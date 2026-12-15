# BEASTBOUND development notes

## v0.411 · Oakheart Valley

Enable Mesh and Image APIs for the full scenery and artwork. From the repository root on macOS, run `swift art/pack.swift` to repack the ForgeGUI images as RGB565 data. Keep the original credits visible. Artwork shares the textures between panels. Cartography samples Atlas for the terrain shared by both map views. The vector map remains available if image creation fails.

Facets builds seven mesh templates. Scenery shares them among trees, ridges, gardens and balloons, and shortens the garden drawing distance under reduced effects. These meshes are client decorations. Collision and travel remain server controlled.

For a smoke test, enter through Play, inspect the journal, powers and field guide, then check the relief map, pack and both effects settings. Visit Blueveil north of the village and the drylands east of the river. Test narrow screens and low-memory devices separately before publishing.

## v0.410 · The Living Kingdom

The Blender generator now uses 60 sets of proportions in catalog order. Keep the traits table aligned with Bestiary. Wildlife.blend contains a 24 fps timeline with 15 named markers. Run the wildlife command below to rebuild the project, Voxels, Motion and the field plate. The clips are generated from shared key poses and sampled in Blender. Choreography interpolates five channels at runtime and Visuals layers procedural turns, blinking, ear movement, body reactions and foot placement. The game uses local part assemblies and does not require a cloud animation upload.

KingdomLife builds the new structures in Roblox. Slots 121–126 belong to guardians and 127–129 to hidden temple residents. Guild tracks rivalries and trades within the current server. Player contacts, reputation and the optional cosmetic charm use the existing player payload. The server validates seal counts when equipping. The Pack uses ForgeGUI artwork with viewport models from Charms as a fallback. The Figma source contains layout studies. Live artwork, text sizing and transitions are implemented in Skytrail. Run `swift art/encode.swift` on macOS to repack the first three icons of the original ForgeGUI sheet. The client keys out its gray background using static gradient rows.

In an isolated Studio playtest, verify the welcome buttons, rotating journal, charm removal and locked charms. Check all 60 rigs and every curve sample. Visit the three temple entrances with an active companion and walk back through the return seals. Check that the player and companion arrive together. Repeat after combat. Observe the ranger schedule through a day change and verify save persistence in a separate test universe before publishing.

## v0.409 · The Seven Seals

### Build the artwork

Use Blender 5.3 from the repository root. Back up any manual changes first. The generators replace the Blender files and Luau exports. Changes made only to a saved scene do not propagate back to the generators.

```sh
blender --background --factory-startup --python-exit-code 1 --python art/expedition.py --python art/plate.py
blender --background --factory-startup --python-exit-code 1 --python art/kingdom.py --python art/atlas_plate.py
```

The catalog in Bestiary drives Wildlife.blend and Voxels. Each creature has separate meshes per motion group. Carving reconstructs cuboids without the render bevels. PreviewRig keeps the original server models and hitboxes. Visuals ranks candidates every 140 ms and admits one new assembly per frame. Full allows six within 48 studs, Light allows two within 24. Existing assemblies have nine studs of distance tolerance.

Kingdom.blend holds a 201 × 201 elevation mesh at eight-stud spacing. Kingdom exports quantized heights, seven archives and architectural details. Atlas interpolates the mesh for Landscape and the contour layer. Water, the contextual village blocks and canopy studies in the render illustrate the layout. Roblox builds its own water, foliage, buildings and bridges. Keep coordinates in Atlas aligned with the Blender generator when moving waterways or trails.

### Save and playtest

Market adds crowns and a table of seal flags keyed by region number to the existing player payload. Older profiles default to zero crowns and no seals. Purchases and rewards run on the server. Check each stamp once, revisit a gate, test purchases outside the market and verify that a fully rested companion costs nothing. Use an isolated test profile when testing rewards. Confirm persistence separately in an unpublished test universe before release.

## v0.408 · Expedition and combat

### Art workflow

