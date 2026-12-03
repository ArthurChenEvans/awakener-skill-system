# Stats: capacity and skill

This replaces the D&D stats (Str, Con, Int, Wis and the rest). The whole system is two ideas:

1. **Capacity is the ceiling.** It's what your body or mind can produce at most.
2. **Skill is how much of that ceiling you can use.** It's your nervous system being good at one specific thing.

So a player thinks "I'm strong but untrained at dodging", not "my Dex is 14".

## 1. Why it works this way

**Speed and agility come from strength.** Sprinting, change of direction and jumping all depend on producing a lot of force fast. A 2022 meta-analysis of 32 studies found reactive strength moderately linked to strength, and linked to acceleration, top speed and especially change of direction speed ([Jarvis et al., 2022, Sports Medicine](https://doi.org/10.1007/s40279-021-01566-y)). So speed is never stored as its own stat. It comes from Power.

**But adaptation is specific (SAID).** The same research shows change of direction is a task-specific skill that depends on things like the angle of the turn ([PMC8544401](https://pmc.ncbi.nlm.nih.gov/articles/PMC8544401)), and different training builds different kinds of it ([PMC6923302](https://pmc.ncbi.nlm.nih.gov/articles/PMC6923302)). Strength raises the ceiling, practice at the movement lets you reach it.

**Near transfer is real, far transfer is weak.** Sala and Gobet's meta-analyses of chess, music and working memory training found training improves closely related skills but far transfer rarely happens ([Sala & Gobet, 2017](https://doi.org/10.1177/0963721417712760)). Working memory training had a clear effect on related cognitive skills and little on far ones ([Sala & Gobet, 2017, Dev. Psych.](https://eprints.lse.ac.uk/102203)). A later review calls the overall far-transfer effect null ([Gobet & Sala, 2022](https://doi.org/10.1177/17456916221091830)). This applies to the body too.

**So there's no Int stat.** Being smart at tactics is the tactics skill on top of a mental capacity. Being smart at alchemy is a separate skill. That's domain specificity, and the transfer rule below handles how much one helps the other.

## 2. The four capacities

| Capacity | Body or mind | What it is | What it feeds |
| --- | --- | --- | --- |
| **Power** | Body | Force produced fast | Strikes, lifting, speed, agility, jumping |
| **Endurance** | Body | Toughness and staying power | Defence against force, body strain capacity, pain tolerance, healing |
| **Focus** | Mind | Attention and working memory | Perception, reaction, insight, spell control, mind strain capacity |
| **Will** | Mind | Holding yourself together under pressure | Resisting mental effects (hypnosis, fear, psychic), mind strain recovery |

Each capacity uses the existing tier ladder: Peak, Enhanced, Supernatural, Godly, Cosmic, values 1 to 20, and **rating = 20 × tier index + value** (Peak is index 0). Everyone awakens at Peak 1 in all four.

Capacities still gate: **a skill can never be a higher tier than its capacity.** Unlike the old stats, they now also feed ratings, because that's what a ceiling does.

## 3. Derived stats (never stored)

Each one is calculated from the capacity plus the skill you're actually using.

| Derived | Capacity | Skill used |
| --- | --- | --- |
| Striking | Power | the Strike card (Punch, Heavy Blow, a sword skill) |
| Speed | Power | the movement card (Step, Sidestep) |
| Agility | Power | the footwork card (Sidestep, Blur Step) |
| Defence | Endurance | none for passive soak, the Guard card for blocking |
| Reaction | Focus | the perception card (Find the Gap) |
| Insight | Focus | the domain skill (tactics, alchemy, a monster lore skill) |
| Resist | Will | the matching resistance skill if you have one |

If you have no skill for the action, you're **Untrained** at it.

## 4. The one formula

```
effective rating = round(capacity rating × expression)
```

| Skill rank | Expression |
| --- | --- |
| Untrained | 0.4 |
| Novice | 0.6 |
| Intermediate | 0.75 |
| Advanced | 0.9 |
| Mastered | 1.0 |

This replaces the old card rating (20 × tier + stat + rank bonus). Every card, check and defence uses it. Passive soak with no skill uses expression 1.0, since tissue toughness isn't a skill.

### Worked examples

**A. Strong but untrained.** Power Enhanced 15 (rating 35), never practised fighting, so Punch at Untrained.
`35 × 0.4 = 14`

**B. Weak but trained.** Power Peak 12 (rating 12), Heavy Blow at Advanced.
`12 × 0.9 = 11`
A still hits harder. Strength matters. But if B masters Heavy Blow and reaches Peak 18, that's `18 × 1.0 = 18`, and B overtakes A without getting stronger than Enhanced.

**C. Master.** Power Supernatural 5 (rating 45), Heavy Blow evolved and Mastered.
`45 × 1.0 = 45`
Against a Peak defender with Endurance rating 10, the margin is 35, so the part is lost. Tiers are supposed to feel overwhelming.

The lesson a player learns fast: capacity alone caps out at 40% of itself, skill alone caps out at your capacity. You need both.

## 5. The transfer rule

Every skill has a **primary capacity** and a few **tags**. When you use a skill and earn XP `x`:

| Who | Gets |
| --- | --- |
| The skill you used | `x × L` |
| Each skill sharing 1 tag | `x × L × S` |
| Each skill sharing 2+ tags | `x × L × 2S` |
| The primary capacity | `x × L × 0.1` |
| Everything else | nothing |

`L` is the learning rate (1.0 base) and `S` is the sibling share (0.25 base). Both come from Study, below.

**Diminishing returns.** XP to the next skill rank is `100 × 2^rank index` (100, 200, 400, 800). XP to the next capacity point is `50 × (1 + value ÷ 5)`, so points get slower as you approach 20, and prestige resets the value to 1 at the next tier (with the XP cost of that tier's slot doubled).

### Tag graph for the starters

```mermaid
graph LR
  Power((Power))
  Endurance((Endurance))
  Focus((Focus))
  Punch[Punch: strike, close]
  Heavy[Heavy Blow: strike, close, force]
  Step[Step: movement]
  Side[Sidestep: movement, footwork]
  Block[Block: guard]
  Grit[Grit: guard, pain]
  Breath[Catch Breath: recovery]
  Wind[Second Wind: recovery, pain]
  Gap[Find the Gap: perception, read]

  Power --- Punch
  Power --- Heavy
  Power --- Step
  Power --- Side
  Endurance --- Block
  Endurance --- Grit
  Endurance --- Breath
  Endurance --- Wind
  Focus --- Gap

  Punch -. "2 tags (50%)" .- Heavy
  Step -. "1 tag (25%)" .- Side
  Block -. "1 tag (25%)" .- Grit
  Breath -. "1 tag (25%)" .- Wind
  Grit -. "1 tag (25%)" .- Wind
```

Reading it: throwing Punches trains Heavy Blow at half speed, so fighting with fists isn't wasted. Grit and Second Wind share "pain", so a tank build feeds its own healing a little. Find the Gap shares nothing yet, which is deliberate: perception is far transfer from punching.

Later, tags come from the wiki's sub-power tree (Peak Human Agility, Reflexes and Speed all sit under Peak Human Condition), so new content plugs into the graph without hand-tuning every pair.

## 6. Study (the metalearning skill)

Study never appears in a rating. It changes how you learn:

| Study rank | Learning rate `L` | Sibling share `S` |
| --- | --- | --- |
| None | 1.0 | 0.25 |
| Novice | 1.1 | 0.30 |
| Intermediate | 1.2 | 0.35 |
| Advanced | 1.3 | 0.40 |
| Mastered | 1.4 | 0.45 |

It earns XP only when another skill ranks up (5 × that rank's index), so you get better at learning by actually learning things, not by grinding Study itself. It's tagged with nothing, so it has no siblings and sends nothing to a capacity.

## 7. What a player tracks

| Number | How many |
| --- | --- |
| Capacity tier and value | 4 |
| Rank of each equipped card | up to 5 |
| Study rank | 1 |
| Body and mind strain | 2 |
| Injuries | as many as you have |

That's about 12 numbers plus injuries. XP, transfer shares and derived stats are all hidden or calculated, and the status window shows derived ratings ready-made.

## 8. Progression simulation plan

A short script (Python first, then the shared Gleam resolver from the combat sim plan) runs four builds for 12 simulated weeks at 20 actions a day:

| Build | Spends actions on |
| --- | --- |
| Specialist | one card only |
| Generalist | all equipped cards evenly |
| Capacity-only | training actions that only feed capacity (gym, runs) at `x × 0.3` to the capacity |
| Metalearner-first | Study-feeding variety for 2 weeks, then specialist |

Measure each week: best card rating, mean card rating, and win rate in 1000 mirror fights per pairing using the combat resolver.

It passes if:
- The specialist has the best single card, the generalist the best mean.
- Capacity-only is never best at any card, but beats an untrained baseline everywhere.
- The metalearner trails at week 2 and is within 10% of the leader (or ahead) by week 12, without breaking any capacity ceiling.
- No build wins more than 60% of fights against every other build.

If capacity-only wins, raise the Untrained penalty. If the metalearner runs away, cap `L` lower.

## Skipped on purpose

Fibre types, energy systems, a general IQ stat and body size or mass. They add realism a chat fight can't show.
