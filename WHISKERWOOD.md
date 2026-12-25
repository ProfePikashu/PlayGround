# WHISKERWOOD — Cat Sanctuary: authoritative master specification

## MAKER QUICK HANDOFF — release-only, read this section first

- This file is the single project master. The platform may overwrite its own Agents.md; do not use that template as the game specification.
- For a release request, fetch the exact owner-provided named branch (not main or a short SHA), inspect status, safely synchronize the already implemented source and keep the runner integration. Do not redesign, code features, create assets, re-run development research or do duplicated testing.
- Compare the existing published source stamp against `node tools/source-fingerprint.mjs`. If identical and the preview works, report reuse; do not rebuild for documentation alone.
- For a genuinely new playable source, select verified Godot 4.8 with installed Web templates and execute `GODOT_BIN=/actual/path/to/Godot_v4.8-stable_linux.x86_64 bash build.sh` once. The full build runs the required tests itself. Publish through the existing preview/deployment lifecycle; verify actual public rendering, not merely local HTTP 200. Do not start duplicate servers or kill unrelated processes.
- Report exact branch/commit, source hash, build result and preview result, with missing capabilities or blockers. Return failures to the owner/Piki for external diagnosis. Do not claim Android or visual acceptance without evidence.
- The remainder of this master is historical design/development material for the owner/Piki. A release-only Maker does not need to reread it unless a specific issue requires it.

## CURRENT HANDOFF — DEVELOPMENT BASELINE (2026-12-25)

**This is the single durable project master: `WHISKERWOOD.md`.** The runner's `Install worker instructions` workflow copies its template over `Agents.md` every time it creates or restores a session. An audit verified the replacement of our 69,471-byte master by a 1,081-byte generic template, including unrelated Pascal/WebGPU instructions. We moved the project specification to this unique name so the platform can keep its own instructions without destroying game context. Historical branches preserve the previous Agents.md; do not modify managed workflows or generated refs to work around this.

### Current baseline and evidence

- Last owner-confirmed gameplay base: `whiskerwood/sanctuary-expansion`, `e96bfae84c5f26343acce9c71efd9374b9b2561b` (12B, audible cats and navigation).
- Latest source and published beta: `whiskerwood/little-personalities`, `a98e4b6d83cd026e4b97a846c5057dd79bb0e432` (12C). External automated suite: **116 PASS, 0 FAIL**, Godot **4.8.stable.official.6b1d9928d**.
- Audit of newest checkpoint `0b324bc9f05b3b49d2d33d5412846ab10d416c80` and deployment `3cf52e2f1ff391ae2b235ddf8fc6020961c989a9`: all 27 non-generated Godot project files matched the beta source Git blobs. The actual published `source.sha256` is `4925c25a3f1aa5d26f17e268af3488c1d32d06f82c277c7214d538750dc0d048`, identical to the external Linux working copy. The previous mismatching published fingerprint was superseded; no explanation for that older mismatch is asserted.
- `whiskerwood/workflow-handoff` is the documentation-only continuation of 12C. Source code, assets, build scripts, Godot gameplay, deployment and tests are unchanged in this documentation revision. No reason to rerun the Maker or re-export solely for this Markdown change.
- `main` remains historical and does not carry the current Godot project; never switch to it by habit. Managed checkpoint, resume and deployment branches are platform output, not editable development branches. No native APK or physical-device acceptance of milestone 12C is claimed.

## Development protocol — Piki + owner develop; Maker only final release

**Owner decision:** minimize Maker use and credits. Work on the game, art, tests, diagnosis, code and Git outside the Maker. Use the Maker only as the final build/export/publication runner when the owner actually wants a new playable Web preview. The eventual primary environment is the owner's Windows PC with PowerShell and Godot; preserve this workflow until explicitly requested otherwise.

### Responsibilities and stages

1. Before every change, identify the latest owner-approved feature branch and exact Git commit. Audit the real repository and compare to the published export where relevant. Do not infer status from chat summaries alone.
2. Agree on a small beta milestone with the owner. Keep works-in-progress in a new development branch based on the last verified source; preserve existing saves, navigation, UI, art and previous branches. Do not edit managed platform refs or merge into main without authorization.
3. Outside the Maker, edit source and create assets/tests in the working development environment or the owner's local clone. Inspect changes and preserve provenance/licenses. Use local Godot and Blender where available; no recurring runtime/download work for the Maker.
4. Validate externally first: run the existing tests on a clean import and isolated test save, add focused regression cases for the feature, inspect actual output, and when available use a graphical Godot window/Android device for visual/touch/audio acceptance. Do not turn headless-only checks into claims of real display/audio certification.
5. If multiple small changes are requested, collect them into one tested beta milestone before requesting one fresh Web publication. Reuse unchanged exports; documentation-only changes do not require a new Web export or another Maker interaction-test run.
6. Review the changed file list, record exact test count, exit code, known limitations, version, parent branch and source fingerprint. Update only this master, commit only the intended source and docs after owner authorization, push a new named branch, and verify exact remote refs and tree. No generated Web binaries, temporary imports, local saves, cache, personal credentials or test data in development commits.
7. Give the Maker only the named remote branch and a short instruction to read `WHISKERWOOD.md`. It must fetch the completed implementation, run the established release gate/export once, and publish/verify the actual playable preview. It must not invent or redesign gameplay, create assets, do duplicated research, redo our development, or use stale instructions. Report failures as evidence and return them to us for diagnosis; don't spend repeated Maker sessions experimenting.

### Current external working copy and validation

An external Linux source working copy already exists in the ChatGPT workspace. The 27 relevant project files were checked against their Git blob hashes and the source fingerprint above (not a full Git clone or a durable Windows checkout). Godot 4.8 is installed there; no graphical display or Web templates were available in the previous sessions. Recheck environment availability when resuming. The existing verified copy can be reused for external work rather than fetching every asset repeatedly. If a fresh clone is needed, fetch the named branch from the GitHub repo `ProfePikashu/PlayGround` using normal authenticated Git access; never assume a scratch workspace is persistent.

On Linux from a clean development checkout:
```bash
cd /path/to/PlayGround
git status --short
git rev-parse HEAD
godot4 --version
bash build.sh --test-only
node tools/source-fingerprint.mjs
```
`build.sh --test-only` imports the project and runs actual Godot interaction tests in a temporary isolated XDG_DATA_HOME, rejects execution failures, SCRIPT ERROR, ERROR and FAIL lines, and never exports Web. Current milestone expects 116 passes; update the number only after actually adding and running new checks. Retain logs locally and include failures honestly. Do not suppress renderer/script errors merely to get a passing build.

### Future Windows / PowerShell workflow (setup instructions only; not executed yet)

