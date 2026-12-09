Feature: Facility lost and found
  Background:
    Given the library and sports desk have found-item listings

  Scenario: Visitors search only available public records
    When I search for "umbrella"
    Then I see "Navy umbrella"
    And I do not see "Gym bag"
    And I do not see "Silver initials"
    When I search for "wallet"
    Then I see "No results"

  Scenario: A member submits a claim and sees its status
    Given I sign in as "member@example.test"
    When I claim the library umbrella
    Then I see "Claim submitted."
    And I see "Submitted"
    And I do not see "Demo proof"
    And I do not see "fictional@example.test"
    When I search for "umbrella"
    Then I see "No results"
    When I attempt another claim directly
    Then the response status is 409

  Scenario: Local staff approve and confirm collection
    Given the umbrella has a submitted claim
    And I sign in as "library@example.test"
    When I open the staff claim
    Then I see "Demo proof"
    And I see "fictional@example.test"
    When I press "Approve claim"
    Then I see "Claim approved."
    When I press "Confirm collection"
    Then I see "Collection confirmed."
    When I attempt collection again directly
    Then the response status is 409

  Scenario: Staff from another facility cannot read or act on the claim
    Given the umbrella has a submitted claim
    And I sign in as "sports@example.test"
    Then I see "Gym bag"
    And I do not see "Navy umbrella"
    When I open the staff claim
    Then the response status is 404
    And I do not see "Demo proof"
    When I attempt collection again directly
    Then the response status is 404
    And the umbrella remains pending

  Scenario: A member cannot directly access a staff claim
    Given the umbrella has a submitted claim
    And I sign in as "member@example.test"
    When I open the staff claim
    Then the response status is 403
    And I do not see "Demo proof"
    When I attempt collection again directly
    Then the response status is 403
    And the umbrella remains pending

  Scenario: Staff reject a claim and make the listing available
    Given the umbrella has a submitted claim
    And I sign in as "library@example.test"
    When I open the staff claim
    And I press "Reject claim"
    Then I see "listing is available again"
    When I search for "umbrella"
    Then I see "Navy umbrella"

  Scenario: Staff add and edit a found item
    Given I sign in as "library@example.test"
    When I add and edit a found item at my facility
    Then I see "Item updated."
    When I search for "Canvas pouch"
    Then I see "Canvas pouch"
    And I do not see "Initials inside the lining"
