# AGENTS.md — Topdown

Godot 4.8 game (GDScript, GL Compatibility). All gameplay logic lives in `scripts/*.gd`; gameplay nodes are built in code, and the scene files in `scenes/` are tiny.

## Working model: one agent per worktree

- `main` in `C:\Users\Erik\topdown` is the trunk. Only the integrator commits to `main`.
- Each workstream gets its own git worktree (`C:\Users\Erik\topdown-<task>`) on its own branch `bionic/<task>`, created from `main`. Your working directory is your worktree; stay in it.
- Never switch branches in your worktree, never `git checkout` / `git reset` / `git rebase` other branches, never write into another worktree's folder.
- Do not push and do not merge into `main`. The integrator merges your branch after you report.
- Commit in small, logical, imperative steps ("Add ...", "Fix ..."). In the commit body, list every shared file you touched (see below) and why.
- If you create a new script, commit the sibling `scripts/<name>.gd.uid` that Godot generates (the headless boot below generates it). Never hand-write a `.uid`.

## File ownership

Hot shared files — every feature wants them:

| File | Lines | What lives there |
|---|---|---|
| `scripts/world.gd` | ~1300 | world layout, buildings, NPC/dungeon placement, interaction glue |
| `scripts/player.gd` | ~880 | player stats, movement, inventory hooks |
| `scripts/player_menu.gd` | ~740 | player UI (stats, inventory, meters) |
| `scripts/combat.gd` | ~700 | turn-based combat |
| `scripts/items.gd` | ~680 | item definitions and data |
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
