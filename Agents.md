# WHISKERWOOD — Cat Sanctuary: mandatory project instructions

Status: owner-directed reconstruction specification, 2026-12-25.
This file is the authoritative design brief for all subsequent implementation, session restarts, and context compaction. The owner has rejected the visual implementation of the existing prototype. Earlier instructions about traditional pixel art and portrait-first mobile web layouts are superseded by this document.

## 1. Non-negotiable scope

This is a native Android game, not a web dashboard, website, administration panel, or reskinned Canvas 2D prototype. Reconstruct the game presentation, renderer, interaction architecture, and assets; do not perform another cosmetic CSS patch.

Preferred engine: Godot 4, GDScript, engine-native UI, real-time 3D rendering, orthographic isometric camera, dedicated scene/resource/animation/audio/save systems, and an Android export target. This is a proposed implementation direction that the owner expects to be followed unless a technical blocker is documented and an alternative is approved. If OMGithub cannot build or preview Godot, explain the limitation and ask before substituting a different architecture. A web export may be used only as a development preview, not as the final Android product. Do not claim an Android build or hardware acceleration that has not been verified.

Preserve the existing prototype and its saves as a legacy baseline. Do not delete or overwrite the user's work, reset progression, alter unrelated OMGithub infrastructure, or deploy billing. Use an incremental migration on a dedicated development branch or equivalent safe workflow.

## 2. Approved visual direction

The owner's attached reference demonstrates a polished stylized 3D isometric miniature sanctuary/diorama, not traditional low-resolution pixel art. Reproduce the level of quality and type of presentation with original designs, not the source game's assets, layout, branding, characters, or UI.

Reference characteristics:
- Open, roofless/cutaway furnished rooms in a true three-dimensional world, with visible wall thickness, floors, doors, windows, furniture, decorations, and indoor/outdoor transitions.
- Distinct cozy rooms with harmonious colors, readable materials, expressive props, rounded characters, and visible cats interacting with their surroundings.
- Soft shadows, ambient occlusion, warm lighting, environmental depth, and a clear orthographic isometric camera.
- A living environment with meaningful detail filling the camera view, rather than a tiny bare grid surrounded by empty space.
- Original high-quality 3D models, materials, animation rigs or equivalent animation resources, and illustrated icons. No primitive shapes, default emojis, or flat geometric placeholders as final assets.

If the reference image is not available in the current session, use the written criteria above and request the image if needed; do not pretend it was inspected.

## 3. Landscape first, without exceptions

- Native Android landscape orientation; design for 1920 x 1080 (16:9), and adapt to wider phone displays (19.5:9 and 20:9).
- No 9:16 portrait-first game. No external GUI around the game world.
- Full-screen world, safe areas for notches and system gestures, and touch-friendly hit targets.
- A portrait development runner screenshot is not proof of correct landscape implementation.
- Smooth touch pan, two-finger pinch zoom, bounded camera movement, focus on a selected cat or room, optional rotation where useful, and correct depth/occlusion.

## 4. Sanctuary world and visual density

Start with a small, modest, partially neglected shelter, limited funds, one rescued cat, and most progression locked. Small does NOT mean visually empty or unfinished.

The first playable shelter should contain a furnished entrance/reception, sleeping area, cat beds, food and water bowls, scratching posts, toys, shelves, storage, windows, doors, decor, and a small outdoor garden. At least two visually distinct interior spaces must be observable. Implement intelligent roof/wall cutaway so the player can see cats inside and interact with them.

Support expanding, moving, upgrading, and decorating rooms on a construction grid. Later unlock feeding stations, litter boxes, playgrounds, gardens, quarantine and rehabilitation rooms, veterinary clinic, maternity wards, storage, adoption center, memorial garden, and staff facilities. Every built facility needs an actual visible world representation and gameplay function. Use original props and decorations, not an exact recreation of another game.

Implement environmental animation, day/night lighting, weather, seasons, and ambient detail progressively. Keep performance appropriate for Android.

## 5. Cats and living simulation

Cats are persistent individuals, not decorative randomly-moving objects. Use original stylized 3D models with distinct coats, markings, colors, sizes, body shapes, faces, ears, tails, and age stages. Provide idle, walk, run, sleep, eat, drink, groom, play, scratch, sit, and affectionate reaction animations. Implement navigation, obstacle avoidance, and believable autonomous actions driven by needs, personality, relationships, and surroundings.

Retain and complete the existing design concepts: individual names, sex, breeds, age, health, hunger, thirst, hygiene, energy, happiness, stress, affection, trust, favorite food/toys/sleeping spots, histories, personality, memories, friendships, rivalries, family, social behavior, responsible breeding, genetics, inheritance, ancestry, aging, and lifecycle. Prepare visitors, adopters, volunteers, veterinarians and staff.

Preserve Pelusita as a hidden Easter egg with a unique original appearance, authentic in-world discovery trigger, persistent state, and special interactions. Do not expose the discovery condition in ordinary player-facing menus.

## 6. HUD and emotional design

The presentation must feel like a native mobile game, with an illustrated original HUD overlaying the world. Avoid generic HTML cards, browser dashboard navigation, oversized empty panels, CSS restyling, emojis as permanent icons, redundant labels, and overlapping controls.

- Compact level/XP, coins/gems, reputation, and relevant needs indicators.
- Illustrated, attractive action buttons with animated feedback, contextual cat/room menus and satisfying reward notifications.
- Collapsible navigation. No permanently open external panels.
- HUD opacity and UI scale must be adjustable and persist.
- Dedicated observation/cinematic mode that hides the HUD while cats continue living autonomously. Provide a discreet way to restore the HUD and keep camera controls usable.
- Smooth transitions, soft touch feedback, optional haptics, and readable layouts at multiple landscape sizes.
- Cute reactions, hearts, expressions, purrs, and varied animation, not just textual feedback.

