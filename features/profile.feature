Feature: Profile
  A Fluxer user has at most one profile, and can delete it.

  Background:
    Given the bot is running
    And the current time is "2026-12-03T12:00:00Z"

  Scenario: Create a profile
    Given user "U1" has no profile
    When "U1" runs "/awaken" with name "Kael"
    Then a profile named "Kael" exists for "U1"
    And it has exactly one starter power
    And every stat is at tier "Peak" value 1
    And its wallet and bank are both 0
    And the reply shows the status window

  Scenario: Name defaults to the display name
    Given user "U1" has no profile
    And "U1" has display name "Chen"
    When "U1" runs "/awaken" with no name
    Then a profile named "Chen" exists for "U1"

  Scenario: Only one profile per user
    Given user "U1" has a profile named "Kael"
    When "U1" runs "/awaken" with name "Other"
    Then no new profile is created
    And the reply is "You have already awakened."

  Scenario Outline: Invalid names are rejected
    Given user "U1" has no profile
    When "U1" runs "/awaken" with name "<name>"
    Then no profile is created
    And the reply is "<reply>"

    Examples:
      | name                              | reply                                                |
      | K                                 | Names must be 2 to 32 characters.                    |
      | ThisNameIsWayTooLongToBeAllowedOk | Names must be 2 to 32 characters.                    |
      | Kael<script>                      | Names can only use letters, digits, spaces and hyphens. |
      | (a blocklisted word)              | That name isn't allowed.                             |

  Scenario: Two awaken commands at the same time create one profile
    Given user "U1" has no profile
    When "U1" sends "/awaken" twice at the same moment
    Then exactly one profile exists for "U1"

  Scenario: Delete asks for confirmation first
    Given user "U1" has a profile named "Kael"
    When "U1" runs "/profile delete"
    Then the profile still exists
    And the reply asks to type "Kael" to confirm within 60 seconds

  Scenario: Confirmed delete removes everything
    Given user "U1" has a profile named "Kael" with items, coins, quest progress and skills
    When "U1" runs "/profile delete" and confirms with "Kael"
    Then no profile exists for "U1"
    And no items, wallet, bank, ledger entries, quest progress, skills or stats remain for it
    And the reply is "Your profile has been deleted."

  Scenario: Wrong or late confirmation does nothing
    Given user "U1" has a profile named "Kael"
    When "U1" runs "/profile delete" and confirms with "kale"
    Then the profile still exists
    When "U1" runs "/profile delete" and confirms with "Kael" after 61 seconds
    Then the profile still exists
    And the reply is "Delete timed out. Nothing was changed."

  Scenario: Deleting cancels open trades
    Given user "U1" has a profile with an open trade with "U2"
    When "U1" deletes their profile
    Then the trade is "cancelled"
    And everything "U2" offered is unlocked and still theirs

  Scenario: Cooldown before awakening again
    Given user "U1" deleted their profile at "2026-12-03T12:00:00Z"
    When "U1" runs "/awaken" at "2026-12-04T11:59:00Z"
    Then no profile is created
    And the reply says they can awaken again in 1 minute
    When "U1" runs "/awaken" at "2026-12-04T12:00:00Z"
    Then a profile exists for "U1"

  Scenario: Commands without a profile
    Given user "U1" has no profile
    When "U1" runs "/status"
    Then the reply is "Awaken first with /awaken."
