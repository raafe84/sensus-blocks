# Sensus Blocks 1.3.0-test

Experimental falling-block puzzle application targeting Sensus IHU 3.2. This candidate contains both the native view and the game sources. Its vehicle view reports the startup status and permits a single diagnostic touch confirmation; gameplay remains locked pending verified vehicle state. It has no service, autostart, VBF, firmware modification or vehicle-control functionality.

This is not a finished playable in-vehicle game. It is not discoverable in Homebrew. It must not be used to replace any existing package. Its candidate ID 0x000000F4 and part number 99780432AA are not verified to be unused on an individual car.

## Verification

- Executable compiled with supplied OpenIHU SDK and Zig 0.17.1, WinCE ARM.
- Game logic, mock DOM UI, QML policy expression, native HMI bounds tests: pass.
- SPAppstore original repo-tool.py check, commit d769a2174582b84c893a5ea33a505acb524f2549: pass.
- Original SPAppstore repo-tool.py test for this exact game package: PASS on Windows 11 on 2026-12-29, as reported by the tester operator (14 files installed; no reported uninstall errors).
- Actual IHU and Qt Quick runtime: not yet tested.
- Earlier, a separate diagnostic package passed installation and removal on Windows. That result does not transfer automatically to this package.

Start test on a bench or parked only, with a recovery plan, after installation tests and package ID verification. Do not approve any replacement or conflict warning. Stop if unexpected behavior occurs.

Not affiliated with Volvo, OpenIHU or SPAppstore.
