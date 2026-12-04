# Decisions log

Design decisions made in chat, with why, so they don't get lost.

## Bots: one bot, two prefixes

- **`s!`** is the awakener game (stats, skills, quests, economy, later combat).
- **`c!`** is the power collector: a light, social collection game built on the Superpower Wiki.
- One codebase and one database ([awakener-bot](https://github.com/ArthurChenEvans/awakener-bot)), sharing the `wiki_` tables. The collector does not feed combat for now.

## Power collector

- **Commands:** roll, claim, view, profile, gift, trade, and power sets (outfits). See the awakener-bot README.
- **Per server.** Each server has its own collections.
- **No uniques.** Anyone can own any power, so people can soft-roleplay as heroes.
- **Anyone in the channel can claim a roll.** Rolls show a number, and `c!claim <number>` claims that roll within 60 seconds.
- **Cooldowns:** roll 60s, claim 120s.
- **Grades come from the wiki's own levels:** Peak Human → Common, Enhanced → Rare, Supernatural → Epic, Absolute → Mythical, Omni → Legendary. Pages without a level are graded by how many sub-powers they have.
- **Roll odds:** Common 60%, Rare 30%, Epic about 10%, Mythical 1 in a million, Legendary 1 in ten million.
- **Server owners can disable grades.**
- **Sets:** up to 10 per player, 6 powers each, one equipped and shown on the profile.

## Power representation

- **No overall rank** for characters or monsters. A single number can't express matchups like a human-bodied hax user against a universal-level body with no hax.
- **Tier ladder dropped.** The Human / Augmented / Primal / Mechanical / Calamity / Planetary / Stellar / Cosmic / Godly / Absolute ladder and its energy anchors were explored and set aside.
- **Effects resolve by tag:** an effect lands unless the target has a resistance with that exact tag.

## Stats, skills and items

See [stats.md](stats.md). In short: stats are bought with coins and only gate skills, skills are learned by doing (Lesser to Perfected), and skills and items share the grades Common, Rare, Epic, Mythical and Legendary.

## Combat

See [combat.md](combat.md). In short: Strike, Guard and Spell in a triangle, 6 cards and 3 passives, HP, strain, four conditions, no randomness, no soft clock.
