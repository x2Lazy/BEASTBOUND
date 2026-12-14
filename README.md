# BEASTBOUND

A creature-taming adventure built in Roblox Studio. Explore Oakheart and six surrounding habitats, bond with wild beasts, develop their powers and challenge traveling rangers.

## v0.407 · Field assignments

Open **M** to find colored camp diamonds and moving ranger dots. Talk to a ranger with **Q** and choose **Quest**. Follow the gold marker to the camp, check its supply sign with **R** or observe the requested species, then return to the same ranger and choose **Collect**. Bring a bonded companion to receive skill points. Friendly matches and assignments build trust.

Look for herds and packs near the seven camps. Visit Briar Rest, Mothlight or Cinder Watch at night for a chance to see Moonlit variants.

## Run the project

1. Install the Rojo Studio plugin and Rojo 7.7.1. The repository pins the command-line version in `aftman.toml`.
2. From the repository root, run `rojo serve`. In Studio, open a development baseplate and connect the Rojo plugin to `localhost:34872`.
3. Review the proposed changes. The project maps three Beastbound folders and preserves unrelated Studio objects. Check any unexpected removal before accepting.
4. Press Play. Terrain, scenery, wildlife and rangers appear at runtime. Use a separate test experience for persistence checks. Studio with API access can write to the experience's player data.

For a standalone build, run `rojo build -o BEASTBOUND.rbxlx`. This repository contains the Rojo source and configuration. Studio-only objects, Roblox-hosted assets and player saves are external.

## First expedition

Find a level 1–3 animal near Oakheart. Dismiss your companion, stand within 12 studs, press **B** and repeat the three rounds of calls. The first beast you bond with becomes your active companion. For stronger animals, bring a companion and weaken the target to 30% health or less.

| Control | Action |
| --- | --- |
| I / J / K | Journal, field guide, power tree |
| M | Map and unlocked waystones |
| Q near a ranger | Talk, ask for a tip, request a release or challenge a ranger with a partner |
| T | Summon or dismiss |
| Click a wild beast, then E | Select and attack |
| F / G / X | Follow, defend, retreat |
| B | Start or cancel bonding |
| 1–4 | Use a power, or use 1–3 to echo calls during bonding |

## Development notes

- [Field systems and testing](DEVELOPMENT.md) covers the v0.407 and v0.406 changes, code layout and remaining checks.
- [Bestiary](src/shared/Bestiary.luau) defines all 60 species. [Atlas](src/shared/Atlas.luau) defines regional boundaries, waystones and sound references.
