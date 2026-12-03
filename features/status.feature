Feature: Status window
  A player can view their stats, skills and progress, without seeing hidden numbers.

  Scenario: View own status
    Given user "U1" has a profile named "Kael"
    And "Kael" has stat "Str" at tier "Peak" value 7
    And "Kael" has skill "Peak Human Endurance" at rank "Novice" skill level 4
    When "U1" runs "/status"
    Then the reply shows name "Kael", level, each stat with its tier and value, and each skill with its rank
    And "Peak Human Endurance" shows progress "4/10" towards "Intermediate"
    And the reply shows equipped items and current injuries
    And the reply shows wallet and bank balances
    And the reply is only visible to "U1"

  Scenario: Hidden proficiency never appears
    Given "Kael" has hidden proficiency 87 towards "Pain Suppression"
    When "U1" runs "/status"
    Then the reply does not mention "Pain Suppression"
    And the reply contains no proficiency numbers

  Scenario: Mastered skill progress
    Given "Kael" has skill "Peak Human Strength" at rank "Mastered"
    When "U1" runs "/status"
    Then "Peak Human Strength" shows "Mastered" with no progress bar

  Scenario: Stat at 20 shows the next tier
    Given "Kael" has stat "Con" at tier "Peak" value 20
    When "U1" runs "/status"
    Then "Con" shows "Peak 20, next: Enhanced"

  Scenario: Injuries with time left
    Given "Kael" has a "major" "blunt" injury on "left arm" healing at "2026-12-04T12:00:00Z"
    And the current time is "2026-12-03T12:00:00Z"
    When "U1" runs "/status"
    Then the injuries list shows "Left arm: major blunt, heals in 24h"

  Scenario: View someone else's public status
    Given user "U2" has a profile named "Rin"
    When "U1" runs "/status @U2"
    Then the reply shows "Rin"'s name, level, stat tiers and skill ranks
    And it does not show "Rin"'s balances, inventory or injuries

  Scenario: Someone without a profile
    Given user "U3" has no profile
    When "U1" runs "/status @U3"
    Then the reply is "They haven't awakened."

  Scenario: Share own status publicly
    When "U1" runs "/status share"
    Then the public reply shows the same fields as viewing someone else's status
