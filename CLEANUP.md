# Clean Godot development branch

This branch is a recovery baseline, not a verified new game build.

- Authoritative design: `Agents.md` (same content as main at 29a3743).
- Parent snapshots: main 29a3743 and deployment cfef327. They retain all original files, including the legacy HTML prototype and previous screenshots.
- This worktree contains only the Godot game as the game entry point. The old root `index.html`, `style.css`, `game.js`, editor cache, duplicate import artifacts and misleading screenshots are not present here. Nothing was deleted from the historical branches.
- Existing Godot source and exported Web files were preserved byte-for-byte; visual/audio/gameplay defects remain. Do not claim an APK or visual acceptance.
- `start.sh` runs `tools/preview.mjs`, which explicitly serves `whiskerwood_godot/build/web/`, correctly declares OMGithub's deployment-output metadata, checks the Godot launcher and requires WASM/PCK. No fallback to legacy HTML.
- `capture.sh` runs `tools/capture-godot.mjs`, which rejects the legacy canvas, waits for Godot startup to finish, then captures actual landscape screenshots at 1920×1080 and 844×390. Inspect the resulting images and gameplay before reporting success. The hosting platform may still produce its own fixed-size screenshots; those are not acceptance evidence.
- The `.godot/` cache is ignored. Web export is retained intentionally for preview. Re-export the project after every source/asset change; do not treat an old build as evidence of changes. Keep Android builds and screenshots out of source control. `build/.gdignore` prevents importing exported assets back into the Godot source.

## Next actions for the implementation agent

1. Fetch this clean branch and use it as the project base in a new session/worktree; don't force-reset, discard or overwrite a modified active worktree. If the platform requires the existing session, inspect its changes, preserve them, and selectively apply these startup/capture/ignore changes. Never serve the old HTML again.
2. Run Godot or install it as already authorized; verify the checked-in export with the actual preview. Re-export after any change to Godot source.
3. Start the project using the OMGithub launcher and set a reachable capture URL. Run `CAPTURE_URL=... CAPTURE_DIR=... bash capture.sh`. Verify both screenshots visually. Test actual touch interactions and save/reload.
4. Fix the substantive issues: primitive BoxMesh/SphereMesh placeholder models, missing music/cat audio, invisible HUD restore button inside the hidden CanvasLayer, absent actual animation updates, missing two-finger pinch zoom/orthographic size changes, hardcoded level/currencies, partial legacy migration, recursive embedding of previous JSON, missing Pelusita discovery. Keep source and export synchronized.
5. Deliver the original detailed 3D visual vertical slice described in Agents.md. Android export is deferred until SDK is available. No automatic billing or production changes.

These recovery scripts have been statically reviewed but not executed in the OMGithub runner. Report actual results and errors honestly.
