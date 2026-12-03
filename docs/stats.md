# Stats, skills and items

This replaces the earlier capacity × skill model. Stats are bought, skills are earned by doing, and items share the skill grade ladder.

## 1. Stats

There are four stats: **Strength, Endurance, Focus, Will.**

- Stats are bought with coins. They are never trained.
- Coins also pay for skill fusions and items, so every spend is a trade-off.
- Stats gate skills. They decide how high a skill's tier can go, and whether some skills can be unlocked at all.
- Stats have 9 steps. Steps 1 to 8 come in pairs, shown as I and II (Mighty II is step 6).

| Step | Strength | Endurance | Focus | Will | Skills can reach |
| --- | --- | --- | --- | --- | --- |
| 1 / 2 | Ordinary I / II | Ordinary I / II | Ordinary I / II | Ordinary I / II | Lesser 5 / Max |
| 3 / 4 | Strong I / II | Hardy I / II | Sharp I / II | Firm I / II | Normal 5 / Max |
| 5 / 6 | Mighty I / II | Tough I / II | Keen I / II | Resolute I / II | Greater 5 / Max |
| 7 / 8 | Colossal I / II | Unyielding I / II | Lucid I / II | Iron I / II | Superior 5 / Max |
| 9 | Immeasurable | Invincible | Impeccable | Indomitable | Perfected |

### Hidden Will

Hidden Will = Will step + a bonus from every skill tagged `will` (Pain Tolerance, Fear Resistance, Perseverance and similar). It is never shown. It is only used to break ties: when two sides come out even at any step of combat, the higher hidden Will wins. Bonus sizes are not decided yet.

## 2. Skills

Skills unlock by doing. Use an action enough and the skill appears.

### Tier

Lesser → Normal → Greater → Superior → Perfected

"Normal" is not shown on the skill name: Lesser Venom Resistance → Venom Resistance → Greater Venom Resistance. A Perfected resistance is full immunity.

### Level

Each tier has levels 1 to 9, then **Max** (level 10).

- XP keeps building past Max toward a hidden level 11 that only the XP calculator sees. Crossing it marks the skill as ready to evolve.
- If the skill's stat does not allow the next tier, XP still banks, and the evolve becomes available the moment the stat is bought. Practice is never wasted.

### Grade

Grade is how good and how broad a skill is, whatever its tier.

| Grade | What lives here |
| --- | --- |
| Common | Standard skills (Venom Resistance, Swordsmanship) |
| Rare | Combined skills, or higher variants of standard skills (Toxin Resistance) |
| Epic | High-tier combinations, or low-tier hax |
| Mythical | Most hax, plus nested combinations built at or near Perfected |
| Legendary | Concept-level. Bosses and events only for now |

### Evolving

When a skill crosses hidden level 11, the player is told it can evolve and what the current options are. Nothing happens automatically.

- **Tier up:** the same skill moves to the next tier at level 1, if the stat allows it.
- **Fuse:** coins plus conditions merge related skills into one higher-grade skill. It starts at Lesser 1 and needs more use to level. Example: Lesser Venom, Poison and Acid Resistance, all past Max, fuse into Lesser Toxin Resistance (Rare), which covers all three.
- **Keep:** the skill stays at Max, like stopping a Pokémon from evolving. The player can evolve it later from the status window. The options list updates as other skills change.

Banked XP from a held skill carries over into the new tier, up to level 3.

### Display

A status line reads: `Superior Toxin Resistance 7 (Rare)`, meaning tier, skill, level and grade.

## 3. Items

- Items use the same five grades: Common → Rare → Epic → Mythical → Legendary.
- Enchant slots = grade index + 1, so 1 for Common up to 5 for Legendary.
- The bot's seeded items map to: worn_gloves Common, iron_gloves Common, rusty_sword Rare.

## Not decided yet

1. How tier, level and grade turn into combat numbers (attack, potency, resistance %).
2. Which stat gates which skill, and whether any skill needs two.
3. Coin costs for stats against fusions and items, and where coins come from.
4. Hidden Will bonus sizes.
5. How fusion recipes are defined and discovered.
