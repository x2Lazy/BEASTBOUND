# Companion research and combat balance
## Progression
Distinct catalog names are stored in research.seen. Existing rosters are scanned once on setup. An ID such as species_3 in research.claimed permanently prevents a second payment. Existing players earn catch-up rewards for the species they hold. Schema version 1 adds only research. Saves remain on Beastbound_v2. Roster size cannot exceed 72. Each threshold pays once in addition to the normal 10 crowns per bond. Duplicate captures cannot award new rations.

|Species|Crowns|Cumulative|Intent|
|---:|---:|---:|---|
|1|10|10|Reinforce first rescue|
|3|20|30|Teach variety|
|6|35|65|Reward exploring beyond starter encounters|
|12|60|125|Cross into another habitat|
|30|120|245|Half of the catalog|
|60|240|485|Completion reward|

A new species adds one ration, up to three. Auto use is enabled by default and toggled in J. When enabled, a rank 3–5 trial spends one on start, even on cancellation. The normal break threshold of two errors rises to three. No random roll. Success is guaranteed after three correct rounds if the target, owner, range and deadline checks pass. Trial entry requires 12 studs and clear sight, a beginner up to level 3 when unsummoned, otherwise a target at or below 30% HP. Bosses cannot be tamed. Maximum distance after starting is 15 studs. Rank = clamp(ceil(level / 3) + Bear family bonus of 1, 1, 5). Each round contains 2 + round + floor(rank / 2) calls. Seconds per call = 0.85 − 0.065 × rank. Response window = 3 + calls × (1.5 − 0.14 × rank). Token increases for every new pattern across attempts in one session.

## Combat
Advantage Fire → Nature → Lightning → Ice → Fire multiplies damage by 1.25. Reverse matchup multiplies by 0.8. Otherwise use 1. Wild victories award 30 XP and 5 crowns, bosses 100 XP and 30 crowns. Level cost is 50 × current level, carrying surplus forward and granting two skill points. These are guaranteed payouts, with no new random item drop. See shared/Config.luau for specialty modifiers.

|Action|Energy|Cooldown s|Window s|
|---|---:|---:|---:|
|Dodge|12|3.2|0.52|
|Guard|15|5|1.85|
|Counter|10|4|0.59|
|Ultimate|0|14|0.95|

|Skill|Energy|Cooldown s|Range|Base damage|
|---|---:|---:|---:|---:|
|Bolt|15|4|35|24|
|Burst|25|8|12|34|
|Mend|30|12|0|0|
|Rush|20|6|24|20|
|Rending Bite|14|5|28|15|
|Crushing Fang|16|6|28|18|
|Twin Fang|18|7|28|21|
|Execution|20|8|28|24|
|Sundering Claw|22|9|28|27|
|Blood Hunt|24|10|28|30|
|Predator Roar|26|11|28|33|
|Savage Circle|28|12|12|36|
|Ambush|30|13|28|39|
|Apex Strike|32|14|28|42|
|Stone Guard|14|5|28|15|
|Renewal|16|6|28|18|
|Iron Pulse|18|7|12|21|
|Thorn Guard|20|8|28|24|
|Fortify|22|9|28|27|
|Purify|24|10|28|30|
|Last Stand|26|11|28|33|
|Guardian Roar|28|12|28|36|
|Counter Fang|30|13|28|39|
|Citadel|32|14|28|42|
|Quickstep|14|5|28|15|
|Frost Snare|16|6|28|18|
|Pounce|18|7|28|21|
|Wind Retreat|20|8|28|24|
|Flash Fang|22|9|28|27|
|Tripwire|24|10|28|30|
|Slipstream|26|11|28|33|
|Blink Strike|28|12|28|36|
|Gale Circle|30|13|12|39|
|Phantom Rush|32|14|28|42|
|Ember Lance|14|5|28|15|
|Glacial Lock|16|6|28|18|
|Arc Chain|18|7|12|21|
|Briar Fang|20|8|28|24|
|Steam Veil|22|9|28|27|
|Wildfire|24|10|28|30|
|Thunder Frost|26|11|28|33|
|Storm Bloom|28|12|28|36|
|Crystal Storm|30|13|12|39|
|Elemental Convergence|32|14|28|42|
|Spirit Mend|14|5|28|15|
|Energy Well|16|6|28|18|
|Dispel|18|7|28|21|
|Siphon|20|8|28|24|
|Binding Roots|22|9|28|27|
|War Cry|24|10|28|30|
|Fracture|26|11|28|33|
|Second Wind|28|12|28|36|
|Life Exchange|30|13|28|39|
|Sanctuary|32|14|28|42|
|Awakened Fang|14|5|28|15|
|Primal Hide|16|6|28|18|
|Ancient Roar|18|7|28|21|
|Spectral Hunt|20|8|28|24|
|Titan Pulse|22|9|12|27|
|Phoenix Heart|24|10|28|30|
|Primal Surge|26|11|28|33|
|Eclipse Bite|28|12|28|36|
|Cataclysm|30|13|12|39|
|Ascendant Wrath|32|14|28|42|
