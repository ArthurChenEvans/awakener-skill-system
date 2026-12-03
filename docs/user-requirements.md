# Awakener bot user requirements

## Scope and actors

The bot lets Discord users awaken a character, grow it by playing, and gain skills from how they actually play. Skills come from the Superpower Wiki tables and are tuned in the core tables.

| Actor | Who they are |
| --- | --- |
| Player | A Discord user with a linked character |
| Admin | The bot owner, who imports the wiki and tunes the game |
| Engine | The bot itself, which tracks behaviour, unlocks skills and resolves encounters |

Command names such as `/awaken` and `/status` are placeholders until the command set is decided.

## Player stories

### 🃏 Awaken a character

As a new Discord member,
I want to awaken a character with one small starting power,
so that I begin as a weak awakener and grow from there,
unlike games that hand out a strong class on day one.

#### ✅ Happy Path

Given I have no character, when I run `/awaken`, then:

- A player, a Discord platform identity and a character are created in one transaction
- The character gets one primitive power, picked at random from powers tagged as starter
- All four capacities (Power, Endurance, Focus, Will) start at Peak 1
- The bot replies with a status window showing the power and capacities

| Field | Constraint |
| --- | --- |
| Character name | 2 to 32 characters, letters, digits, spaces and hyphens |
| Discord user ID | Unique per platform identity |

#### 🔲 Empty / Null / Non-Existent Case

Given I run `/awaken` with no name, then the character is named after my Discord display name.

#### 💥 Broken Case

Given I already have a character, when I run `/awaken`, then nothing is created and the bot replies *"You have already awakened."*

#### 🛡️ Abuse Case Protection

- One character per Discord account
- Names are checked against a blocklist before saving

### 🃏 Act and have it count

As an awakened player,
I want everything I do with the bot to be recorded,
so that my playstyle shapes what I become,
unlike systems where only XP totals matter.

#### ✅ Happy Path

Given I have a character, when I do a daily, duel, explore or take damage, then:

- An action log row is written with its type, severity and platform
- The action adds proficiency to every skill and capacity linked to that action type
- Gain is multiplied by severity, so a near-death hit counts far more than a scratch

#### 🔲 Empty / Null / Non-Existent Case

Given I have no character, when I run any game command, then the bot replies *"Awaken first with /awaken."*

#### 💥 Broken Case

Given an action type has no gains configured, then the action is still logged and nothing else changes.

#### 🛡️ Abuse Case Protection

- One game command per user every 3 seconds
- Repeating the same action for the same power inside one hour gives less each time

### 🃏 Gain skills by doing them

As an awakened player,
I want to unlock skills by doing the thing they are about,
so that getting hurt by fire leads to Fire Resistance,
unlike random skill drops with no link to how I play.

#### ✅ Happy Path

Given my hidden proficiency in a power reaches its threshold, and my capacities meet that power's requirements, then:

- The skill is added at the lowest rank, with acquired via set to proficiency
- The bot announces it in the style of a system message

#### 🔲 Empty / Null / Non-Existent Case

Given my proficiency passes the threshold but a capacity requirement is not met, then the skill stays locked and unlocks the moment the capacity catches up.

#### 💥 Broken Case

Given the power was removed from the wiki, then no new unlocks happen for it and existing copies keep working.

#### 🛡️ Abuse Case Protection

- Proficiency is never shown as a number, so players cannot farm to an exact threshold

### 🃏 Raise capacities and prestige

As an awakened player,
I want my capacities to rise from what I do and prestige at 20,
so that I can move from Peak to Enhanced and beyond,
unlike stat points I spend once and forget.

#### ✅ Happy Path

Given a capacity reaches 20 in its tier, when its proficiency fills again, then:

- The capacity moves to the next tier at value 1
- Capacities set the ceiling: they gate skill tiers and feed every rating through capacity × skill expression (see [stats](stats.md))

#### 🔲 Empty / Null / Non-Existent Case

Given a capacity is at 20 in the highest tier, then proficiency stops building and the status window shows it as capped.

#### 💥 Broken Case

Given a tier is missing from the tier table, then the capacity stays at 20 and the error is logged for the admin.

#### 🛡️ Abuse Case Protection

- The same diminishing returns as skills apply to capacity gains

### 🃏 Rank up skills through use

As a player with a skill,
I want the skill to get stronger the more I use it,
so that a skill I lean on reaches Intermediate, Advanced and Mastered,
unlike skills that stay the same forever.

#### ✅ Happy Path

Given I use a skill, then its skill level goes up, and past every 10 levels it moves to the next rank with a higher magnitude.

#### 🔲 Empty / Null / Non-Existent Case

Given the skill is Mastered, then skill level keeps counting for derivation checks but the rank stays.

#### 💥 Broken Case

Given I try to use a skill I do not have, then the bot replies *"You don't know that skill."*

#### 🛡️ Abuse Case Protection

- Skill use only counts inside an encounter, not as a standalone command

