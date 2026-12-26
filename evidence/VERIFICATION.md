# Cloud verification — December 26, 2026

| Check | Result |
| --- | --- |
| TypeScript / Vite production build | Passed |
| Tool unit tests | 6/6 passed |
| JSON fixture parity (SwiftUI and React) | Matched |
| Chromium desktop dashboard (1280px) | Passed |
| Chromium mobile viewport (390px) deep link / trip selection / prompt fill | Passed |
| Mobile horizontal overflow | None at tested viewport |
| Disconnected send guard | Passed |
| Real SDK connection picker | Opened, displayed OpenRouter sign-in |
| Uncaught browser JS errors | None in smoke test |
| Actual AI provider sign-in and chat | Not tested; needs an authorized account |
| Native compile / XCTest / iPhone Safari / VoiceOver | Not tested; requires Xcode and a real device |
| HTTPS hosting and site key | Not set up |

The images are screenshots of the actual local React build in Chromium, not SwiftUI screenshots. They contain no model-generated response. The app is a demo using fictional local snapshots.

To reproduce the web browser smoke test after building, set CHROMIUM_PATH to an installed Chromium executable and run `npm run smoke` from web; it launches a local production preview and writes the screenshots.
