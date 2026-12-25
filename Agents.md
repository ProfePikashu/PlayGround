# WHISKERWOOD — Cat Sanctuary: mandatory project instructions

Status: owner-directed master specification, updated 2026-12-25 after the genuine Godot Web preview opened successfully.

**CURRENT ACTIVE MILESTONE: UI/HUD reconstruction first.** The 3D engine and cleaned preview architecture are accepted as a technical foundation. The current HUD and placeholder art are not approved. Do not start downloading or integrating 3D asset packs, expanding rooms, or implementing new gameplay features until the new HUD is visually approved. Preserve the working Godot world during this milestone.

This file is the single authoritative master design brief, implementation roadmap, audit history, and operational guidance for all subsequent sessions. Update this same file on main when the owner authorizes new decisions; do not create a new Markdown brief for each iteration. Any historical CLEANUP.md is retained only as a historical record, not a competing specification. Fetch the latest origin/main:Agents.md at the beginning of each session and after context compaction. Earlier instructions about traditional pixel art, portrait-first mobile web layouts, and the rejected HTML prototype are superseded.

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

### 6.1 Mandatory next task — completely redesign the in-game HUD

The owner has rejected the current Godot interface in the latest visible preview: generic dark gray rectangular panels, tiny almost invisible text, oversized empty controls, hardcoded numbers and unintuitive text-only FEED/HIDE buttons. Do not recolor those panels and report success. Replace them with a coherent, polished, original mobile game interface while leaving the working 3D environment intact.

Visual direction:
- Create a dedicated cozy sanctuary UI theme: warm ivory/cream surfaces, deep forest/sage accents, honey/gold reward accents, gentle peach or lilac secondary accents, readable dark text, clearly visible key icons, delicate borders, subtle depth, and soft but defined shadows. This palette is a suggested starting point, not a restriction on an improved original theme.
- Use original illustrated game icons or properly licensed icon assets, not operating-system glyphs, text approximations, default emoji, gray Godot theme buttons, generic browser cards, or tiny unreadable text. Every icon must be recognizable at small landscape-phone sizes.
- Buttons must look unmistakably tappable: consistent silhouette, coherent icon scale, distinct normal/pressed/selected/focused/disabled states, subtle press animation, and a small satisfying UI sound if an appropriate licensed/original effect is available. Make the action understandable at a glance without relying on long labels. Use short localized labels only where helpful; use accessible descriptions/tooltips for icon-only actions.
- Maintain a calm, cozy, light but readable visual identity. Do not place dark-on-dark or light-on-light text or icons. Aim for contrast of at least 4.5:1 for ordinary labels and 3:1 for large text/essential controls, including against real bright and dark scene backgrounds.
- Clearly separate visual hierarchy: game world first; currencies and progression second; primary controls third; contextual detail panels only when requested.

### 6.2 Landscape HUD hierarchy and controls

Use engine-native Godot Control nodes with anchors, containers, minimum sizes and a reusable Theme resource; no webpage, no fixed coordinates tied to 1920x1080, and no external dashboard. Adapt to 16:9 and wide Android screens. Respect safe areas; aim for touch hit areas of at least 48 dp on a real phone, with sufficient spacing. Test screen-size scaling instead of assuming that 1920px layout values remain readable when compressed to 844x390.

Suggested original arrangement (adjust as needed to avoid obscuring the sanctuary):
- Top-left: compact paw/level emblem, level and XP bar; compact sanctuary status only if it communicates useful information.
- Top edge: clearly separated coin and gem counters, with distinct illustrated currency icons and actual saved values.
- Top-right: a recognizable illustrated gear for settings and an eye icon for hiding/showing the HUD; optional camera controls grouped discreetly.
- Lower edge or a compact side strip: illustrated shortcuts for cats, rescue, construction, missions, skill/research and market as those systems become available. Do not expose incomplete mechanics as working features. Locked planned systems must be visibly disabled with a concise unlock explanation or omitted until functional.
- On selecting a cat or interacting with its needs, use a small contextual panel with readable cat name, portrait/illustration, hunger/wellbeing bars and clear food/water/play actions. Replace the giant FEED button with an intuitive illustrated bowl action. Do not show a large permanent status card when nothing needs attention.
- Keep the playable scene largely unobstructed; collapse nonessential panels and group actions. Do not clutter every empty corner just because a control can be added.

Use signals to bind HUD to gameplay state. Display the current cat needs, coins, gems, level and XP, not the present hardcoded LV 3, 240 XP, 1,280 coins and 42 gems. For this milestone, if a subsystem has not yet migrated, show a truthful unavailable/locked state or omit its counter; do not invent progress or grant rewards. Preserve and test the existing feeding action and save data.

### 6.3 Eye control and observation mode — non-negotiable

