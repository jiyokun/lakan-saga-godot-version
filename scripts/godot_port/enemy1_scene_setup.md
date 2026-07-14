# Enemy1 scene node setup

Build this hierarchy in the editor (mirrors the Unity GameObject structure exactly):

```
Enemy1 (CharacterBody2D)  -- script: enemy1.gd
├── AnimatedSprite2D       -- needs animations named: idle, move, player_detected,
│                             charge, look_for_player, melee_attack (matches the
│                             anim_name strings passed in enemy1.gd's _ready())
├── CollisionShape2D
├── Core (Node)             -- script: core.gd
│   ├── Movement (Node)      -- script: movement.gd
│   ├── Stats (Node)         -- script: stats.gd
│   ├── Combat (Node)        -- script: combat.gd
│   ├── CollisionSenses (Node) -- script: collision_senses.gd
│   │                             (assign wall_check / ledge_check in Inspector)
│   └── Death (Node)         -- script: death.gd
├── WallCheck (Marker2D)     -- positioned at the edge, facing right
├── LedgeCheck (Marker2D)    -- positioned at the character's feet
├── PlayerCheck (Marker2D)   -- assign to EnemyEntity's player_check export
└── MeleeAttackPosition (Marker2D) -- assign to Enemy1's melee_attack_position export
```

**Node name matters**: `Core.get_core_component("Movement")` looks up a *child
node named exactly "Movement"* — same for "Stats", "Combat", "CollisionSenses",
"Death". Keep those names as-is.

## Data resources (.tres)

Create these via FileSystem → right-click → New Resource, pick the matching
class, then fill in values in the Inspector — this is your ScriptableObject
equivalent:

- `e1_data.tres` (DEnemyEntity) → assign to Enemy1's `entity_data`
- `e1_idle_data.tres` (DEnemyIdleState) → `idle_state_data`
- `e1_move_data.tres` (DEnemyMoveState) → `move_state_data`
- `e1_player_detected_data.tres` (DEnemyPlayerDetectedState) → `player_detected_state_data`
- `e1_charge_data.tres` (DEnemyChargeState) → `charge_state_data`
- `e1_look_for_player_data.tres` (DEnemyLookForPlayerState) → `look_for_player_state_data`
- `e1_melee_attack_data.tres` (DEnemyMeleeAttackState) → `melee_attack_state_data`

Reuse the same .tres across multiple enemy instances, exactly like sharing
one ScriptableObject asset across prefabs in Unity.

## Collision layers

`whatIsGround`/`whatIsPlayer` in Unity are LayerMasks. In Godot, set up
matching Project Settings → Layer Names (2D Physics) layers, then pick them
via the `what_is_ground`/`what_is_player` export dropdowns (they render as
checkboxes since they're `@export_flags_2d_physics`).

## Not ported yet (flag if you want these next)

- Damage hop / knockback (`damageHopSpeed` in the data is defined but not
  wired up to anything yet)
- Boss-specific mechanics (Enraged state, health bar UI hookup)
- Enemy2 / Enemy3 (ranged + charge variants) — the generic
  `EnemyRangedAttackState` is ready, just needs an Enemy2-style entity class
  built the same way Enemy1 was
