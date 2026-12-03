# Database ERD

One SQLite file, split by table prefix:

- `wiki_` tables are a read-only import of the Superpower Wiki (powerlisting.fandom.com). Only the import script writes to them. Re-imports upsert on `pageid`, and pages missing from a new scrape get `removed_at` instead of being deleted.
- `core_` tables hold every game decision and all game state. Every `pageid` FK in core points to `wiki_page.pageid`.

The body and damage tables (`core_body_part`, `core_damage_type`, `core_severity`, `core_injury_recovery`, `core_power_attack`, `core_power_body_dependency`, `core_character_injury`, `core_character_strain`) are described in [body-damage-recovery.md](body-damage-recovery.md) and are not drawn here yet.

```mermaid
erDiagram
  wiki_page ||--o{ wiki_page_category : "in"
  wiki_category ||--o{ wiki_page_category : "groups"
  wiki_page ||--o{ wiki_link : "links to"

  wiki_page ||--o| core_power_profile : "tuned as"
  core_prestige_tier ||--o{ core_power_profile : "sits in"
  wiki_page ||--o{ core_power_tag : "tagged"
  core_tag ||--o{ core_power_tag : "applies"
  core_tag ||--o{ core_tag_interaction : "vs"
  wiki_page ||--o{ core_power_stat_requirement : "requires"
  core_stat ||--o{ core_power_stat_requirement : "gates"
  core_prestige_tier ||--o{ core_power_stat_requirement : "at tier"
  wiki_page ||--o{ core_power_trait_affinity : "leans"
  core_trait ||--o{ core_power_trait_affinity : "matches"

  core_player ||--o{ core_platform_identity : "logs in via"
  core_player |o--o{ core_character : "owns, null for monsters"
  core_character ||--o{ core_character_stat : "has"
  core_stat ||--o{ core_character_stat : "measured"
  core_prestige_tier ||--o{ core_character_stat : "current tier"
  core_character ||--o{ core_character_trait : "scored"
  core_trait ||--o{ core_character_trait : "in"

  core_character ||--o{ core_action_log : "performs"
  core_action_type ||--o{ core_action_log : "classifies"
  core_action_type ||--o{ core_action_power_gain : "trains power"
  wiki_page ||--o{ core_action_power_gain : "trained by"
  core_action_type ||--o{ core_action_stat_gain : "trains stat"
  core_stat ||--o{ core_action_stat_gain : "trained by"
  core_action_type ||--o{ core_action_trait_weight : "feeds"
  core_trait ||--o{ core_action_trait_weight : "fed by"

  core_character ||--o{ core_power_proficiency : "builds"
  wiki_page ||--o{ core_power_proficiency : "toward"
  core_character ||--o{ core_character_skill : "knows"
  wiki_page ||--o{ core_character_skill : "is"
  core_skill_rank ||--o{ core_character_skill : "at rank"

  core_power_derivation ||--|{ core_derivation_input : "needs"
  wiki_page ||--o{ core_derivation_input : "input"
  core_skill_rank ||--o{ core_derivation_input : "min rank"
  wiki_page ||--o{ core_power_derivation : "results in"

  core_character ||--o{ core_skill_roll : "triggers"
  core_skill_roll ||--|{ core_skill_roll_option : "offers"
  wiki_page ||--o{ core_skill_roll_option : "option"

  core_challenge ||--o{ core_challenge_requirement : "needs"
  core_tag ||--o{ core_challenge_requirement : "tag"

  wiki_page {
    int pageid PK
    string title
    text wikitext
    timestamp last_revised
    timestamp removed_at "null unless gone"
  }
  wiki_category {
    int id PK
    string name
  }
  wiki_page_category {
    int pageid FK
    int category_id FK
  }
  wiki_link {
    int from_pageid FK
    int to_pageid FK
  }
  core_power_profile {
    int pageid PK
    int prestige_tier_id FK
    int base_rarity
  }
  core_prestige_tier {
    int id PK
    string name "peak to cosmic"
    int order_index
  }
  core_tag {
    int id PK
    string code "fire, pain, mental"
  }
  core_power_tag {
    int pageid FK
    int tag_id FK
  }
  core_tag_interaction {
    int tag_a_id FK
    int tag_b_id FK
    float modifier
  }
  core_stat {
    int id PK
    string code "strength, endurance, focus, will"
  }
  core_power_stat_requirement {
    int pageid FK
    int stat_id FK
    int prestige_tier_id FK
    int min_value "1 to 20"
  }
  core_trait {
    int id PK
    string code "aggression, stealth"
  }
  core_power_trait_affinity {
    int pageid FK
    int trait_id FK
    float affinity
  }
  core_player {
    uuid id PK
    timestamp created_at
  }
  core_platform_identity {
    uuid id PK
    uuid player_id FK
    string platform
    string external_id
  }
  core_character {
    uuid id PK
    uuid player_id FK "nullable"
    string name
    int level
  }
  core_character_stat {
    uuid character_id FK
    int stat_id FK
    int prestige_tier_id FK
    int value "1 to 20"
    float proficiency
  }
  core_character_trait {
    uuid character_id FK
    int trait_id FK
    float score
  }
  core_action_type {
    int id PK
    string code "duel, took_fire_damage"
  }
  core_action_log {
    uuid id PK
    uuid character_id FK
    int action_type_id FK
    float severity "danger multiplier"
    string source_platform
    timestamp occurred_at
  }
  core_action_power_gain {
    int action_type_id FK
    int pageid FK
    float amount
  }
  core_action_stat_gain {
    int action_type_id FK
    int stat_id FK
    float amount
  }
  core_action_trait_weight {
    int action_type_id FK
    int trait_id FK
    float weight
  }
  core_power_proficiency {
    uuid character_id FK
    int pageid FK
    float proficiency "hidden"
    float window_gain "diminishing"
  }
  core_skill_rank {
    int id PK
    string name "novice to mastered"
    int order_index
    int levels_required
    float magnitude
  }
  core_character_skill {
    uuid id PK
    uuid character_id FK
    int pageid FK
    int rank_id FK
    int skill_level
    string acquired_via "proficiency, derivation, consumption, purchase, roll"
  }
  core_power_derivation {
    int id PK
    int result_pageid FK
  }
  core_derivation_input {
    int derivation_id FK
    int pageid FK
    int min_rank_id FK
  }
  core_skill_roll {
    uuid id PK
    uuid character_id FK
    bigint rng_seed
    timestamp rolled_at
  }
  core_skill_roll_option {
    uuid id PK
    uuid skill_roll_id FK
    int pageid FK
    float final_weight
    bool chosen
  }
  core_challenge {
    int id PK
    string name
    float difficulty
  }
  core_challenge_requirement {
    int challenge_id FK
    int tag_id FK
    float magnitude
  }
```
