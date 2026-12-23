# Day 4 – Set 2 – Airline Web Check-in – Blocked Dependency

**Set 2 – Airline Web Check-in – Blocked Dependency**

**ASSUMED DATA: The assignment does not include a backlog for this set. The 10 sprint stories below are the ones created in JIRA (AIR4-1 to AIR4-10); the next-sprint stories, names and times in the stand-up are assumed. If your trainer gave real data, replace the numbers (the method stays the same).**

## Task 1 – Capacity

Capacity = 6 members × 8 days × 70% focus factor = 33.6 person-days. With roughly 1 story point per person-day (team calibration assumed), the ceiling is about 33 points (never commit above capacity).

The team commits 31 points, about 8% below the ceiling, because the seat-upgrade story depends on an external payment-gateway sandbox and carries extra risk.

## Task 2 – Sprint Goal, Stories and Definition of Ready

**Sprint Goal: passengers can complete web check-in end to end – find their booking, verify their details, choose or upgrade a seat, confirm the check-in and download a boarding pass.**

| JIRA key | Story | Points |
| --- | --- | --- |
| AIR4-1 | Search existing booking | 3 |
| AIR4-2 | Verify passenger details | 3 |
| AIR4-3 | Confirm web check-in | 5 |
| AIR4-4 | Download boarding pass | 3 |
| AIR4-5 | Select available seat | 3 |
| AIR4-6 | Purchase seat upgrade | 5 |
| AIR4-7 | View baggage allowance | 2 |
| AIR4-8 | Receive check-in confirmation | 3 |
| AIR4-9 | Change contact details | 2 |
| AIR4-10 | View check-in status | 2 |

Selected: 3 + 3 + 5 + 3 + 3 + 5 + 2 + 3 + 2 + 2 = 31 points (below the 33.6 capacity).

**Definition of Ready check**

| Story | Clear story | Acceptance criteria | Estimated | Dependencies known | Result |
| --- | --- | --- | --- | --- | --- |
| AIR4-1 Search existing booking | ✓ | ✓ | ✓ (3) | ✓ | Ready |
| AIR4-2 Verify passenger details | ✓ | ✓ | ✓ (3) | ✓ | Ready |
| AIR4-3 Confirm web check-in | ✓ | ✓ | ✓ (5) | ✓ | Ready |
| AIR4-4 Download boarding pass | ✓ | ✓ | ✓ (3) | ✓ | Ready |
| AIR4-5 Select available seat | ✓ | ✓ | ✓ (3) | ✓ seat inventory API | Ready |
| AIR4-6 Purchase seat upgrade | ✓ | ✓ | ✓ (5) | ✓ payment-gateway sandbox (at risk) | At risk |
| AIR4-7 View baggage allowance | ✓ | ✓ | ✓ (2) | ✓ | Ready |
| AIR4-8 Receive check-in confirmation | ✓ | ✓ | ✓ (3) | ✓ email service | Ready |
| AIR4-9 Change contact details | ✓ | ✓ | ✓ (2) | ✓ | Ready |
| AIR4-10 View check-in status | ✓ | ✓ | ✓ (2) | ✓ | Ready |

AIR4-6 passes the DoR but is flagged because its payment dependency is external.

## Task 3 – Impediment Log and Removal by the Scrum Master

| Field | Detail |
| --- | --- |
| ID | IMP-01 |
| Description | The payment-gateway sandbox is unavailable, so the seat-upgrade story (AIR4-6, 5 points) cannot be integrated or tested. |
| Impact | AIR4-6 (16% of the sprint) is at risk; the upgrade step of the Sprint Goal may be missed. |
| Owner | Scrum Master |
| Escalation path | Scrum Master → gateway vendor support → Delivery Manager → vendor account manager |
| Expected resolution | Within 24 hours of raising a priority ticket; decision point at the end of the next working day |
| Status | Open |

**How the Scrum Master removes it**

