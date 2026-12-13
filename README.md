# More Carry Capacity

A Project Zomboid (Build 42) mod that raises how much you can carry without taking encumbrance out of the game.

Instead of one flat number, it raises the base the game builds your carry capacity from. Strength, the Strength traits, hunger, thirst, illness and injuries all still change your capacity, and your hard limit grows with it. You can still end up with a Heavy Load.

## How vanilla works

```
carry capacity = floor( floor(8 × Strength multiplier) − condition penalties ) × Strength trait multiplier
```

- **Strength multiplier:** 0.8 at level 0 up to 2.5 at level 10.
- **Strength trait multiplier:** Weak ×0.75, Feeble ×0.9, Stout ×1.25, Strong ×1.5.
- **Condition penalties:** up to −2 each for hunger and thirst, up to −3 each for illness and injuries, and −1 for bleeding.
- **Hard limit:** your inventory holds at most 50, whatever your capacity is.
- **Heavy Load moodle:** stage 1 starts when you carry more than your capacity, and each further stage at 125%, 150% and 175%.

## What this mod changes

- **Base carry weight:** the 8 becomes a sandbox option (default **25**). Everything else in the formula stays.
- **Hard limit:** your healthy carry capacity times a sandbox multiplier (default **2×**), not a flat 50. With 2× the Heavy Load stages get even bands and stop just before the hard limit. Hunger and injuries lower your capacity but not your hard limit.
- **Strength XP from carrying:** vanilla gives a chance of Strength XP while you move carrying more than 50% of your capacity. The mod lowers that to **25 weight or 50%, whichever is lower**, so a bigger capacity doesn't make Strength harder to train.
- **Strength trait multiplier:** vanilla only refreshes it when the character loads, so a Strength level-up that swaps Feeble for Stout waited for a reload. The mod applies it right away.
- **Weightless keys (optional, off by default):** keys and key rings weigh nothing anywhere: in your inventory, in bags, in storage or on the floor. That covers the four vanilla keys (`Key1`, `Key_Blank`, `KeyPadlock`, `CarKey`), all 29 vanilla key rings and any modded item of the key type or with the key ring tag. Padlocks are filed under the key item type too, but they keep their weight.

## At the default settings

Healthy character whose Strength trait matches their Strength level:

| Strength | Trait | Vanilla capacity | Vanilla hard limit | Mod capacity | Mod hard limit |
|---|---|---|---|---|---|
| 0 | Weak | 4 | 50 | 15 | 30 |
| 1 | Weak | 5 | 50 | 16 | 32 |
| 2 | Feeble | 7 | 50 | 23 | 46 |
| 3 | Feeble | 8 | 50 | 27 | 54 |
| 4 | Feeble | 9 | 50 | 31 | 62 |
| 5 | none | 12 | 50 | 39 | 78 |
| 6 | Stout | 17 | 50 | 53 | 100 (106) |
| 7 | Stout | 18 | 50 | 60 | 100 (120) |
| 8 | Stout | 20 | 50 | 65 | 100 (130) |
| 9 | Strong | 27 | 50 | 84 | 100 (168) |
| 10 | Strong | 30 | 50 | 93 | 100 (186) |

The game caps a character's inventory at **100** (`ItemContainer.getCapacity()`), and on a server it checks item transfers against that cap in Java. A Lua mod can't lift it, so a hard limit above 100 is cut to 100. The number in brackets is what the multiplier would give without the cap.

## Sandbox options

On the **More Carry Capacity** page:

| Option | Range | Default |
|---|---|---|
| Base Carry Weight | 10–40 | 25 |
| Hard Limit Multiplier | 1.0–2.5 | 2.0 |
| Weightless Keys | on/off | off |

Weightless Keys takes effect the next time the save is loaded. The other options apply right away.

## Install

Copy or symlink `Contents/mods/MoreCarryCapacity` into `~/Zomboid/mods/`, then enable **More Carry Capacity** in the Mods menu.

```bash
ln -s "$PWD/Contents/mods/MoreCarryCapacity" ~/Zomboid/mods/MoreCarryCapacity
```

Disable any other carry capacity mod first.

## Notes

- Nothing the mod changes is saved in your save file. The game resets the base to 8 and the inventory limit to 50 every time a character loads, and the mod sets them again. Removing the mod returns a save to vanilla.
- Weightless Keys sets the weight in the key and key ring item scripts while the world loads, after the save's sandbox options are read and before any item loads. An item's weight isn't saved with it, so this reaches keys already in your save. Leaving a game reloads all item scripts, so another save that has the option off gets normal key weights.
- The game does this math in 32-bit floats, and the mod rounds the same way, so its hard limit always matches the capacity the game shows.
- On a dedicated server the mod also sets each online player's hard limit on the server, since the server checks item transfers against it.
- The mod id `MoreCarryCapacity` only uses letters, so it meets the mod id rules that 42.23 introduces for ModStorage. The mod doesn't use ModStorage: sandbox options are saved with the world.
- The icon is drawn in `art/icon.svg`. `art/render.sh` renders it to `preview.png` (Steam Workshop, 512×512), `poster.png` (Mods menu, 256×256) and `icon.png` (mod list, 64×64). `workshop.txt` holds the Workshop title, description and tags.
- Checked against the game code of Build 42.22.
