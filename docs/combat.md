# Combat v1

1v1 fights, player vs player and player vs monster. Pokémon-style simultaneous picks with TCG-style collected cards. Everything resolves deterministically, and the only uncertainty is what your opponent will pick.

This builds on [body-damage-recovery.md](body-damage-recovery.md): margin vs defence, damage types, body parts and injuries, strain as the cost, tiers as the 20-point rating, and tag interactions. Where this doc and that one disagree, this one wins for combat.

## 1. The decision each round

Each round both players secretly pick **one card**, plus a **target body part** if it's a Strike. The bot reveals both, resolves them, and edits the battle message.

It's hard because every pick has a counter (section 2), so the right pick depends on what you think your opponent will do. That read is shaped by public information: range, conditions, injuries and strain on both sides. Pushing your strength costs strain, and strain stacks into exhaustion, so you can't spam your best card either.

### How picks stay secret

Picks are sent to the bot by DM (`s!pick 2 head`). Only the input goes by DM. The bot posts and edits everything in the channel. Without this, whoever types second sees the first pick and the mind-game disappears. If DMs for picks are a no-go, the fallback is alternating initiative (the player who moved second last round must lock in first), which keeps it fair but makes it about reacting rather than reading.

No pick within 60 seconds counts as **Hesitate**: you do nothing.

## 2. Card types and the counter loop

Four types. **Boons and Debuffs are merged into one type, Spell**, because they share the same counters (both are setup that pays off later, and both get interrupted by a hit). Jinx/Hex/Curse and Boon/Blessing/Miracle stay as names for how strong a Spell is (section 4), not as separate types.

| Type | What it does |
| --- | --- |
| **Strike** | Attacks a body part at a range (Close or Far) |
| **Guard** | Blocks Strikes this round |
| **Shift** | Changes range, and makes your next Strike stronger |
| **Spell** | Puts a condition on yourself (a buff) or your opponent (a debuff) |

Spells come in two kinds. Their tier names say how long the condition lasts (section 4):

| Kind | Targets | Conditions it gives | Tier names |
| --- | --- | --- | --- |
| **Buff** | You | Braced, Focused | Boon → Blessing → Miracle |
| **Debuff** | Your opponent | Exposed, Rooted, Dazed | Jinx → Hex → Curse |

### Counter matrix

Row against column. **+2** means a clear win, **+1** an edge, **0** an even trade, and the negatives are the reverse.

| | Strike | Guard | Spell | Shift |
| --- | --- | --- | --- | --- |
| **Strike** | 0 | -2 | +2 | -1 |
| **Guard** | +2 | 0 | -2 | -1 |
| **Spell** | -2 | +2 | 0 | +2 |
| **Shift** | +1 | +1 | -2 | 0 |

What makes each cell true:

- **Strike beats Spell:** a Spell resolves at the end of the round, and any injury on the caster that round interrupts it.
- **Guard beats Strike:** an incoming Strike's margin drops by 10, and the striker takes 1 body strain from recoil.
- **Spell beats Guard:** Guard does nothing against Spells, so the guard's strain is wasted and the Spell lands.
- **Spell beats Shift:** Spells target the person, not the place, so moving doesn't avoid them.
- **Shift beats Strike (edge):** a Strike only hits at its own range. Shifting out of range makes it miss.
- **Shift beats Guard (edge):** the shifter's next Strike gets +3 while the guard wastes strain.

### Nothing dominates

No row is greater than or equal to another row in every column, so no type is ever strictly better than another. Solving the matrix as a zero-sum game (fictitious play, 300,000 iterations) gives an optimal mix that uses every type: roughly Strike 35%, Spell 30%, Guard 24%, Shift 12%. Shift is the least-used type in a single round, but it's the only way to control range, so its real value carries across rounds. The AI-vs-AI sim (section 6) is where that gets checked.

### Weakness and effectiveness

There's no separate type chart. Effectiveness is already handled by **tag interactions** on damage types (fire vs ice, Fire Resistance vs burn), applied to a Strike's attack rating. One system instead of two.

## 3. Complexity budget and the rules sheet

| Budget | Limit |
| --- | --- |
| Card types | 4 |
| Ranges | 2 (Close, Far) |
| Conditions | 5 |
| Keywords | 6 |
| Spend lines per card | 1 |
| Numbers on a card | 4 at most (rating, strain, range, duration) |
| Learned active cards in a fight | 4 (working memory) |
| Passives that apply in a fight | 6 at most (one per category) |

### One-page rules

**Setup.** Both fighters start at Close. Each brings the 4 basic cards plus up to 4 learned active cards (fewer if their hippocampus is exhausted). Passives apply automatically.

