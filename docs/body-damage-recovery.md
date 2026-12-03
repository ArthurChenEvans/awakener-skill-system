# Body, damage and recovery system

There is no HP or mana. Every hit damages a specific body part in a specific way, and every power used strains the body or mind.

The point of the system is to feel as close to isekai / manhwa awakener systems as possible, not to be balanced. Players are supposed to get overpowered, and everything else can get overpowered back.

## Starter powers

Each starter is the Peak level of a wiki ability, and climbs Enhanced, Supernatural and beyond as its capacity prestiges (see [stats](stats.md)). In this system a starter either sets an attack's power or a body's defence or healing.

| Power | In-game description | Role in damage |
| --- | --- | --- |
| Peak Human Strength | Your muscles work at the very limit of what a human body can manage. You hit, lift and grip harder than almost anyone. | Sets the rating of unarmed and melee attacks |
| Peak Human Endurance | You keep going through pain that would stop anyone else. | Cuts the pain penalty that injuries put on every other skill |
| Peak Human Recovery | You shake off stuns, fatigue and wounds faster than a normal person. | Raises the healing factor, so every injury heals sooner |
| Peak Human Senses | Your sight, hearing, smell, taste and touch are as sharp as a human's can be. | Raises the chance to hit the part you aim for, and to spot attacks |
| Peak Human Agility | You move, turn and dodge with a gymnast's control. | Turns some hits into glancing blows by lowering their margin |

The first content pack is these 5 powers across their 4 wiki levels (Peak Human, Enhanced, Supernatural, Absolute), plus their derivation targets. Every other wiki page stays inactive until it is added to a pack.

## Body model

A character is a set of parts, each with its own injuries, plus a mind. Skills list the parts they need, so a damaged part weakens exactly the skills that use it.

| Part | Vital | What depends on it | If lost |
| --- | --- | --- | --- |
| Brain (head) | Yes | Consciousness, thinking, every psychic skill | Death |
| Eyes (left, right) | No | Sight, aiming, visual skills | Blind on that side, aim penalty |
| Ears (left, right) | No | Hearing, balance | Deaf on that side, balance penalty |
| Nose | No | Smell, tracking | No smell |
| Jaw and mouth | No | Speech, bite, voice skills | No speech or bite |
| Neck and throat | Yes | Breathing, speech, turning the head | Death |
| Heart | Yes | Circulation, stamina | Death |
| Lungs | Yes | Breath, stamina, voice | Death if both |
| Abdomen and organs | No | Digestion, filtering poison | Poison lasts far longer |
| Spine | Yes | Movement below the injury | Paralysed below it |
| Arms (left, right) | No | Lifting, striking, blocking | That arm's skills stop |
| Hands (left, right) | No | Grip, weapons, fine work | That hand's skills stop |
| Legs (left, right) | No | Moving, kicking, dodging | Movement and dodge penalty |
| Skin (whole body) | No | Target for burns, poison on contact, frost | Never lost, only damaged |
| Mind | Yes | Split into four brain regions, see Strain instead of mana | Coma |

A vital part at critical severity takes the character out of the fight. A vital part lost means death.

## Damage types

The type decides how an injury feels and behaves, separately from how bad it is. A bruise and a paralysis can share a severity and play completely differently.

| Type | What it does | Function loss | Pain | Spreads | Can remove a part |
| --- | --- | --- | --- | --- | --- |
| Blunt | Bruise, then fracture, then crush | ×1 | High | No | Yes, crushed |
| Cut | Bleeding wound, can sever | ×1 | Medium | No, but bleeds each turn | Yes, severed |
| Pierce | Deep wound that can reach organs behind the part | ×1 | Medium | To the organ behind | No |
| Tear | Torn muscle or ligament | ×1.5 | High | No | No |
| Burn | Damaged skin and flesh, infection risk | ×1 | Very high | To nearby parts at major and above | Yes, charred |
| Freeze | Numbness, frostbite | ×1.2 | Low | No | Yes, frostbitten |
| Poison | Slow damage that moves through the body | ×0.5 | Low | To organs, then the next vital part | No |
| Disease | Slow onset, very long illness | ×0.5 | Low | Whole body | No |
| Paralysis | The part stops responding but nothing is broken | ×2, capped at 100% | None | No | No |
| Psychic | Confusion, pain in the mind, broken focus | ×1 | Mental | To the mind's strain pool | No |
| Exhaustion | Overuse of the body or mind | ×1 | Low | No | No |

