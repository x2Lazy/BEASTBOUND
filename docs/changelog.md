# v0.412 · Field Notes preview
Status is internal review. Do not publish, migrate live data or tag this build until the gates in [master_plan](master_plan.md) pass. Original release e3b75b7 is the rollback point. The game uses the existing Beastbound_v2 store and a new research subrecord. Never restore a test profile into the live store.

## Change inventory
1. Setup PR #1 updated .gitignore and added docs/audit_v_current.md. The local AGENTS.md points to the vault. Its absolute path stays outside the public remote. Existing Roblox, ForgeGUI and other MCPs were preserved. Superpowers is installed as a marketplace plugin. SFXMint, Context7 and GitHub have MCP entries, with no secret values committed.
2. Design PR #9 added docs/perf_baseline.md, game_design_v2.md and master_plan.md. Issues #2–8 track acceptance. Performance measurements apply to the preview, not the 0.411 release.
3. Research draft #10 changed src/server/Main.server.luau and src/client/Main.client.luau. New src/server/Research.luau, ProfileUpdate.luau, tests/Research.spec.luau, tests/ProfileUpdate.spec.luau and docs/balance.md. Claims are server-owned. Verify bulk load and contested captures before a live test.
4. Map draft #11 added blender/Blockout.blend and Highlands.blend, tools/terrain.py, spires.py, tri_check.py, src/client/Highlands.client.luau and Observatories.luau plus docs/map_plan.md. Changed src/shared/Kingdom.luau and src/client/Scenery.client.luau. Replaced the relief data, kept gameplay anchors and removed duplicate ridge rendering. Older settlement assets remain. No change to live terrain data outside playtests.
5. Effects draft #12 added src/client/EffectService.luau and docs/vfx_library.md and changed Visuals.client.luau. The module caps local bursts and pools temporary geometry. Built-in particles remain until custom flipbooks pass review.
6. UI draft #13 added src/client/UIController, InterfaceTheme, Home, Credits, Settings, Results and Pause modules. Updated Artwork, Skytrail and Atlas.client. Added design/FieldNotes.js, design/manifest.json and design/figma_exports with Bolt, Crest, Crown, Heart, Ice, Journal, Leaf, Map, Pack and Rush SVGs. Added docs/design_system.md. The prior image bank remains in Git. The title uses a live scene and a rig. Current Figma file is empty due to a tool quota.
7. Audio draft #14 added src/client/AudioManager.luau, tools/audio_plan.py and docs/audio_manifest.json. Audio.client is now the bootstrap. Original approved library IDs continue to play. Five local buses, a maximum of eight simultaneous short cues, a rain player and four loop players. Music fades in 1.8 seconds between regional tracks, Wildlands in combat and Arena during a boss. The same track can be shared until new licensed recordings are available.
8. Integration adds README.md preview notes, docs/performance.md, docs/changelog.md and docs/index.md. No project files moved or purged. Do not include source recordings, API credentials, test injections or personal vault settings in any public commit.

## Manual regression checklist
- Fresh player opens Play. Loaded roster opens Continue. Repeat on phone landscape, portrait, tablet, Xbox profile and actual controller. Exit before a target is selected and confirm Custom camera follows the player.
- Trial with no companion and an eligible beginner. Repeat with an active companion and a target at exactly 30% health. Check cancellation, death, owner leaving, late input and two players targeting the same animal. Verify no duplicate payment on reconnect.
- Simulate a throttled session acquisition and conflicting owner. A nil result must never count as a retryable failure. Use an isolated universe with version history enabled before any real persistence test.
- Test rollover from 59 to 60 distinct species and the 72 creature cap. Check journal, tree, dialogue, shop, duels, regions, gates, caves and effects under both quality settings.
- Check phone heat and memory after 15 minutes. Inspect rendering and script time for boss, travel, crowd, roster and join spikes. Confirm license and approval of every final game asset. Collect independent review using the vault quality rubrics before merge.

## Dependencies
The server gameplay draft is independent of the terrain. The audio draft uses the new controls from UI. Review the five feature PRs separately and compare against the integrated branch. Do not deploy the integration branch until the same file tree has passed review. See [performance](performance.md) for measured values and missing coverage.

## Phase 8 · The Expanse

[Feature and validation notes](expanse.md) cover the fivefold terrain footprint, 120 additional species, 12 lake waystones, proximity loading, field guide, atlas, new research milestones and remaining gates. The original milestone inventory above describes the prior build.

## Phase 9 · Wildways preview

