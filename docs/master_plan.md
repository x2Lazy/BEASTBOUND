# BEASTBOUND • implementation order
Each milestone starts after the previous contract is stable. Timing below is a proposed work sequence, not a release promise. Branch from the last tested dependency and merge via review. Roll back to e3b75b7 using Git history if a profile lock, collision or frame-time gate fails.

1. [Tracking issue](https://github.com/x2Lazy/BEASTBOUND/issues/2) Measure PC and mobile profiles. Publish baseline, uncertainty and gameplay priorities.
2. [Tracking issue](https://github.com/x2Lazy/BEASTBOUND/issues/3) Validate save migration, research milestones and calming rations with duplicate, stale and concurrent events.
3. [Tracking issue](https://github.com/x2Lazy/BEASTBOUND/issues/4) Complete Blender kit, inspect triangle reports and verify every mandatory route and optional cave.
4. [Tracking issue](https://github.com/x2Lazy/BEASTBOUND/issues/5) Pool effects. Stress test with light graphics and verify warnings remain visible.
5. [Tracking issue](https://github.com/x2Lazy/BEASTBOUND/issues/6) Review Figma source and prove keyboard, touch and controller reachability.
6. [Tracking issue](https://github.com/x2Lazy/BEASTBOUND/issues/7) Confirm generated audio rights, moderation, bus gain and voice cap.
7. [Tracking issue](https://github.com/x2Lazy/BEASTBOUND/issues/8) Compare production-style foreground profiles, simulate reconnect and two players and collect independent review.

## Release gates
60 FPS target means 16.67 ms per frame on PC. Aim for 33.33 ms on physical low-end mobile. Measure median and p95 after warmup. Client effect CPU allowance 1 ms P95, UI 1 ms, server simulation 5 ms per step, at most one 6048-triangle additional landmark resident. Reject unbounded emitter growth and recurring inventory snapshots. Profile network traffic, growth after repeated openings and camera clearance. Studio background runs are diagnostic only. Never tag builds with unresolved data-loss, control, asset licensing, performance or content gaps.