Pain is a separate penalty applied to every skill, not just the hurt part's skills. Peak Human Endurance reduces it.

## Severity and recovery

Severity sets how much of a part stops working. Recovery time comes from the damage type, not the severity alone, so a minor poisoning can outlast a major bruise. Injuries on the same part stack.

| Severity | Base function loss | Effect |
| --- | --- | --- |
| Minor | 25% | Pain, small skill penalty |
| Major | 60% | Part barely usable |
| Critical | 100% | Part useless, a vital part takes you out of the fight |
| Lost | 100%, permanent | Part is gone and never heals by itself |

The damage type's multiplier is applied to the base loss, capped at 100%. A minor tear is 25% × 1.5 = 37.5%.

Base recovery, in hours:

| Type | Minor | Major | Critical |
| --- | --- | --- | --- |
| Blunt | 2 | 24 | 96 |
| Cut | 4 | 36 | 120 |
| Pierce | 6 | 48 | 144 |
| Tear | 12 | 72 | 240 |
| Burn | 8 | 72 | 240 |
| Freeze | 2 | 24 | 120 |
| Poison | 24 | 72 | 168 |
| Disease | 48 | 120 | 336 |
| Paralysis | 1 | 6 | 24 |
| Psychic | 2 | 12 | 72 |
| Exhaustion | 1 | 8 | 24 |

A lost part only comes back through a regeneration skill at Supernatural or higher.

Actual recovery = base hours ÷ healing factor, where:

```
healing factor = 1 + (best rating among Recovery and Regeneration skills) / 10
```

With no healing skill the factor is 1.

Treatment (medical equipment, magical items, healers) exists in the setting. Players save up for it through simple, safe daily quests. It has no mechanics yet.

## Strain instead of mana

Physical powers strain the body. Magic and psychic powers strain the mind, and mental strain is a form of brain damage that only rest fixes. Heavy magic use plays like cramming for a PhD exam while drinking and skipping sleep: the longer and more complex it gets, the worse the caster thinks, feels and remembers.

### Body strain

- Each physical power use adds its strain cost to the body pool, against a capacity of the character's Endurance rating
- Past 100% of capacity is minor exhaustion, past 150% major, past 200% critical, applied to the muscles the power used

### Mental strain

The Mind row in the body model splits into four brain regions. Each takes exhaustion injuries like any other part, and each breaks a different thing.

| Region | What it does | Minor | Major | Critical |
| --- | --- | --- | --- | --- |
| Prefrontal cortex | Decisions, logic, planning, impulse control | Complex skills can misfire | Complex skills often misfire, simple ones sometimes | Only the simplest skills work |
| Amygdala | Emotional control | Small chance to act on impulse (panic or rage) | Frequent impulsive actions, defence penalty | Loses control of the turn |
| Hippocampus | Working memory, learning | 3 skill slots in a fight instead of 4 | 2 slots, no proficiency gain | 1 slot |
| General cortex | Perception, language, carrying out any skill | All skill ratings −10% | −30% | −60%, knocked out |

Working memory slots are how many different skills a character can use in one fight. A fresh mind has 4.

How strain is worked out:

1. Each magic or psychic use has a complexity (1 for a simple effect, up to 5 for high-level work) and a tier
2. Raw strain = complexity × (tier index + 1)
3. Strain taken = raw strain × (1 − mitigation), where mitigation comes from the caster's mental skills and the rank of the power being used, capped at 80%
4. Strain builds up in the mind pool, against a capacity of the character's Focus rating. Past 100% gives minor exhaustion, past 150% major, past 200% critical
5. Which region takes it depends on the power: complex, sustained or high-level work hits the prefrontal cortex and hippocampus first, violent or fear-based powers hit the amygdala, and anything at critical spreads to the general cortex

So a caster with weak mental skills using complex magic burns out fast, while a trained mind barely notices the same spell. Exhaustion stacks like any injury, and keeping on casting while exhausted is like never sleeping: it only gets worse until the caster rests.

Pushing into exhaustion is a high-severity action, so it trains mental skills and Recovery fastest. That's the Ho Jae route for mages.

## Tiers

