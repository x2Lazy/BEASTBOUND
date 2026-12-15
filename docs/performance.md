# v0.412 · performance and acceptance
Same 3.5 second delay and four-second title sample as [baseline](perf_baseline.md). The preview includes a different intro camera, research integration, new mixer and effect pools. These observations are for comparison, not isolation of any one change.

## Before
|Profile|Viewport|Frames|FPS|Median ms|P95 ms|Max ms|Studio MB|Instances|Parts|Meshes|Emitters|RX Kbps|TX Kbps|Heartbeat ms|
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|default|1318, 803|109|27.14|17.05|71.85|573.43|5767.16|88897.00|15827.00|414.00|38.00|27.16|11.10|0.66|
|samsung_galaxy_a06|359, 718|131|32.57|16.83|71.17|527.51|5632.94|88770.00|15776.00|411.00|38.00|21.79|9.35|1.32|

## After
|Profile|Viewport|Frames|FPS|Median ms|P95 ms|Max ms|Studio MB|Instances|Parts|Meshes|Emitters|RX Kbps|TX Kbps|Heartbeat ms|
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|default|1318, 803|240|59.99|16.66|17.70|33.39|5887.98|87359.00|16065.00|350.00|41.00|24.43|11.50|0.32|
|samsung_galaxy_a06|359, 718|241|60.01|16.66|18.31|21.27|5695.05|87296.00|15961.00|355.00|41.00|31.73|13.59|0.31|

Median intervals were already close to a 60 Hz refresh. Earlier samples contained single-frame stalls over half a second. The later desktop P95 of 17.70 ms still exceeds the 16.67 ms target. The simulated phone P95 of 18.31 ms was measured on the development Mac. Part count and memory increased on both profiles while visible mesh instances decreased. The later mobile network reading increased. One sample per run cannot separate cache warming, initial asset load, window focus, camera position, random spawns and code changes. Compare sustained loaded scenes and separate camera benchmarks before attributing a speedup. This is not evidence of 60 FPS on a real low-end phone.

## Verification matrix
- Both module suites passed in Studio Edit against source. They cover milestone replay and roster migration, ration limits, invalid and late calls, retries and lock refusal. No live profile was modified in the isolated tests.
- UI smoke checks include desktop entry and settings, iPhone 13 portrait title bounds, Xbox simulated focus, keyboard activation and recovery of the Custom camera. The focus warning is intermittent. A pre-existing asset type mismatch for 203785492 remains in console. That ID was absent from the repository audit.
- Seven visits returned matching landmark profiles. Both terrain passes reported 907 ground hits with zero misses and no exposed-water samples. Probes do not prove navigability of every segment.
- Overlapping requests admitted eight bursts full, three reduced and eight after recovery. A follow-up saw two folders in the test environment, one with three slots and one with eight. Both had zero active lights at cooldown. The direct test required the module from a separate execution context. Recheck pool cardinality in a standalone client.
- Five bus tests reached 0.40 on both their SoundGroup and AudioFader. No new private masters or Roblox asset IDs exist.
- Outstanding requirements include the same-method combat trace, Script Profiler, real low-end Android, memory soak, multiplayer, all characters and abilities, cloud saves, migration failure simulation with actual DataStores, device accessibility and independent quality review.

## Separate MicroProfiler capture
The scheduled runs found the live MicroProfiler inactive. An additional desktop trial explicitly activated it after Continue. The summon input and overlapping bursts were exercised and live frame data read via LibMP. Nine frames were available. CPU interval median 15.346 ms, P95 and maximum 33.666 ms. The small sample is diagnostic only. Capture was stopped, camera verified Custom, play stopped, simulator reset and the test profile removed. Rojo rebuilt successfully. All 55 source hashes matched Studio Edit and none contained the temporary profile flag.

## Expanse field sample

A four-second Studio sample at Starfall, 1511 × 803, recorded 192 frames, 47.83 FPS, 19.10 ms median frame, 33.07 ms p95 and 91.18 ms maximum. There were 10,289 parts and 422 meshes in the client view of the workspace. The lake scenery folder contained 146 local items. Window focus was unverified. This sample does not certify 60 FPS or isolate the effect of the larger terrain. Repeat with foreground focus, production data, two clients and physical mobile hardware. Studio reported an asset-type mismatch for ID 203785492. No direct reference to that ID was found in project scripts.

## Tracks · Starfall mini update

At 1318 × 803 in Studio, Always high enabled, the original client exceeded 1,000 trail grove folders while idle. Removing only duplicate instances in the test brought the next six-second sample to 45.8 FPS. After the cache fix the count held at 25 on full graphics at Oakheart, Rimeglass and Starfall. A stationary camera test kept 884 local scenery descendants before and after the measurement.

Short Starfall samples ranged from 28.8–33.1 FPS before and 35.9–48.9 after. Studio reset the scripted camera between some measurements and wildlife moved. These observations do not establish a controlled speedup or 60 FPS on player devices. Only the final seven-second camera hold explicitly verified an unchanged camera transform. No graphics reductions were applied.

## Frame time · full detail preview

The 60 FPS goal remains open. A 60 Hz frame has 16.67 ms. Short matched Studio samples on an M2 MacBook Air with 8 GB RAM, clear weather, Always high, normal effects and Automatic graphics used a 1704 × 803 viewport and 3408 × 1606 framebuffer. Studio ran client and server together. Camera warmup was 1.4 seconds, then six seconds of play or four seconds of sky.

| View | FPS before → after | Median ms before → after | p95 ms before → after | After GPU median ms |
| --- | --- | --- | --- | --- |
| Oakheart | 43.0 → 44.0 | 22.5 → 21.5 | 33.5 → 32.6 | 22.2 |
| Starfall | 39.8 → 40.2 | 25.5 → 25.4 | 37.7 → 37.7 | 28.7 |
| Sky | 58.7 → 58.0 | 16.7 → 16.8 | 24.5 → 24.6 | 11.9 |

These differences are too small to establish a sustained improvement. Excluded an intermediate run with a narrower viewport and 32 FPS sky. Wildlife, automatic graphics and system load vary. GPU waiting was visible in Studio and both gameplay views exceed the frame budget on the GPU alone. The Mac had roughly 8 GB of system swap in use. No attribution of that total to the game is possible here.

Use tests/FrameProbe.luau in a client playtest near each view. Focus the window first. The probe rejects focus loss during sampling, view changes and reduced effects. Run three 30-second samples per scene, then a traversal and combat pass. Compare the same framebuffer, graphics level, light, weather and camera in standalone Roblox before making a release claim. Investigate terrain, grass and shadow pass costs separately. Keep visible detail intact.

The Atlas comparison covered all 800,000 tile centers. Each returned identical height, water distance and path status. A terrain check across twelve lakes found twelve water hits and twelve land hits. The tile builder reuses 400 column records in place of allocating 800,000. Studio still logged an asset type warning for 203785492 during startup.

Reference notes include MicroProfiler Guide, Performance Fundamentals and Developer Console and Stats.
