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

## Azuron • blue fire breath

Tags #beastbound #vfx #combat

The mouth is the source and the warning circle is the destination. The server stores the aim when the cast begins. Move the source with the jaw during anticipation and emission. Keep the destination fixed so a player can actually escape.

1. **Anticipation.** Use the current windup and gather blue light at the jaw. Keep the body darker than the mouth. The pose compresses before contact. See [[Markers and Events]].
2. **Release.** In `Resonance.cast`, check the attack timestamp once per release. The leading edge starts 65 ms before contact. `Radiance.blueFire` reaches full length after about 53 ms. Six swirling jets expand around a brighter cyan-white core. Fade toward cobalt at the wide end to preserve a visible silhouette.
3. **Follow-through.** The cone lasts 0.85 s. Vary jet lengths and widths out of phase, keeping a stable center. Widen the spread near the target. The mouth follows the animated socket until a new cast begins or the socket jumps more than seven studs. A shock ring, 20 sparks and a fading pool of blue light finish the motion.
4. **Sound.** Layer a short fire burst at 0.81 playback speed and a lower rushing sound 140 ms later. Limit distant sounds. Avoid retriggering each frame.
5. **Performance.** Use the shared Lightwork scheduler and distance checks. Reduced FX uses a single short strand. Never remove the server warning, apply gameplay damage on the client, or allow cosmetics to change hit detection. See [[Combat Systems Architecture]] and [[VFX Performance Budgets and Culling]].

### Reusable animation rules

- Keep feet and the bite aligned with the target at impact. Compress, reverse, strike, then let the neck, wings and tail settle at slightly different times.
- Build species variation from a gesture, rhythm and anatomical scale. Check actual sampled transforms as well as names. A new color alone does not change a movement.
- Match arrival to habitat. Sky creatures bank around the seal, aquatic creatures breach and circle, land creatures rise and plant their feet. Match the server ready time to the end of the entrance.
- During recall, remove the creature from the combat roster immediately. Keep the visual model just long enough to fold into the seal. Cleanup must also handle camera cuts, respawn and loss of the target.

### Review in Studio

Watch one single-target cast from the side and one crowded encounter from behind the player. Step outside the circle during the windup. Inspect the jaw, the edge of the plume, the end of the light fade and any leftover instances. Repeat with Reduced FX and check the same hit time.

### Astral gate and cast studies

The purple still has a dark pupil behind white geometric edges, a separate ground plane and four secondary seals. Let these shapes rotate at different rates. Anchor the gate behind the emerging lead and keep the floor aligned to the world. Cache the images across casts. Preserve a geometry fallback when the image budget is exhausted. Reduced FX suppresses the large screen-facing gate.

- Purple Claw and Astral Shot use anticipation followed by staggered cuts or a contraction before the beam. Keep the cast warning visible and release the bright edge close to contact.
- The green lance and prismatic crown separate vertical lift from falling particles. Keep the space above the target clear during windup.
- The solar wings, two cosmic eyes and infinity study use one dominant silhouette with slower counter-motion. The paired loops informed hybrid casts. The constellation recording informed the circular power nodes and quiet background.
- The two uploads ending in 6832646 were identical. The narrated export demonstrates a reference and import workflow. No external project, model or plugin from it is required.

Studio review used a daylight summon, a separate close camera and the full set of 19 pattern calls. The first pass lost small seal edges in daylight. Enlarging the orbitals and raising core contrast helped. A billboard can still intersect nearby scenery. Check dusk, five summons, small screens and real combat before release.
