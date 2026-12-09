# Pepper: Before the Hero

*A 2D fantasy action-platformer about protecting a hero without ever being seen.*

## Game Overview

Pepper has fallen in love with a hero on a quest to defeat the Demon King. Worried that he may be seriously hurt—or never return—she ventures ahead of him and secretly confronts the bosses guarding his path. She fights to leave each enemy vulnerable enough for the hero to finish the encounter, then slips away before he discovers who helped him.

The game is inspired by the responsive platforming and combat of **Hollow Knight** and the distinct, challenging boss encounters of **Cuphead**. Its central twist is a **countdown**: Pepper must complete her objective before the hero arrives.

> **Project status:** Playable prototype through Week 8 — movement, dash, animation, particles, menus, HUD, audio, an accessibility option, a two-level flow with save/load and a return path, an enemy hazard encounter, polish/optimization work, Windows and Web exports with touch controls, and team-Git practice. Boss fights, countdowns, and stealth/escape objectives are planned features, not yet implemented.

## Genre and Tools

- **Genre:** 2D action platformer / timed boss rush
- **Engine:** Godot 4 (2D)
- **Language:** GDScript
- **Version control:** Git and GitHub
- **Course:** CS-5105N Game Development

## Gameplay

### Currently Implemented — through Week 8

- Left and right movement using keyboard input
- Jumping with gravity-based movement and coyote time
- Dash with cooldown, particles, and sound effect
- Sprite animation state machine (idle, run, jump, fall, dash, hurt, attack frames)
- Landing squash-and-stretch via `AnimationPlayer`
- Main menu with Start and Quit, plus in-game Menu and Restart buttons
- `CanvasLayer` HUD showing dash cooldown status
- Background music and gameplay sound effects on separate Music/SFX audio buses
- Larger Text accessibility toggle (session-only)
- Camera limits and enlarged background for full level coverage
- Two playable levels (`level_1`, `level_2`) with TileMap platforms and decoration
- Bridge-based transition from Level 1 to Level 2
- Enemy AI with PATROL, CHASE, and ATTACK states
- Player health system with damage, knockback, invulnerability, and respawn
- Pepper cannot attack the enemy yet — the enemy currently functions as a hazard
- Persistent save file (`user://save.json`) tracking unlocked levels
- Main menu **Continue** button that resumes at the highest unlocked level
- HP bar above the dash indicator, screen shake on damage, and a dash-ready HUD pulse
- Return teleport from Level 2 back to the Level 1 bridge island
- Windows desktop export (`builds/pepper.exe`) and Web export (`builds/web/`)
- On-screen touch controls on Web (move left/right, jump, dash) alongside keyboard input

### Planned Features

- Sword attacks and evasive dashing
- Bosses with individual attack patterns and mechanics
- Timed encounters tracking the hero's arrival
- A goal to weaken bosses and leave without being discovered
- Multiple arenas and progressively more difficult encounters
- Health, timer, menus, audio, animation, and visual feedback

## Controls

| Action | Keyboard |
| --- | --- |
| Move left | `A` or `Left Arrow` |
| Move right | `D` or `Right Arrow` |
| Jump | `Space` |
| Dash | `Shift` |

Additional combat controls will be documented as those features are developed.

## How to Run

