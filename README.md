# The Lost Art of Magic Power

A 2D top-down action game about a wizard who builds the world around them. Draw walls, fire and magic circles on a tile grid within the wizard's reach, and use them to survive waves of monsters. The game blends the exploration of Zelda, the action of Diablo and the freedom of a paint program.

> Status: early prototype. Core mechanics work, story and content are still in development.

## Screenshots

![Gameplay](docs/1.png)

## Concept

The game starts on a blank white page: the wizard is inside a dream, and the world has to be drawn from scratch. Eventually the wizard realises they are dreaming and wakes up in their camp, which becomes the hub for expeditions into randomly generated levels.

The hero follows one of two paths, light or dark, which will change the character's look and abilities (a Star Wars style choice). The player character is a floating head, which keeps the art simple and leaves room for expressive faces, hats and auras.

## Current features

- **Grid building.** Paint blocks on a tile grid inside a range circle around the player. Building costs mana, which regenerates over time. Removing a block refunds part of its cost.
- **Blocks with properties.**
  - Wall: solid, blocks monsters, has hit points and can be destroyed.
  - Fire: damages anything standing in it and disappears after 3 seconds.
  - Power circle: heals, speeds you up and boosts mana regeneration, but only when you stand inside a closed ring of these blocks, not on one.
- **Monsters.** A* pathfinding on a grid where the player's blocks change path costs. Monsters go around fire and walls when it is cheap, and bite through walls when it is not.
- **Player health, death and restart** from the last manual save.
- **Inventory.** A Minecraft style screen (E) with a helmet slot, a skin preview, 32 item slots and a 3 slot hotbar. The player starts with a wand, which is required for building.
- **Selectable characters.** Several faces with an unlock system, ready for per-character boosts.
- **Menus and saves.** Main menu with 3 save slots (create and delete), pause menu with options, manual save and save on exit. There is no continuous autosave by design.
- **Event bus architecture.** Systems communicate through a central signal hub instead of referencing each other directly.

## Planned

- Random maps and levels, the camp hub and the dream storyline
- Light and dark progression paths with different looks and powers
- More blocks, upgradable fire, spell attacks and loot
- Character boosts, hat rendering on the head, more monster types and bosses
- Performance measurements (A* timings, monster counts) exported to CSV

## Controls

| Input | Action |
|---|---|
| WASD / arrow keys | Move |
| 1, 2, 3 | Select hotbar slot |
| Left mouse button | Place block (wand selected) |
| Right mouse button | Remove block (wand selected) |
| Mouse wheel / Q / R | Change block type |
| E | Open or close inventory |
| Esc | Pause menu |
| M | Spawn a monster (testing) |

## Tech

- Engine: Godot 4 (GDScript)
- Tiles: `TileMapLayer` with a tile set generated in code, so no art is needed to run the prototype
- Pathfinding: `AStarGrid2D` with per-tile weights
- Saves: JSON files in `user://`

## Project structure

    autoload/      global singletons (EventBus, GameState, SaveManager, Inventory)
    data/          data definitions (blocks, items, faces)
    scenes/
      player/      player scene and script
      prologue/    build system, block effects, navigation, progress saving
      enemies/     monster and spawner
      ui/          main menu, pause menu, inventory, hotbar, death screen
      world/       random map prototype
    assets/        sprites

## Running the project

1. Install a recent Godot 4 release.
2. Clone the repository:

        git clone https://github.com/kamikaj/the-lost-art-of-magic-power.git

3. Open `project.godot` in Godot and press F5. The game starts from the main menu.

## Author
Kamil Sitarski
