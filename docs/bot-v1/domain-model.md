# Bot v1: tactical domain model

Scope for v1 is a Python bot on Fluxer covering profiles, status, quests, economy, equipment and enchantment. Combat is out of scope. The skill system rules (proficiency, stats as gates, tiers, injuries) come from the other docs in `docs/` and are read here, not redesigned.

Gherkin scenarios for every rule below live in `features/`.

## Bounded contexts

| Context | Owns | Talks to |
| --- | --- | --- |
| Identity | Player, platform identity (Fluxer user ID) | Everything, by player ID only |
| Character | Profile, stats, skills, proficiency, injuries | Quests (rewards), Equipment (body parts) |
| Quests | Quest definitions, quest instances, progress, claims | Character, Economy, Inventory (rewards) |
| Economy | Wallet, bank, ledger, trades | Inventory (items in trades) |
| Inventory | Items, equipment slots, enchantments | Character (body parts), Economy (costs) |

Each context only changes its own tables. Cross-context changes go through one application service call wrapped in a single database transaction, so a reward or a trade either fully happens or not at all.

## Aggregates

### Profile (Character context)

- Root: `Profile`, one per player
- Holds: name, created_at, permadeath flag, stats, skills, hidden proficiency, injuries
- Invariants:
  - A player has at most one active profile
  - Hidden proficiency is never exposed through any read model
  - Deleting a profile removes all its child rows (stats, skills, items, quest progress, wallet, bank, open trades) in one transaction
  - A player who deleted a profile can create a new one only after a 24 hour cooldown, so deleting is not a free starter reroll

### QuestBoard (Quests context)

- Root: `QuestInstance`, one per profile per quest per period
- Value objects: `QuestPeriod` (daily, weekly, event window, with start and end in UTC), `Objective` (action type plus target count), `Reward` (coins, items, proficiency)
- Invariants:
  - Daily quests reset at 00:00 UTC, weekly quests at 00:00 UTC Monday, event quests at their own window
  - Progress only counts actions that happened inside the instance's period
  - A reward is claimed at most once per instance
  - An unclaimed completed quest can still be claimed for 24 hours after its period ends, then it expires

### Account (Economy context)

- Root: `Account`, one per profile, holding wallet and bank balances
- Value object: `Money`, a non-negative integer number of coins (never a float)
- Every balance change writes a `LedgerEntry` (amount, reason, reference ID, timestamp). Balances must always equal the sum of the ledger
- Invariants:
  - Neither balance can go below zero
  - Deposit moves coins wallet to bank, withdraw moves bank to wallet, the total never changes
  - Amounts are whole numbers from 1 up to a configured maximum (1,000,000,000 assumed)
  - Concurrent operations on one account are serialised, so two commands cannot spend the same coins

### Trade (Economy context)

- Root: `Trade`, between two different active profiles
- States: `proposed` → `accepted` → `completed`, or `proposed` → `declined` / `cancelled` / `expired`
- Each side offers coins from their wallet and unequipped items
- Invariants:
  - Offered coins and items are locked while the trade is open and cannot be spent, deposited, equipped, enchanted or offered elsewhere
  - Completing a trade swaps everything in one transaction and re-checks that both sides still own what they offered
  - Changing an offer after the other side accepted resets their acceptance
  - A trade expires 5 minutes after its last change

### Item (Inventory context)

- Root: `Item`, an instance owned by one profile
- Value objects: `ItemTemplate` (name, slot, rarity, base modifiers), `Slot`, `Enchantment`
- Invariants:
  - An item belongs to exactly one profile
  - Equipping puts an item in its template's slot, and each slot holds at most one item
  - An item cannot be equipped into a slot whose body part is lost (no gloves on a lost hand)
  - An item has a number of enchantment slots set by its rarity (common 1, rare 2, epic 3, legendary 4 assumed)
  - An item cannot hold the same enchantment twice
  - Locked items (in an open trade) cannot be equipped, enchanted or destroyed

## Equipment slots

Head, body, hands, legs, feet, main hand, off hand, accessory 1, accessory 2. Each slot maps to body parts in the body model, so injuries and lost parts can block it.

## Commands and events

| Command | Context | Emits |
| --- | --- | --- |
| CreateProfile | Character | ProfileCreated |
| DeleteProfile | Character | ProfileDeleted |
| ViewStatus | Character | none (read) |
| ListQuests, ClaimQuest | Quests | QuestClaimed |
| RecordAction | Character | ActionRecorded (feeds quest progress) |
| Balance, Deposit, Withdraw | Economy | CoinsMoved |
| ProposeTrade, UpdateOffer, AcceptTrade, DeclineTrade, CancelTrade | Economy | TradeCompleted, TradeClosed |
| Equip, Unequip | Inventory | ItemEquipped, ItemUnequipped |
| Enchant, RemoveEnchantment | Inventory | ItemEnchanted, EnchantmentRemoved |

## Assumptions to confirm

- "Flexor" means Fluxer, and the bot is Python
- Withdraw and deposit mean moving coins between an on-hand wallet and a bank (bank coins can't be lost or traded directly)
- Trades are player to player, coins and items, both sides confirm
- Enchanting always succeeds and costs coins, removing an enchantment destroys it
- Quests are daily, weekly and timed events
