# Field Notes preview baseline
One Studio client, temporary level 15 Sabertooth, no data writes. Wait 3.5 seconds after play starts. Leave title open at spawn. Count workspace descendants once. Accumulate RenderStepped intervals until 4000 ms have elapsed. Use elapsed time for FPS and nearest rank for median and P95. Read client Stats once at end. Counts include invisible parts. Reuse this trace for regression screening only. This is the v0.412 preview after terrain and menu work, before expedition and effects integration.

|Profile|Viewport|Frames|FPS|Median ms|P95 ms|Max ms|Studio MB|Instances|Parts|Meshes|Emitters|RX Kbps|TX Kbps|Heartbeat ms|
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|default|1318, 803|109|27.14|17.05|71.85|573.43|5767.16|88897.00|15827.00|414.00|38.00|27.16|11.10|0.66|
|samsung_galaxy_a06|359, 718|131|32.57|16.83|71.17|527.51|5632.94|88770.00|15776.00|411.00|38.00|21.79|9.35|1.32|

Studio's background cap and streaming during startup confound these results. The mobile profile changes simulation and viewport on the same Mac. Memory includes Studio overhead. No physical phone, script profiler capture, MicroProfiler trace or sustained combat run yet. Do not infer causality from a single run. Retest foreground with five runs per scenario, then a 15-minute physical device soak. Capture idle at village, large battle with low effects, and 60-entry roster. Compare CPU vs GPU time, LuaHeap and traffic at fixed player counts. Follow the vault's Performance Fundamentals, Developer Console and Stats, and Mobile and Low-End Optimization guidance.
