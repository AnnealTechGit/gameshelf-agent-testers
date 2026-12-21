#!/usr/bin/env bash
# Starts a Game Shelf test run with the right build settings.
# Usage: bash gameshelf/run.sh [android personas] [ios personas] [ref] [brief]
# Default: the first shadow run, 2 Android + 2 iOS phones on main with the Game Shelf brief.
set -euo pipefail
ANDROID=${1:-anna,malik}
IOS=${2:-clara,jonas}
REF=${3:-main}
BRIEF=${4:-briefs/gameshelf.md}

gh workflow run agent-testers.yml \
  -f source_repo=AnnealTechGit/Game-Shelf -f ref="$REF" \
  -f app_dir=artifacts/game-shelf -f app_id=com.yourgameshelf.app \
  -f android_build='bash "$GITHUB_WORKSPACE/gameshelf/build.sh" android' -f apk_path=gameshelf-test.apk \
  -f ios_build='bash "$GITHUB_WORKSPACE/gameshelf/build.sh" ios' -f ios_app_path=gameshelf-test.app \
  -f android_personas="$ANDROID" -f ios_personas="$IOS" \
  -f brief="$BRIEF" \
  -f block_hosts='app.posthog.com eu.i.posthog.com us.i.posthog.com graph.facebook.com api.mixpanel.com api2.amplitude.com sentry.io api.revenuecat.com'
echo "Started. Follow it with: gh run watch"
