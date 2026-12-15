# BEASTBOUND

A creature-taming adventure built in Roblox Studio. Explore Oakheart and 18 surrounding habitats, bond with wild beasts, develop their powers and challenge traveling rangers.

## v0.412 · The Expanse preview

[Explore the 12 lakes](docs/expanse.md) · [Blender world](blender/Wilds.blend) · [120 new creatures](art/Frontier.blend)

Open the [development notebook](docs/index.md) for integration status. This branch tracks the preview alongside the feature PRs. Press **J** to see research progress, **P** for settings and **M** to plan travel. Discover new species to earn crowns and calming rations. These are automatic on difficult trials when enabled. The multiplayer world keeps running while menus are open.

## v0.411 · Oakheart Valley

Follow the red roofs and bunting through Oakheart toward Blueveil Falls. Look for spotted mushrooms under the trees, striped balloons above the peaks and ochre spires beyond the river.

Press **M** to see the terrain map and choose a camp. Open **J** to see creature temperaments and track bonds across the six habitats. The journal, pack, powers, conversations and combat HUD share the new teal and gold interface.

[Title art](art/Valley.png) · [Icon sheet](art/Icons.png) · [Figma layouts](https://www.figma.com/design/w0ZE15aWqgNv0OLzP9Wgg3?node-id=5-16)

## v0.410 · The Living Kingdom

Press **Play** on the new welcome screen. Open **I** and drag your companion to rotate the preview. Use the wheel or the on-screen controls to zoom. Open **Pack** to equip a cosmetic charm on the active companion. The Trail Bell is free. Sun Crest and Star Prism unlock at three and seven passport stamps.

At each camp, look west of the tents for a new building. Rest at an inn or stable, shop at Moon Shop or check the guild notice. Six guardians patrol the outer regions. Explore the three caves and hold **R** at a glowing seal to enter the temple beneath it. The return seal is behind you. Finish combat before leaving.

[Blender models and animation timeline](art/Wildlife.blend) · [Figma menu and pack layouts](https://www.figma.com/design/w0ZE15aWqgNv0OLzP9Wgg3?node-id=4-5) · [Layout source](art/skytrail.figma.js)

## v0.409 · The Seven Seals

![Six of the sixty close-up models](art/Fieldplate.png)

The new [wildlife library](art/Wildlife.blend) provides detailed models for all 60 species. Open **J** for the field guide, **I** for the journal or **K** for the power tree. Nearby creatures use the stepped Blender designs. Distant creatures retain the lighter silhouettes.

### Ranger passport and Oakheart Exchange

* Press **M**, choose a region and select **Gate**. Hold **R** under the arch near its camp to collect the regional seal. Each of the first six stamps awards 25 crowns. The seventh awards 100.
* A victory earns 5 crowns, or 30 for a boss. Bonding earns 10 and completing a ranger assignment earns 20.
* Hold **R** at either striped stall on the north road in Oakheart. A 60-crown manual grants your active companion one skill point. A 12-crown feast restores a summoned companion outside combat. The stall skips the charge when both health and energy are full.

[Editable terrain and architecture](art/Kingdom.blend) · [Blender terrain overview](art/Kingdom.png) · [Build notes](DEVELOPMENT.md)

## v0.408 · Combat and exploration

Build resonance by dealing damage, guarding and countering. Match Fire against Nature, Nature against Lightning, Lightning against Ice or Ice against Fire for a 25% bonus. Reversing a matchup reduces damage by 20%. Press **M** to see topographic contours, discover landmarks and switch **Effects** between Full and Light. Light mode reduces particles, distant actors, animation detail and shadows for this client session.

| Key | Companion action |
| --- | --- |
| Z | Dodge sideways during an incoming strike |
| C | Guard for 1.85 seconds |
| V | Counter just before impact |
| U | Spend 100 resonance on an elemental ultimate against your current target |

See the [editable Blender assemblies](art/BEASTBOUND-forms.blend), [export script](art/build_creatures.py) and [Figma design](https://www.figma.com/design/w0ZE15aWqgNv0OLzP9Wgg3?node-id=2-2). Figma access follows the file's own sharing settings.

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

- [Field systems and testing](DEVELOPMENT.md) covers the v0.408 update and earlier changes, code layout and remaining checks.
- [Bestiary](src/shared/Bestiary.luau) defines all 180 species. [Atlas](src/shared/Atlas.luau) defines regional boundaries, waystones and sound references.
