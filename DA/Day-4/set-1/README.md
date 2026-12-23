# Day 4 – Set 1 – Digital Wallet Application – Mid-Sprint Change

**Set 1 – Digital Wallet Application – Mid-Sprint Change**

**ASSUMED DATA: The assignment refers to a 'supplied' backlog / completed-points table that is not in the document. The 7 sprint stories below are the ones created in JIRA (WAL4-1 to WAL4-7); the other backlog items and the burndown numbers are assumed. If your trainer gave real data, replace the numbers (the method stays the same).**

## Task 1 – Velocity, Sprint Backlog and Sprint Goal

Average velocity = (21 + 24 + 23) / 3 = 68 / 3 = 22.67, about 23 points. The team commits about 23 points.

| JIRA key | Story | Points | Selected for sprint |
| --- | --- | --- | --- |
| WAL4-1 | User login | 3 | Yes |
| WAL4-2 | View wallet balance | 2 | Yes |
| WAL4-3 | Add money to wallet | 5 | Yes |
| WAL4-4 | Transfer money | 5 | Yes |
| WAL4-5 | Transaction history | 3 | Yes |
| WAL4-6 | Transaction receipt | 3 | Yes |
| WAL4-7 | Wallet profile | 2 | Yes |
| – | KYC document upload | 8 | No |
| – | Biometric login | 5 | No |
| – | Download statement PDF | 5 | No |
| – | Scan QR to pay | 8 | No |

Selected: 3 + 2 + 5 + 5 + 3 + 3 + 2 = 23 points, matching the average velocity of 22.67.

**Sprint Goal (measurable)**

By Day 10, a registered user can log in, view the wallet balance, add money, transfer money to another wallet and see the transaction history; 100% of the acceptance tests for these stories pass and no critical defect is open.

## Task 2 – Task Breakdown (hours) and Sprint Board

| Story | Task | Owner | Hours | Board status (Day 3) |
| --- | --- | --- | --- | --- |
| WAL4-3 Add money to wallet | Design UPI top-up flow and API contract | Dev 1 | 3 | Done |
| WAL4-3 Add money to wallet | Build top-up API | Dev 1 | 8 | Done |
| WAL4-3 Add money to wallet | Build top-up UI | Dev 1 | 6 | In Progress |
| WAL4-3 Add money to wallet | Integrate UPI sandbox | Dev 1 | 6 | In Progress |
| WAL4-3 Add money to wallet | Unit and integration tests | Dev 1 | 5 | To Do |
| WAL4-3 Add money to wallet | Code review and fixes | Dev 1 | 2 | To Do |
| WAL4-5 Transaction history | Transaction query with pagination | Dev 2 | 4 | Done |
| WAL4-5 Transaction history | History API endpoint | Dev 2 | 5 | In Progress |
| WAL4-5 Transaction history | History list screen | Dev 2 | 6 | To Do |
| WAL4-5 Transaction history | Tests | Dev 2 | 4 | To Do |
| WAL4-5 Transaction history | Code review | Dev 2 | 2 | To Do |
| WAL4-4 Transfer money | Receiver and balance validation rules | Dev 3 + Dev 4 | 4 | To Do |
| WAL4-4 Transfer money | Atomic debit/credit transfer API | Dev 3 + Dev 4 | 10 | To Do |
| WAL4-4 Transfer money | Transfer UI | Dev 3 + Dev 4 | 8 | To Do |
| WAL4-4 Transfer money | Transfer notification | Dev 3 + Dev 4 | 3 | To Do |
| WAL4-4 Transfer money | Daily limit and fraud checks | Dev 3 + Dev 4 | 5 | To Do |
| WAL4-4 Transfer money | Tests | Dev 3 + Dev 4 | 8 | To Do |
| WAL4-4 Transfer money | Review and merge | Dev 3 + Dev 4 | 3 | To Do |

Totals: Add money = 30h, Transaction history = 21h, Transfer money = 41h (92h for the three stories).

## Task 3 – Daily Stand-up (Day 3)

| Team member | Yesterday | Today | Impediment |
| --- | --- | --- | --- |
| Dev 1 (Add money) | Finished the UPI API contract and the top-up API skeleton. | Build the top-up UI and start the sandbox integration. | UPI sandbox credentials not yet received. |
| Dev 2 (Transaction history) | Completed the transaction query with pagination. | Build the history API endpoint. | None. |
| Dev 3 (Transfer money) | Finished View wallet balance (WAL4-2) and fixed its review comments. | Start the receiver and balance validation rules for Transfer money. | Need the Product Owner to confirm the daily transfer limit. |

## Task 4 – Re-prioritisation after the Refund-to-Wallet Request (Day 4)