**Basic cards (everyone has these, they don't use slots):** Punch (Strike, Close, blunt, rated on Power), Block (Guard), Step (Shift), Catch Breath (buff Spell: remove 3 strain).

**Each round:**
1. Both pick a card (and a body part for Strikes) by DM.
2. Reveal.
3. **Shift** resolves: change range if you chose to. Your next Strike gets +3.
4. **Guard** goes up.
5. **Strikes** resolve at the same time. A Strike only hits if its range matches the current range. Margin = attack rating − defence (Endurance rating, see [stats](stats.md)) − 5 if the target part is vital. Guard −10, conditions apply. Severity from margin: below −5 nothing, −5 to 4 minor, 5 to 14 major, 15 to 24 critical, 25+ lost. Recoil: striking into a Guard costs 1 body strain.
6. **Spells** resolve, unless the caster was injured this round (interrupted).
7. Pay strain for the card you used. Body cards strain the body, Spells strain the mind. Exhaustion follows the strain rules.
8. Conditions tick down.

**Conditions** (one round at Jinx/Boon strength, see section 4):

| Condition | Who has it | What it does | How the holder gets rid of it |
| --- | --- | --- | --- |
| Exposed | Debuffed fighter | Defence −5 | Guard (you cover the gap) |
| Rooted | Debuffed fighter | Can't Shift | Land a Strike (you break free) |
| Dazed | Debuffed fighter | Every card costs +2 mind strain | Shift (distance clears your head) |
| Braced | Buffed fighter | Defence +5 | Lost if a debuff lands on you |
| Focused | Buffed fighter | Attack +5 | Lost if you take any injury |

The same condition doesn't stack, it refreshes. Every debuff has one answer the debuffed player can pick, and every buff has one thing the opponent can do to break it, so no setup is unanswerable.

**Keywords:**
- Close / Far: the range a Strike works at
- Interrupt: an injury cancels your Spell this round
- Recoil: striking into a Guard costs 1 strain
- Spend: use up a condition for a card's bigger effect (section 4)
- Vital: head, neck and heart get +5 defence

**Winning:**
- A vital part reaching critical takes you down.
- Critical mind exhaustion knocks you out.
- You can yield (`s!yield`).
- After 12 rounds, the winner is the fighter with fewer injury points (minor 1, major 3, critical 6), then lower total strain. Otherwise it's a draw.

## 4. Cards and evolution

A card's **tier** is its evolution stage, following the wiki levels: Peak, Enhanced, Supernatural, Absolute. A card can never be a higher tier than its capacity, so capacities keep gating skills. Its **rating** = capacity rating × rank expression (Untrained 0.4, Novice 0.6, Intermediate 0.75, Advanced 0.9, Mastered 1.0), see [stats](stats.md).

Spell strength names come from tier. A Spell's condition lasts longer as it evolves:
- Debuffs: Jinx (Peak, Enhanced) lasts 1 round, Hex (Supernatural) 2 rounds, Curse (Godly and up) 3 rounds.
- Buffs: Boon, then Blessing, then Miracle, the same way.

Strain cost goes up by 1 per tier.

### Spending conditions

Some cards have one spend line, written as base effect, then the condition, then the bigger effect:

`Close blunt Strike : spend Exposed --> +10 attack`

Read it as: the card always does the first part. If the condition is there when the card resolves, it's used up and the card does the bigger version instead. It's deterministic: either the condition is there or it isn't.

Who you can spend from:
- **Debuffs on your opponent:** Exposed by Strikes, Rooted by Strikes, Dazed by Spells.
- **Buffs on yourself:** Braced by Guards, Focused by Strikes and Spells.

Rules that stop the problems Wizard101's version had:
- **Conditions are short.** At the lowest tier they last 1 round, so a setup has to be cashed in next round. Your opponent can see it, knows the big card is coming, and can answer it. That keeps setup as a mind-game instead of a guaranteed payoff.
- **Spending is always clearly better.** A spend line turns one condition into a clearly bigger effect, never one-for-one at a lower value.
- **No stuns and no global wipes.** The harshest condition, Rooted, takes away one option, never your whole turn. No card clears every setup at once.
- **Plain words.** "Spend" and the arrow notation, no jargon like "gambit" or "ramp".

Spend payoffs scale with tier: +10 at Peak and Enhanced, +15 at Supernatural, +20 at Godly and up.

### Passives

You can turn a Mastered card into a passive. It leaves your active slots for good, and its passive line applies automatically in every fight. This keeps the "mastered means automatic" idea. To keep it readable and stop power creep:

- Every card belongs to one passive category: Power, Toughness, Healing, Perception, Footwork or Mind. **Only the strongest passive in each category applies.** You can own as many passives as you like, but at most 6 lines ever matter, and the battle message shows them on one line.
- Cards that are actions at heart (all Strikes, most Shifts) have no passive line, so they stay active.
- Passive bonuses are small and flat (+2), so they never outweigh what you actually pick.

### The five starters

| Starter (wiki level) | Card | Type | Card text | Strain | Passive (Mastered) |
| --- | --- | --- | --- | --- | --- |
| Peak Human Strength | Heavy Blow | Strike, Close, blunt | Rated on Power `: spend Exposed --> +10 attack` | 2 body | Power: +2 to Close Strikes |
| Peak Human Endurance | Grit | Guard | Block, and ignore pain penalties next round `: spend Braced --> the striker takes 3 recoil strain, not 1` | 1 body | Toughness: pain penalties halved |
| Peak Human Recovery | Second Wind | Buff Spell (Boon) | Remove 4 strain `: spend Focused --> remove 4 strain and become Braced` | 1 mind | Healing: +2 to healing rating |
| Peak Human Senses | Find the Gap | Debuff Spell (Jinx) | Target becomes Exposed `: spend Dazed --> also Rooted` | 1 mind | Perception: Vital bonus against you is ignored |
| Peak Human Agility | Sidestep | Shift | Change range, and −3 to Strikes aimed at you this round `: spend Focused --> −8 instead` | 1 body | Footwork: −2 to every Strike aimed at you |

The basic cards (Punch, Block, Step, Catch Breath) have no spend lines, so they stay simple.

A quick example of the combos: Find the Gap makes your opponent Exposed. Next round Heavy Blow spends it for +10. Your opponent can see Exposed on themselves, so they might Guard (which also clears Exposed), and then you'd have been better off casting a Spell. That's the read.

Evolutions follow the wiki levels, getting stronger and costing more strain each step:

| Wiki ladder | Peak | Enhanced | Supernatural | Absolute (Godly+) |
| --- | --- | --- | --- | --- |
| Strength | Heavy Blow | Crushing Blow | Shattering Blow | World-Breaker |
| Endurance | Grit | Iron Will | Unbreakable | Undying |
| Recovery | Second Wind | Rapid Recovery | Instant Recovery | Eternal Vigour |
| Senses | Find the Gap (Jinx) | Read the Weakness (Jinx) | Perfect Insight (Hex) | All-Seeing (Curse) |
| Agility | Sidestep | Blur Step | Afterimage | Untouchable |

## 5. Randomness

**None in PvP.** The −3 to +3 roll from the body doc is removed for combat. Two fighters with the same cards and the same picks always get the same result. Simultaneous Strikes resolve together, so there's no initiative roll either.

**Monsters show their intent.** Each monster has a fixed pattern, and before you pick, the battle message shows a tell for its next move (for example "The wolf crouches low...", meaning Strike). Some monsters show two possible moves, so you know the options but not which one. All information comes before you commit, so it's about reading, not luck.

## 6. AI-vs-AI simulation plan

The point is to check that no card, type or deck wins more than about 55 to 60% of the time.

1. **One resolver.** Write round resolution as a pure Gleam function, `resolve(state, pick_a, pick_b) -> state`, used by both the bot and the sim, so the sim tests the real rules.
2. **Agents:**
   - random
   - greedy (best immediate margin)
   - counter-last (assumes the opponent repeats their last pick and counters it)
   - mixed (plays the matrix's optimal mix)
   - scripted monsters
3. **Decks:** every starter, every pair of starters, and each evolution tier against equal and one-lower tiers.
4. **Runs:** 10,000 fights per pairing of deck and agent, with a fixed seed so results are reproducible.
5. **Report:**
   - win rate per card, type and deck
   - how often each type gets picked
   - average fight length
   - how fights end (vital critical, exhaustion, round cap)
6. **Pass criteria:**
   - no card, type or deck above 60% against the field
   - every type picked at least 10% by the strongest agent
   - average fight 4 to 8 rounds
   - fewer than 10% of fights reach the round cap
7. **Read the logs before trusting the numbers.** A dumb agent can look like an imbalance.

## Changes from the blueprint

- Boons and Debuffs merged into **Spell**. Jinx/Hex/Curse and Boon/Blessing/Miracle are now tier names, not types.
- Weakness and effectiveness folded into tag interactions.
- Ranges cut from three to two.
- 4 basic cards always available, so the counter loop always exists even for a new character with one starter.
- Passives: unlimited to own, but only one per category applies, and Strikes never become passive.
- The −3 to +3 roll removed from combat. Monsters show intent before you pick.
- Added spend lines (Wizard101 roshambo and gambits, in plain words), with one answer for every condition. Momentum is no longer a keyword, it's just part of Shift's text.

## Open questions

- [ ] Are DM picks OK, or should combat use alternating initiative?
- [ ] Should a fight's injuries persist afterwards (the body doc says yes), and should PvP duels between friends be exempt?
- [ ] Does yielding or losing cost anything beyond the injuries you took?
