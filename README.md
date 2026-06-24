# 🎓 College Simulator

A first-person college simulator built in **Godot 4.6**. Walk a school corridor, step into eight subject classrooms, sit down across the desk from a professor, and take a tough **oral exam** with genuinely hard university-level questions.

![Godot](https://img.shields.io/badge/Godot-4.6-478CBF?logo=godotengine&logoColor=white)

## ✨ Features

- **First-person controller** — WASD move, mouse look, sprint, jump.
- **A real schoolhouse** — light-brown wooden plank floors, wooden walls, fully enclosed classrooms with open framed doorways and engraved name signs.
- **Eight subjects**, one professor each: Mathematics, Physics, Chemistry, Biology, Computer Science, History, Literature, Economics.
- **Oral exams** — click a seated professor NPC, sit in the chair across her desk, and answer hard multiple-choice questions (shuffled options, explanations on every answer).
- **GPA, honors & graduation** — pass 12 questions to graduate with Latin honors based on your GPA.

## 🎮 Controls

| Key | Action |
|-----|--------|
| `W A S D` | Move |
| `Mouse` | Look |
| `Shift` | Sprint |
| `Space` | Jump |
| `Click` / `E` | Sit for the oral exam at a professor |
| `1`–`4` / Click | Answer |
| `Esc` | Free the mouse |

## ▶️ Running

1. Install [Godot 4.6+](https://godotengine.org/download).
2. Open the project: `godot --path .` (or open `project.godot` from the Godot project manager).
3. Press **F5** / the Play button.

## 🗂 Structure

```
project.godot        # project config (main scene = Main.tscn)
Main.tscn            # root scene -> Game.gd builds everything procedurally
scripts/Game.gd      # world generation, question bank, oral-exam UI & game flow
scripts/Player.gd    # first-person character controller
icon.svg             # app icon
```

The entire campus (floors, walls, doorways, desks, chairs, chalkboards and the
professor NPCs) is generated procedurally from Godot primitives in `Game.gd` —
no external 3D assets required.

## 📝 License

MIT
