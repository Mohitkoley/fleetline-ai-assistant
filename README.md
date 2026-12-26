# Fleetline — AI Fleet Assistant

An independent demo combining a SwiftUI trip manifest with the official TensorPass AI Connect React SDK (v0.1.27). The scenario is a fleet dispatcher who needs to understand a trip's latest status while mobile. The data are fabricated snapshots, not a live dispatch system.

## What's implemented

- Native SwiftUI navigation, local bundled data, loading/error/retry states and a configurable HTTPS browser handoff scoped to the selected trip ID.
- Responsive React dashboard with trip selection, deep-linked trip, connection picker using the real AI Connect SDK, question suggestions, streaming answer/tool trace rendering and disconnected-state guard.
- One restricted, read-only SDK tool, `get_trip_status(tripId)`, using fictional in-memory data. No backend, database, provider API key, driver identifiers or permissions.
- Tool validation, unknown-tool rejection, snapshot labeling and six automated tool-level tests.

## Architecture

```text
SwiftUI manifest -> Trip detail -> OS browser (HTTPS ?trip=FL-2042)
       |                                |
   bundled JSON                         React dashboard
                                        |
                             AiConnectProvider / useAiChat
                                        |
                         Visitor's AI Wallet or sign-in flow
                                        |
                         get_trip_status (read-only ToolSource)
                                        |
                                local dummy JSON
```

The Swift app intentionally hands off rather than claiming that the Safari extension works inside an app's WKWebView. The app never receives wallet secrets. The browser's default may not be Safari; use Safari or the TensorPass browser with wallet enabled. The native app remains usable offline for local snapshots.

## Run web

Use Node 24+ and npm. The demo uses published packages; contributing directly to the upstream source repository separately requires Node 26+.

```sh
cd web
npm ci
npm test
npm run build
npm run dev
```

Visit http://localhost:5173/?trip=FL-2042. To exercise the AI path, connect your own provider through AI Wallet or available sign-in. A public site key is needed for hosted TensorPass sign-in/free answers; see [official site key documentation](https://tensorpass.app/docs/quickstart/site-key). Create it for a domain you control and populate `web/.env.local` (see `.env.example`). Never put model-provider secrets in a Vite variable.

Deploy the `web/dist` directory to an HTTPS host you control, including `callback.html`; use the root of the origin because the callback path is absolute. Configure the site key/verification on the registered domain as required by TensorPass. No site is registered or published by this draft.

## Run iOS

Needs macOS with Xcode 15+ and XcodeGen.

```sh
cd ios
brew install xcodegen # only if not already installed
xcodegen generate
open FleetAssistant.xcodeproj
```

Select an iOS 17+ simulator or your iPhone. Change the demo bundle ID and select signing team if installing on a physical device. Build and run. In the app's gear/settings screen, enter the HTTPS URL of the deployed web page. Select FL-2042, tap Open AI Connect, connect your AI, and ask "Why is this trip delayed?" Compare the answer and the tool trace with the trip snapshot. Try FL-2043, an unknown ID, and disconnect.

The test target checks the scoped URL, rejects insecure URLs, and decodes the local fixture. On macOS run Product > Test. The iOS code has not been built or tested in Xcode on this Linux cloud environment.

## Cloud verification

See [verification results](evidence/VERIFICATION.md) and screenshots in the evidence directory. Web build, unit tests and browser smoke checks passed. Actual wallet sign-in, iOS compile and Safari are explicitly pending.

## Suggested manual acceptance test

1. Select FL-2042 in iOS. Verify the delayed badge and local ETA 35 min. Use airplane mode, reopen, and confirm the local detail works.
2. Restore network, configure HTTPS URL and open the AI Connect page; verify FL-2042 is preselected. Turn on the wallet in Safari if needed.
3. Connect your own AI, send the question above, inspect the real `get_trip_status` result. It should indicate a road diversion and a 35-minute ETA, labeled fictional. No generated answer is included or represented as an actual model output in this draft.
4. Disconnect, check that sending is disabled, then reconnect. Try a malformed/unknown trip ID question and verify the assistant does not substitute invented data.
5. Test VoiceOver/Dynamic Type, rotation, browser exit/return and unavailable network. Record actual observed results and any defect.

## Review and disclosure

This is an AI-assisted draft created by ChatGPT at Mohit's request, not evidence that Mohit independently wrote or tested it. Mohit should run, understand, review, modify and validate it himself before using it in an application; describe the AI assistance honestly. No external submission, GitHub repo, star, issue or pull request was made. No claim is made that TensorPass, wallet sign-in or model-provider responses were end-to-end tested.

SDK reference: [AI Connect repository](https://github.com/tensorpass/aiconnect) and [official React quickstart](https://tensorpass.app/docs/quickstart/react). This project is not affiliated with or endorsed by TensorPass.

## Cloud macOS CI (no physical Mac needed for simulator builds)

The manual GitHub Actions workflow `.github/workflows/ios-simulator.yml` uses the standard hosted Apple Silicon `macos-15` runner with Xcode 16.4 and an available iOS 18 simulator selected at runtime. It runs the XCTest unit and UI test targets, capturing an actual simulator screenshot, Xcode test result bundle and zipped simulator-only .app. The job is capped at 20 minutes and retains artifacts for seven days; it requires neither Apple Developer membership nor signing credentials. No app is distributed, published or submitted.

To run: commit **source** (including the hidden `.github` directory) into a new private GitHub repository. Open Actions → Fleetline iOS simulator → Run workflow. Confirm available included GitHub Actions compute credit first: private repository runs may incur usage charges after the allowance is exhausted. The resulting app is for the simulator, not a signed device IPA. Live Safari AI Wallet testing still requires an authorized provider and a real Apple device or supported browser.

Official references: [GitHub-hosted runners](https://docs.github.com/en/actions/reference/runners/github-hosted-runners), [macOS-15 runner software](https://github.com/actions/runner-images/blob/main/images/macos/macos-15-arm64-Readme.md), [GitHub Actions billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions).
