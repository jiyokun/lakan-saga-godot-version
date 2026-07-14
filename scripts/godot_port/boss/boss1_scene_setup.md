# Boss1 scene node setup

```
Boss1 (CharacterBody2D)  -- script: boss1.gd
├── AnimatedSprite2D       -- needs animations named: idle, move, jump, attack, enraged
├── CollisionShape2D
├── ContactDamageArea (Area2D)   -- deals contact damage to the player on touch
│   └── CollisionShape2D          (equivalent of OnTriggerEnter2D/OnCollisionEnter2D)
├── Core (Node)             -- script: core.gd
│   ├── Movement (Node)      -- script: movement.gd
│   ├── Stats (Node)         -- script: stats.gd  (boss health lives here)
│   ├── Combat (Node)        -- script: combat.gd
│   ├── CollisionSenses (Node) -- script: collision_senses.gd
│   │                             (assign wall_check / ledge_check)
│   └── Death (Node)         -- script: death.gd
├── WallCheck (Marker2D)
├── LedgeCheck (Marker2D)
└── AttackPosition (Marker2D)  -- assign to Boss1's attack_position export
```

Same node-naming rules as the enemies: `Core`'s children must be named
exactly "Movement"/"Stats"/"Combat"/"CollisionSenses"/"Death".

**Add the boss to the "player" group's target search** — no change needed on
your end, `BossEntity._ready()` looks for `get_tree().get_nodes_in_group
("player")`, so just make sure your player CharacterBody2D is in a group
named `"player"` (Node → Groups tab).

## Data resources (.tres)

- `boss1_data.tres` (DBossEntity) → `entity_data`
- `boss1_idle_data.tres` (DBossIdleState) → `idle_state_data`
- `boss1_move_data.tres` (DBossMoveState) → `move_state_data`
- `boss1_jump_data.tres` (DBossJumpState) → `jump_state_data`
- `boss1_attack_data.tres` (DBossAttackState) → `attack_state_data`
  (assign a `projectile_scene` here)
- `boss1_enraged_data.tres` (DBossEnragedState) → `enraged_state_data`
  (`enraged_health_threshold` is the HP value that triggers the enrage
  phase — set it below `max_health` but above 0)

## Behavior notes

- **Enrage phase**: handled in `boss1.gd`'s `_process()`, checked every
  frame against `Stats.current_health`. Crossing the threshold switches to
  `enraged_state`, tints the sprite red, and bumps move speed via
  `enraged_speed_multiplier`.
- **Jump attack pattern**: `B1_JumpState` waits `time_in_air_before_attack`
  seconds while airborne before switching to the attack state — this is
  the "boss jumps, hangs, then throws a projectile" beat from your
  original.
- **Contact damage**: unlike the enemies (which only deal damage via their
  melee attack state), the boss also deals damage just by touching the
  player, via `ContactDamageArea`. Set its `damage` amount from
  `entity_data.damage`.
- One thing I did NOT replicate: the original `Boss1.Update()` called
  `LogicUpdate()` twice per frame (once via `base.Update()`, once
  directly at the end) — that reads like an accidental duplicate call in
  the source rather than intentional, so `boss1.gd` calls it once. If you
  actually relied on that double-tick for timing somewhere, let me know
  and I'll add it back.

## Not ported yet

- Boss2 / Boss3 (once you're happy with Boss1's pattern, these should be
  quick mirrors, same as Enemy2/Enemy3 were)
- Health bar UI wiring (`entity_data.max_health` / `Stats.current_health`
  are there, just need a UI hookup)
- Boss defeat sequence / level-complete trigger (currently just goes back
  to idle at 0 HP, matching the original's slightly odd zero-health
  handling — you may want `Death`'s existing `died` signal instead)