- Raise a priority ticket with the vendor support today and share logs; confirm the outage ETA.
- Escalate to the Delivery Manager and the vendor account manager if there is no response within 4 hours.
- Developers meanwhile build AIR4-6 against a stub/mock payment service (for example WireMock) so the upgrade UI and logic stay on track.
- Re-order work: pull forward stories with no dependency (AIR4-4, AIR4-7, AIR4-8, AIR4-9, AIR4-10).
- Inform the Product Owner of the risk; if unresolved by the decision point, the PO decides whether to move AIR4-6 to the next sprint.
- Record the outcome in the Retrospective and add 'sandbox availability confirmed' to the DoR for stories with external dependencies.
## Task 4 – Refinement of Next Sprint's Top Five Stories

| Story | Points before | Action | Points after |
| --- | --- | --- | --- |
| N1 Group check-in for a family | 13 | Too big – split vertically into N1a add family members (5), N1b adjacent seat allocation (5), N1c group boarding pass (3) | 5 + 5 + 3 |
| N2 Check-in reminder email | 3 | Clarified acceptance criteria | 3 |
| N3 Online baggage prepayment | 5 | Re-estimated after the gateway risk is known | 5 |
| N4 Seat-map accessibility | 5 | Re-estimated: screen-reader work discovered | 8 |
| N5 Change seat after check-in | 3 | No change | 3 |

The oversized story N1 was split vertically, so each slice delivers working value and fits within one sprint.

## Task 5 – Sprint Review Agenda and Demo Script

| Time | Agenda item |
| --- | --- |
| 0–5 min | Welcome, Sprint Goal and what was committed |
| 5–25 min | Demo against acceptance criteria |
| 25–35 min | Impediment story: AIR4-6 status and plan |
| 35–45 min | Stakeholder feedback |
| 45–55 min | Backlog update and next sprint outlook |

| Step | Demo action (against acceptance criteria) | Expected result |
| --- | --- | --- |
| 1 | Search a booking by reference and last name (AIR4-1) | Booking shown; an invalid reference shows an error |
| 2 | Verify passenger details (AIR4-2) | Details accepted; a missing field is flagged |
| 3 | Open the seat map and pick 14C (AIR4-5) | Seat reserved; an occupied seat cannot be selected |
| 4 | View the baggage allowance (AIR4-7) | Allowance for the fare is displayed |
| 5 | Purchase a seat upgrade using the mock gateway (AIR4-6) | Payment success shows the new seat; failure keeps the original seat |
| 6 | Confirm web check-in (AIR4-3) and see the status (AIR4-10) | Status changes to Checked in |
| 7 | Download the boarding pass (AIR4-4) and view the confirmation (AIR4-8) | Boarding pass PDF opens; confirmation message/email is received |

## Task 6 – Asynchronous Written Stand-up (Two Time Zones)

Format: each member posts in the team channel by 10:00 local time (Team A: Bengaluru IST, Team B: London GMT) using Yesterday / Today / Blockers.

| Member (zone) | Yesterday | Today | Blockers / needs |
| --- | --- | --- | --- |
| Priya (IST) | Finished AIR4-5 seat-map UI; merged PR #41. | Start AIR4-7 baggage allowance; review PR #44. | None. |
| Rahul (IST) | Built the AIR4-6 upgrade UI against the mock gateway. | Write AIR4-6 unit tests. | Real gateway sandbox still down (IMP-01). |
| Tom (GMT) | Reviewed the AIR4-1 PR; fixed 2 defects. | Test AIR4-2 passenger verification. | Need the privacy checklist from compliance – @Priya please share. |
| Emma (GMT) | Prepared the AIR4-4 boarding-pass template. | Implement AIR4-4 PDF generation. | None. |

| Aspect | Live stand-up | Async written stand-up |
| --- | --- | --- |
| Time | Fixed 15 min; hard across time zones | Post at a convenient local time |
| Interaction | Immediate questions, instant discussion | Delayed replies (hours); needs @mentions |
| Record | Not recorded unless noted | Searchable written history |
| Risk | Dominated by loud voices; late joiners miss it | Can become a status report; blockers may be missed |
| Best for | Co-located teams or overlapping hours | Distributed teams with little overlap; keep a short live sync for blockers |

## JIRA Evidence

- Sprint plan with the 10 selected stories (31 points): jira-backlog.png
- Board during the sprint: jira-board.png
- Impediment flagged on AIR4-6 (payment-gateway sandbox): jira-impediment.png

## Submission

- README.md (impediment log, sprint plan, review agenda, async stand-up)
- jira-backlog.png
- jira-board.png
- jira-impediment.png

