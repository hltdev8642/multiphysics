# Multiphysics (PRGD + IBSIT + MBCS)

Combined, API-only physics enhancement for Teardown.

- PRGD-inspired: FPS-based debris cleanup, optional dust/explosion/fire on break, dynamic light disable (once)
- IBSIT-inspired: Impact-based crumble + optional gravity collapse impulse
- MBCS-inspired: Mass-based collateral holes with conservative limits
- Dual UIs: options.lua (main menu) and pause overlay button ("Multiphysics")
- All settings under savegame.mod.mphys.* to avoid collisions

Notes

- This mod uses official API functions only (see ref/function_list.lua).
- The project runs inside Teardown; static analyzers may flag Ui*/Query*/Set* as undefined.
- Defaults are conservative. Tune via the main menu or pause overlay.

Attribution

- Inspired by Progressive Destruction, Impact Based Structural Integrity, and Mass Based Collateral System. Reimplemented and consolidated with original assets excluded.
