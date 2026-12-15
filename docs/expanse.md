# The Expanse · v0.412 review build

From Oakheart, follow the east or west road to the long north–south trails at x ±850. Step within 18 studs of a beacon. Open J and select the habitat name above its ten species to view the route in M. Pin site targets the beacon. Goal pins the lake center. Travel unlocks after discovery. Approach the pier for swimmers and look above the path for dragons.

## Design and compatibility

The playable rectangle is 3,200 × 4,000 studs, five times the former 1,600 × 1,600 footprint. Mountains and water count toward that area. Twelve lake districts surround the original routes. Seven existing waystones and species 1–60 retain their IDs. Each new area adds four water species, three flyers and three shore species. The roster limit is 200. Research grants additional rewards at 90, 120, 150 and 180. Back up a development profile before testing migration. No production data changes are required.

- [Editable terrain](../blender/Wilds.blend) and [blockout](../blender/WildsGrey.blend) use an eight-stud grid. The final shoreline adds coves after the blockout. Run Blender in background mode with tools/terrain.py followed by -- final, then run tools/tri_check.py against the saved scene. The runtime samples the exported relief into Roblox Terrain. Piers, waystones and local vegetation are placed in Studio code.
- [Creature scene](../art/Frontier.blend) contains 120 assemblies. Run Blender in background mode with art/expedition.py followed by -- frontier to rebuild them and FrontierParts. Omit the argument to rebuild the original 60. The models share anatomy templates and action curves. Water bodies have articulated spines. Serpents have 16–18 segments. Hand polish, individual combat timing and clip review remain.
- Server slots 130–249 activate within 294 studs of a lake center. An unoccupied lake clears after all players leave a 385-stud radius and engagements end. Swimmers stay within a 120-stud radius. Flyers circle and descend on engagement. Summoned pets still use the common ground follower. Test water pursuit, transitions from water to shore, and several occupied lakes before release.
- [Figma plugin source](../design/FieldNotes.js) adds a lake guide frame. Run the local development plugin in a blank design page using design/manifest.json. The live Figma document has not been updated. Original runtime artwork remains in place.
- The audio plan contains 1,240 cues and 2,985 planned variations. No new recordings were generated. Continue using existing playback until approved replacements are available.

## Review checklist

Studio tested all 180 preview rigs, 12 lake centers, 12 beacon approaches, the original 907 route samples, ten live slots at each lake, departing a lake, fast travel and guide-to-atlas selection. Total research payout was 2,455 crowns and a repeat refresh paid zero. Test sessions used temporary data. The final build restored normal loading. See [performance](performance.md) for limitations.

Allow roughly 9–16 person-weeks for production review and completion, assuming one experienced generalist and available service quotas. Budget 2–3 for habitat landmarks and paths, 3–6 for individual rig and movement work, 2–3 for Figma and audio, and 2–4 for combat, migration, multiplayer and device testing. These estimates overlap the earlier phase gates. Keep the release untagged until reviewers verify them.
