Feature: Economy
  Players have a wallet and a bank. They can check balances, deposit, withdraw and trade.

  Background:
    Given user "U1" has a profile named "Kael" with wallet 500 and bank 1000
    And user "U2" has a profile named "Rin" with wallet 200 and bank 0

  Scenario: Check balance
    When "U1" runs "/balance"
    Then the reply shows wallet 500, bank 1000 and total 1500

  Scenario: Deposit
    When "U1" runs "/deposit 300"
    Then "Kael" has wallet 200 and bank 1300
    And two ledger entries with reason "deposit" are written that sum to 0

  Scenario: Withdraw
    When "U1" runs "/withdraw 1000"
    Then "Kael" has wallet 1500 and bank 0

  Scenario: Deposit or withdraw everything
    When "U1" runs "/deposit all"
    Then "Kael" has wallet 0 and bank 1500

  Scenario Outline: Invalid amounts
    When "U1" runs "/<command> <amount>"
    Then the balances do not change
    And the reply is "<reply>"

    Examples:
      | command  | amount        | reply                                   |
      | deposit  | 0             | Amount must be at least 1.              |
      | deposit  | -50           | Amount must be at least 1.              |
      | deposit  | 12.5          | Amount must be a whole number.          |
      | deposit  | abc           | Amount must be a whole number.          |
      | deposit  | 1000000000001 | Amount is over the limit.               |
      | deposit  | 501           | You only have 500 in your wallet.       |
      | withdraw | 1001          | You only have 1000 in the bank.         |

  Scenario: Locked coins cannot be deposited
    Given "Kael" has 400 coins locked in an open trade
    When "U1" runs "/deposit 200"
    Then the reply is "You only have 100 free in your wallet."

  Scenario: Concurrent spends cannot overdraw
    When "U1" sends "/deposit 500" and "/deposit 500" at the same moment
    Then exactly one deposit succeeds
    And "Kael" has wallet 0 and bank 1500

  Scenario: Balances always match the ledger
    Given any sequence of deposits, withdrawals, quest rewards and trades for "Kael"
    Then wallet plus bank equals the sum of "Kael"'s ledger entries

  Scenario: Propose a trade
    Given "Kael" owns an unequipped "Iron gloves"
    When "U1" proposes a trade to "U2" offering "Iron gloves" and 100 coins for 150 coins
    Then a trade in state "proposed" exists
    And "Iron gloves" and 100 of "Kael"'s wallet coins are locked
    And "U2" is asked to accept or decline

  Scenario: Both accept and the trade completes
    Given an open trade where "Kael" offers "Iron gloves" and 100 coins and "Rin" offers 150 coins
    When "U1" accepts and "U2" accepts
    Then "Rin" owns "Iron gloves"
    And "Kael" has wallet 550 and "Rin" has wallet 150
    And the trade is "completed"
    And ledger entries with reason "trade" are written for both sides

  Scenario: Changing an offer resets acceptance
    Given "U2" has accepted the open trade
    When "U1" adds 50 coins to their offer
    Then "U2" is no longer marked as accepted

  Scenario: Decline and cancel unlock everything
    Given an open trade where "Kael" offers "Iron gloves"
    When "U2" declines
    Then the trade is "declined"
    And "Iron gloves" is unlocked

  Scenario: Trades expire
    Given an open trade last changed at "2026-12-03T12:00:00Z"
    When the time passes "2026-12-03T12:05:00Z"
    Then the trade is "expired"
    And all offered coins and items are unlocked

  Scenario Outline: Invalid trades
    When "U1" proposes a trade <setup>
    Then no trade is created
    And the reply is "<reply>"

    Examples:
      | setup                                         | reply                                        |
      | to themselves                                 | You can't trade with yourself.               |
      | to a user with no profile                     | They haven't awakened.                       |
      | offering 600 coins                            | You only have 500 free in your wallet.       |
      | offering bank coins                           | Only wallet coins can be traded.             |
      | offering an equipped item                     | Unequip that item before trading it.         |
      | offering an item already in another trade     | That item is already in another trade.       |
      | offering nothing and asking for nothing       | A trade needs at least one coin or item.     |

  Scenario: Ownership is re-checked on completion
    Given an open trade where "Kael" offers "Iron gloves"
    And "Iron gloves" no longer belongs to "Kael" because his profile was deleted
    When "U2" accepts
    Then the trade is "cancelled"
    And nothing changes hands

  Scenario: Only the two traders can act on a trade
    Given an open trade between "U1" and "U2"
    When user "U3" presses accept on it
    Then the reply is "This trade isn't yours."
