# Traffic Rider — Feature Roadmap

Features are ordered by priority: core loop mechanics first, polish and meta systems later.
Stop to playtest after each group before moving on.

---

## Done
- Chunk system (infinite road scrolling)
- Player lateral movement with strategy pattern (StandardMovement resource)
- Camera lean tied to turning rate
- Traffic spawning with guaranteed weave path (gap lane per cluster)
- Centralized speed management via GameManager autoload
- Vehicle texture randomization at spawn

---

## Group 1 — Core Feel (do next)
These make the prototype actually feel like the game.

- [ ] Camera immersion: FOV scaling with speed, vertical bob, lateral lag
- [ ] Collision detection: player vs vehicle, player vs road boundary
- [ ] Lives system: lose a life on collision, brief slowdown/invincibility period
- [ ] Game over trigger: round ends when lives reach zero

---

## Group 2 — Core Loop
These complete the basic gameplay loop.

- [ ] Proximity / near-miss detection: player passes a vehicle within threshold distance
- [ ] Scoring system: distance points (per frame), near-miss bonus, multipliers
- [ ] Boost meter: fills on near-misses, depletes on use; sets GameManager.speed_multiplier
- [ ] Oncoming lane detection: bonus points for riding in oncoming lane
- [ ] Basic HUD: speed (mph), score, lives remaining, boost meter

---

## Group 3 — Content & Variety
- [ ] Pickups: score boost, boost meter refill, meta currency (coins)
- [ ] Two-way traffic: oncoming lane with vehicles travelling in opposite direction
- [ ] Forward speed ramp: base_speed increases gradually over time (difficulty curve)
- [ ] Additional vehicle types with unique sizes and speed ranges
- [ ] Multiple chunk types (straight, variations) with weighted selection

---

## Group 4 — Screens & Flow
- [ ] Game over screen: final score, currency earned, retry / menu buttons
- [ ] Title / main menu screen
- [ ] Settings screen: audio volume, control remapping
- [ ] Pause menu

---

## Group 5 — Meta & Persistence
- [ ] Save system: save/load currency, upgrade levels, high scores
- [ ] Upgrade system: spend meta currency on speed, handling, boost capacity, etc.
- [ ] Leaderboards (local high score table; online if applicable)

---

## Group 6 — Polish & Optimisation
- [ ] Audio system: engine sound (pitch scales with speed), near-miss whoosh, collision, music
- [ ] Vehicle object pooling (replace queue_free / instantiate with pool)
- [ ] Particle / VFX: boost trail, collision sparks, near-miss wind effect
- [ ] Boost camera effects: FOV pulse, chromatic aberration / vignette shader

---

## Notes
- 1 unit = 1 metre throughout. Speed range: 36 m/s (80 mph) – 89 m/s (200 mph).
- GameManager.base_speed drives all world movement. GameManager.speed_multiplier is set by boost/collision systems.
- Traffic always guarantees one open gap lane (gap_lane randomised per cluster).
- Vehicle relative_speed is the approach speed beyond world scroll — stays constant regardless of boost, so density feels higher at boost speed.