Implement a dedicated always-accessible eye/eye-off icon toggle as an original, cute game button:
- HUD visible: eye icon indicates observation mode is available; tapping hides every nonessential HUD panel, action button, tooltip and notification without pausing the world.
- HUD hidden: a discreet eye-off/restore-eye icon remains visible in the same safe corner; one tap restores the HUD. Make its meaning unmistakable. No HIDE/HUD text-only button.
- Place the eye toggle in an independent overlay/CanvasLayer or sibling Control that is NEVER inside a hidden HUD root, and is not affected by HUD opacity or scale. Create it once, not on each toggle. Do not hide the entire CanvasLayer containing the restore control.
- Continue allowing pan and actual orthographic pinch zoom while observing. Keep the world running and preserve audio, cat activity and camera state. Hiding the overlay must not consume a gameplay action or award XP.
- On save/relaunch with hidden HUD, the restore control still works. There must be no duplicate restore buttons, no inaccessible mode, no invisible hit regions blocking the camera. Show/hide has a short tasteful transition; reduced-motion preference disables motion where applicable.

### 6.4 Real in-game settings and feedback

Replace the default desktop-like Window dialog with an illustrated, responsive in-game settings panel, reachable through the gear. Use meaningful section labels and real sliders/toggles, with consistent iconography. Preserve settings independently: HUD opacity, UI scale, master/music/UI/gameplay/ambient/cat volume, haptics, camera sensitivity, graphics quality, language, reduced motion. Only present as functional what is actually connected; unfinished audio categories must be explicitly unavailable until their sound assets are integrated. A zero volume setting must silence its associated audio. Do not substitute a 650 Hz electronic beep for a cozy UI sound or a cat sound. Do not spend time on full soundtrack production in this HUD milestone.

Persist actual settings and reapply them on reload including hidden state and safe restoration. Keep eye control legible independently. Buttons should provide subtle press feedback, disabled and selected states, and optional haptic feedback that honors the setting. Contextual reactions, hearts and reward animations should be restrained and readable.

### 6.5 Maintainable implementation and immediate fixes

Separate the HUD into reusable scene(s), a Theme and an interface controller rather than adding all new UI into the already monolithic main.gd. Keep game state, save handling, camera and world rendering independent from HUD signals. Do not reconstruct the entire world or introduce unrelated refactors. Preserve the working export and existing save format with safe versioning.

Fix the two related technical blockers identified during source review:
- Correct the incorrect mobile orientation setting from window/handheld/orientation=1 (portrait) to landscape 0 in project.godot. The Web preview appearing horizontal is not proof of correct native orientation.
- Repair the orthographic zoom: bind wheel and two-finger pinch to a bounded Camera3D.size change, not just camera distance. Prevent GUI touches from triggering drag/feeding or competing tweens. Test mouse and mobile touch independently.

### 6.6 HUD-specific acceptance gate

Before proceeding to 3D asset imports or other milestones, deliver actual fresh Godot screenshots and interaction evidence:
1. 1920x1080 landscape screenshot, normal HUD visible and legible, with the current world preserved.
2. 844x390 landscape or equivalent wide-phone screenshot showing buttons, status and safe areas without overlaps or unreadable text.
3. Same scene with HUD hidden and only the discreet eye restoration control visible.
4. Settings panel screenshot showing opacity/scale controls and their effect; do not claim unavailable audio channels work.
5. Repeated hide/show cycles, reload in observation mode, restoration with opacity reduced, touch hit testing, actual feeding state update, zoom/pan, and settings persistence verified.
6. Re-export the Godot Web build, verify it is the actual new UI (not a stale screenshot or export), and inspect images before claiming completion.

Stop after this HUD milestone and present the evidence for owner approval. The later detailed art and gameplay milestones remain valid but are deferred. Do not use the old viewport screenshot as proof.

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

## 10. Milestone sequence — HUD first, then full playable visual vertical slice

**10A (active now):** complete section 6's HUD-only reconstruction and related landscape/zoom fixes; verify new export and obtain owner approval. Keep the existing 3D scene stable. Do not acquire or import new 3D models yet.

**10B (deferred until HUD approval):** prioritize detailed visual quality and working core interactions BEFORE adding more advanced gameplay. Deliver actual playable content, not another planning report or cosmetic CSS patch:

1. A real 3D isometric furnished starting shelter with at least two interior spaces.
2. One detailed animated cat with believable movement and a working feeding interaction.
3. Functional landscape camera and touch controls.
4. Original illustrated and hideable game HUD with opacity and scale settings.
5. Real music, cat meows, purrs, and sound effects with working volume controls.
6. Save and reload functionality.
7. A clear migration status for remaining mechanics.

Then expand the game in milestones, keeping the same approved visual direction.

### 10C. Deferred candidate asset library (research only, not yet approved for integration)

