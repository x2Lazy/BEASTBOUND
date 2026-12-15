# Field Notes · burst profiles
Local renderer in src/client/EffectService.luau, invoked from Visuals.client. These bursts layer over the existing elemental core and streaks. Each slot owns an invisible nonqueryable anchor, Attachment, PointLight and disabled ParticleEmitter. Emit once at the authoritative event. At most 8 bursts × 22 = 176 burst particles. Light FX uses 3 slots and ceil(0.3 × count), at most 21 after existing bursts drain. Weather and legacy geometry are separate. The global scene is not covered by this count.

|Trigger|Tint|Full count|Max speed studs/s|Y acceleration|
|---|---|---:|---:|---:|
|Fire|FF9845|16|17|26|
|Ice|94E6FF|13|19|−20|
|Lightning|FFE280|18|26|−8|
|Nature|9CEC79|12|9|8|
|Successful bond|FFE28F|22|13|15|
|Broken bond|FF897D|10|11|−16|
|Correct step|BBFFDB|6|6|6|
|Other impact|FFF2DC|8|14|−20|

Particles travel at 55–100% of profile speed. Drag 2, spread 95° both axes, lifetime 180–420 ms, opacity 94% to zero, size 0.28 → 0.46 at 25% → 0. Lights use range 9, brightness 1.25 → 0 in 160 ms, disabled within 6 studs or under reduced motion or reduced effects. Slots are unavailable for 480 ms. Reject bursts behind camera or beyond 145 studs (60 reduced). Existing impact tween parts recycle up to 128 idle slots. Damage labels last 860 ms with up to 24 retained. Profile FieldNotes.Burst in MicroProfiler.

Outstanding work includes original flipbooks in place of the engine sparkle texture, independently profiled boss and status variations, move-specific trails, full pool migration and scene-wide budgeting. Gameplay warnings must remain visible at all levels. See VFX Performance Budgets and Culling in the vault.
