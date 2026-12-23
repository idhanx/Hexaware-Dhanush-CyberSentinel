# Day 3 – Set 3 – Hospital Appointment Booking Application

## 1. Product Vision

For patients who lose time phoning and queueing, the Hospital Appointment App
is a mobile application that lets them book, reschedule and cancel doctor
appointments and receive reminders. Unlike front-desk phone booking, it shows
real-time doctor availability and prevents double-booking, reducing waiting
time and missed appointments for the hospital group.

### Stakeholders and Scrum Role Mapping

| Stakeholder                                  | Interest                                   | Role mapping                                  |
| -------------------------------------------- | ------------------------------------------ | --------------------------------------------- |
| Hospital Operations / Patient Services Head  | Owns the business outcome and priorities   | Product Owner                                 |
| Delivery / Project Lead                      | Facilitates the team, removes impediments  | Scrum Master                                  |
| Mobile, backend and QA engineers             | Build and test the app                     | Developers                                    |
| Patients                                     | Primary users who book and cancel          | Customer                                      |
| Doctors                                      | Manage schedules and see appointments      | Customer (user)                               |
| Front-desk / reception staff                 | Handle walk-ins, affected by bookings      | Customer (user, consulted)                    |
| Hospital IT / compliance (patient privacy)   | Security and regulatory compliance         | Stakeholder consulted by the PO (not a role)  |

## 2. Epics and User Stories

| Epic                           | Description                                |
| ------------------------------ | ------------------------------------------ |
| Booking                        | Find a doctor and reserve a slot.          |
| Rescheduling and Cancellation  | Change or cancel bookings.                 |
| Reminders                      | Notify patients before their appointment.  |
| Doctor Schedule Management     | Doctors control their availability.        |

The 12 stories (US01–US12) with priority and points are in backlog.md. US01 is
HOSP3-1 in JIRA, US02 is HOSP3-2, and so on.

## 3. INVEST Review

I = Independent, N = Negotiable, V = Valuable, E = Estimable, S = Small, T = Testable.

| ID   | I   | N   | V   | E   | S   | T   |
| ---- | --- | --- | --- | --- | --- | --- |
| US01 | Yes | Yes | Yes | Yes | Yes | Yes |
| US02 | Yes | Yes | Yes | Yes | Yes | Yes |
| US03 | Yes | Yes | Yes | Yes | Yes | Yes |
| US04 | Yes | Yes | Yes | Yes | Yes | Yes |
| US05 | Yes | Yes | Yes | Yes | Yes | Yes |
| US06 | Yes | Yes | Yes | Yes | Yes | Yes |
| US07 | Yes | Yes | Yes | Yes | Yes | Yes |
| US08 | Yes | Yes | Yes | Yes | Yes | Yes |
| US09 | Yes | Yes | Yes | Yes | Yes | Yes |
| US10 | Yes | Yes | Yes | Yes | Yes | Yes |
| US11 | Yes | Yes | Yes | Yes | Yes | Yes |
| US12 | Yes | Yes | Yes | Yes | Yes | Yes |

### Stories rewritten after the first review

| Original story | Failed | Rewritten |
| -------------- | ------ | --------- |
| US01: Book an appointment, built only after doctor selection and slot display were finished | Independent | US01 takes a chosen doctor and slot as input and is built and tested against a seeded schedule, so it no longer waits for US02 and US03. |
| US05: Reschedule = cancel (US06) + book (US01) done by the same code | Independent, Small | US05 is limited to moving to another free slot as one atomic action: the old slot is released only after the new one is secured. |
| US07: Receive an appointment reminder (no timing given) | Testable, Estimable | Rewritten with a measurable rule: a push reminder is sent 24 hours before the appointment, and tested with a fake clock. |

## 4. Acceptance Criteria

### US01 – Book an Appointment

Scenario 1: Successful booking

```
Given Dr. Rao has a free slot at 10:00 tomorrow
When I select the slot and tap "Confirm"
Then the appointment is booked
And the slot becomes unavailable
And a confirmation is shown
```

Scenario 2 (negative): Slot already taken

```
Given another patient confirmed the 10:00 slot while I was viewing it
When I tap "Confirm"
Then the booking is rejected with "Slot already taken, please choose another"
And no appointment is created
And the updated free slots are displayed
```

Scenario 3: Overlapping appointment

```
Given I already have an appointment at 10:00 with another doctor
When I try to book a second one at 10:00
Then the app warns me of the clash and asks me to choose another time
```

