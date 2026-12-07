# Bloop's Star Snack

A tiny original arcade game made for the EdVyro Game Development task:
one clear core mechanic (risk/reward star collecting), built in Godot 4 with
placeholder art drawn in code.

## Play
1. Install **Godot 4.x** (free, godotengine.org).
2. Open the Godot project manager → **Import** → choose `project.godot`.
3. Press **F5** (or the Play button) to run.

- **Arrow keys** — move Bloop.
- **Space / Enter** — restart after winning or losing.

Win by collecting **10 stars in 60 seconds**. Spikes cost one of your **3 lives**
(you get a short blinking invulnerability after a hit).

## What's in this repo
| File | Purpose |
|---|---|
| `docs/DESIGN.md` | One-page design doc (audience, goal, rules, controls) |
| `docs/sketch_main_screen.png` | Wireframe of the main screen |
| `docs/sketch_feedback_states.png` | Sketches of feedback states (collect / hit / win-lose) |
| `scripts/main.gd` | Game manager: spawning, HUD, win/lose logic |
| `scripts/player.gd`, `star.gd`, `spike.gd` | Core loop behaviours |
| `art/` | Placeholder sprites (player, star, spike, background) |

## How this maps to the task checklist
1. ✅ One-page design document → `docs/DESIGN.md`
2. ✅ Main screen + feedback states sketched → `docs/sketch_*.png`
3. ✅ Playable core loop with placeholder art → run the project in Godot
4. ✅ Short explanation → this README + design doc

## Getting your one proof link
Push this folder to a **GitHub repository** and submit the repo URL
(enable *Settings → Pages* if you also export an HTML5 build and want it playable
in the browser). Alternatively, export to HTML5
(**Project → Export → Web**) and upload the zip to **itch.io** as a browser game,
then submit the itch.io page link. Either way, one link contains everything.

## Optional portfolio upgrade
Watch a new player start the game without explaining anything. If they hesitate,
the intro message or HUD wording needs adjustment — iterate on that text first.
