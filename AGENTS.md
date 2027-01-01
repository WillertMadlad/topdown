# AGENTS.md — Topdown

Godot 4.8 game (GDScript, GL Compatibility). All gameplay logic lives in `scripts/*.gd`; gameplay nodes are built in code, and the scene files in `scenes/` are tiny.

## Working model: one agent per worktree

- `main` in `C:\Users\Erik\topdown` is the trunk. Only the integrator commits to `main`.
- Each workstream gets its own git worktree (`C:\Users\Erik\topdown-<task>`) on its own branch `bionic/<task>`, created from `main`. Your working directory is your worktree; stay in it.
- Never switch branches in your worktree, never `git checkout` / `git reset` / `git rebase` other branches, never write into another worktree's folder.
- Do not push and do not merge into `main`. The integrator merges your branch after you report.
- Commit in small, logical, imperative steps ("Add ...", "Fix ..."). In the commit body, list every shared file you touched (see below) and why.
- If you create a new script, commit the sibling `scripts/<name>.gd.uid` that Godot generates for it (run `"$GODOT" --headless --path . --import` to generate missing `.uid` files; the plain boot does not). Never hand-write a `.uid`.

## The world is built by modules

`scripts/world.gd` is attached to the `Main` node. Its `_ready()` calls the builder modules in a fixed order, then restores a pending save and adds the clock. Every builder is a `RefCounted` script of `static func`s; the first argument `w` is always the world root node. Builders spawn plain nodes (Polygon2D, StaticBody2D, Area2D, sprites...) onto `w`; there is no map editor data, the layout is the code.

| File | Lines | What lives there |
|---|---|---|
| `scripts/world.gd` | ~70 | build order in `_ready`, save restore, clock. The only place to wire in a new build step |
| `scripts/world_kit.gd` | ~220 | shared primitives: geometry/colour constants (`MAP_SIZE`, `WEST_EDGE`, `MAZE_*`, `HOUSE_WALL`...), `add_patch`, `add_block`, `add_wall`, `add_road`, `add_trail`, `add_signpost`, `add_stairs`, `add_stairs_mark`, `add_ladder_mark`, `add_planks`, `add_window`, `add_rug`, `add_shelf`, `add_plant`, `add_barrel`, `add_keeper`, `add_treasure_chest` |
| `scripts/world_terrain.gd` | ~100 | ground, meadow (pond/tree/flower/fence), roads, the west bank, map borders, screen hints |
| `scripts/world_forest.gd` | ~240 | east forest, edge forest, tree/bush/mushroom drawing, procedural tree textures (`TreeArt`) |
| `scripts/world_dungeon.gd` | ~290 | dungeon maze, basement levels, maze carving (`carve_maze`, `maze_order`), ladder marks, dungeon vendor |
| `scripts/world_town.gd` | ~290 | house, bed, shop, blacksmith, inn + inn basement + inn upstairs rooms |
| `scripts/world_guild.gd` | ~110 | guild hall, guild hospital, rescuers, quest giver |

Rules for world changes:

1. An edit to a building or area goes in that area's function in the matching module (`add_shop` in `world_town.gd`, `add_dungeon_basement` in `world_dungeon.gd`, ...). Do not move code between modules.
2. `world_kit.gd` is shared by every area. Only touch it to add/change a primitive that several areas need; never reformat or reorganise it.
3. Adding a whole new area? Create `scripts/world_<area>.gd` following the same pattern (`extends RefCounted`, `static func add_<area>(w: Node2D)`, `const Kit = preload("res://scripts/world_kit.gd")`) and add one call in `world.gd` `_ready()` at the right point in the build order. Node order is draw order — later nodes draw on top; `add_ground` moves the ground to index 0.
4. Dependency direction is one-way, no cycles: `world -> terrain/forest/dungeon/town/guild -> kit`, plus `terrain -> forest/dungeon` and `forest -> dungeon`. A new module may preload `Kit`, and anything downstream of it, but never something that preloads it (GDScript preload cycles fail to load).
5. Everything in `_ready()` runs once at map load. Node names and order matter: other scripts find world nodes by name (`TreasureChest`, `Player`, `Clock`, enemies, ore rocks, rescuers...). Do not rename or reorder nodes that already exist.

## File ownership

Hot shared files — every feature wants them:

| File | Lines | What lives there |
|---|---|---|
| `scripts/player.gd` | ~880 | player stats, movement, inventory hooks |
| `scripts/player_menu.gd` | ~740 | player UI (stats, inventory, meters) |
| `scripts/combat.gd` | ~700 | turn-based combat |
| `scripts/items.gd` | ~680 | item definitions and data |
| `scripts/world_kit.gd` | ~220 | world primitives shared by every area |
| `scripts/save_game.gd` | ~220 | save slots, serialization |

Rules:

1. Put new behaviour in a new script `scripts/<feature>.gd` (plus its scene or a node built in code) and wire it in with the smallest possible edit to a shared file — a few lines, one hook.
2. Do not reformat, rename, reorder or "tidy" code outside the lines your task needs. No drive-by refactors.
3. If your task needs a large edit to a hot shared file (roughly more than ~35 changed lines in one of the files above), stop and report it. The integrator will sequence that work so two branches do not rewrite the same region.
4. Keep commits self-contained so another branch can be merged on top of yours without touching the same hunks.

## Verify before every commit

```bash
GODOT="C:/Users/Erik/Downloads/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe"
"$GODOT" --headless --path . --check-only --script res://scripts/<changed>.gd   # for each script you touched
"$GODOT" --headless --path . --quit-after 3                                     # boots the main scene
```

Both runs take under a second and print nothing on success. The first compiles one script; the second loads the main scene and fails loudly on parse errors in anything it reaches. A new worktree re-imports into its own `.godot/` cache on first run (`--path . --import` if you need it up front; a few seconds). These checks do not exercise gameplay — in your final report say what you actually ran in the editor and what you did not.

For a refactor that should not change what gets built (moving/renaming world code, splitting a function), prove it with the scene tree dump in `tools/dump_world_tree.gd`:

```bash
"$GODOT" --headless --path . --script res://tools/dump_world_tree.gd -- before.txt
# ...make the change...
"$GODOT" --headless --path . --script res://tools/dump_world_tree.gd -- after.txt
diff before.txt after.txt      # must be empty
```

It boots `scenes/main.tscn` for 4 frames and prints every node with class, name, position, z, script and layer. Write the dumps outside the repo (e.g. in your scratchpad); do not commit them.

## Finish with a report

Reply with: what changed (files, one line each); which shared files you edited and what hunk; verification output; anything you deliberately left out or think the integrator must know.

## Integrator: creating and merging workstreams

New workstream (run from the trunk worktree):

```bash
git worktree add ../topdown-<task> -b bionic/<task> main
```

Then create one Bionic project whose working directory is `C:\Users\Erik\topdown-<task>` and run one session in it. One session per worktree — sessions in the same project share its working directory.

Merging a finished branch:

```bash
# if main has moved since the branch started, bring it up to date first
git -C ../topdown-<task> rebase main        # resolve, then re-run the checks, then commit
git merge --no-ff bionic/<task>            # in the trunk worktree
# re-run the boot check on main
git worktree remove ../topdown-<task>
git branch -d bionic/<task>
```
