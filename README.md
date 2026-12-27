# Fleetline — AI Fleet Assistant

An independent, AI-assisted demonstration connecting native SwiftUI fleet operations with TensorPass AI Connect React SDK 0.1.27. All trip data is fictional, local and read-only; this is not live GPS tracking or a production dispatch service.

**Live demo:** [Fleetline (delayed trip)](https://fleetline-ai-assistant.vercel.app/?trip=FL-2042)

## Architecture

- **iOS:** SwiftUI navigation, local bundled JSON, loading/error/retry, trip detail, and configurable HTTPS browser handoff. No provider credentials or personal data in the native app. Open the link in Safari or a browser that supports AI Wallet; the project does not assume Safari extensions run inside WKWebView.
- **Web:** Vite + React, AiConnectProvider and useAiChat, one read-only get_trip_status(tripId) ToolSource, schema validation, answering-state guard supporting eligible guest and connected sessions and streaming tool trace. The app never updates trips or contacts a driver.
- **Data:** Three fictional trip snapshots shared between iOS and the browser. The AI should cite the snapshot, not invent live tracking data.

## Verified results (December 26–27, 2026)

| Check | Result |
| --- | --- |
| Web production build | Passed |
| Tool unit tests | 6/6 passed |
| Chromium mobile/desktop smoke checks | Passed; real SDK connection picker opened |
| macOS Xcode 16.4 simulator build | [Passed, 2m 42s](https://github.com/Mohitkoley/fleetline-ai-assistant/actions/runs/51926217999) |
| Native XCTest | 3 unit + 1 UI test passed, zero failures |
| Production HTTPS / deep-link | Verified |
| GitHub → Vercel continuous deployment | [Ready from commit a5b045f](https://vercel.com/mohit-koleys-projects/fleetline-ai-assistant/DXe7ixHX6g71YaEm4Eigrmf5zkfg) |
| Real AI Connect reply in iPhone Safari | Passed (Dec 27): `get_trip_status` called for FL-2042; model returned 35-minute ETA, 12-minute road-diversion delay and 22.1 km remaining, labeled fictional. |
| Native app on physical iPhone | Not yet tested; native verification is simulator-only. |

The native simulator artifact and Xcode result bundle are available in the linked CI run (artifact retention applies). The screenshots in the repository evidence directory show the original React smoke test, not the iOS UI.

## Run locally

Web (Node 24+):

```sh
cd web
npm ci
npm test
npm run build
npm run dev
```

On your Mac with Xcode and XcodeGen:

```sh
cd ios
xcodegen generate
open FleetAssistant.xcodeproj
```

Choose an iOS simulator. For a physical iPhone, configure your own signing team and bundle ID. Enter the hosted HTTPS demo URL in the app's gear/settings screen. Select FL-2042 and open the AI Connect page.

## Cloud development

- The actual source is tracked in web/ and ios/. The ZIP is an archival initial package, not the current source of truth.
- Push web changes to main to deploy to Vercel automatically. The existing project uses the web root, Vite preset, npm ci, npm run build, and dist output folder. Its public URL remains unchanged.
- Run the Fleetline iOS simulator workflow manually from GitHub Actions; it uses versioned source, a real macOS runner, and no device signing. Check remaining included compute before rerunning; it is capped at 20 minutes.
- Hosted TensorPass sign-in and eligible free answers are enabled with a registered, public site key in `web/.env.production` (see the [official site-key docs](https://tensorpass.app/docs/quickstart/site-key)). No provider secrets belong in Vite variables. Visitors can use eligible free answers or their own connected provider.

## Acceptance checklist

1. Select FL-2042, verify delayed status and 35-minute ETA, then open the configured HTTPS page.
2. Use eligible free AI or connect your own AI account, then ask why the trip is delayed. Inspect the actual get_trip_status trace and compare its fictional road-diversion snapshot. Reconnect and test an unknown ID, offline and browser return.
3. Still to test: native app on a physical iPhone, Dynamic Type, VoiceOver, rotation, browser return and offline/connection recovery.

## Disclosure

Built with ChatGPT assistance at Mohit's request as an independent demo. Mohit should review, understand, and verify the project before presenting it; do not claim independent authorship or tests that haven't happened. Not affiliated with or endorsed by TensorPass. No recruiter submission or upstream PR has been made.

References: [AI Connect repository](https://github.com/tensorpass/aiconnect), [React SDK quickstart](https://tensorpass.app/docs/quickstart/react), [Vercel Git deployment](https://vercel.com/docs/git).