| Action | Item | Points | Reason |
| --- | --- | --- | --- |
| ADDED | R1 – Refund to wallet (new Must) | 5 | Business request; it credits the wallet, so it fits the sprint theme. |
| REMOVED | WAL4-6 – Transaction receipt (back to the top of the backlog) | 3 | Not part of the Sprint Goal; not started; a nice-to-have on top of history. |
| REMOVED | WAL4-7 – Wallet profile (back to the backlog) | 2 | Not part of the Sprint Goal; not started; lowest priority. |
| UNCHANGED | WAL4-1, 2, 3, 4, 5 | 18 | Directly serve the Sprint Goal. |

Net sprint size stays at 23 points (18 kept + 5 for R1). The Sprint Goal is unchanged.

**Who decides: the Product Owner decides priority and what is added or removed; the Developers decide whether the new item fits their capacity and estimate it; the Scrum Master facilitates and protects the Sprint Goal; the business requester proposes but does not decide.**

## Task 5 – Burndown (10 days)

**ASSUMED DATA: completed-points table**

| Day | Points completed | Remaining (end of day) | Ideal remaining | Note |
| --- | --- | --- | --- | --- |
| 1 | 0 | 23 | 20.7 | Sprint starts |
| 2 | 3 | 20 | 18.4 | User login done |
| 3 | 2 | 18 | 16.1 | Wallet balance done |
| 4 | 0 | 18 | 13.8 | R1 added, receipt and profile removed (net 0) |
| 5 | 0 | 18 | 11.5 |  |
| 6 | 5 | 13 | 9.2 | Add money done |
| 7 | 3 | 10 | 6.9 | Transaction history done |
| 8 | 5 | 5 | 4.6 | Refund (R1) done |
| 9 | 0 | 5 | 2.3 |  |
| 10 | 5 | 0 | 0.0 | Transfer money done |

![Burndown chart](burndown.png)

Interpretation: the actual line stays above the ideal line from Day 3 to Day 5, so the team is behind plan early in the sprint. Days 4 and 5 are flat because the refund request was analysed and swapped in (5 points in, 5 out) and the larger stories were still in progress. Days 6 to 8 recover the delay as three stories finish, but the last 5-point story (Transfer money) is finished only on Day 10, which leaves no buffer. Action: slice large stories, test continuously and limit work in progress so value finishes earlier.

## Task 6 – Retrospective and DoD → Pipeline Mapping

| What went well | What to improve |
| --- | --- |
| Team handled the mid-sprint change calmly; the PO decided quickly. | Transfer money was left to the end; Day 10 was risky. |
| The Sprint Goal was protected by swapping equal-size work. | UPI sandbox credentials arrived late and blocked Add money. |
| Daily stand-ups surfaced impediments early. | Refund rules were unclear until Day 5; refinement was too shallow. |

| Action item | Owner | Due |
| --- | --- | --- |
| Split any story above 5 points during refinement before it enters a sprint. | Product Owner + Tech Lead | Before Sprint 2 planning |
| Request third-party sandbox credentials at least 3 days before the sprint starts. | Scrum Master | Sprint 2, Day 1 |

**Definition of Done mapped to the build pipeline**

| DoD item | Pipeline stage | Gate / evidence |
| --- | --- | --- |
| Code compiles; no lint errors | Build | CI build and linter pass on every push |
| Unit and integration tests pass, coverage threshold met | Test | Test report; coverage ≥ 80% (assumed target) |
| Security scan, no critical defects | Test | SAST/dependency scan clean |
| Peer review approved | Review | Pull request needs ≥ 1 approval |
| Merged and deployed to staging | Merge | Merge to main triggers deploy; smoke tests green |

Because each DoD item is a pipeline gate, 'Done' is checked automatically and cannot be skipped.

## Impediment Log

| ID | Date | Description | Impact | Owner | Status |
| --- | --- | --- | --- | --- | --- |
| IMP-1 | Day 3 | UPI sandbox credentials not received | Add money (WAL4-3) integration blocked | Scrum Master | Resolved Day 4 (vendor issued credentials) |
| IMP-2 | Day 4 | Refund rules (partial/full, time limit) unclear | R1 cannot be estimated | Product Owner | Resolved Day 5 (rules documented) |

## JIRA Evidence

- Sprint plan before the change (7 stories, 23 points): jira-sprint-plan.png
- Re-prioritisation after the refund request (R1 = WAL4-8 in; WAL4-6 and WAL4-7 out): jira-scope-change.png
- Sprint backlog with stories and sub-tasks after the change: jira-backlog.png
- Board during the sprint: jira-board.png
- Impediment flagged on WAL4-3 Add money (UPI sandbox credentials): jira-impediment.png
- Burndown chart: burndown.png

## Submission

- README.md (sprint backlog, impediment log, burndown, retrospective, pipeline mapping)
- burndown.png
- jira-sprint-plan.png
- jira-scope-change.png
- jira-backlog.png
- jira-board.png
- jira-impediment.png