1. Install **Godot 4** from [godotengine.org](https://godotengine.org/download).
2. Clone the project, or download the repository as a ZIP:

   ```bash
   git clone https://github.com/KKYuuki/Pepper-Before-The-Hero.git
   ```

3. Open **Godot Project Manager**, choose **Import**, and select the project's `project.godot` file.
4. Open the project and press **F5** to run the main scene.
5. Use the controls above to test Pepper's movement.

## Project Structure

```text
res://
├── assets/
│   ├── audio/          # background music tracks
│   ├── backgrounds/    # level background art
│   ├── bosses/         # (empty — planned)
│   ├── characters/     # pepper sprite frames
│   ├── enemies/        # (empty — sprite is generated at runtime)
│   ├── props/          # AI-generated shrine decoration
│   ├── sfx/            # jump, dash, sword swing sounds
│   ├── tiles/          # tileset + AI source image
│   └── ui/             # (empty — planned)
├── scenes/
│   ├── level_1.tscn    # gameplay level
│   ├── level_2.tscn    # enemy arena level
│   ├── main.tscn       # legacy Week 1 arena (unused)
│   ├── main_menu.tscn  # start screen
│   ├── enemy.gd        # enemy FSM (patrol/chase/attack)
│   ├── level2.gd       # marks Level 2 unlocked on scene load
│   ├── level_return.gd # Level 2 -> Level 1 return trigger
│   ├── level_transition.gd  # bridge exit trigger
│   ├── player.gd       # player controller
│   ├── hud.gd          # HP bar, dash cooldown HUD + menu buttons
│   └── main_menu.gd    # menu button logic (Start/Continue/Quit/Large Text)
├── scripts/
│   ├── game_settings.gd  # session accessibility settings
│   └── save_manager.gd   # persistent unlocked-level save (user://save.json)
├── screenshots/
├── builds/           # exported builds: pepper.exe/.pck (Windows) + web/ (HTML5)
├── default_bus_layout.tres  # Master/Music/SFX audio buses
├── export_presets.cfg      # Windows Desktop + Web export presets
├── icon.svg
└── project.godot
```

`README.md` and `.gitignore` live at the repository root. Asset folders will be populated as development continues.

## Weekly Development Log

| Week | Focus | Progress |
| --- | --- | --- |
| 1 | Godot project, initial scene, and Git setup | Completed |
| 2 | Player movement, physics, collision, and game feel | Completed |
| 3 | Two levels, TileMaps, hazards, and transitions | Completed |
| 4 | Character animation, particles, and documented AI asset | Completed |
| 5 | UI, audio, accessibility, and peer playtest | Completed |
| 6 | Two-level flow, bridge transition, and enemy FSM | Completed |
| 7 | Polish, save/load, profiling, and second playtest | Completed |
| 8 | Multi-platform export and team Git practice | Completed |

## Development Notes

**Week 2 core mechanic:** Pepper runs and jumps across platforming spaces using a `CharacterBody2D` controller. Her movement is processed during the physics update, with gravity applied while airborne and `move_and_slide()` handling collisions.

**Game feel:** Coyote time makes jumps more forgiving by allowing input to register briefly after Pepper steps off a ledge. This is the Week 2 feedback improvement.

**Testing checklist:** Verify movement in both directions, jumping, landing on the platform, sprite facing direction, and the coyote-time behavior.

Week 2:
![Pepper's Movement and Jumping](screenshots/week2.png)

Week 3:
![Pepper's Platform and Assets](screenshots/week3.png)

Week 4:
![Animation, particles, and AI shrine asset](screenshots/week4.png)

Week 5:
![Main menu with Start, Quit, and Large Text toggle](screenshots/week5_menu.png)
![Level 1 with HUD dash indicator, Menu and Restart buttons](screenshots/week5.png)

Week 6:
![Level 2 enemy encounter — FSM patrol, chase, and attack](screenshots/week6.gif)

## Week 5 Notes — UI/UX, Audio & Accessibility

**Audio**

- `default_bus_layout.tres` defines three buses: **Master**, **Music**, and **SFX** (both sending to Master).
- Background music (`assets/audio/1. Echoes of Adventure.wav`) plays on an `AudioStreamPlayer` routed to the Music bus, looping via the WAV import's Forward loop mode.
- Jump and dash sound effects play through `AudioStreamPlayer2D` nodes on the SFX bus, triggered from `player.gd`.
- `SwordSFX` is assigned to the SFX bus but is not yet connected to an attack mechanic.

**HUD and Menu**

- The HUD is a `CanvasLayer` (`Level1/HUD`) so it stays fixed to the screen regardless of camera movement.
- `DashLabel` shows `DASH: READY` or the remaining cooldown in seconds, read directly from the player's existing cooldown timer.
- `scenes/main_menu.tscn` is the startup scene with Start and Quit buttons; keyboard focus starts on Start.
- HUD Menu and Restart buttons (top-right) return to the main menu or reload Level 1 via `reload_current_scene()`.

**Accessibility**

- The main menu has a **Large Text** toggle affecting the menu and gameplay HUD.
- Normal sizes: menu title 48px, menu buttons 28px, dash label 32px, HUD buttons 20px. Large sizes: 64px, 36px, 44px, and 26px respectively.
- The setting lives in `scripts/game_settings.gd` as a static variable — it persists across scene transitions during the session but resets when the game restarts (no disk save).

**Peer Playtest and Improvement**

A five-minute peer playtest surfaced two issues: Pepper appeared too large on screen, and the background image ended visibly, exposing dark empty areas at the screen edges.

Implemented response:

- Camera limits set to `(0, 0)` through `(1440, 816)` so the view always stays inside the background.
- Background scale increased to `(3.0, 3.0)`, covering 1440×816 world pixels.
- Camera zoom set to `(1.0, 1.0)` so the camera follows Pepper across the level while the larger background prevents uncovered areas.

## Week 6 Notes — Enemy AI & Damage

**Level Flow**

- Level 1's right end features a decorative bridge walkway with an invisible collision walkway and a one-shot `Area2D` transition trigger.
- Reaching the bridge end loads `level_2.tscn`, a flat enemy arena with the same forest background, camera setup, HUD, and music.
- Pepper spawns at `(160, 550)` in Level 2 with full systems intact (movement, dash, HUD, audio).

**Enemy AI**

- The enemy (`scenes/enemy.gd`) uses an explicit finite state machine with condition-based transitions — no random movement.
- **PATROL:** moves between patrol boundaries (x 550–850) at 60 px/s while the player is undetected.
- **CHASE:** an `Area2D` detection zone (radius ~180 px) spots Pepper and the enemy follows at 140 px/s — slower than Pepper's 260 px/s so she can escape.
- **ATTACK:** within ~48 px the enemy stops and runs a timed cycle — 0.3 s windup, 0.2 s active hit window, 0.7 s recovery — dealing damage at most once per swing.
- Leaving detection range at any point returns the enemy to PATROL.

**Player Damage**

- Pepper starts with 3 health points; a successful enemy attack deals 1 damage.
- After a hit, Pepper gains ~0.7 s of invulnerability, flashes/blinks, and is knocked back away from the enemy.
- At zero health, Pepper respawns at the level spawn point with full health.

**Gameplay Limitation**

- Pepper cannot attack or defeat the enemy yet — there is no player attack input or enemy health system.
- The enemy currently functions as an environmental hazard.

## Week 7 Notes — Juice, Save/Load & Optimization

**Save / Load**

- `scripts/save_manager.gd` (`class_name SaveManager`) persists progress to `user://save.json` as `{"unlocked_level": N}` — stored in the OS user-data folder, outside the repository.
- Progress loads lazily and safely: a missing file defaults to Level 1, malformed JSON falls back to Level 1 without crashing, and non-positive/non-integer values are rejected.
- `mark_unlocked()` only ever raises progress and only writes to disk when the value increases; `reset_progress()` restores Level 1.
- Entering Level 2 (`scenes/level2.gd` `_ready()`) marks Level 2 unlocked — the save is written only after the scene has actually loaded.
- The main menu shows a **Continue** button only when valid saved progress exists. Continue loads the highest unlocked level (Level 2 when unlocked, otherwise Level 1). **Start** always begins a new game at Level 1 and does not erase unlock progress.
- Returning from Level 2 to Level 1 does not touch the save — the Level 2 unlock and Continue button remain intact.

**HUD and Polish**

- `HPBar` (`ProgressBar`) sits above the Dash label in both levels, showing current health out of `player.max_health` with a red fill on a darker red background. It updates on damage and respawn via change detection in `hud.gd`.
- Screen shake: taking damage adds trauma to the player camera, producing a subtle decaying offset (max ~6 px, squared falloff, ~1.5/s decay) that always returns to zero — including on respawn. Rejected hits during invulnerability do not shake.
- Dash-ready pulse: when the dash cooldown finishes, the `DASH: READY` label does a brief scale pulse (1.0 → 1.15 → 1.0, ~0.25 s) — once per cooldown, not continuously.

**Level Transitions**

- Level 1 → Level 2: unchanged bridge walkway + one-shot `LevelTransition` trigger.
- Level 2 → Level 1: a `ReturnTrigger` Area2D beside the left wall (marked by a "◄ LEVEL 1" sign) returns Pepper to Level 1 once per visit.
- The return uses a dedicated spawn: `Player.pending_spawn_position = Vector2(1060, 369)` places Pepper on the Level 1 bridge island — verified grounded and clear of the transition trigger — instead of the normal starting spawn. The override is consumed and cleared on scene load, so new games still spawn at the usual start position.

**Optimization**

- The HUD cooldown label now reformats and reassigns its text only when the displayed tenth-of-a-second value changes, instead of every rendered frame — eliminating ~60 redundant string allocations per second during cooldown.
- Honest note: headless before/after `Performance` monitor readings were noisy and inconclusive; this is a code-inspection-justified allocation reduction, not a measured FPS improvement.

**Testing**

- The second five-minute peer playtest was completed; the peer reported the game worked successfully.
- Follow-up development (not peer suggestions): the HP bar, return teleport relocation, and dedicated bridge-island return spawn were refined after implementation review, and the developer confirmed the return spawn visually in-engine.

## Week 8 Notes — Multi-Platform Export & Team Git

**Exports**

- `export_presets.cfg` defines two presets: **Windows Desktop** (x86_64) and **Web** (HTML5, no-threads).
- **Windows:** `builds/pepper.exe` + `builds/pepper.pck` — exported via `godot --headless --export-release` and manually launched; gameplay confirmed working by the developer.
- **Web:** `builds/web/` (`index.html`, `.wasm`, `.pck`, `.js` loader) — exported with `threads/support=false` (no-threads configuration) so the build runs on ordinary static hosting without requiring cross-origin isolation (COOP/COEP) headers. Served locally and manually tested in a browser; gameplay confirmed working.
- The Windows executable exceeds GitHub's 100 MiB file limit, so `*.exe` is routed through Git LFS via `.gitattributes` (LFS was already used for `.png`/`.wav` assets).

**Web Touch Controls**

- On Web exports only (`OS.has_feature("web")`), the HUD builds four semi-transparent on-screen buttons: ◀ ▶ (bottom-left) and JUMP / DASH (bottom-right).
- Buttons drive the existing input actions (`move_left`, `move_right`, `jump`, `dash`) via `Input.action_press/release`, so keyboard controls keep working unchanged and movement/jump/dash physics are untouched.
- Stuck-input safeguards release all virtual actions on button release, application focus loss, and HUD exit.
- Touch controls were verified in the browser on desktop; dedicated mobile-device testing was not performed.

**Team Git Practice**

- Conducted in the separate `Pepper-Team-Practice` repository (this coursework repo was not used for the exercise).
- Three pull requests were opened and merged: the Week 8 practice-notes PR, a `conflict/branch-a` PR, and a `conflict/branch-b` PR.
- A genuine merge conflict was produced by Git when `main` (with branch-a merged) was merged into `conflict/branch-b` — both branches had edited the same README line. The conflict was resolved preserving both branches' information, committed, pushed, and merged via the third PR.

## Asset Credits and AI Disclosure

Temporary prototype graphics may be used while final sprites are being selected. Third-party sprite, music, and sound licenses—and any AI-generated assets, tools, prompts, and edits—will be documented here as they are incorporated. Do not assume that a free download permits redistribution or commercial use; check each asset's license.

### AI-Generated Asset — Mossy Shrine Lantern (Week 4)

- **Tool:** ChatGPT (OpenAI Image Generation)
- **Purpose:** Generate a fantasy environmental lantern shrine sprite for Level 1.

**Generation prompt:**

> "A crisp pixel-art game sprite depicts a centered, front-facing fantasy lantern shrine on a transparent checkerboard background, built from dark wood, stone, and metal with moss, ivy, rocks, and small plants. Its layered, pagoda-like roof shelters a warmly glowing yellow-orange chamber framed by dark beams, while a sturdy moss-covered stone base and earthy 16-bit shading complete the ancient, overgrown look."

**Asset processing:**

- Original generated image preserved at `assets/tiles/Mossy Shrine Lantern Sprite.png` (1303×1207 px).
- Cropped transparent margins to the content bounds (662×980 px).
- Resized to 64×96 px while preserving the original ~2:3 aspect ratio.
- Reduced the palette to 24 opaque colors to match the project's pixel-art style.
- Thresholded alpha to binary transparency, removing soft generation halos.
- Saved the optimized asset as `assets/props/MossyShrineLantern.png` (RGBA PNG).

**Integration:**

- Added to `scenes/level_1.tscn` as `Level1/Props/MossyShrineLantern`, a decorative `Sprite2D` positioned on the main ground surface.
- Uses nearest-neighbor texture filtering for crisp pixels.
- No gameplay scripts, interactions, lighting, or collision were added.

### AI-Assisted Code — Enemy FSM & Player Damage (Week 6)

- **Tool:** Devin (AI coding assistant)
- **Scope:** `scenes/enemy.gd` (the PATROL/CHASE/ATTACK finite state machine, detection Area2D wiring, attack timing, and placeholder sprite generation) and the health/damage additions to `scenes/player.gd` (`take_damage`, invulnerability, knockback, hurt animation priority, and respawn health reset) were drafted with AI assistance.
- **Student review:** The student reviewed and understood the FSM states, condition-based transitions, detection and attack area logic, damage timing, and player damage handling before submission.
- **Student ownership:** The student tested and verified the implemented behavior in-engine and made the final decisions about the submitted implementation.

### AI-Assisted Code — Save/Load, Juice & Return Spawn (Week 7)

- **Tool:** Devin (AI coding assistant)
- **Scope:** `scripts/save_manager.gd` (JSON save/load, validation, monotonic unlock writes), `scenes/level2.gd` (unlock-on-load hook), the Continue button in `scenes/main_menu.gd`/`.tscn`, the HP bar wiring in `scenes/hud.gd` and both level scenes, screen shake and the dash-ready pulse, the HUD cooldown update optimization, and `scenes/level_return.gd` with the `Player.pending_spawn_position` return-spawn mechanism were drafted with AI assistance.
- **Student review:** The student reviewed the save schema, unlock/Continue flow, HUD changes, and transition behavior before submission.
- **Student ownership:** The student tested and verified the implemented behavior in-engine and made the final decisions about the submitted implementation.

### AI-Assisted Code — Web Touch Controls (Week 8)

- **Tool:** Devin (AI coding assistant)
- **Scope:** the Web-only virtual touch controls in `scenes/hud.gd` (`_build_touch_controls`, button creation, `Input.action_press/release` wiring, and stuck-input safeguards) were drafted with AI assistance.
- **Student review:** The student reviewed the control layout, input mapping, and release safeguards, and tested the Web build in a browser.
- **Student ownership:** The student verified the exported builds run correctly and made the final decisions about the submitted implementation.

## Repository

[KKYuuki / Pepper-Before-The-Hero](https://github.com/KKYuuki/Pepper-Before-The-Hero)

---

*An individual game development class project. Inspired by genre mechanics; not affiliated with the creators of Hollow Knight or Cuphead.*
