# BEASTBOUND development notes

## v0.406 · Living wildlife

The world starts with eight Oakheart encounters, 60 regional encounters and ten additional animals near ranger routes. Each region outside Oakheart has ten species. A creature can move between wild and ranger ownership while keeping its individual appearance. Rangers and their partnerships live for the current server session.

- Gentle animals ignore proximity. Wary animals back away. Guardians defend a 10-stud space. Hunters notice companions and rangers within 23 studs. Levels 1–3 stay gentle on approach, including bears. An attacked beast can retaliate.
- Ten rangers scout, chat, greet players, offer food, travel with partners, flee, alert neighbors and release animals. They seek healthy, unclaimed gentle or wary animals. They can give field tips even without a partner.
- Practice duels use temporary health and turn-based actions. Strike beats Feint, Feint beats Guard, and Guard beats Strike. Walking away, leaving or timing out ends the match.
- Each creature's seed determines rarity, size, shade, pattern and a possible mutation. The six rarity probabilities from Common to Mythic are 50%, 28%, 14%, 6%, 1.8% and 0.2%. The roster holds 72 individuals.
- In the guide, a dismissed active partner at level 15 can permanently choose Dawn for health or Dusk for attack. The bonus grows at levels 35 and 60. The 60 species share three combat styles and modular body parts.

## Source layout

| Location | Responsibilities |
| --- | --- |
| src/server/Main.server.luau | Player sessions, Beastbound_v2 persistence, bonding, combat, spawning, movement and weather |
| src/server/Rangers.luau | Ranger characters, pursuit, conversations, transfers and sparring |
| src/server/World.luau and Landscape.luau | Buildings, terrain, vegetation and exploration objects |
| src/shared | Atlas, species, combat definitions, audio references and the shared procedural rig |
| src/client | HUD, journal, guide, draggable power tree, map, animation, effects and sound |

## Earlier milestones

The local history begins at the v0.401 Rojo baseline. The v0.402 work added creature selection, animated previews, combat meters, cooldowns and skill navigation. Subsequent changes added elemental effects, combat AI, trust trials and audio. The v0.405 world includes regional travel, weather, caves, treasure and the draggable skill tree.

## Regression checklist

1. Start in an isolated test place. Check for 60 distinct species and ten rangers including those traveling with pets. Watch a full offer, patrol and release cycle. Confirm that a wild index belongs to only one creature at a time.
2. Bring a summoned partner near a level 1 bear. Check for no damage without provocation. Compare a territorial animal and a hunter. Follow a fleeing ranger until the pursuit ends.
3. Bond, summon and dismiss. Switch between I, J and K and keep the guide open across several server updates. Check the preview, all six pages and both evolution choices on separate test characters.
4. Ask for a tip, spar and leave early. Finish a second match. Verify real health, energy and ownership. Request a release and check that the same animal becomes selectable again.
5. With two clients, contest a bond and a duel. Rejoin an isolated saved session to verify progression. Profile mobile frame rate and network usage with a full roster before release.
6. Check the Studio output for audio asset permission or type errors. An earlier playtest logged a type mismatch for asset 203785492.
