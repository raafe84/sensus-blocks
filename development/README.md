# Klocki — development source, 1.3.1-test

Source snapshot of the installed IHU 3.2 startup-test app (native WinCE/ARM, Qt Quick 2.0) and the separate playable browser edition. Existing Homebrew distribution files remain in the repository root and packages directory.

- native/ — C++ host and HMI layout handling
- qml/ — Qt Quick interface
- src/ — shared game engine and browser template
- assets/ — application icons
- tests/ — engine, UI, port and layout tests for the development snapshot
- licenses/ — third-party notices
- docs/ — static validation and package check records
- tools/ — browser/QML asset generator and static binary verification

Klocki.html is the standalone phone/PC edition. The vehicle startup-test application is not the finished vehicle game. This snapshot does not contain a release/deployment pipeline or generated binary files. The package checks and Windows test status are recorded separately. No changes were made to the installed package in this source-only update.

## System-managed fullscreen (development)

The **Pełny ekran** button is shown only in a visible, expanded home-screen tile
(layout state 3) when the optional IVIExtension fullscreen API is available.
A click requests the system's own fullscreen view; the app waits for the HMI
widget-state handshake and renders inside the newly allocated safe region.
The system's own Home/back control exits fullscreen. No independent fullscreen
window, forced layout, vehicle-state override, or firmware changes are used.

The latest source snapshot had an unconditional `allowed: true` binding.
The fail-closed read-only policy is restored here: without a verified, fresh,
parked and game-permitted state, gameplay stays locked. Fullscreen can still
be tested on the locked status panel. There is no verified native parking
provider in this project.

Independent structure and safety tests:
```
node --test tests/structure.test.js
node --test tests/safety.test.js
```
The legacy `port.test.js` entry runs both, so existing package builders retain
both checks. An optional desktop smoke test uses PySide6 (Qt 6, not the car's
Qt 5.1): from development, run `python tests/fullscreen_qml_test.py`.

The ARM build and static PE checks do not certify runtime compatibility or
driver-distraction compliance. No vehicle installation is part of this source
change.
