# Mistria Auto Water

Everything you plant in Fields of Mistria gets watered by itself, every day.

Made for game version **1.0.9**. This is an early version: tested outside the game, not yet played through.

There's nothing to press. Plant a seed and the soil turns dark right away. Each morning your crops are already watered.

- Works on your farm, in greenhouses, and for the one plant you grow in the story.
- Crops still grow at their normal speed and only in their own season.
- Empty soil stays dry. Trees, bushes and grass never need water in this game.
- You can leave the farm for days. Everything is checked once more at bedtime, wherever you are.

## What you give up

It works like a rainy day, so you don't get the rewards for watering by hand:

- **Farming XP:** watering gives 1 XP per tile. Tilling (4), planting (4) and picking (6) still count. That's roughly a third less per crop.
- **Essence:** each watered tile gives 1 to 6 by hand, depending on your watering can.
- **Perks:** Bountiful, Refreshing, Green Thumb and Well Watered no longer do much, because they're about watering.

No achievement is blocked, but farming level 60 takes more crops.

If you'd rather keep the choice, set `only_at_bedtime` to `true`. The soil then stays dry during the day so you can water by hand, and whatever you skipped is watered when you go to bed.

Water Sprite Statues aren't needed with this mod. A charged one still uses up its charge.

## Your save

The mod adds nothing to your save. Settings are in `mod_data\autowater\autowater.json`; change them while the game is closed.

## Install

You need MOMI, the [Mods of Mistria Installer](https://github.com/Garethp/Mods-of-Mistria-Installer/releases), 0.19.0 Beta 1 or newer. Close the game, copy the `autowater` folder into the `mods` folder in the game's folder, and run MOMI. Keep the name `autowater`.
