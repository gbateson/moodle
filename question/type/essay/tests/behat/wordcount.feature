@qtype @qtype_essay @javascript
Feature: Test word count in an Essay question with plain text input
  As a student
  In order to meet word count settings
  I need to be able to see my word count as I type

  Background:
    Given the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
      | student1 | Student   | 1        | student0@example.com |
    And the following "courses" exist:
      | fullname | shortname | category |
      | Course 1 | C1        | 0        |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "question categories" exist:
      | contextlevel | reference | name           |
      | Course       | C1        | Test questions |
    And the following "questions" exist:
      | questioncategory | qtype | name | questiontext    | defaultmark | responseformat   |
      | Test questions   | essay | TF1  | First question  | 20          | plain            |
      | Test questions   | essay | TF2  | Second question | 20          | plain            |
      | Test questions   | essay | TF3  | Third question  | 20          | editorfilepicker |
    And the following "questions" exist:
      | questioncategory | qtype | name | questiontext    | defaultmark | responseformat | responserequired | minwordenabled | minwordlimit | maxwordenabled | maxwordlimit |
      | Test questions   | essay | TF4  | Fourth question | 20          | plain          | 1                | 1              | 3            | 1              | 5            |
      | Test questions   | essay | TF5  | Fifth question  | 20          | editor         | 1                | 1              | 0            | 1              | 5            |
    And the following "activities" exist:
      | activity | name   | intro              | course | idnumber | grade |
      | quiz     | Quiz 1 | Quiz 1 description | C1     | quiz1    | 20    |
      | quiz     | Quiz 2 | Quiz 2 description | C1     | quiz2    | 20    |
    And quiz "Quiz 1" contains the following questions:
      | question | page |
      | TF1      | 1    |
      | TF2      | 1    |
      | TF3      | 1    |
    And quiz "Quiz 2" contains the following questions:
      | question | page |
      | TF4      | 1    |
      | TF5      | 1    |
      | TF1      | 1    |

  Scenario: Essay question with Response format set to 'Plain text' shows word count during attempt
    Given I am on the "Quiz 1" "mod_quiz > View" page logged in as "student1"
    And I press "Attempt quiz"
    When I set the field "Answer text Question 1" to "Stamptown has a netflix special"
    Then I should see "5" in the "Question 1" "qtype_essay > plaintext wordcount"
    And I should see "0" in the "Question 2" "qtype_essay > plaintext wordcount"
    And I should see "0" in the "Question 3" "qtype_essay > editor wordcount"

  Scenario: Essay questions show word count during preview
    Given I am on the "Quiz 1" "mod_quiz > View" page logged in as "student1"
    And I press "Attempt quiz"
    And I set the field "Answer text Question 1" to "Stamptown has a netflix special"
    And I set the field "Answer text Question 3" to "Stamptown is the greatest show on earth"
    And I press "Finish attempt ..."
    And I press "Submit all and finish"
    When I click on "Submit all and finish" "button" in the "Submit all your answers and finish?" "dialogue"
    Then I should see "5" in the "Answer text Question 1" "qtype_essay > preview plaintext wordcount"
    And I should see "0" in the "Answer text Question 2" "qtype_essay > preview plaintext wordcount"
    And I should see "7" in the "Answer text Question 3" "qtype_essay > preview editor wordcount"

    When I am on the "Quiz 1" "mod_quiz > View" page logged in as "teacher1"
    And I follow "Attempts: 1"
    And I click on "Review attempt" "link" in the "Student 1" "table_row"
    Then I should see "5" in the "Answer text Question 1" "qtype_essay > preview plaintext wordcount"
    And I should see "0" in the "Answer text Question 2" "qtype_essay > preview plaintext wordcount"
    And I should see "7" in the "Answer text Question 3" "qtype_essay > preview editor wordcount"

  Scenario: Students see the word limits, and a warning as they type outside the limits
    Given I am on the "Quiz 2" "mod_quiz > View" page logged in as "student1"
    And I press "Attempt quiz"
    Then I should see "Word count should be at least 3 words and no more than 5 words." in the "Question 1" "question"
    And I should see "Word count should be no more than 5 words." in the "Question 2" "question"
    And I should not see "Word count should be" in the "Question 3" "question"
    And I should see "0 words" in the "Question 1" "qtype_essay > plaintext wordcount"
    And I should not see "This response is" in the "Question 1" "question"
    When I set the field "Answer text Question 1" to "One two"
    Then I should see "2 words" in the "Question 1" "qtype_essay > plaintext wordcount"
    And I should see "This response is shorter than the minimum required length of 3 words." in the "Question 1" "question"
    When I set the field "Answer text Question 1" to "One two three"
    Then I should see "3 words" in the "Question 1" "qtype_essay > plaintext wordcount"
    And I should not see "This response is" in the "Question 1" "question"
    When I set the field "Answer text Question 1" to "One two three four five six"
    Then I should see "6 words" in the "Question 1" "qtype_essay > plaintext wordcount"
    And I should see "This response is longer than the maximum allowed length of 5 words." in the "Question 1" "question"
    And I should not see "The word limit for this question is" in the "Question 1" "question"
    When I set the field "Answer text Question 2" to "<p>One two three four five six</p>"
    Then I should see "This response is longer than the maximum allowed length of 5 words." in the "Question 2" "question"
    When I set the field "Answer text Question 2" to "<p>One two three</p>"
    Then I should not see "This response is" in the "Question 2" "question"

  Scenario: The word limit warning is shown when returning to a question that is outside the limits
    Given I am on the "Quiz 2" "mod_quiz > View" page logged in as "student1"
    And I press "Attempt quiz"
    And I set the field "Answer text Question 1" to "One two three four five six seven"
    And I press "Finish attempt ..."
    When I click on "1" "link" in the "quizsummaryofattempt" "table"
    Then I should see "7 words" in the "Question 1" "qtype_essay > plaintext wordcount"
    And I should see "This response is longer than the maximum allowed length of 5 words." in the "Question 1" "question"
    And I should not see "The word limit for this question is" in the "Question 1" "question"

  @editor_atto
  Scenario: The word count and word limit warning are updated as students type in the Atto editor
    Given the following "user preferences" exist:
      | user     | preference | value |
      | student1 | htmleditor | atto  |
    And I am on the "Quiz 2" "mod_quiz > View" page logged in as "student1"
    And I press "Attempt quiz"
    And I should see "0 words" in the "Answer text Question 2" "qtype_essay > editor response wordcount"
    When I click on ".editor_atto_content" "css_element" in the "Question 2" "question"
    And I type "One two three four five six"
    Then I should see "6 words" in the "Answer text Question 2" "qtype_essay > editor response wordcount"
    And I should see "This response is longer than the maximum allowed length of 5 words." in the "Question 2" "question"
    When I press the backspace key
    And I press the backspace key
    And I press the backspace key
    Then I should see "5 words" in the "Answer text Question 2" "qtype_essay > editor response wordcount"
    And I should not see "This response is" in the "Question 2" "question"

  @editor_textarea
  Scenario: The word count and word limit warning are updated as students type in the plain text area editor
    Given the following "user preferences" exist:
      | user     | preference | value    |
      | student1 | htmleditor | textarea |
    And I am on the "Quiz 2" "mod_quiz > View" page logged in as "student1"
    And I press "Attempt quiz"
    And I should see "0 words" in the "Answer text Question 2" "qtype_essay > editor response wordcount"
    When I set the field "Answer text Question 2" to "<p>One two three four five six</p>"
    Then I should see "6 words" in the "Answer text Question 2" "qtype_essay > editor response wordcount"
    And I should see "This response is longer than the maximum allowed length of 5 words." in the "Question 2" "question"
    When I set the field "Answer text Question 2" to "<p>One two three</p>"
    Then I should see "3 words" in the "Answer text Question 2" "qtype_essay > editor response wordcount"
    And I should not see "This response is" in the "Question 2" "question"

  Scenario: The review page shows the word limits and the word count, and a warning only if the response is outside the limits
    Given I am on the "Quiz 2" "mod_quiz > View" page logged in as "student1"
    And I press "Attempt quiz"
    And I set the field "Answer text Question 1" to "One two three four five six seven"
    And I set the field "Answer text Question 2" to "<p>One two three</p>"
    And I press "Finish attempt ..."
    And I press "Submit all and finish"
    When I click on "Submit all and finish" "button" in the "Submit all your answers and finish?" "dialogue"
    Then I should see "Word count should be at least 3 words and no more than 5 words." in the "Question 1" "question"
    And I should see "Word count: 7 words" in the "Question 1" "question"
    And I should see "This response is longer than the maximum allowed length of 5 words." in the "Question 1" "question"
    And I should see "Word count should be no more than 5 words." in the "Question 2" "question"
    And I should see "Word count: 3 words" in the "Question 2" "question"
    And I should not see "This response is" in the "Question 2" "question"