The Blender project contains 14 body assemblies. Each numbered species uses one assembly with additional species details, coloration and procedural animation from PreviewRig and Visuals. The game reads the exported dimensions in FormProfiles. No cloud mesh IDs or uploaded animation clips are required. Blender is optional for playing.

From the project root, run `blender --background --factory-startup --python-exit-code 1 --python art/build_creatures.py` to regenerate the Blender project and Luau profiles. On macOS you can use `/Applications/Blender.app/Contents/MacOS/Blender` as the executable. Back up hand edits first. The script rebuilds the scene from its tables and overwrites both files. The exporter reads position, dimensions and pitch from the tagged parts. Arbitrary sculpted geometry requires a separate mesh import workflow.

### Runtime

- Reactions are server-timed and respect player state, cooldowns and energy. Dodge, Guard and Counter use 12, 15 and 10 energy respectively. Ultimate checks range and sight at cast and impact. The Titan gains Twin Quake at 65% health and Tempest at 30%. Friendly practice duels retain their own rules.
- The guide, journal and live animals share body profiles. Gait, airborne motion, guard, roll and cast poses run on the client. Wild plates prioritize the target and avoid overlapping each other.
- The atlas derives its contour lines from the terrain height function. Seven scenery landmarks also appear on the local map. A client-side effects option reduces rendering work. Player collection data is omitted from periodic resource updates.
- Foreground Studio camp samples varied around 40–51 FPS with lower samples in the 30s. Background samples were often about 15 FPS even when looking away from the world. These are short observations on one Mac. There is no verified sustained 60 FPS result.

### Checks and remaining work

Studio constructed previews for all 60 species. A save-free fight exercised both phase transitions, timed counters and the ultimate. The terrain map and Light switch were checked in Play mode. Recheck performance on mobile, crowded servers and longer sessions. Test persistence separately before publication. An existing Studio asset warning mentions 203785492, which is absent from the game scripts.

## v0.407 · Ecosystem and guild

- **Population.** The 60-species roster now starts with 117 individuals including 35 camp animals and 15 animals along ranger routes. Each family has two adults and a juvenile, with a two-member pack nearby. Level 1–3 animals remain peaceful on approach. Player combat and bonding take priority over background hunts. Predator catches are nonlethal and grant no player experience.
- **Needs.** Animals forage, drink, sleep, patrol, pursue prey and guard young. Rain slows thirst and sends some animals to shelter. Mist shortens hunting range. At dusk each of three camps rolls independently for a Moonlit Owl, Mothwing or Raven. Unclaimed visitors leave at dawn.
- **Rangers.** Fifteen rangers have individual routines, partners, friends and personalities. They barter berries and herbs, train teams of up to two, and hold best-of-three practice matches. Team training increases difficulty in friendly duels. These simulations restart on a new server.
- **Player history.** The existing player payload stores reputation and one active quest under guild, plus contact-specific trust, visits, completed tasks, cooldowns and the last finished duel outcome. Older saves initialize these fields on first contact. Supply and observation assignments award points to the active companion. Allies earn an extra point.
- **World.** FieldSites builds seven camps with supplies, water, forage, bedrolls, hearths and trail markers. Atlas shares coordinates with the map, minimap and server. Ranger map pins capture a position. A completed quest tracks its ranger live.
- **Runtime.** Ecology updates decisions twice per second. Distant wild animals route less frequently. Visuals batches part transforms and uses rigid poses at distance.

### Studio checks

With temporary data, tested a supply assignment from acceptance to collection, the trust upgrade, a player duel and its remembered result. Observed ranger exchanges and matches, hunting and flight, rain shelter, sleeping and two Moonlit variants. After testing, removed the temporary profile and compared the final scripts with Studio.

A short camp sample measured about 15 client FPS in Studio after batching. Profile a foreground client, mobile hardware and a populated server before release. Verify cross-session persistence in a separate test experience. The existing asset type warning for 203785492 remains.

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
| src/server/Rangers.luau and Guild.luau | Ranger characters, routines, assignments, relationships, trades and duels |
| src/server/Ecology.luau and FieldSites.luau | Needs, family and predator behavior, night encounters and camps |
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