## 7. Real audio and persistent settings

Implement an actual audio manager using original or properly licensed sound assets. Do not use copyrighted recordings or music from the reference game.

Include relaxing original background music, variations for day/night, multiple cat meows, purrs and playful sounds, nature ambience (birds, rain, wind), button clicks, construction, rewards, rescue/discovery sounds, and suitable variation to avoid repetition.

Independent, functional controls: master, music, UI sounds, gameplay effects, ambient sounds, and cat sounds. Settings also include HUD opacity, UI scale, camera sensitivity, graphics quality, reduced motion, haptics, and English/Spanish language. All settings survive reload/relaunch and actually change the corresponding system. Audio behavior must be verified, not inferred from the existence of sliders.

## 8. Progression, economy, and monetization

Migrate compatible gameplay state and mechanics: coins, premium gems, XP, levels, skill points, research points, reputation, rescues, facility construction, cat needs and relationships, missions, daily rewards, and existing localization.

Starting content is intentionally limited. Create a real branching skill tree and research progression with dependencies, locked nodes, costs, meaningful effects, and clear unlock conditions. Gate facilities, equipment, locations, services, and advanced mechanics by progress. Balance income, care expenses, donations, construction, research, rewards, rescue capacity, and time so free players can progress meaningfully.

Prepare optional future monetization: exclusive premium cosmetics and optional progression accelerators. No real billing, purchase simulation represented as real billing, charge, or activation without explicit authorization. Keep core rescue/care gameplay accessible and avoid requiring payment for ordinary progression.

## 9. Verified legacy code audit (published baseline)

Repository: ProfePikashu/PlayGround.
Baseline: deployment commit 7f3912a1ac175fb9fe6862a9a720d95a530ddab4 and checkpoint 33c209f46f12f2ac3f5f48b1236d5aad71680cb9. These are published snapshots; newer live-session changes may exist and must be checked before migration.

- index.html, style.css and game.js implement a browser Canvas 2D game and DOM-based dashboard-like HUD. The landscape CSS media queries do not constitute a landscape-locked native Android app.
- game.js uses getContext('2d'), polygon/rectangle/circle drawing, a small hardcoded terrain grid, primitive building/tree/cat functions, and manually fixed facility placements. The published tree contains no 3D asset or game audio library.
- hitTest() is called by the pointer handler but is not defined in the verified source snapshot.
- Several data-build, data-rescue, data-pet-action, and data-skill UI controls lack corresponding handlers in the published source; research and missions contain largely static presentation. Verify these mechanics end to end before claiming they are complete.
- Existing audio volume fields are stored but no playback engine is present. Master and separate cat-volume controls are missing. Graphics quality is saved but not applied to real rendering quality. UI-scale is set as a CSS variable but not meaningfully implemented.
- discoverPelusita() exists, but is not connected to a discovery trigger in the published snapshot.
- Hidden legacy-state DOM elements remain coupled to renderUI(); gameplay and rendering must be separated. Avoid duplicate rewards, repeated state mutation or recursive save/render behavior.

Verify the latest worktree before migration. Do not assume a visible button, placeholder, or named function means a finished mechanic.

Preserve the legacy whiskerwoodSave localStorage data via a versioned, non-destructive migration or a documented import path into the native save system. Test old saves, new saves, save reload, and no accidental reset of money, XP, cats, inventory, upgrades, or settings.

## 10. First implementation milestone: playable visual vertical slice

Prioritize visual quality and working core interactions BEFORE adding more advanced gameplay. Deliver actual playable content, not another planning report or cosmetic CSS patch:

1. A real 3D isometric furnished starting shelter with at least two interior spaces.
2. One detailed animated cat with believable movement and a working feeding interaction.
3. Functional landscape camera and touch controls.
4. Original illustrated and hideable game HUD with opacity and scale settings.
5. Real music, cat meows, purrs, and sound effects with working volume controls.
6. Save and reload functionality.
7. A clear migration status for remaining mechanics.

Then expand the game in milestones, keeping the same approved visual direction.

## 11. Acceptance gates and evidence

Before reporting completion, inspect and verify actual gameplay:
- Landscape screenshot at 1920 x 1080 or equivalent 16:9 viewport.
- HUD-hidden screenshot.
- Close-up of the visible interior rooms and actual cat model.
- Touch camera/pinch zoom and interaction tests.
- Sound playback and settings tests.
- Saved game reload and legacy migration tests.
- Verified list of functional, incomplete, and deferred systems.
- Android export/build status, including explicit blockers.

A syntax check, successful server launch, static mockup, empty grid, or screenshot of a portrait dashboard is not acceptance. If the environment cannot furnish interactive or Android evidence, report exactly what remains unverified. Do not fabricate results.

## 12. Operational rules

- Run long-lived servers and watchers in persistent sessions such as tmux; do not background them in bounded commands without explicit detachment and cleanup.
- After a timeout, inspect the process and endpoint before retrying or claiming failure.
- When applicable, use the available Playwright/Chromium capture environment to verify the development preview, using the actual project URL and dimensions. Inspect the rendered screenshot, not just build status. Report software rendering honestly.
- Never alter OMGithub infrastructure or generated deployment/checkpoint refs just to change the game's appearance.
- Keep this specification in the repository; carry it forward across context compaction and session restoration. If a local copy is stale, fetch the authoritative file from main without resetting or discarding the active worktree.
- Do not commit, merge, publish or delete unrelated changes without the owner's authorization.

The current visual prototype has been rejected. Rebuild the game according to this document.
