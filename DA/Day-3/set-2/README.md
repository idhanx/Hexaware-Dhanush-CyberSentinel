# Day 3 – Set 2 – Insurance Claims Portal

## Product Vision

Build a secure insurance portal where customers can submit claims,
upload documents, track claim progress and receive settlement notifications.

## Waterfall vs Agile

| Waterfall                  | Agile                          |
| -------------------------- | ------------------------------ |
| Sequential phases          | Iterative development          |
| Requirements defined early | Requirements refined regularly |
| Feedback at milestones     | Frequent feedback              |
| Formal change control      | Backlog reprioritisation       |

Agile allows insurance staff and customers to review working features
frequently and improve claim forms and notifications throughout development.

## Epics

1. Claim Registration
2. Document Upload
3. Claim Tracking
4. Settlement Notifications

## INVEST Review

I = Independent
N = Negotiable
V = Valuable
E = Estimable
S = Small
T = Testable

| Story | I   | N   | V   | E   | S   | T   |
| ----- | --- | --- | --- | --- | --- | --- |
| US01  | Y   | Y   | Y   | Y   | Y   | Y   |
| US02  | Y   | Y   | Y   | Y   | Y   | Y   |
| US03  | Y   | Y   | Y   | Y   | Y   | Y   |
| US04  | Y   | Y   | Y   | Y   | Y   | Y   |
| US05  | Y   | Y   | Y   | Y   | Y   | Y   |
| US06  | Y   | Y   | Y   | Y   | Y   | Y   |
| US07  | Y   | Y   | Y   | Y   | Y   | Y   |
| US08  | Y   | Y   | Y   | Y   | Y   | Y   |
| US09  | Y   | Y   | Y   | Y   | Y   | Y   |
| US10  | Y   | Y   | Y   | Y   | Y   | Y   |
| US11  | Y   | Y   | Y   | Y   | Y   | Y   |
| US12  | Y   | Y   | Y   | Y   | Y   | Y   |

Review assumes the scope and acceptance criteria are agreed.
Some stories depend on existing claim or document data.

## Splitting an Oversized Story

Original story
As a customer, I want to submit, save, resume and manage claims
so that I can complete the entire claims process.

Problem
The story contains several customer outcomes and is too large.

Split into

- US01 – Submit a new claim
- US03 – Save claim as draft
- US04 – Resume a saved claim

Each story provides a distinct customer outcome.

## Acceptance Criteria

### US01 – Submit a New Claim

Given all required claim details are valid
When the customer submits the claim
Then the system creates a claim and displays its reference.

### US02 – Validate Mandatory Details

Given a required field is empty
When the customer submits the claim
Then the system highlights the missing field and blocks submission.

### US03 – Save Claim Draft

Given the customer has entered partial claim details
When the customer selects Save Draft
Then the system saves the draft for that customer.

### US04 – Resume Claim

Given the customer has a saved draft
When the customer opens it
Then the system displays the saved details for editing.

## Planning Poker

Example simulated votes

| Story | Votes         | Final points |
| ----- | ------------- | -----------: |
| US01  | 5, 5, 3, 8, 5 |            5 |
| US02  | 3, 3, 2, 3, 3 |            3 |
| US03  | 3, 3, 5, 3, 3 |            3 |
| US04  | 2, 2, 3, 2, 2 |            2 |
| US05  | 5, 5, 8, 5, 5 |            5 |
| US06  | 3, 3, 2, 3, 3 |            3 |
| US07  | 3, 3, 5, 3, 3 |            3 |
| US08  | 2, 2, 1, 2, 2 |            2 |
| US09  | 3, 3, 5, 3, 3 |            3 |
| US10  | 3, 3, 2, 3, 3 |            3 |
| US11  | 3, 3, 5, 3, 3 |            3 |
| US12  | 5, 5, 3, 5, 5 |            5 |
| Total |               |           40 |

### Outlier Discussion

US01 received an 8-point vote because of potential duplicate detection.
The 3-point vote assumed existing validation services.
The agreed scope includes basic validation and claim creation.
The final estimate is 5 points.

### Reference Story

US02 is the reference story at 3 points.
It requires field validation, error messages and testing.

## Scrum Roles, Events and Artifacts

### Roles

- Product Owner – Orders the backlog.
- Scrum Master – Coaches the team and helps remove impediments.
- Developers – Deliver usable increments.

### Events

- Sprint Planning – Establish the goal and plan the work.
- Daily Scrum – Inspect progress and adapt the plan.
- Sprint Review – Inspect the outcome with stakeholders.
- Sprint Retrospective – Identify improvements.

### Artifacts

- Product Backlog – Ordered list of product work.
- Sprint Backlog – Sprint Goal, selected work and delivery plan.
- Increment – Usable work meeting the Definition of Done.

## Definition of Done

A story is Done only when all of the following are true:

- Code is written and peer-reviewed (pull request approved).
- Unit tests are written and pass.
- All Given / When / Then acceptance criteria pass, including validation failure cases.
- Customer data (policy number, claim details, documents) is validated and not written to logs.
- The build pipeline is green and the change is merged to the main branch.
- The story is deployed to the test environment and verified by QA.
- No critical or high-severity defects remain open.
- Documentation and release notes are updated where needed.
- The Product Owner accepts the story at Sprint Review.

Story states on the JIRA board: To Do, In Progress, In Review, Done.
The Definition of Done is attached in JIRA (description of INS3-1): jira-dod.png.

## JIRA Evidence

- Backlog (4 epics, 12 stories, 40 points): jira-backlog.png
- Board with the four states: jira-board.png
- Definition of Done in JIRA: jira-dod.png

## Submission

- backlog.md
- dor-dod.md
- jira-backlog.png
- jira-board.png
- jira-dod.png
