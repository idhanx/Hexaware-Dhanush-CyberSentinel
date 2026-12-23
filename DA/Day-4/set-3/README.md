# Day 4 – Set 3 – E-Learning Platform – Scope Change Handling

**Set 3 – E-Learning Platform – Scope Change Handling**

**ASSUMED DATA: The assignment does not include a backlog or completed-points table for this set. The 8 sprint stories below are the ones created in JIRA (LEARN4-1 to LEARN4-8); the status at Day 6 and the completed-points table are assumed. If your trainer gave real data, replace the numbers (the method stays the same).**

## Task 1 – Sprint Plan (velocity 30) and Sprint Goal

| JIRA key | Story | Points | In sprint |
| --- | --- | --- | --- |
| LEARN4-1 | User login | 3 | Yes |
| LEARN4-2 | Browse courses | 3 | Yes |
| LEARN4-3 | Enrol in course | 5 | Yes |
| LEARN4-4 | Watch lesson video | 5 | Yes |
| LEARN4-5 | Track learning progress | 5 | Yes |
| LEARN4-6 | Attempt course quiz | 5 | Yes |
| LEARN4-7 | View quiz results | 2 | Yes |
| LEARN4-8 | View learner profile | 2 | Yes |

Selected: 3 + 3 + 5 + 5 + 5 + 5 + 2 + 2 = 30 points = velocity of 30.

**Sprint Goal: by Day 10 a learner can log in, find and enrol in a course, watch lessons, track progress, attempt a quiz and see the results, with 100% of the acceptance tests for these stories passing.**

## Task 2 – Change-Impact Note: Certificate Download (Day 6, 5 points as requested)

| Question | Analysis |
| --- | --- |
| Status at Day 6 (assumed) | LEARN4-1, 2 and 3 done; LEARN4-4, 5 and 6 in progress; LEARN4-7 blocked (missing API contract); LEARN4-8 not started. |
| Is it needed for the Sprint Goal? | No – the certificate is not part of login, enrol, watch, track, quiz and results. |
| What can be swapped out | LEARN4-8 View learner profile (2 points, not started, not in the Sprint Goal) goes back to the Product Backlog. |
| What must wait | Branded certificate templates, sharing to social media and email delivery. A full certificate (5 points) does not fit without dropping goal work. |
| Proposal | Split the request: 'Certificate-lite' = download a PDF certificate for a course shown as 100% complete in LEARN4-5 (2 points) swaps with LEARN4-8 (2 points). The sprint stays at 30 points. |
| Dependency | Certificate-lite needs the course-completion flag from LEARN4-5, so it starts only after LEARN4-5 is done. |
| Goal protection | The Sprint Goal is unchanged. If LEARN4-4, 5 or 6 slip, Certificate-lite is dropped first. |
| Who decides | The Product Owner decides the swap; the Developers confirm the estimate and capacity; the Scrum Master protects the goal and the sprint. |

## Task 3 – Blocked Developer on a Missing API Contract

| Role | Statement |
| --- | --- |
| Developer (stand-up) | Yesterday: built the quiz-results screen layout (LEARN4-7) and the question navigation for LEARN4-6. Today: continue with the quiz timer. Impediment: the quiz-results API contract (endpoint, request and response fields) has not been provided, so I cannot finish the results screen. |
| Scrum Master follow-up | (1) Identify the API owner (assessment backend team) and contact them today. (2) Arrange a 30-minute contract session within 24 hours and agree a draft OpenAPI spec. (3) Ask the developer to code against a mock (Postman or JSON server) meanwhile. (4) Log it as an impediment with owner and ETA. (5) Escalate to the Engineering Manager if there is no draft within 24 hours. (6) Tell the PO that LEARN4-7 is at risk. |

## Task 4 – Velocity Calculation with an 80% Done Story

**ASSUMED DATA: completed-points table**

| Story | Points | Status at sprint end | Counted points |
| --- | --- | --- | --- |
| LEARN4-1 User login | 3 | Done | 3 |
| LEARN4-2 Browse courses | 3 | Done | 3 |
| LEARN4-3 Enrol in course | 5 | Done | 5 |
| LEARN4-4 Watch lesson video | 5 | Done | 5 |
| LEARN4-5 Track learning progress | 5 | Done | 5 |
| LEARN4-6 Attempt course quiz | 5 | 80% done (does not meet the DoD) | 0 |
| LEARN4-7 View quiz results | 2 | Done | 2 |
| Certificate-lite (replaced LEARN4-8) | 2 | Done | 2 |
| TOTAL | 30 |  | 25 |

**Sprint velocity = 25 points.**

How partially done work is counted: Scrum counts only work that meets the Definition of Done. LEARN4-6 is 80% complete (about 4 of its 5 points) but earns 0 points. It returns to the Product Backlog, is re-estimated for the remaining work (about 1 point) and carried into the next sprint, where only the remaining effort is planned. Counting partial credit would inflate velocity, hide risk and make forecasting unreliable; the last 20% (testing, integration, review) is often the hardest part.

## Task 5 – Retrospective (Start – Stop – Continue)

| Start | Stop | Continue |
| --- | --- | --- |
| Agreeing API contracts before the sprint starts | Starting new work while existing stories are unfinished | Daily stand-ups that surface blockers |
| Slicing stories to 5 points or fewer | Accepting mid-sprint changes without a swap | Pairing on complex stories |
| Running automated tests in the pipeline | Leaving testing to the last two days | Short, clear Sprint Goals |

**SMART action items**

| # | Action (Specific, Measurable) | Owner | Deadline (Time-bound) |
| --- | --- | --- | --- |
| 1 | Agree and publish API contracts (OpenAPI) for every story before it is accepted into a sprint; 100% of Sprint 2 stories have a linked contract. | Tech Lead | Before Sprint 2 planning |
| 2 | Keep every story in a sprint at 5 points or fewer and finish testing at least one day before the sprint ends; check at planning and on Day 8. | Product Owner | Sprint 2 planning |
| 3 | Add a unit-test and lint stage to the pipeline so that every pull request must pass; track the pass rate in the dashboard. | Scrum Master + DevOps | End of Sprint 2, Day 3 |

## Task 6 – How Automation Supports the Definition of Done

- Unit tests: prove each acceptance criterion automatically on every commit, so 'tested' is evidence, not opinion; regressions are caught within minutes.
- Linting and static analysis: enforce coding standards and flag bugs and security smells before human review, making reviews faster.
- Pipeline (CI/CD): builds, runs tests, scans and deploys to staging on every merge; a failed stage blocks the story from being 'Done'.
- Result: Done is consistent, repeatable and fast, which improves velocity reliability and lets the team release small increments confidently.
## JIRA Evidence

- Sprint plan before the change (8 stories, 30 points): jira-sprint-plan.png
- Sprint after the swap (Certificate-lite LEARN4-9 in, LEARN4-8 out, LEARN4-7 flagged): jira-backlog.png
- Board during the sprint, with the flagged blocked story: jira-board.png

## Submission

- README.md (sprint plan, change-impact note, velocity calculation, retrospective actions)
- jira-sprint-plan.png
- jira-backlog.png
- jira-board.png

