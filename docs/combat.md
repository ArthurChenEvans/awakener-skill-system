# Combat v2

1v1 fights, player vs player and player vs monster. Both sides pick a card at the same time, then the round resolves. No randomness in PvP: the only uncertainty is what your opponent will pick.

This replaces combat v1 (Strike, Guard, Shift, Spell, two ranges, five conditions, injury bands). Stats play no part in a fight. They only gate which tiers your cards can reach (see [stats.md](stats.md)).

## 1. The rule in one line

**Strike beats Spell, Spell beats Guard, Guard beats Strike.**

Each round you are deciding: commit to damage (Strike), commit to setup (Spell), or protect yourself and read them (Guard).

Evade and Shift were cut. Evade did the same job as Guard (answer a Strike, lose to a Spell), so at equal tiers one always crowded the other out. Range was cut because there is no map. Speed is parked for now.

## 2. Loadout

- **6 action cards.** At least 1 and at most 3 of each type. A 3 Strike / 2 Spell / 1 Guard deck plays very differently from a 1 / 2 / 3 deck.
- **3 passives, one of each kind:**

| Kind | Symbol | Rule |
| --- | --- | --- |
| Always | ◆ | Always on. The weakest kind |
| Locked-on | 🔒 | Turns on once when its condition is met, then stays on for the fight |
| Conditional | ◐ | Turns on and off whenever its conditions are met. The strongest kind |

- **Everything starts hidden.** Your opponent sees 6 face-down cards and 3 "?" passive slots. Cards are revealed when played and stay revealed, since they are reused.

## 3. Tiers

Every card and passive is Lesser, Normal, Greater, Superior or Perfected, worth **10 / 25 / 50 / 75 / 100%**. Resistances cut damage of their tag by that %, so a Perfected resistance is immunity to that one tag.

## 4. Pairings

| | vs Strike | vs Guard | vs Spell |
| --- | --- | --- | --- |
| **Strike** | Both take full damage | Fully blocked. The attacker takes 10 recoil, and the guarder gets a free look next round | Hits, and cancels the Spell |
| **Guard** | | Nothing happens, both recover strain | The Spell lands, plus 15 chip damage |
| **Spell** | | | Both resolve |

Baseline numbers (from the sim, Normal tier): **HP 100** (passives can raise it), **Strike 32 damage**, **chip 15**, **recoil 10**.

### Edge cases

- **Both reach 0 HP in the same round:** whoever is less far below zero survives on 1 HP. Exactly equal is a draw.
- **Both pay for a look in the same round:** they cancel out and picks are simultaneous. The cost is still spent.
- **Potency against resistance:** resistance is a %, so there is nothing to tie.

## 5. Conditions

One buff and three debuffs. Each condition can only be on you once, and reapplying it refreshes its duration. Duration by tier: Lesser and Normal 1 round, Greater and Superior 2, Perfected 3.

| Condition | Hits | Effect | Cleared by |
| --- | --- | --- | --- |
| **Empowered** (buff) | Damage | Your next Strike deals +25%. Lost if you take damage first | Using it |
| **Exposed** | Damage | You take +50% damage, from Strikes and from chip | Playing a Guard |
| **Bleeding** | HP | You lose 5 HP at the end of each round | Casting a Spell |
| **Blinded** | Information | You commit your pick first, and your Guard wins no look | Landing a Strike |

Conditions are also the triggers for ◐ Conditional passives ("while Bleeding...", "when you become Exposed...").

Cut: Weak and Slow (never worth casting in the sim), Drained (useless at +2 strain, dominant at +3, and dead as "no strain recovery"; Bleeding already covers a slow drain you have to deal with).

## 6. Spells

A Spell either applies one debuff (duration from its tier) or gives you Empowered. A Spell that lands on a Guard also deals 15 chip.

## 7. Strain

| | Body strain | Mind strain |
| --- | --- | --- |
| Filled by | Strike 3, Guard 2 | Spell 3 |
| Capacity | 10 (passives can raise it) | 10 |
| Recovers | 2 per round you don't use it | 2 per round you don't use it |
| Over capacity | Physically exhausted: physical cards act one tier lower | Mentally exhausted: Spells act one tier lower, and you can't take looks |

Strain makes you alternate. Three heavy Strikes in a row tips you into exhaustion.

There is no soft clock. It added cognitive load and punished good defence, and the sim showed fights end without one.

## 8. A round

1. **Processing** is your budget for the round. You start with 1, and passives add more. Playing a card costs 1. A **look** costs 1: see their pick before you choose, or read one of their revealed passives in full.
2. **Picks** are simultaneous unless someone looks. If one side looks, the other commits first and posts it in the channel, which also solves hidden picks on a platform without private input.
3. Cards resolve by the pairing table, then conditions, then strain.

## 9. Information

- Cards are revealed when played.
- A passive reveals its **effect** when it triggers, but not its **condition**. Spending a look reads the full card.
- So each passive has three knowledge levels: **Hidden** → **Seen** → **Read**.
- You learn an enemy deck by paying with time (surviving long enough to see it) or with a slot (perception passives).

## 10. Damage and after the fight

HP only during a fight. After it, how low you ended decides one status that heals over real time:

| Ended at | Status | Until healed |
| --- | --- | --- |
| Above 50% HP | Fine | Nothing |
| 1 to 50% | Bruised | Start your next fight at 75% HP |
| 0 (lost) | Wounded | Start at 50% HP, some quests locked |

This replaces the body-part injury bands from [body-damage-recovery.md](body-damage-recovery.md). Healing skills shorten Bruised and Wounded.

## 11. Monsters

Same three card types, but fixed **patterns** in place of a deck, and a **tell** each round showing the card type, or two possible types. They follow strain and conditions like players. Normal monsters keep the deck shape, and bosses can break it (more copies, a 4th passive).

## 12. Sim results

Scripts: [scripts/sim/](../scripts/sim/). The smart agent looks two rounds ahead and plays against itself.

Structures compared:

| Structure | Theoretical mix | 2-round agent vs itself | Median fight |
| --- | --- | --- | --- |
| 4-type loop (Strike, Guard, Evade, Spell) | Strike 42 / Guard 45 / Evade 5 / Spell 8 | Guard 4% | 13 rounds |
| **Triangle (Strike, Guard, Spell)** | Strike 31 / Guard 45 / Spell 24 | **Strike 29 / Guard 38 / Spell 33** | **9 rounds** |
| 2 verbs with lasting wards | Strike 36 / Spell 3 / Ward 61 | Spell 12% | 11 rounds |

Final baseline (300 fights, no Drained, no clock): Strike 33 / Guard 39 / Spell 28, median 9 rounds (6 to 12). Spell picks: Exposed 29 / Bleeding 40 / Blinded 10 / Empowered 21.

Caveat: the agent only looks two rounds ahead, so it may undervalue slow effects like Bleeding and Blinded.

## 13. Not decided yet

- Speed: parked. It used to live in Evade.
- How a skill's tier and grade turn into exact card numbers beyond the Normal-tier baseline.
- Monster patterns and tells in detail.