After HUD approval, these independently described source collections may be evaluated as a base for original custom art. Do not download, purchase or import them during milestone 10A. Verify the actual file license, provenance, scale, formats, rig/animation, visual compatibility and mobile performance before incorporation. Document author, source URL, license, changes and attribution obligations in a structured asset manifest (for example JSON) or in this master, not a new competing design brief. Use properly licensed assets; never copy another game's proprietary assets, branding or exact room layouts.

- Vuena free cat sample (GLB/FBX, rigged, animations, CC0 on the author's itch.io/GitHub source; Sketchfab listing uses CC BY): https://vuena.itch.io/blocky-pets-free ; https://github.com/Vuena/free-low-poly-animals-cc0
- Stripe the Cat by DreamNoms (Sketchfab, rigged/animated, CC Attribution): https://sketchfab.com/3d-models/stripe-the-cat-rigged-and-animated-2e3030b71a6d4b219fdc7304f8e58013
- Grab3D Cozy Pet Supplies (listed CC0, pastel pet props, inspect triangle counts/optimize): https://grab3d.com/kits/cozy-pet-supplies/
- Quaternius Ultimate House Interior (CC0, furniture and room props): https://quaternius.com/packs/ultimatehomeinterior.html
- Quaternius Ultimate Nature (evaluate for garden greenery and outdoor decoration): https://quaternius.com/packs/ultimatenature.html

Favor the CC0 editions and curate compatible original designs. Check licensing from the actual source before relying on any modeling or licensing claim. The owner prioritizes the UI before this asset work.

## 11. Acceptance gates and evidence

For the current 10A milestone, use the HUD-specific acceptance gate in section 6.6; the wider gates below apply when each corresponding system is actually implemented. Do not block UI delivery on deferred asset, soundtrack, or Android SDK work.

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

## 12. Operational rules and clean baseline — consolidated from historical CLEANUP.md

Repository recovery history:
- Legacy snapshots retained at checkpoint 33c209f, deployment 7f3912a, and later Godot deployment cfef327 (these are historical, not current implementation targets).
- Clean recovery branch whiskerwood/godot-clean at e747002 preserved the Godot source and Web export, removed the legacy root HTML/CSS/JS from that worktree, excluded editor caches and invalid screenshots, and kept existing historical refs intact.
- Most recent reviewed source checkpoint 47748afe08f29f959dbed1cb3f168024521df6fb and published Godot-only deployment 5dd99ef6996b9631b5bffd49d0153a179f6c0543. The clean preview path is now adopted, and the owner has shown a genuine landscape Godot Web render. These are snapshots; inspect the latest worktree before editing. Do NOT switch back to the older clean recovery snapshot if it would discard later working changes.
- Current source audit: one 545-line main.gd contains procedural meshes, hardcoded HUD labels, minimal idle/tail animations, primitive effects, basic save and migration, and partially improved HUD hide/restore. Reloading a hidden save can still hide the whole CanvasLayer, causing a restore trap. No imported GLB/FBX/BLEND/audio library was present in the verified source checkpoint. These are existing technical debts, not instructions to work on all of them at once; prioritize section 6.
- start.sh runs tools/preview.mjs, which serves only whiskerwood_godot/build/web/, declares the correct OMGithub deployment-output directory, checks the launcher and requires WASM/PCK. No fallback to legacy HTML.
- capture.sh runs tools/capture-godot.mjs, rejects the legacy canvas, waits for Godot initialization, and captures landscape 1920×1080 and 844×390 evidence. Use CAPTURE_URL and CAPTURE_DIR, inspect screenshots yourself and test interactions; platform default captures are not necessarily acceptance evidence.
- .godot/ is ignored, build/.gdignore protects against re-importing exported files, and Web export artifacts are intentionally retained for the development preview. Re-export after every source/asset change and verify the deployed build matches the current source. Keep caches, local editor imports, old evidence, APK/AAB and unrelated generated material out of source control.
- Do not create another project instruction Markdown. Historical CLEANUP.md is superseded by this section and is retained in history only for auditability. Do not erase history or modify managed refs. If the active worktree has unsaved changes, inspect/preserve them and carry forward only approved updates, never force-reset.

Operational rules

- Run long-lived servers and watchers in persistent sessions such as tmux; do not background them in bounded commands without explicit detachment and cleanup.
- After a timeout, inspect the process and endpoint before retrying or claiming failure.
- When applicable, use the available Playwright/Chromium capture environment to verify the development preview, using the actual project URL and dimensions. Inspect the rendered screenshot, not just build status. Report software rendering honestly.
- Never alter OMGithub infrastructure or generated deployment/checkpoint refs just to change the game's appearance.
- Keep this specification in the repository; carry it forward across context compaction and session restoration. If a local copy is stale, fetch the authoritative file from main without resetting or discarding the active worktree.
- Do not commit, merge, publish or delete unrelated changes without the owner's authorization.

The Godot technical baseline is now functioning. The owner has rejected the current visual UI, not the engine. Implement milestone 10A now; keep the rest of this master specification intact and deferred until the HUD is approved.