### 🃏 Derive and fuse skills

As a player with high-rank skills,
I want maxed or combined skills to turn into new ones,
so that Concentration can become Thought Acceleration,
unlike flat skill lists with nowhere to grow.

#### ✅ Happy Path

Given I hold every input skill of a derivation at its minimum rank, then the result skill is added with acquired via set to derivation and the inputs are kept.

#### 🔲 Empty / Null / Non-Existent Case

Given I already have the result skill, then nothing is added.

#### 💥 Broken Case

Given a derivation points at a removed wiki page, then it is skipped and logged.

#### 🛡️ Abuse Case Protection

- Derivations are only checked on rank-up, not on demand

### 🃏 Pick from a skill roll

As a player who just levelled up,
I want to be offered a few skills that fit how I play, with some luck,
so that I get a choice,
unlike fixed level rewards.

#### ✅ Happy Path

Given I reach a roll level, then the engine offers 3 powers, weighted by my traits and rarity plus randomness, and I pick one with a button.

#### 🔲 Empty / Null / Non-Existent Case

Given I ignore the offer for 24 hours, then it expires and nothing is added.

#### 💥 Broken Case

Given I click a button on an expired or someone else's offer, then the bot replies *"This offer isn't yours or has expired."*

#### 🛡️ Abuse Case Protection

- The roll seed is stored, so a roll cannot be re-rolled by repeating the command

### 🃏 Fight players, monsters and events

As an awakened player,
I want to challenge another player, a monster or an event,
so that my skills and capacities decide the outcome,
unlike chat games decided by a coin flip.

#### ✅ Happy Path

Given I start an encounter, then the resolver compares both sides using the hit rules in [body-damage-recovery.md](body-damage-recovery.md), posts a short log, and records the actions and their severity.

#### 🔲 Empty / Null / Non-Existent Case

Given the challenged player has no character or declines within 60 seconds, then the duel is cancelled.

#### 💥 Broken Case

Given I challenge myself, then the bot replies *"You can't duel yourself."*

#### 🛡️ Abuse Case Protection

- The same two players can duel at most 5 times per day for progress
- Event and monster encounters share the 3 second command cooldown

### 🃏 View my status window

As an awakened player,
I want to see my capacities, tiers and skills,
so that I know what I have become,
unlike guessing from past messages.

#### ✅ Happy Path

Given I run `/status`, then I see my character name, level, each capacity with its tier and value, each skill with its rank and derived rating, and current injuries. Hidden proficiency is not shown.

#### 🔲 Empty / Null / Non-Existent Case

Given I have no skills yet beyond the starter, then the skills list shows only that one.

#### 💥 Broken Case

Given I run `/status @someone` who has no character, then the bot replies *"They haven't awakened."*

#### 🛡️ Abuse Case Protection

- Replies are only visible to the person who ran the command, unless they choose to share

> _This entire user story + AC is one kanban card. Split only if implementation complexity warrants it mid-sprint._

## Admin stories

### 🃏 Import and refresh the wiki

As the admin,
I want to load the scraper's output into the wiki tables,
so that every power on the Superpower Wiki is available to the game,
unlike hand-entering powers one by one.

#### ✅ Happy Path

Given a finished scrape, when I run the import, then every page is upserted on pageid into the wiki tables, with categories and links.

#### 🔲 Empty / Null / Non-Existent Case

Given a page that was imported before is missing from the new scrape, then it gets a removed at date instead of being deleted.

#### 💥 Broken Case

Given the scrape is incomplete (no done flag in state.json), then the import refuses to run.

#### 🛡️ Abuse Case Protection

- Only the import script writes to wiki tables, the bot has read access only

### 🃏 Tune powers and actions

As the admin,
I want to set tags, capacity requirements, tiers and action gains,
so that the game plays the way I design it,
unlike raw wiki data with no game rules.

#### ✅ Happy Path

Given I edit tuning data, then it is saved only in core tables and takes effect on the next action.

#### 🔲 Empty / Null / Non-Existent Case

Given a power has no profile yet, then it cannot be unlocked, rolled or used. The game only uses powers that have been added to a content pack.

#### 💥 Broken Case

Given tuning refers to a pageid that does not exist, then the database rejects it through the foreign key.

#### 🛡️ Abuse Case Protection

- Tuning commands only work for the admin's Discord ID

> _This entire user story + AC is one kanban card. Split only if implementation complexity warrants it mid-sprint._

## Out of scope and open questions

Out of scope for the first version: trading, guilds, treatment mechanics, a web dashboard, and any non-Discord platform.

- [ ] Final command names and whether commands are slash commands or buttons
- [ ] Roll levels and how many options an offer shows (3 assumed)
- [ ] Exact cooldowns and daily caps (3 seconds and 5 duels assumed)
- [ ] Whether traits decay over time
- [ ] Whether consumption (gaining a skill from a defeated monster) is in the first version
- [ ] Whether starters are random on `/awaken` or picked by the player
