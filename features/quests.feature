Feature: Quests
  Players get daily, weekly and timed event quests that reward coins, items and proficiency.

  Background:
    Given user "U1" has a profile named "Kael"
    And quest "Morning training" is daily with objective "train" x3 and reward 50 coins
    And quest "Weekly patrol" is weekly with objective "explore" x10 and reward 300 coins and item "Iron gloves"

  Scenario: List quests
    Given the current time is "2026-12-03T09:00:00Z"
    When "U1" runs "/quests"
    Then the reply lists "Morning training" with progress "0/3" and time left "15h"
    And it lists "Weekly patrol" with progress "0/10"

  Scenario: Actions advance progress
    When "Kael" records action "train" 2 times
    Then "Morning training" progress is "2/3"

  Scenario: Progress stops at the target
    When "Kael" records action "train" 5 times
    Then "Morning training" progress is "3/3"
    And "Morning training" is "completed"

  Scenario: Claim a completed quest
    Given "Morning training" is completed
    When "U1" runs "/quests claim Morning training"
    Then "Kael"'s wallet increases by 50
    And a ledger entry with reason "quest_reward" is written
    And "Morning training" is "claimed"

  Scenario: Item rewards go to the inventory
    Given "Weekly patrol" is completed
    When "U1" claims "Weekly patrol"
    Then "Kael" owns an unequipped "Iron gloves"

  Scenario: Cannot claim twice
    Given "Morning training" is claimed
    When "U1" runs "/quests claim Morning training"
    Then the wallet does not change
    And the reply is "You've already claimed that today."

  Scenario: Double click on claim pays once
    Given "Morning training" is completed
    When "U1" sends the claim twice at the same moment
    Then "Kael"'s wallet increases by exactly 50

  Scenario: Cannot claim an unfinished quest
    Given "Morning training" progress is "1/3"
    When "U1" claims "Morning training"
    Then the reply is "That quest isn't finished yet (1/3)."

  Scenario: Daily reset at midnight UTC
    Given "Morning training" progress is "2/3" on "2026-12-03"
    When the time passes "2026-12-04T00:00:00Z"
    Then "Kael" has a new "Morning training" with progress "0/3"

  Scenario: Actions just before and after reset
    When "Kael" records action "train" at "2026-12-03T23:59:59Z"
    And "Kael" records action "train" at "2026-12-04T00:00:00Z"
    Then the 2026-12-03 "Morning training" progress is "1/3"
    And the 2026-12-04 "Morning training" progress is "1/3"

  Scenario: Late claim grace period
    Given "Morning training" was completed on "2026-12-03" and not claimed
    When "U1" claims it at "2026-12-04T23:59:00Z"
    Then "Kael"'s wallet increases by 50
    When another unclaimed completed daily from "2026-12-01" is claimed on "2026-12-03"
    Then the reply is "That quest has expired."

  Scenario: Event quest outside its window
    Given quest "Gate surge" is an event from "2026-12-10T00:00:00Z" to "2026-12-12T00:00:00Z"
    And the current time is "2026-12-03T12:00:00Z"
    When "U1" runs "/quests"
    Then "Gate surge" is not listed

  Scenario: Quest progress is removed with the profile
    Given "Morning training" progress is "2/3"
    When "U1" deletes their profile
    Then no quest instances remain for "Kael"
