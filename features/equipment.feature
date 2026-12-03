Feature: Equipment and enchantment
  Players equip items into body slots and add enchantments to them.

  Background:
    Given user "U1" has a profile named "Kael" with wallet 1000
    And "Kael" owns an unequipped common "Iron gloves" for slot "hands"
    And "Kael" owns an unequipped rare "Steel sword" for slot "main hand"
    And enchantment "Keen" costs 200 coins
    And enchantment "Sturdy" costs 150 coins

  Scenario: Equip an item
    When "U1" runs "/equip Iron gloves"
    Then "Iron gloves" is in slot "hands"
    And "/status" lists "Iron gloves" under equipment

  Scenario: Equipping into a full slot swaps
    Given "Kael" has "Leather gloves" equipped in "hands"
    When "U1" equips "Iron gloves"
    Then "Iron gloves" is in slot "hands"
    And "Leather gloves" is unequipped and still owned

  Scenario: Unequip
    Given "Iron gloves" is equipped
    When "U1" runs "/unequip hands"
    Then slot "hands" is empty
    And "Iron gloves" is still owned

  Scenario: Unequip an empty slot
    When "U1" runs "/unequip head"
    Then the reply is "Nothing is equipped in head."

  Scenario: Lost body part blocks a slot
    Given "Kael" has lost both hands
    When "U1" equips "Iron gloves"
    Then the reply is "You can't wear that, your hands are gone."
    And slot "hands" is empty

  Scenario: Losing a part unequips what was on it
    Given "Iron gloves" is equipped
    When "Kael" loses both hands
    Then "Iron gloves" is unequipped and still owned

  Scenario Outline: Cannot equip
    When "U1" equips "<item>"
    Then the reply is "<reply>"

    Examples:
      | item                    | reply                          |
      | Mythril crown           | You don't have that item.      |
      | an item in an open trade | That item is locked in a trade. |

  Scenario: Enchant an item
    When "U1" runs "/enchant Steel sword Keen"
    Then "Steel sword" has enchantment "Keen"
    And "Kael"'s wallet is 800
    And a ledger entry with reason "enchant" is written

  Scenario: Enchantment slots depend on rarity
    Given "Iron gloves" is common with 1 enchantment slot
    And "Iron gloves" has enchantment "Sturdy"
    When "U1" enchants "Iron gloves" with "Keen"
    Then the reply is "Iron gloves has no free enchantment slots (1/1)."
    And the wallet does not change

  Scenario: Same enchantment twice
    Given "Steel sword" has enchantment "Keen"
    When "U1" enchants "Steel sword" with "Keen"
    Then the reply is "Steel sword already has Keen."

  Scenario: Not enough coins
    Given "Kael" has wallet 100
    When "U1" enchants "Steel sword" with "Keen"
    Then the reply is "Enchanting costs 200, you have 100."
    And "Steel sword" has no enchantments

  Scenario: Enchanting is all or nothing
    Given the database fails after the coins are taken
    When "U1" enchants "Steel sword" with "Keen"
    Then "Kael"'s wallet is still 1000
    And "Steel sword" has no enchantments

  Scenario: Remove an enchantment
    Given "Steel sword" has enchantment "Keen"
    When "U1" runs "/disenchant Steel sword Keen"
    Then "Steel sword" has no enchantments
    And no coins are refunded

  Scenario: Locked items cannot be enchanted
    Given "Steel sword" is in an open trade
    When "U1" enchants "Steel sword" with "Keen"
    Then the reply is "That item is locked in a trade."

  Scenario: Enchantments travel with traded items
    Given "Steel sword" has enchantment "Keen"
    When "Kael" trades "Steel sword" to "Rin"
    Then "Rin"'s "Steel sword" has enchantment "Keen"