- The Blender terrain generator places twelve lakes with a fixed seed and bakes winding paths into Watershed. The older straight trail instructions in expanse.md are superseded. Use J and select a habitat name to locate its waystone in M. Existing discovery IDs remain stable.
- The wildlife generator now varies crest shapes, markings, tail lengths and wing profiles across 180 species. Models retain shared anatomical families. In flight, birds, insects and dragons use distinct wing rhythms, bank, glide and tuck their feet. Regenerate both the frontier and original libraries when changing the generator.
- The 24 new lake residents work in pairs and react to weather and danger. They share the conversation system with the 15 original rangers. The original rangers still handle adoption and dueling.
- Settings → Creature detail changes between Auto distance and Always high. This client preference lasts for the session. Always high keeps detailed models inside the current visibility range and may cost frame time. Light FX still limits visibility distance.
- Studio tests covered 180 preview assemblies, all 12 lake populations, 39 NPCs, 907 ground samples, wet lake centers and dry waystones. At Starfall a fixed camera showed 3 high detail models in Auto and 10 in Always high. Zenith's wing angle changed by 53 degrees relative to the body. The loading art, controls and field view were inspected on desktop. Physical mobile, multiplayer and independent art review are pending.
- Local vault references included Terrain Deep Dive - Materials Water and Performance, Pathfinding, and Enemy and NPC Animation.

## Tracks · mini update

Scenery now keys groves by their integer grid coordinates. A stationary player keeps 25 patches on full settings or nine in Light FX. The former loader accumulated new copies every 0.6 seconds. Vegetation, visibility ranges and detail budgets are unchanged.

The field guide uses one cached image containing 180 pixel portraits. If editable images are unavailable, the guide uses its existing glyphs. The saved creature seed controls coat tint, markings, wing span and crest height where applicable. Existing species, combat values and saves remain compatible.

Lake wildlife, territorial wanderers and moonlit encounters now choose destinations from a set of terrain-aware candidates. Individuals have their own cruising speed, pauses and heading preferences. Shy animals respond to a fast approach. Social, combat and taming states keep priority.

Studio checks included ten active lake species, three area transitions, 180 field guide slots, 180 preview rigs and repeatable coat variants across all species. Use tests/Tracks.spec.luau on a client with editable images available to regression-test the cache and artwork. Device and multiplayer tests remain open.

## Frame time · review build

Reused terrain buffers, narrowed lake searches without changing terrain samples, cached moving parts by joint and skipped wildlife ranking when every nearby creature qualifies. Batched grass movement and removed orphan tree decorations on stream-out. Hidden map markers skip position updates. Added a full-detail frame probe and terrain comparison test. See [measurements](performance.md) for the remaining 60 FPS gap. No graphics presets changed.

## v0.413 preview · Veil

Open Journal (I) while recalled, select a creature and choose Add ally. The lead and up to four allies rise from separate seals when you press T. Press T again outside combat to recall everyone. Set lead swaps a selected ally with the current lead. The formation lasts for the session. No profile migration is required.

Allies follow and flank the commanded target, pause during duels and bonding, and stop assisting at low health on ordinary wildlife. The lead keeps XP, energy, cooldowns, manual powers and dodge (Z). Added timed attack sweeps, direction-aware dodge and landing, elemental bursts, recovery effects and arrival audio.

Press B near an eligible beast. Watch the calls. Before the first answer in round one or two, choose the displayed chance to attempt an immediate bond. A failed roll ends the encounter. Alternatively, repeat the calls in order. Completing round three guarantees the bond. Difficulty, mistakes and calming rations affect early odds. Fixed the missing player state in the round token generator.

Studio checks used temporary save-free data. Verified five summons, sixth rejection, recall, dodge, a finishing strike, four assistants attacking, seal cleanup, all eight burst presets, early capture and a three-round capture. The server module tests cover both roll boundaries, invalid tokens, timing, slot limits and repeat selections. Final camera layout still needs visual review because the last viewport was 1 × 1. Mobile, multiplayer and independent art review remain open. No live publication.

Vault references include Threat Modeling a Roblox Game and Replicating VFX - Server Validates, Clients Render.

## v0.413 preview · Formation saves

The lead and ordered allies now survive a rejoin. Press T to summon them again. The existing profile stores up to four ally references by species, seed and roster index. Old profiles start with no allies. Invalid, missing, duplicate or lead references are skipped. The normal autosave, departure and session checks remain in place.

Summon placement uses the camera heading, checks nearby walls and spaces the entrance circles apart. The artwork clears the raised plaza in Oakheart. In two Studio sessions using an isolated serialized profile, the same lead and four ally seeds returned in order after a lead swap. Two Wolves were distinct. Five summons and zero leftover effect parts were verified. No live store was used. Review crowding during regrouping and missing terrain near the stalls seen in the last capture before publishing.

Vault references include Cookbook - Data and Saving and Session Locking and Profile Libraries.

## v0.413 preview · Convergence

- Added a grass foundation under central Oakheart and adjusted market props and trees. Formation spacing accounts for creature size. Long serpents turn toward the summoner during their entrance.
- Tap the formation header or press Y for Wedge, Circle, Spread and Assault. The profile remembers this choice. Circle helps protect the player near the lead. Assault responds to incoming attacks and shortens the assist interval.
- The party panel shows each ally's HP and role. Allies can ward or heal the weakest creature, expose an opponent or strike. Different elements hitting the same enemy within 2.4 seconds can trigger one of six links. A link adds 12 resonance and has a 3.5-second cooldown. Exhausted allies sit out until recall.
- Hostile wildlife can target players, leads and allies. Move outside the warning circle for player attacks. Lead reactions use Z, C or V. Use X to retreat with allies. Gentle wildlife retains its passive approach behavior.
- Species use seven shared attack families with individual names, colors, timing and reach. Added elemental summon bursts, rare and evolved halos, trails, fractures, follow-up impacts and audio cues from the existing sound bank.