Choose a directory the owner confirms is free, e.g. `E:\Whiskerwood`. Install/locate Git and the same Godot 4.8 build before local development. Use the normal authenticated Git client (for a private repo use the account's standard credential flow, no access tokens in scripts or commits). One command or reviewed block at a time; inspect the result before proceeding. For the initial clone only, from an existing parent directory:

```powershell
Set-Location -LiteralPath 'E:\'
git clone --branch whiskerwood/workflow-handoff https://github.com/ProfePikashu/PlayGround.git 'E:\Whiskerwood'
if ($LASTEXITCODE -ne 0) { throw 'Clone failed' }
```

After the clone:
```powershell
Set-Location -LiteralPath 'E:\Whiskerwood'
git status --short
git rev-parse HEAD
git branch --show-current
Get-Command godot*,git -ErrorAction SilentlyContinue
```

Do not repeat clone into an existing checkout. Fetch and create a new development branch from the exact agreed remote branch after checking status; never force checkout or discard local work. Native local GUI can run the Godot project without using the Maker. For the automated suite, prefer the existing tested Linux script (WSL if installed and compatible with the chosen Godot executable) or prepare a Windows-native PowerShell runner in a later approved milestone. Native automated tests MUST use a disposable test project or separately isolated user-data directory, verified before running, because tests write `user://whiskerwood_native_save_v1.json`; never run them against the owner's real save directory. Never overwrite personal save data. Windows runner, Android export templates/SDK/JDK and device checks have not yet been configured or verified; don't install or change them without agreement. Source fingerprint encodes platform path separators, so compare Linux deployment stamps using the same Linux implementation; use Git tree/blob equality when comparing across operating systems.

### Maker handoff contract (only when there is a new playable source milestone)

Use the actual authorized feature branch, not a stale hardcoded branch. Typical message:

> Fetch origin/<agreed-feature-branch>, safely synchronize the tested source, and read the MAKER QUICK HANDOFF section of WHISKERWOOD.md from FETCH_HEAD. Agents.md is runner-managed. The implementation and external regression checks are complete. Use Godot 4.8, run the established build/export gate once only, publish fresh preview and verify the public result. Do not develop, reimplement, redesign, or run repeated diagnostics. Report any blocker with its exact evidence.

For this documentation-only branch, optionally read the master without running a build:
```bash
git fetch origin refs/heads/whiskerwood/workflow-handoff
git show FETCH_HEAD:WHISKERWOOD.md | sed -n '1,13p'
```

For final release, use the existing build script and known matching Godot 4.8 executable/templates. `bash build.sh` imports, executes the release-gate tests once, then exports fresh Web files; do NOT run `bash build.sh --test-only` first inside Maker. Use the platform's existing preview lifecycle and deployment manifest; if the source fingerprint is unchanged and matching artifacts already exist, reuse them, not a duplicate server or export. The public preview is distinct from local HTTP status. Preserve runner-managed start/capture wrappers and never alter unrelated infrastructure. Ask the owner to play the actual preview on the phone.

### Next milestone status

No gameplay change requested or implemented in this documentation handoff. Proposed next feature, pending explicit approval: replace hard-coded Pelusa/Menta assumptions with a dynamic resident registry, safe independent IDs, rescue/adoption flow, per-pair relations and capacity-aware pathing. Keep the catalogue and existing behavior. Proceed incrementally with realistic tests and owner acceptance. Further breeding, economy, construction, native Android packaging and art iterations remain separate milestones.

### 12C implemented beta scope

- **Personalities:** one randomly chosen temperament per resident, stored under stable resident ID. Initial pools deliberately differ (Pelusa: Curious, Affectionate, Sleepy, Glutton; Menta: Playful, Territorial, Jealous, Shy). Traits modestly bias need scoring, box preference or irritation; hunger, thirst and urgent needs still dominate. A nearby neglected autonomous cat can express jealousy after another receives petting; it affects friendship slightly, without punishment or injury. Existing positive and negative relationships remain.
- **Natural habits:** original keyframed rig extensions for kneading, yawning and stretching; automatic yawn/stretch after getting out of bed, occasional idle habits, and paired ground naps on the playroom rug for friendly tired residents. Two separate positions respect peer spacing. Existing animations, climbing, self-grooming and vocal effects remain. Independent facial/limb art refinement and more personality variety remain future work.
- **Litter and boxes:** two physical litter trays and two cardboard hideouts with toy mice in the garden, matching static nav footprints. Cats route to a safe entry, jump into a prop, perform the activity, and jump back to navigable floor; saved/interrupted positions fall back to the safe entry. A persistent toilet-urgency value accumulates with simulation and drinking/eating, triggers autonomous visits at 70%, and resets after a completed visit. Each completed use dirties that tray by 25%; visible markers show dirt, heavily dirty trays reduce hygiene, and cleaning removes dirt. Cardboard boxes can be preferred for play or napping; no purchases, construction or resource costs in this beta.
- **Diary UI:** one illustrated Journal button, fits landscape; the native modal blocks world gestures. Selected resident's editable name, trait, bladder urgency, time/day, dirty tray indicators, Clean trays, Use tray (manual and adequate need), Call cat, Cycle on/off, most recent moments and discovered secret achievements. No extra permanent action bar. Name editing preserves internal ID and catalogue references. Eye hides emotion bubbles and closes the diary. Call cat gives an actual vocal reply then walks toward a reachable floor spot near the camera focus; does not interrupt climbing/sleep/carry/conflict/prop use. On the browser a user gesture unlocks Web audio.
- **Emotion and progression:** readable in-world heart, Zz, irritation, jealousy, call and sparkle cues. Limited local event history (60 entries max, most recent 20 in the diary), saved eight secret achievements (kneading, cardboard nap, cleaning, paired nap, call response, jealousy, tiff, night exploration). Achievements award once from completed events, no money/currency yet. 
- **Basic clock:** 240 simulation seconds per in-game day, starts 08:00; smoothly transitions actual directional light color/energy, ambient light and background toward readable cool nighttime and original daytime palette. Cycle can be paused from the diary. No offline time progression, weather, night-specific assets or new music.
- **Save compatibility:** stable resident IDs and old data are retained. Added temperament and toilet urgency per resident, nested `simulation.little` journal, achievements, dirt, clock and cycle; unknown metadata merges instead of replacing. Existing save file and legacy storage key remain. Beta visuals and animations are provisional.

### 12C verification and publication record

Use the already installed **Godot 4.8.stable.official.6b1d9928d** with matching templates. Prefer the actual path reported earlier, `/tmp/opencode/godot48/bin/Godot_v4.8-stable_linux.x86_64` (or locate the existing 4.8 binary); do NOT use stale 4.3. 
```bash
GODOT_BIN=/tmp/opencode/godot48/bin/Godot_v4.8-stable_linux.x86_64 bash build.sh
```
The existing full build runs the interaction suite as its release gate; do not schedule a duplicate test-only run in the Maker. Final source verification: **116 PASS, 0 FAIL**; original 89 checks retained, plus journal touch/modal, responsive layout, editable identity, original keyed skeletal animations, actual litter routing/use/dirt/cleaning, safe box entry/exit, unique achievements, paired sleep, jealousy, call navigation/audio dispatch, lighting and reload persistence. Source fingerprint: `4925c25a3f1aa5d26f17e268af3488c1d32d06f82c277c7214d538750dc0d048`. External tests were headless; the latest published artifact fingerprint now matches the external source. Actual animation aesthetics, mobile keyboard and physical-device acceptance remain owner checks.

Publish the fresh Godot Web export via the existing platform lifecycle on port 3000 (or PORT). If occupied, verify whether the existing project listener is serving the fresh fingerprint; do not start a duplicate or kill unrelated processes. Ensure the deployment manifest targets the fresh `whiskerwood_godot/build/web` directory and actual public preview renders, not merely localhost HTTP 200. Test journal name entry on phone, eye, call, cycle, and observe the new activities. Keep prior audio/gesture/camera behavior. Report missing capabilities or visual/audio flaws honestly. Do not claim an APK or native certification.

### Accepted prior milestone 12B (historical implementation details)

### 12B implemented source

- **Circulation:** one expanded native navigation region with obstacle footprints and matching AStarGrid2D routes. Permanent obstacle cells remain blocked, temporary peer-clearance discs are removed after routing, cats reroute on obstruction, and a deterministic pull-out/yield rule gives moving manual residents precedence and uses stable IDs for ties. Each resident retains its own agent, goal and animation. Peer separation is 0.68 world units; no overlap is deliberately introduced. Separate feeding/drinking destinations and retreat destinations reduce contention. A blocked route has bounded retries and can safely give up rather than walk forever. Existing valid/invalid carry behavior and camera gestures are preserved.
- **Space:** the grid expands from 34 × 24 to 34 × 60 (2.5× gross grid area before obstacles). Reception and original sleeping room remain; a rear playroom and front fenced garden connect through two broad doorways. The new original optimized Blender kit `assets/models/shelter/annex.glb` (14 material meshes, source `tools/create-annex.py`) contains two four-level padded climbing structures, a cloth tunnel, rug, flowers, stepping stones and garden fence. Furniture footprints, walls, props and camera bounds match the expanded scene. Two separate climbing towers and additional bowls/toy are present.
- **Climbing/grooming:** autonomous need scoring can choose climbing when energy is adequate and no urgent need wins; four animated jumps to a high perch, observation, then step-by-step descent. Save positions and interruption fall back to the reserved safe entrance. The imported cat rig gets two original keyed animations (`groom`, with paw raise and head/jaw lick cycles; `warning`, with spine, ear and tail changes); imported jump/call/run/attack animations remain. No new cat breed or replacement model.
- **Social:** cats can call then answer, approach each other, socialize, increase friendship and play chase; hunger, low energy or poor friendship can lead to warning posture + hiss/growl, brief stylized swatting/yowl, and separate retreat. Relationships and conflict totals persist, with cooldowns, and switching to manual cancels a pending social sequence safely. No damage, blood, injury or death.
- **Audio:** five original AI-generated isolated cat sounds (`call`, `reply`, `warning`, `tiff`, `purr`) as compressed mono Ogg Vorbis assets; not copied from Minecraft or any other game. Positional resident voices and separate Cat sounds slider multiply master volume and persist. No external asset download, credentials, cloud runtime, or audio generation required by Maker. Headless verification confirms imports/event dispatch and volume; auditory/visual quality still needs listening and observing a real preview.
- **Compatibility:** all previous 247 catalogue entries, modes, resident identities, saved needs/emotions/relationships, unknown save metadata, HUD hide/show and touch behavior remain. No new save schema break, no breeding yet, no APK claim.


---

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


### 5.0 Resident simulation — approved modes (milestone 12A)

Each cat defaults to independent autonomous activity, driven by fullness, hydration, rest, hygiene, affection, fun and wellbeing; no use of paid inference or tokens. Mode selection is per resident, not global. Manual control stops spontaneous decisions, but time and needs continue; the player may feed, give water, pet, play, command rest and safely lift/relocate the selected cat with long-press and drag, while other cats continue independently. Use safe floor validation and preserve camera gestures. Social behavior arises from proximity, needs, personality and history; disagreements are brief non-injurious, followed by separation, and positive encounters improve relationship. Expand later with richer relationship/personality data and dedicated animations as art becomes available. Never confuse an individual resident with a newly discovered pedigree. Keep the initial shelter one cat, with an explicit rescue to admit Menta for the first two-resident simulation. No offline suffering/death, no real-world animal handling advice.

### 5.1 Feline encyclopedia — authoritative catalogue design (approved 2026-12-25)

Whiskerwood is a rescue, care, collection and conservation simulation. Players discover individuals, unlock durable entries in an original illustrated in-game field guide and work toward collections and achievements. Do not copy any existing game's exact screens, names, artwork, drop tables or breeding recipes. The goal is a broad, extensible catalogue (120+ base entries/variants as a design target and potentially thousands of valid individual appearances, not a claim of 120 assets or all combinations already implemented).

**Separate data concepts** (never confuse them):
- Species / scientific taxon: domestic cat (`Felis catus`) or a wild species. Store taxonomy version, scientific name, localized common name, aliases, range/biome and source. A regional population, taxonomic synonym or coat morph is not automatically a new species.
- Domestic breed / registry variety: registry-specific recognition and name, parent breed group, hair length and body profile. One stable canonical ID plus aliases; separate meaningful varieties when a registry recognizes them or the game needs them. Unpedigreed/rescued domestic cats are legitimate individuals, not inherently European Shorthair pedigree cats.
- Phenotype / morphology: base pigment, pattern, dilution, white markings, hair length/texture, size and model profile, eyes, ears, tail, paw traits, marks and age stage. Validity rules restrict combinations by species and breed.
- Individual: stable ID, breed/species ID, name, age, sex, origin/rescue story, appearance seed and explicit inherited traits, needs, health, personality, relationships, family/lineage, discovered date, habitat and save state. An individual is not a breed.
- Discovery record: seen / researched / rescued / cared for / adopted or released when appropriate; family and phenotype collection progress, achievements, unlocked entries and evidence. Never mark an entry discovered simply because it was loaded or has a placeholder.
- Game rarity is authored separately from real population abundance, registry popularity, conservation status or health. Do not invent biological frequencies; probabilities can be balanced later. Never make illness, disability or welfare-compromising traits an optimal reward/rarity farming strategy.

### 5.2 Domestic catalogue seed — breed families, official varieties and regional candidates

Use the following broad starter **data scope**, not a fixed universal breed count or a request to produce all meshes in one run. TICA currently presents 73 recognized breed/variety entries; WCF, FIFe, CFA, GCCF and other registries count/group them differently. Keep the registry/recognition metadata per entry. Include the complete recognized registry entries for each selected registry by auditing official lists; retain unrecognized, rare or experimental populations as explicitly labeled candidates, not as internationally recognized breeds. English canonical names, Spanish and other localizations separately. Reconcile names rather than duplicating aliases.

| Group | Catalogue coverage |
| --- | --- |
| Domestic non-pedigree | Domestic Shorthair, Domestic Longhair, Domestic Mediumhair (appearance category), mixed/unknown ancestry; European Shorthair/Celtic is a distinct pedigree breed |
| Traditional | American Shorthair, British Shorthair, British Longhair, Brazilian Shorthair, European Shorthair/Celtic, German Longhair (Deutsch Langhaar), Original Longhair |
| Persian / fluffy | Persian, Himalayan (Persian colourpoint in some registries), Chinchilla Longhair (registry-specific Persian-type variety), Exotic Shorthair, Turkish Angora, Turkish Van, Turkish Vankedisi (solid-white variety) |
| Large / longhair | Maine Coon (including Polydactyl), Norwegian Forest Cat, Siberian, Neva Masquerade (registry-specific breed/variety), Aphrodite's Giant SH/LH |
| Ragdoll family | Ragdoll, RagaMuffin, Cherubim, Sacred Birman |
| Oriental / points | Siamese, Thai, Balinese, Oriental Shorthair, Oriental Longhair/Mandarin, Colorpoint Shorthair, Foreign White SH/LH (white Siamese/Balinese registry forms), Tonkinese, Tibetan (Tonkinese Longhair) |
| Asian and regional | Burmese (American and European registry forms), Asian SH/LH and related Tiffanie/Tiffany registry forms (do not merge unrelated names without review), Burmese Longhair/Tiffany (NZCF/SACC), Mandalay, Korat, Singapura, Khao Manee, Suphalak, Konja, Ceylon |
| Mediterranean / African | Anatoli, Arabian Mau, Abyssinian, Somali, Egyptian Mau, Sokoke, Aegean (Greek landrace, not universally accepted) |
| Stripes / spots | Bengal SH/LH (Cashmere), Ocicat (including classic variant when registry permits), Toyger, Australian Mist, Serengeti (TICA advanced new breed at time of research), Kanaani |
| Colour-focused | Russian Blue, Russian Black, Russian White (registry-specific forms), Chartreux, Nebelung, Bombay, Havana/Havana Brown, Suffolk (retain its registry-specific identity), York Chocolate, Burmilla SH/LH |
| Hairless | Canadian Sphynx, Donskoy/Don Sphynx, Peterbald; coated/brush/velour varieties where documented |
| Rex / unusual textures | Cornish Rex, Californian Rex (Cornish Rex LH), Devon Rex, German Rex, Selkirk Rex SH/LH, LaPerm SH/LH, Ural Rex SH/LH, Tennessee Rex, American Wirehair, Lykoi |
| Bobtails | American Bobtail SH/LH, Japanese Bobtail SH/LH, Kurilian Bobtail SH/LH, Karelian Bobtail SH/LH, Mekong Bobtail, Manx (tailed and tail-length forms), Cymric (tailed and tail-length forms), Pixiebob SH/LH, Toybob (TICA advanced new breed at time of research; recognized in WCF) |
| Morphology-specific | American Curl SH/LH, Highlander SH/LH, Munchkin SH/LH + standard-leg variants, Minuet/Napoleon SH/LH + standard-leg (Talls) variants, Scottish Fold SH/LH (Highland Fold), Scottish Straight SH/LH (Highland Straight), Snowshoe |
| Additional minority registry candidates | Transylvanian SH/LH, Aztek (check current individual registry status), other documented regional/experimental lines only after verifying source and status |
| Domestic breeds of wild ancestry | Bengal, Savannah, Chausie (registry-specific permitted forms; linked to earlier entries, not duplicates) |

Registry recognition is not a welfare endorsement. For breeds with potentially harmful inherited morphology, depict existing rescues respectfully, represent their individual health needs, and never encourage reproducing a welfare-compromising trait for a prize. Include further verified regional or registry entries through data updates, not invented breeds passed off as real. Any historical/discontinued or experimental name must be labeled and source-checked.

**Source registry references (reviewed December 2026):**
- TICA recognised breed list: https://tica.org/ticas-breeds/browse-all-breeds/ ; developing breeds https://tica.org/ticas-breeds/advanced-new-breeds/
- CFA https://cfa.org/Breeds/ ; FIFe https://fifeweb.org/cats/breeds/ ; GCCF https://www.gccfcats.org/getting-a-cat/choosing/cat-breeds/
- WCF EMS code including cross-registry breed/colour varieties, 1 November 2026 revision: https://wcf.de/pdf-en/WCF-EMS_EN.pdf ; https://wcf.de/en/wcf-ems-code/
- NZCF Mandalay standard https://nzcf.com/file_downloads/sop/SH-00-ALL-2025.pdf ; Greek Aegean landrace https://europetnet.org/pet-resources/cat-breeds/aegean-cat/
- These are taxonomy/appearance references, not licensed game assets. Do not reuse registry pictures or proprietary game assets as textures/models without permission.

### 5.3 Phenotypes — modular appearance and rare discoveries

Build appearance from reusable rig/shape/material layers, using recorded valid compatibility rules. Do not produce one duplicated model per colour. The initial verified CC0 cat and original furnishings remain; each new model must have an original or documented compatible license. Catalogue previews must distinguish actual available art from unimplemented entries; use neutral locked silhouettes or clearly labeled in-game placeholders where needed. No internet downloads at runtime.

- Pigments/colour families: black, white, blue (dilute grey), chocolate, cinnamon, lilac, fawn, red/orange, cream, caramel/apricot where valid; silver, golden, amber and breed-specific modifiers. Do not treat all as independent genetic alleles or allow all combinations indiscriminately.
- Pattern layers: solid/self, mackerel/classic-blotched/spotted/ticked tabby, marble, rosettes, tortoiseshell, calico, dilute tortie/calico, tuxedo, bicolour, harlequin, Van, locket, mittens/gloves, snowshoe, colourpoint (seal/blue/chocolate/lilac/red/cream/tortie/lynx as appropriate), sepia, mink, smoke, cameo, shaded, shell/chinchilla, grizzled ticked, roan.
- Documented special variants: Finnish Salmiak (white-tipped coat, KIT-associated 2024 report); Karpati/transylvanian pattern; male calico/tortoiseshell as exceptionally rare documented individuals; true genetic mosaic/chimera distinct from split-face visual markings; polydactyly (not exclusive to Maine Coon); complete/partial heterochromia, albinism and acquired vitiligo; Norwegian Forest amber age-dependent appearance; Burmese russet age-dependent appearance; Siberian sunshine/extreme sunshine, British copper, Bengal charcoal, Kurilian carneol (registry-specific), Lykoi roan and other verified forms.
- Eye colours: blue/deep blue, green, gold/yellow, copper/orange, aqua/turquoise, complete or sectoral heterochromia. Match pigment/registry constraints; rare appearances may be independent discovery descriptors.
- Shape: natural size/age diversity; short, semi-long, long, curly, wire, hairless/brush/velour coats; upright, naturally curled and folded ear profiles; normal, bobbed, short and tailless forms; standard legs and supported individual variations; paw/digit count; unique fur markings, scars and disability only as personal histories with appropriate care, never as breed rarity rewards.
- Generate deterministic per-individual appearance seeds and permanently record resolved phenotype, base definition version and lineage. Existing cats must not reroll their appearance when the game reloads or a catalogue template is updated.
- Use a separate category for fantasy cosmetics and secret fictional creatures. Never mislabel fantasy colours, wings, glow, mythical forms, etc. as real breeds or biological mutations.

Scientific/registry source anchors: UC Davis Veterinary Genetics Laboratory https://vgl.ucdavis.edu/resources/cat-coat-color ; Salmiak https://pubmed.ncbi.nlm.nih.gov/38721753/ ; amber https://vgl.ucdavis.edu/test/norwegian-forest-cat-amber ; russet https://vgl.ucdavis.edu/test/burmese-russet ; CORIN golden/copper/sunshine https://onlinelibrary.wiley.com/doi/full/10.1111/age.13228 ; feline chimerism https://pubmed.ncbi.nlm.nih.gov/32452546/ ; WCF EMS above.

### 5.4 Wild felids — conservation catalogue

Baseline: all 40 living wild species in the IUCN SSC Cat Specialist Group 2017 classification (41 species including the domestic cat, 77 subspecies in that revision; taxonomy evolves). Record scientific taxon IDs, accepted names/aliases, classification source/version and biome. Use a separate wild-felid track and expert-managed facilities, not domestic pet mechanics or a real-world exotic pet guide. The scientific list below is a full baseline, not 40 immediately playable models.

| Lineage | Species (canonical/common names) |
| --- | --- |
| Panthera (7) | Lion (`Panthera leo`), tiger (`P. tigris`), jaguar/yaguareté (`P. onca`), leopard (`P. pardus`), snow leopard (`P. uncia`), clouded leopard (`Neofelis nebulosa`), Sunda clouded leopard (`N. diardi`) |
| Caracal (3) | Serval (`Leptailurus serval`), caracal (`Caracal caracal`), African golden cat (`C. aurata`) |
| Ocelot (8) | Ocelot (`Leopardus pardalis`), margay (`L. wiedii`), Andean cat (`L. jacobita`), pampas cat (`L. colocola` / taxonomic spelling aliases), northern tiger cat/oncilla (`L. tigrinus`), southern tiger cat/tirica (`L. guttulus`), Geoffroy's cat (`L. geoffroyi`), kodkod/guiña (`L. guigna`) |
| Bay cat (3) | Marbled cat (`Pardofelis marmorata`), Bornean bay cat (`Catopuma badia`), Asian golden cat (`C. temminckii`) |
| Lynx (4) | Bobcat (`Lynx rufus`), Canada lynx (`L. canadensis`), Eurasian lynx (`L. lynx`), Iberian lynx (`L. pardinus`) |
| Puma (3) | Cheetah (`Acinonyx jubatus`), cougar/puma (`Puma concolor`), jaguarundi (`Herpailurus yagouaroundi`) |
| Leopard cat (6) | Pallas's cat/manul (`Otocolobus manul`), rusty-spotted cat (`Prionailurus rubiginosus`), flat-headed cat (`P. planiceps`), fishing cat (`P. viverrinus`), Asian leopard cat (`P. bengalensis`), Sunda leopard cat (`P. javanensis`) |
| Felis (6) | Jungle cat (`Felis chaus`), black-footed cat (`F. nigripes`), sand cat (`F. margarita`), Chinese mountain cat (`F. bieti`), Afro-Asiatic wildcat (`F. lybica`), European wildcat (`F. silvestris`) |

**Taxonomic updates / variants:** support later catalogue updates and subspecies/geographical forms without duplicate IDs. Include the clouded tiger cat / gato tigre yungueño (`Leopardus pardinoides`) and revised pampas-cat complex (`L. braccatus`, `L. pajeros`, `L. garleppi`, `L. fasciatus` / `munoai`) as versioned taxon alternatives or distinct entries in the chosen modern taxonomy. Do not double-count a broad species and its taxonomic splits as independent totals. Eventually audit all documented geographic forms/subspecies (e.g. tiger, leopard, lion, cheetah, puma and smaller felids) against a pinned taxonomy. Historic extinct forms may be encyclopedia/archive content, not present-day rescue spawns unless clearly fictional.

Wild phenotypic records: white, golden, snow-white and pseudomelanistic tiger; white lion; melanistic jaguar and leopard (black panthers, not a separate species); king cheetah pattern; other documented melanistic, leucistic or rare individual forms only after verification. Include records in appropriate species pages. Wild morphs may be chance observations or unique conservation events; never reward forced breeding for such morphs.

Hybrid records of domestic-wild ancestry: Bengal (leopard cat), Savannah (serval), Chausie (jungle cat); also documented Safari (Geoffroy's cat) and Caracat (caracal) as special rescue/education records, not conventional pedigreed unlocks if not accepted by chosen registry. Liger and tigon as historical/exceptional captive-hybrid rescue education records; not a natural wildlife species and no player-directed interspecies breeding of wild animals. The game is about rescue and ethical conservation, not producing or trading exotic pets.

Sources: https://www.catsg.org/classification ; https://www.catsg.org/cats/livingspecies ; updated mammal taxonomy https://www.mammaldiversity.org/ ; Argentine clouded tiger cat https://sib.gob.ar/index.php/especies/leopardus-pardinoides ; tiger colour variation https://www.nature.com/articles/cr201732 ; pseudomelanism https://pubmed.ncbi.nlm.nih.gov/34518374/ ; king cheetah https://pmc.ncbi.nlm.nih.gov/articles/PMC3709578/ ; hybrid welfare https://www.four-paws.org.za/our-stories/publications-guides/hybrid-cats-problematic-exotic-breeds ; safari hybrid https://bigcatrescue.org/conservation-news/hybrid-facts . These references are informational, not asset licenses.

### 5.5 Discovery, world-map encounters and one-of-a-kind cats (planned 11C)

Differentiate daily random domestic rescues from higher-level discoveries, conservation missions, and unique scripted encounters. Introduce a world map with unlocked regions and biomes (town/suburb/port, forest, mountains, grassland, desert, tropical forest, snow, wetlands). Each taxon/phenotype has a region/biome eligibility set and authored game-availability conditions (progression, shelter capacity, season, weather, time of day, research or story flags). This is fictional gameplay, not a tool to locate or capture wild animals in real life.
- Common repeatable encounters and rotating rescue opportunities; uncommon/rare repeatable encounters; notable one-time named individuals; special event-only appearances; legendary fictional secrets clearly distinct from real taxa.
- Discover via clues, exploration, camera traps, rescue reports, NPC calls or research. Domestic rescues enter the shelter after appropriate capacity/care checks. Wild cases are observation or supervised conservation/rehabilitation and release with appropriate staff/habitat, not cats to deploy in a living room or sell.
- Rare appearances may require a region, weather pattern, season, in-game time, completed quest or research unlock. Never make a player permanently miss ordinary catalogue completion due to a real-world limited calendar window; provide later rotation/research routes. Truly unique named characters have stable single-spawn flags and a persistent recovery mechanism if an encounter is missed. Never spawn duplicate copies after load, relaunch, reroll, time change or event retry. Use seeded spawn state persisted across save/load; no arbitrary exact probabilities yet.
- Pelusita is the special owner-defined secret: never reveal its trigger in ordinary UI, never make it a gacha item, premium purchase, gene result or random generic cat. Preserve unique ID, encounter history and discovery state. Additional named rare cats require owner-approved original stories.

### 5.6 Heredity, rare combinations and achievement recipes (planned 11B; do not implement before 11A)

The owner wants the satisfying collection loop of mixing compatible cats, research, genealogy and surprising results, inspired by the general collection/breeding and animal-management genres; design an original system without copying another game's recipes, UI, progression or creatures.
- Domestic reproduction is optional, simplified fictional management gated by ethical care, appropriate age/health, research, capacity, staff and a compatibility rule set. Existing rescued adults can be cared for/adopted without reproductive gameplay. Do not model real breeding procedures or encourage reproducing welfare-compromising conditions, forced breeding, wild interspecies crosses, or selecting sick animals for rare rewards.
- Plan compatible domestic allele/trait inheritance, lineage IDs, parent links, genotype/phenotype distinctions, hidden/carrying traits abstracted as game data, seeded outcome generation and non-guaranteed phenotype discovery. Player can inspect family trees, hints and records rather than fixed exact copied combinations. Breed ancestry is recorded honestly: mixed ancestry does not instantly create a real recognized breed; new ancestry combinations are mixed/unique individuals, not fabricated pedigrees. Validate genotype/phenotype compatibility; separate documented traits from fantasy-only rules.
- Examples of original collection goals: complete a domestic coat family, discover a dilute pattern, document a rare verified phenotype through rescue/research, discover distinct eye-colour combinations, finish a region field guide, maintain a multi-generation domestic family record, complete a healthy-care/rehabilitation milestone, or reunite named family members. The rarest discoveries can arise via map encounters as well as compatible ordinary inheritance. Phenotypes that have no welfare impact may be rare discoveries; health conditions, congenital disorders and disabilities unlock compassionate-care milestones, not breeding recipes.
- Tiered catalogue medals (entry, family, regional, pattern, conservation, full collection), milestones and hidden achievements with an original name/style. Example titles for design discussion only: “Whiskerwood Naturalist”, “A World of Whiskers”, “Pawprints Through Generations”, “The Painted Coat”, “Guardian of the Wild”. Final names and rewards require balancing/owner approval; no monetization or random paid breeding.
- Store achievement IDs, current progress, unlocked timestamps and reward-claimed flags; idempotent award events and save/load to prevent farming or duplicate rewards. No exact odds, breeding duration, costs, currency rewards or paid boosts decided yet. Do not make all catalogue items available on day one.

### 5.7 Catalogue UX / lightweight architecture (11A)

Plan a native Godot landscape-friendly encyclopedia panel opened by an original book/paw icon. Preserve all current camera/HUD gestures and the eye button; catalogue modal captures its own input, can be closed immediately, respects safe areas. Search by localized name/alias; category filters: domestic, wild, morphology, rare documented forms, regional variants, special/secret and discovered/undiscovered. Browse a virtualized/recycled grid rather than loading hundreds of 3D models or images at once. A compact entry detail page can show original or licensed artwork, name, classification/registry, origin, temperament as a non-binding tendency, size, coat/eyes/tail, description, care/habitat, discovery record and compatible variants. Only show genuine available asset previews; unrevealed secret discoveries cannot leak through search, counts, tooltips or filenames exposed to the user. Use local fallbacks for missing assets and avoid downloads at runtime.

Keep catalogue *definitions* separate from *player save state*. Suggested resource paths under `whiskerwood_godot/data/catalogue/`: JSON or Godot Resources for taxa, breeds, phenotype rules, encounters and achievements; stable untranslated IDs and schema versions, localization keys, source/licensing metadata, asset availability and unlock flags. Use one loader/validator and small focused catalogue controller, not a giant rewrite of main.gd. Avoid committing copies of assets for every colour: make a small modular material/profile library and add original model/rig packs in stages. No need to import dozens of models, add network dependencies or run Blender in the preview environment for 11A.

### 5.8 Milestone order and acceptance gates

**11A (implemented initial source slice; visual Web acceptance pending):** create schema and registry-backed seed data covering the domestic families, wild baseline, rare variants and source/recognition metadata. Create the native illustrated catalogue UI; existing starter cat counts only under its truthful identity. Only a small subset with valid art and verified interactions should be enabled as playable residents. All other data entries remain undiscovered/locked/unavailable as appropriate. Add schema checks for IDs, aliases, taxonomy count/versions, referential integrity, no invalid species/breed assignments, discoverability state, save migration, search/filter and responsive UI. First show catalogue opening/closing and actual available cat entry from the functioning 3D scene. Do not add breeding, large maps or more models in the same change.

**11B (future):** implement deterministic compatible domestic inheritance, individual lineages and original collection/achievement mechanics; tests for valid traits, lineage, persistence, idempotent achievements, no secret reveal and continued navigation. Balance with care and shelter capacity. Do not implement until 11A owner acceptance and a clear instruction.
**11C (future):** map region/biome unlocking, seeded encounter scheduler, unique named encounters/recovery and genuine conservation records/facilities. Tests for eligibility, event rarity configuration, persistence and no duplicate unique spawn. Add wild models and habitats in limited, licensed, visually verified waves.
**11D (continuous art iteration):** improve lighting/materials, detailed cozy room textures, animation variety, sound/music, multi-cat autonomous behaviour and more species art without regressing the 0.1 base.

For every implementation milestone: preserve current 22 interaction checks, extend with relevant new tests, verify fresh Web build and real preview landscape, inspect screenshot(s) and obtain owner acceptance. Capture verified evidence, list any remaining blockers and unavailable assets. No claim of a complete encyclopaedia or APK until actually delivered. All decisions about actual probabilities, unlock levels, costs, specific breeding outcomes and premium features remain proposals, not hard-coded requirements.


## 6. HUD and emotional design

### 6.1 HUD design requirements — accepted functional foundation, ongoing polish

The first Godot interface was rejected: generic dark gray panels, almost invisible labels, hardcoded numbers and text-only FEED/HIDE. The owner acknowledges the later visual improvement but rejects the navigation and primitive appearance of the current game. The latest source checkpoint 8844603 changes panel styling but still constructs the cat portrait as the word "cat", the action icons as F/P, the tools as S/-- and restoration as "Show HUD". These are placeholders, not illustrated intuitive buttons. Do not merely recolor panels or add letters, text glyphs and geometric badges and report success. Use real original/appropriately licensed icon textures, clear touch targets and a coherent game UI, preserving the working renderer and gameplay while allowing the approved first-room/cat art upgrade.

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

Fix the technical blockers identified during source review:
- Correct the still-incorrect mobile orientation setting from window/handheld/orientation=1 (portrait) to landscape 0 in project.godot. The Web preview appearing horizontal is not proof of correct native orientation.
- Repair the orthographic zoom: bind wheel and two-finger pinch to a bounded Camera3D.size change, not just camera distance; zoom around the current center/focal area and respect world bounds.
- Use screen-to-world drag in the camera's horizontal right/forward basis (or ground-plane ray intersections) rather than subtracting raw screen x/y from global x/z. Moving a finger to the right must move the view consistently in screen space regardless of camera angle. Normalize sensibility to viewport size and zoom. Use one smoothed target/interpolation update, not a new tween on each drag event. Camera orientation and focus must stay stable.
- Make world input respect UI input: use unhandled input or an explicit gesture/router state that excludes consumed GUI touches; suppress duplicate emulated mouse/touch sequences; track touch IDs; handle cancel/release and transition from two fingers to one without jumping or treating pinch/drag as click. No hidden UI intercepts pan.
- Add world selection through camera ray picking/collision layers. Distinguish a short stationary tap from dragging/pinching. Tap a cat to select and show a small action panel; tap a room to show its relevant actions; tap empty space to dismiss. Double-tap a cat to focus smoothly. A discreet illustrated home/center button returns to the overview. Add only working controls or clearly locked/unavailable actions.
- The eye control is a real open/closed eye icon, not "--", "S" or "Show HUD". Keep exactly one persistent independent control at the same safe corner, unaffected by HUD opacity or visibility; use a single visibility state to restore correctly on reload.
- Bind stat meters to explicit node references/signals and real persistent state. The existing position-based Fill search and hardcoded level/currency fake data must not remain. Replace the Pet text-only toast with a truthful existing interaction or disable it pending implementation. Retain feeding/save compatibility.
- Test mouse, single touch, multi-touch, GUI controls, orientation configuration, zoom, focus and repeated HUD restoration independently.

### 6.6 HUD-specific acceptance gate

Validate the navigation and HUD implementation before integrating the first room/cat assets. No separate owner approval is required between these two technical steps of the now-authorized limited iteration, but do not claim acceptance until the integrated result is reviewed. Produce actual fresh Godot screenshots and interaction evidence:
1. 1920x1080 landscape screenshot, normal HUD visible and legible, with the current world preserved.
2. 844x390 landscape or equivalent wide-phone screenshot showing buttons, status and safe areas without overlaps or unreadable text.
3. Same scene with HUD hidden and only the discreet eye restoration control visible.
4. Settings panel screenshot showing opacity/scale controls and their effect; do not claim unavailable audio channels work.
5. Repeated hide/show cycles, reload in observation mode, restoration with opacity reduced, touch hit testing, actual feeding state update, zoom/pan, and settings persistence verified.
6. Re-export the Godot Web build, verify it is the actual new UI (not a stale screenshot or export), and inspect images before claiming completion.

After the technical HUD/navigation checks pass, proceed directly to the limited imported-art slice in 10B. Present combined evidence for owner approval before expanding additional rooms or mechanics. Do not use the old viewport screenshot as proof.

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

## 10. Milestone sequence — working navigation, genuine art and interface

**10A (functional foundation accepted; retain these regression requirements):** finish section 6 with true illustrated icons, an intuitive touch/camera input router, world selection/focus, real orthographic zoom, persistent eye toggle, responsive native HUD, truthful state and native landscape configuration. Verify the current scene and Web export before changing 3D art. Do not create another cosmetic pass.

**10B (first functional art slice accepted; final art remains to be improved):** implement the first genuinely art-directed 3D slice, using selected licensed free assets and original customization. Deliver one furnished starter room (with a second distinct existing space visible if practical) and one correctly scaled, detailed, animated cat. Do not claim the primitive sphere cat, box furniture or geometric badges are final graphics. Keep original room composition; do not recreate the reference game's proprietary elements.

### Required rendering and asset pipeline for 10B

- Choose a coherent, cozy stylized 3D aesthetic: detailed but optimized meshes, rounded/bevelled silhouettes, well-defined materials and contrasting palette, readable flooring, wall thickness, windows and trim oriented correctly, uncluttered details, warm balanced lighting and legible shadows. Avoid blown-out exposure, excessively pale surfaces, giant cats, and bare background extending around a tiny shelter.
- Import only a small curated set from the free candidate sources in section 10C (or create original licensed assets). Start with one rigged cat, a bed, scratching post, feeding/water bowls, a reception desk/shelf and a few props. Prefer GLB/glTF for direct import; convert FBX/Blend when appropriate. Verify actual license and record source/author/license/changes/attribution; don't import incompatible or unknown licenses. Do not commit large unused packs, purchase assets or download from unofficial mirrors.
- Use a consistent meter-based scale and pivots: size the cat plausibly relative to rooms, doors, furniture and bowls. Use consistent UV/material palette and textures; select lightweight LODs, sensible texture resolutions, reusable shared materials, and optimize repeated instances for Android. Avoid making every prop a separate heavyweight texture set.
- Author reusable PackedScene room modules and cat scenes; place objects inside actual scene hierarchy, retain stable gameplay interaction anchors and navigation/collision geometry. Use imported render meshes for visible assets; simple primitive collision shapes are fine but must be invisible in normal gameplay. Do not procedurally build all final render meshes with BoxMesh/SphereMesh or replace a box with a differently colored box.
- Connect the chosen cat's skeleton/AnimationPlayer or animation tree to idle, walk, eat, sit and sleep. Verify that animations actually play; drive movement via navigation, avoid teleporting/tweening through furniture and retain the feeding interaction. The initial cat is a normal resident; Pelusita remains a hidden discovery.
- Use actual furniture/prop instances instead of add_box, add_sphere and fake bevel functions. If importing a model fails, explain the specific missing file, format, license or tool; never disguise primitive geometry as a completed model. If an asset requires a purchase or inaccessible download, stop that asset attempt and use an approved free alternative or ask.
- Retain the existing clean Web preview and scene logic; re-export when any source or asset changes. Do not move rendering back to HTML or rewrite unrelated runtime infrastructure.

### Target modular architecture (incremental, not a wholesale refactor)

Within whiskerwood_godot, keep assets/cats, assets/furniture, assets/buildings, assets/icons and assets/audio; use scenes/sanctuary, scenes/rooms, scenes/cats and scenes/ui; split main.gd into focused scripts as each relevant feature is touched (camera_controller, navigation_manager, cat_controller, hud_controller, audio_manager, save_manager). Use Godot scene composition, explicit state and signals. Preserve existing save data and the working entry scene, avoiding speculative abstractions or large rewrites unrelated to this slice.

### Full vertical slice and acceptance (progressively)

Prioritize actual visual quality and tested core interactions BEFORE adding more advanced gameplay. The broader vertical-slice requirements remain:

1. A real 3D isometric furnished starting shelter with at least two interior spaces.
2. One detailed animated cat with believable movement and a working feeding interaction.
3. Functional landscape camera and touch controls.
4. Original illustrated and hideable game HUD with opacity and scale settings.
5. Real music, cat meows, purrs, and sound effects with working volume controls.
6. Save and reload functionality.
7. A clear migration status for remaining mechanics.

For historical 10A/10B acceptance and later regression checks, present a fresh normal HUD screenshot, hidden HUD screenshot (eye visible), phone-sized landscape screenshot, a close-up of the imported model and furnished room, and verified gesture/feed/save behavior. Include a short record of which actual models/resources were imported and the animation names tested. The owner reviewed and accepted the functional first-room-and-cat slice on 2026-12-25; future catalogue/genetics/encounters are scoped and phased in §5.8. Soundtrack, final visuals and extensive later gameplay remain separate milestones.

### 10C. Candidate asset library (approved for limited free-asset evaluation in 10B)

These independently described source collections may be evaluated as a base for original custom art after 10A technical verification. The owner has authorized a small free-asset integration for the first room/cat, not blanket importing or any purchases. Verify the actual file license, provenance, scale, formats, rig/animation, visual compatibility and mobile performance before incorporation. Document author, source URL, license, changes and attribution obligations in a structured asset manifest (for example JSON) or in this master, not a new competing design brief. Use properly licensed assets; never copy another game's proprietary assets, branding or exact room layouts.

- Vuena free cat sample (GLB/FBX, rigged, animations, CC0 on the author's itch.io/GitHub source; Sketchfab listing uses CC BY): https://vuena.itch.io/blocky-pets-free ; https://github.com/Vuena/free-low-poly-animals-cc0
- Stripe the Cat by DreamNoms (Sketchfab, rigged/animated, CC Attribution): https://sketchfab.com/3d-models/stripe-the-cat-rigged-and-animated-2e3030b71a6d4b219fdc7304f8e58013
- Grab3D Cozy Pet Supplies (listed CC0, pastel pet props, inspect triangle counts/optimize): https://grab3d.com/kits/cozy-pet-supplies/
- Quaternius Ultimate House Interior (CC0, furniture and room props): https://quaternius.com/packs/ultimatehomeinterior.html
- Quaternius Ultimate Nature (evaluate for garden greenery and outdoor decoration): https://quaternius.com/packs/ultimatenature.html

Favor the CC0 editions and curate compatible original designs. Check licensing from the actual source before relying on any modeling or licensing claim. The owner prioritizes navigation and real HUD controls before limited first-room-and-cat art integration.

## 11. Acceptance gates and evidence

For the current 10A–10B iteration, use the technical HUD/navigation acceptance gate in section 6.6 and the imported-art gate in section 10. Do not block this limited delivery on soundtrack or Android SDK work. The wider gates below apply as each corresponding system is actually implemented.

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
- Most recent reviewed source checkpoint 8844603a8ab003bfa058e193bc3862ff2504c80a and published Godot-only deployment b6d9e532ead76d0840a8408449e79ded39445342. Previous functioning checkpoint 47748af/deployment 5dd99ef. The clean preview path is adopted, and the owner has shown genuine landscape Godot Web rendering. These are snapshots; inspect the latest worktree before editing. Do NOT switch back to the older clean recovery snapshot if it would discard later working changes.
- Latest source audit (8844603): main.gd has 708 lines and 45 function declarations, one main scene, procedural BoxMesh/SphereMesh visible geometry, flat colors, a false bevel parameter that creates another identical BoxMesh, static room placements, misaligned primitive windows, no imported GLB/FBX/BLEND/illustrated SVG or playable audio assets, small idle/tail oscillations, a 650 Hz effect, and a partially implemented save. The updated HUD uses position-based panels at creation time, letter placeholders F/P/S/--, a "cat" label in place of a portrait, and hardcoded LV 3/240 XP/1,280 coins/42 gems. Pet currently displays a toast only. The current meter-update routine uses positions rather than explicit state-bound references. The settings dialog is still a default Window. Reload with hidden HUD sets the entire layer invisible, so restoration is inaccessible. Camera input listens in _input(), moves along global axes with raw pixel deltas, creates competing tweens on drag, changes distance rather than orthographic size, and lacks true world selection. project.godot still has landscape error orientation=1. These are verified static source findings; exact behavior should be tested in the runner. Prioritize the 10A/10B tasks above rather than rewriting everything at once.
- Latest checkpoint carried the old Agents.md blob af110f3 rather than the then-current master's blob 6a0cd7bf. A local stale document is not a valid implementation brief: fetch and read WHISKERWOOD.md from the latest authoritative branch named in CURRENT HANDOFF. Preserve the runner-managed Agents.md. Do not assume a conversation summary retained the specifications.
- start.sh runs tools/preview.mjs, which serves only whiskerwood_godot/build/web/, declares the correct OMGithub deployment-output directory, checks the launcher and requires WASM/PCK. No fallback to legacy HTML.
- capture.sh runs tools/capture-godot.mjs, rejects the legacy canvas, waits for Godot initialization, and captures landscape 1920×1080 and 844×390 evidence. Use CAPTURE_URL and CAPTURE_DIR, inspect screenshots yourself and test interactions; platform default captures are not necessarily acceptance evidence.
- .godot/ is ignored, build/.gdignore protects against re-importing exported files, and Web export artifacts are intentionally retained for the development preview. Re-export after every source/asset change and verify the deployed build matches the current source. Keep caches, local editor imports, old evidence, APK/AAB and unrelated generated material out of source control.
- Do not create another project instruction Markdown. Historical CLEANUP.md is superseded by this section and is retained in history only for auditability. Do not erase history or modify managed refs. If the active worktree has unsaved changes, inspect/preserve them and carry forward only approved updates, never force-reset.

Operational rules

- Run long-lived servers and watchers in persistent sessions such as tmux; do not background them in bounded commands without explicit detachment and cleanup.
- After a timeout, inspect the process and endpoint before retrying or claiming failure.
- When applicable, use the available Playwright/Chromium capture environment to verify the development preview, using the actual project URL and dimensions. Inspect the rendered screenshot, not just build status. Report software rendering honestly.
- Never alter OMGithub infrastructure or generated deployment/checkpoint refs just to change the game's appearance.
- Keep this specification in the repository; carry it forward across context compaction and session restoration. If a local copy is stale, fetch the authoritative file from the branch identified in CURRENT HANDOFF without resetting or discarding the active worktree.
- Do not commit, merge, publish or delete unrelated changes without the owner's authorization.

Milestones 12A and 12B were accepted by the owner in Android Web preview, including audible cat vocalizations. Milestone 12C is the Little Personalities beta in whiskerwood/little-personalities. Await owner acceptance of this fresh preview; inheritance, economy, dynamic construction and world encounters remain gated behind explicit requests. WHISKERWOOD.md is the sole project master; Agents.md may be generated by the runner and is not the game specification.