### US04 – View Booking Confirmation

```
Given my booking succeeded
When the booking is saved
Then I see a confirmation with doctor, date, time and booking ID
```

### US06 – Cancel an Appointment

Scenario 1: Cancel in time

```
Given I have an appointment more than 2 hours from now
When I tap "Cancel" and confirm
Then the appointment status becomes "Cancelled"
And the slot is released
And I receive a cancellation message
```

Scenario 2 (negative): Late cancellation

```
Given my appointment starts in less than 2 hours
When I try to cancel
Then the app blocks it and shows "Please call the hospital to cancel"
```

Scenario 3: Already cancelled

```
Given the appointment is already cancelled
When I open it
Then the Cancel button is not shown
```

The 2-hour cancellation cut-off is an assumed policy and must be confirmed
with the Product Owner.

## 5. Prioritisation and Planning Poker

### Business Value vs Effort

Business value is scored 1–10 by the Product Owner. Effort is the story points.
Value per point is value divided by points. Quadrants: Quick win (value 7+,
points 3 or fewer), Major project (value 7+, points above 3), Fill-in (value
below 7, points 3 or fewer), Thankless (value below 7, points above 3).

| Rank | Story                          | Value | Points | Value per point | Quadrant      |
| ---: | ------------------------------ | ----: | -----: | --------------: | ------------- |
| 1    | US02 – View available slots    | 9     | 3      | 3.00            | Quick win     |
| 2    | US04 – View booking confirmation | 6   | 2      | 3.00            | Fill-in       |
| 3    | US09 – Set doctor availability | 9     | 3      | 3.00            | Quick win     |
| 4    | US03 – Select a doctor         | 8     | 3      | 2.67            | Quick win     |
| 5    | US06 – Cancel appointment      | 8     | 3      | 2.67            | Quick win     |
| 6    | US07 – Appointment reminder    | 7     | 3      | 2.33            | Quick win     |
| 7    | US10 – Block unavailable slots | 7     | 3      | 2.33            | Quick win     |
| 8    | US01 – Book an appointment     | 10    | 5      | 2.00            | Major project |
| 9    | US08 – Reminder preference     | 4     | 2      | 2.00            | Fill-in       |
| 10   | US11 – View doctor schedule    | 5     | 3      | 1.67            | Fill-in       |
| 11   | US12 – Update consultation hours | 5   | 3      | 1.67            | Fill-in       |
| 12   | US05 – Reschedule appointment  | 7     | 5      | 1.40            | Major project |

Total: 38 points.

Delivery order note: US01 has the highest business value (10) and is the core
booking flow, so it starts in the first sprint even though its value-per-point
ratio is lower than the quick wins. US01 also needs US02 and US03 to be usable,
so those three are planned together.

### Planning Poker Round

Reference story: US02 – View available slots = 3 points.

| Story | Initial votes | Final estimate |
| ----- | ------------- | -------------: |
| US01  | 3, 5, 5, 8, 5 | 5              |
| US06  | 2, 3, 3, 3, 5 | 3              |
| US08  | 1, 2, 2, 2, 3 | 2              |

For US01 the voter of 3 assumed a ready-made slot-locking component. The voter
of 8 was concerned about concurrent bookings for the "slot already taken"
case. The team agreed that concurrency control is required, so 5 was chosen.

### Story Point vs Hour

- An hour is an absolute measure of time and differs between people. A senior
  developer might take 4 hours and a junior 10 hours for the same work.
- A story point is a relative measure of size, combining effort, complexity
  and uncertainty compared with a reference story. It stays valid for the
  whole team.
- Points are used with velocity (points per sprint) to forecast delivery.
  Hours are used only for task planning inside a sprint.
- Example: US01 (5 points) is about 1.7 times as big as US02 (3 points). We
  do not claim that US01 equals 12 hours.

## 6. Jira Board, DoR and DoD

The Jira project (HOSP3) contains four epics and twelve stories.

- Total estimated points: 38
- Backlog screenshot: jira-backlog.png
- Board screenshot: jira-board.png
- Definition of Ready and Done in JIRA: jira-dor-dod.png
- Backlog: backlog.md
- Definition of Ready and Done: dor-dod.md

![JIRA backlog](jira-backlog.png)

![JIRA board](jira-board.png)

![DoR and DoD in JIRA](jira-dor-dod.png)

## Submission

- README.md
- backlog.md
- dor-dod.md
- jira-backlog.png
- jira-board.png
- jira-dor-dod.png