Studio checks used a temporary in-memory profile. The tests covered 180 move definitions, six elemental pairings, 60 formation slots, invalid targets, all seven cast families, reduced effects and cleanup. Single-player combat demonstrated damage to an unaccompanied player, a lead and allies, Plasma and Storm roots, contextual warnings and formation persistence in the serialized test profile. An existing asset type warning for 203785492 remains. Mobile, multiplayer, long-session performance, full world inspection and individual visual review of every species remain open. No live data or publication.

Vault references include Replicating VFX - Server Validates, Clients Render and Genre Playbook - Zombie and Wave Survival Co-op.

## v0.413 • Moonrise

- Added attack poses timed to server contact, asymmetric dives, dodge compression and recovery, rising summon poses and delayed jaw, wing and tail movement. The 180 species share seven attack families.
- Added counter-rotating summon ribbons, secondary ground waves, an animated mouth origin, a bright beam core with orbiting filaments and a three-stage ultimate. One lighting envelope limits overlapping foreground effects. Reduced effects bypasses the new light jobs.
- Replaced the sunset with an aurora, snowy ridges, lake reflections and layered pines. Moved wide-screen messages above the summon area.
- Measured 5,420 decoded frames from seven private clips. Used selected visual sequences to compare anticipation, beam duration, brightness peaks and residual motion. No footage or reference frames are included.

The timing follows the vault note Markers and Events. Design references include [Riot on effect readability](https://www.riotgames.com/it/artedu/visual-effects), [AnimSchool on overlapping action](https://blog.animschool.edu/2024/04/19/follow-through-and-overlap-animation-tips/) and [Roblox on rendering costs](https://create.roblox.com/docs/performance-optimization/improve).

Studio tests sampled 40,401 active poses, including direction checks for 37 diving species. A single-player session with an in-memory profile exercised a five-member formation, Skyfire, Plasma, and a hostile Fangrush. Seven attack families ran in the isolated effects test. Mobile, multiplayer, sustained frame rate and individual visual inspection of all 180 species remain open.

A charged ultimate fired and consumed the test charge. Reduced summoning used one effect. After settling, the isolated attack folder and Lightwork were empty, and Twilight was disabled.

## First Light • personal powers and the bond reveal

- Open Powers from a journal entry or cycle creatures in the tree. Each creature retains its points, learned IDs and four slots. Recall the formation before editing. Existing builds retain their 60 choices. A further 24 nodes use the species, trait, elements and seed to select combinations of effects and bonuses. Each costs one point.
- Allies rotate learned equipped skills on their assist timer. They use simplified healing, protection, status and damage effects. Only the lead casts the full versions.
- A successful bond gives the same species and preserves the original rarity and mutation as a minimum. The server rolls one extra time. The higher rarity wins. Either mutation roll can grant a mutant. The reveal is cosmetic and skipping it never changes the result. Existing owned creatures are unchanged.
- Standard final odds are Common 25%, Uncommon 35.84%, Rare 23.8%, Epic 11.4%, Legendary 3.5604%, Mythic 0.3996%. Mutation is independent at 4.9375%. Moonlit encounters guarantee mutation and at least Rare. Capture success still depends on the trust trial.
- Studio checked all 15,120 node definitions and 1,000 ticket boundaries. A temporary profile exercised skill prerequisites, invalid requests, separate wolves, slot assignment and serialization. The test invoked successful bonding directly and verified a new Uncommon Wolf and the edited build in the serialized profile. Live rejoin, full trial, multiplayer, mobile and ally combat balancing remain unverified. See the vault note Pet Hatching and Following End to End.

## Twin Hunts · internal review after First Light

- All 180 wild species use the existing bonding game and rarity reveal. Weaken the two named hunts, six guardians and Ancient Titan to 20 percent for a six-second opportunity. Approach and use B. Defeat and capture are separate outcomes.
- Fenroth patrols Timberwood and Azuron uses blue breath in Stonepeak. Rewards appear in a passive feed. Train a recalled creature from the journal. Player practice duels require both players to opt in.
- Species combine 15 gestures and 12 cadences with combat traits. The lead and allies use these combinations. Wild attackers use a smaller response set. Check the bank, breach and ground entrances before combat. Recall removes gameplay participation before the visual fade finishes.
- Reworked the constellation and equipped powers, updated shared menu and HUD treatments, introduced the lead gate and 19 cast patterns. Adjusted habitat placement and sound cues. References for implementation include the vault notes Pet Hatching and Following End to End and Combat Systems Architecture.
- Studio checks used isolated profiles. TwinHunts.spec covers 8,100 pose samples, hits interrupted by bonding, rarity probabilities and training. Manual and fixture checks included three boss bonds, portal cleanup and the skill effects. Earlier terrain probe sampled 750 trees and pillars. The playtest logged an asset type mismatch for 203785492, which is absent from the source tree.
- Still pending independent art review, real two-client sessions, a full sound mix review, mobile layout and frame pacing checks. No live publication or store migration.
