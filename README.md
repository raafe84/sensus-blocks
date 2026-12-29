# Klocki — 1.3.1-test (previously Sensus Blocks)

Experimental original falling-block puzzle application targeting Sensus IHU 3.2. The vehicle view reports the startup status and permits a diagnostic touch confirmation; gameplay remains locked pending verified vehicle state. No service, autostart, VBF, firmware modification or vehicle-control functionality.

## Changes in 1.3.1-test

- Register the collapsed home-screen tile's title and image.
- Short display name: Klocki.
- Smaller artwork within unchanged icon canvas sizes, to improve spacing.

The package ID is unchanged (0x000000F4); do not replace unrelated apps with this ID. The repository remains non-discoverable.

## Verification

- 1.3.0-test: original Homebrew Windows installation test passed, and the tester reported successful IHU 3.2 startup and touch on 2026-12-29. A missing collapsed tile title/icon and oversized menu icon were reported.
- 1.3.1-test: ARM/WinCE static checks, game logic, mock UI, HMI layout policy, and original SPAppstore repo-tool.py check passed. The Windows installation test could not be rerun on the Linux build host. The fix is not yet verified on a real IHU.
- Gameplay lock is unchanged.

Test parked only. Stop if unexpected behavior occurs. Not affiliated with Volvo, OpenIHU or SPAppstore. The packaged license notices include the SPAppstore noncommercial license for the adapted tile description implementation.