Every skill and stat has a tier, defined relative to the job the skill does, so the same ladder works for strength, senses, healing and thinking.

| Index | Tier | Definition |
| --- | --- | --- |
| 0 | Peak | The best a human can do at that job |
| 1 | Enhanced | Anything within biological or technological limits. If an animal or a standard machine can do it, you can |
| 2 | Supernatural | Better at that job than the best animal or machine |
| 3 | Godly | Continents and planets start to fear it. Conceptual skills and authorities begin to unlock |
| 4 | Cosmic | Beyond the scale of a single planet |

Higher tiers are left open for now. Each tier holds values 1 to 20.

The wiki's own levels map onto these: Peak Human pages are Peak, Enhanced pages Enhanced, Supernatural pages Supernatural, and Absolute pages go to Godly or above, decided per power.

## Resolving a hit

A hit compares the attack's rating against the target part's defence, and the margin between them sets the severity. Every attack declares its target part, its damage type and its strain cost.

Every tier and value turns into one number, so different tiers compare directly:

```
rating = 20 × tier index + value
```

A full tier gap is 20 points, so a tier above you is always a big deal.

1. Attack = the attacking skill's rating, plus a rank bonus (Novice 0, Intermediate 2, Advanced 4, Mastered 6)
2. Multiply the attack by the tag interaction between the damage type and any resistance the target has (Fire Resistance against burn ×0.5, for example)
3. Defence = the target's Endurance rating
4. Margin = attack − defence − a quarter of the target's agility (Power × footwork expression) + a random roll from −3 to +3
5. Margin below −5 does nothing. −5 to 4 is minor, 5 to 14 major, 15 to 24 critical, and 25 or more lost (critical for types that cannot remove a part)
6. Apply the injury, its function loss and pain, then work out recovery from the type's base hours and the target's healing factor

### Example: one punch, two targets

A throws a punch at Enhanced 1 (rating 21, Novice, blunt) and it lands on B's arm and C's arm. Rolls are 0 to keep it readable.

| | B | C |
| --- | --- | --- |
| Endurance | Peak 12 (rating 12) | Supernatural 2 (rating 42) |
| Healing skill | None (factor 1) | Regeneration at Enhanced 2 (rating 22, factor 3.2) |
| Margin | 21 − 12 = 9 | 21 − 42 = −21 |
| Result | Major blunt injury to the arm, a fracture | Nothing |
| Effect | That arm works at 40%, high pain on every skill | None |
| Recovery | 24 ÷ 1 = 24 hours | None |

If A instead punched at Supernatural 18 (rating 58), C's margin is 16, a critical arm injury. C heals it in 96 ÷ 3.2 = 30 hours. B's margin would be 46, so B's arm is crushed and lost for good.

## New core tables

These sit beside the tables in [erd.md](erd.md). HP and mana columns are not needed anywhere.

| Table | Key columns | Purpose |
| --- | --- | --- |
| core_body_part | id, code, vital, side | The parts list above |
| core_damage_type | id, code, function_multiplier, pain, spreads, can_remove | The damage types above |
| core_severity | id, name, base_function_loss, margin_min | Minor to lost, with the margin bands |
| core_injury_recovery | damage_type_id, severity_id, base_hours | The recovery table |
| core_power_attack | pageid, damage_type_id, target_part_id (null = aimed), strain_cost, strain_system | What a power hits and how |
| core_power_body_dependency | pageid, body_part_id, weight | Which parts a skill needs, so injuries weaken it |
| core_character_injury | id, character_id, body_part_id, damage_type_id, severity_id, inflicted_at, heals_at | Live injuries on a character |
| core_character_strain | character_id, system (body or mind), amount | Strain built up in the current fight |

## Decisions and open questions

- Death means respawning, with injuries stacked as they were. Players can choose permadeath mode instead
- Permadeath means a new character each time. Dead characters' sheets can still be viewed. In exchange, proficiency builds 20% faster and the random roll in every hit and skill roll gets +1 in the player's favour (both numbers are placeholders)
- Injuries on the same part stack
- Treatment exists in the setting but has no mechanics yet
- Recovery is leaning towards real time. If so, the base hours above probably need scaling down (a critical tear is 10 real days)
- [ ] How the hit part is chosen: by the attacker, at random, or at random and nudged by Senses
- [ ] What tiers sit above Cosmic
