# Game Shelf agent testers

This repo is pierridotite/mobile-agent-testers set up for Game Shelf (AnnealTechGit/Game-Shelf,
private). The runs happen here, in a public repo, so GitHub's runners (macOS included) are free.
Reports, screenshots and build logs are encrypted with our key; the public log shows counts only.

## What was added for Game Shelf
- `gameshelf/build.sh`: builds the app with pnpm (the template's Expo build uses npm, which the
  Game Shelf workspace refuses). Test builds leave out RevenueCat and Sentry, so purchases are off
  and no crash reports are sent.
- `briefs/gameshelf.md`: what the testers do in Game Shelf and what they must never do.
- `gameshelf/run.sh`: starts a run with the right settings.
- `.github/workflows/agent-testers.yml`: Node 22 for the builds, and an optional `APP_LOGIN`
  secret written to the runner only, so testers can sign in to a test account.

## Secrets (repo Settings, Secrets and variables, Actions)
| Secret | What goes in it |
|---|---|
| `ARTIFACT_PASSPHRASE`, `CLAUDE_CODE_OAUTH_TOKEN` | Set by `setup.sh` |
| `SOURCE_REPO_TOKEN` | Fine-grained token, read-only Contents on AnnealTechGit/Game-Shelf only |
| `BUILD_ARGS` | One per line: `EXPO_PUBLIC_CLERK_PUBLISHABLE_KEY=...`, `EXPO_PUBLIC_API_BASE_URL=https://yourgameshelf.com`, `EXPO_PUBLIC_CLERK_PROXY_URL=https://yourgameshelf.com/api/__clerk` |
| `APP_LOGIN` (optional) | The test account's email and access code, for testers to sign in |

## Run
```bash
bash gameshelf/run.sh                 # 2 Android + 2 iOS phones on main
bash scripts/collect.sh <run id>      # decrypt the reports into runs/<id>/SUMMARY.md
```
