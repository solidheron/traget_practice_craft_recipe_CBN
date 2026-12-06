# Throwing Practice (Cataclysm: Bright Nights)

A small mod that adds a CDDA-style **throwing practice** recipe to Cataclysm: Bright Nights.
You practice throwing with a rock. The craft produces nothing you keep, and the rock is never used up.

> **Status:** Not tested in game. Written for BN build `809c446` (2026-12-05) with `lua_api_version` 2.

---

## Features

- **One practice recipe** in the crafting menu (Other > Other). Search for "throwing practice" to find it.
- **Known from the start:** `autolearn` is on and the difficulty is 0, so the recipe works at Throwing 0.
- **No failure loop:** at difficulty 0 you don't get the endless "You mess up and lose 0% progress" message.
- **Rock is kept:** the rock is a tool (`-1` charges), so it's needed but never consumed.
- **Automatic cleanup** (Lua):
  - Deletes the finished `throwing_practice` placeholder item, without a message.
  - Deletes an interrupted "in progress throwing practice" craft from your inventory.
- **Low overhead:** each turn the script only checks whether you're crafting.
  Inventory scanning runs only on the turn crafting stops.

---

## Installation

1. Create the folder `data/mods/throwing_practice/` in your BN install.
2. Put these four files in it:
   ```
   throwing_practice/
   ├── modinfo.json
   ├── recipes.json
   ├── preload.lua
   └── main.lua
   ```
3. Check that no file got a hidden `.txt` extension (common on Windows).
4. Enable **Throwing Practice** in your world's mod list and load the game.
5. To confirm Lua loaded, look in `config/debug.log` for:
   ```
   throwing_practice: main.lua loaded
   ```

**Requirements:** a BN build with Lua support. `modinfo.json` must contain `"lua_api_version": 2`,
or BN won't run the scripts.

---

## Files

| File | Purpose |
|---|---|
| `modinfo.json` | Mod metadata. Depends on `bn` and turns on Lua with `lua_api_version`. |
| `recipes.json` | Defines the `throwing_practice` placeholder item and the practice recipe. |
| `preload.lua` | Registers a hook that runs once per turn and calls `mod.check_practice()`. |
| `main.lua` | Detects when crafting stops and removes leftover practice items. |

### Recipe details

| Field | Value |
|---|---|
| Recipe ID | `throwing_practice_beginner` (result `throwing_practice` + `id_suffix` `beginner`) |
| Skill | `throw` |
| Difficulty | 0 |
| Time | 5 minutes |
| Tool | `rock` (not consumed) |
| Result | `throwing_practice` (1 g placeholder, deleted automatically) |

The `beginner` ID suffix is intentional. It matches the recipe ID an earlier version of the
mod saved, which prevents the `invalid recipe id "throwing_practice_beginner"` error on old saves.
**Don't rename it** if you have saves that used an earlier version.

---

## How it works

1. You start the practice craft. BN creates an "in progress throwing practice" item, usually wielded.
2. Every turn, `main.lua` records whether you're doing the `ACT_CRAFT` activity.
3. On the turn that changes from **crafting** to **not crafting**:
   - **Finished:** the `throwing_practice` result item is removed.
   - **Interrupted:** any in-progress craft named "throwing practice" is unwielded if needed and removed.
4. One cleanup also runs right after a save loads, to clear a craft that was in progress when you saved.

---

## Skill experience

This version **doesn't add XP through Lua**. Any Throwing XP comes from BN's own crafting system.
BN probably limits crafting XP by recipe difficulty, so a difficulty-0 recipe may give little or
no XP. This hasn't been checked against BN's source.

---

## Known limitations

- **English only:** interrupted crafts are matched by the text `"throwing practice"` in the item name.
  If you play in another language, change that string in `handle_interrupted()` in `main.lua`.
- **Inventory only:** items dropped on the ground (for example, when your inventory is full) aren't cleaned up.
- **Interrupted practice can't be resumed:** it's deleted as soon as crafting stops. It costs nothing, so start a new one.
- **`ACT_CRAFT` not confirmed:** the crafting activity ID is assumed to be `ACT_CRAFT`.
  If cleanup never happens, check this ID first.

---

## Troubleshooting

| Problem | Likely cause / fix |
|---|---|
| Recipe not in crafting menu | Mod not enabled for this world, or a JSON error. Check `debug.log`. |
| `invalid recipe id "throwing_practice_beginner"` | The recipe's `id_suffix` was changed or removed. Restore `"id_suffix": "beginner"`. |
| `throwing_practice` items pile up | Lua isn't running. Check `lua_api_version` and look for the "main.lua loaded" log line. |
| Interrupted crafts aren't deleted | Wrong activity ID, non-English game, or the craft is on the ground. |
| "You mess up and lose 0% progress" loop | Recipe difficulty isn't 0. Set `"difficulty": 0`. |

---

## Credits

Inspired by the throwing practice recipe in Cataclysm: Dark Days Ahead.
