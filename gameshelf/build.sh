#!/usr/bin/env bash
# Builds Game Shelf for the agent testers. Used as the custom android_build / ios_build command,
# because the template's Expo build installs with npm and Game Shelf is a pnpm workspace that refuses npm.
# Usage (cwd = src/artifacts/game-shelf, set by scripts/build/*.sh): bash "$GITHUB_WORKSPACE/gameshelf/build.sh" android|ios
#
# App settings come from the BUILD_ARGS secret, one KEY=VALUE per line. Only EXPO_PUBLIC_* keys are used:
#   EXPO_PUBLIC_CLERK_PUBLISHABLE_KEY, EXPO_PUBLIC_API_BASE_URL (or EXPO_PUBLIC_DOMAIN), EXPO_PUBLIC_CLERK_PROXY_URL
# Leave the RevenueCat keys and EXPO_PUBLIC_SENTRY_DSN out on purpose: without them the app turns
# store purchases off (lib/billing.native.ts) and sends no crash reports (lib/mobile-sentry.ts).
set -euo pipefail
PLATFORM=${1:?android or ios}
APP_DIR=$PWD
WORKSPACE_ROOT=$(git -C "$APP_DIR" rev-parse --show-toplevel)

while IFS= read -r line; do
  line=${line%$'\r'}
  case "$line" in
    EXPO_PUBLIC_REVENUECAT_*|EXPO_PUBLIC_SENTRY_DSN=*) echo "Skipping ${line%%=*}: kept out of test builds" ;;
    EXPO_PUBLIC_*=*) name=${line%%=*}; [[ $name =~ ^EXPO_PUBLIC_[A-Z0-9_]+$ ]] && export "$line" ;;
  esac
done <<<"${BUILD_ARGS_SECRET:-}"
: "${EXPO_PUBLIC_CLERK_PUBLISHABLE_KEY:?add EXPO_PUBLIC_CLERK_PUBLISHABLE_KEY to the BUILD_ARGS secret}"
unset EXPO_PUBLIC_SENTRY_DSN EXPO_PUBLIC_REVENUECAT_IOS_API_KEY EXPO_PUBLIC_REVENUECAT_ANDROID_API_KEY
export SENTRY_DISABLE_AUTO_UPLOAD=true CI=1

# Same pnpm as the EAS production profile (eas.json), only the mobile app and its workspace libraries
cd "$WORKSPACE_ROOT"
npx -y pnpm@10.26.1 install --frozen-lockfile --filter "./artifacts/game-shelf..."
cd "$APP_DIR"

if [ "$PLATFORM" = android ]; then
  npx expo prebuild --platform android --no-install
  # x86_64 only: the emulators are x86_64, and one ABI keeps the build short
  (cd android && ./gradlew assembleRelease -PreactNativeArchitectures=x86_64 --build-cache)
  APK=$(find android/app/build/outputs/apk/release -name '*.apk' | head -1)
  cp "$APK" "$APP_DIR/gameshelf-test.apk"
else
  npx expo prebuild --platform ios --no-install
  (cd ios && pod install)
  WS=$(ls -d ios/*.xcworkspace | head -1); SCHEME=$(basename "$WS" .xcworkspace)
  xcodebuild -workspace "$WS" -scheme "$SCHEME" -configuration Release -sdk iphonesimulator \
    -arch arm64 -derivedDataPath ios/build CODE_SIGNING_ALLOWED=NO build
  rm -rf "$APP_DIR/gameshelf-test.app"
  cp -R "$(ls -d ios/build/Build/Products/Release-iphonesimulator/*.app | head -1)" "$APP_DIR/gameshelf-test.app"
fi
