# Hospital Appointment Desk

The hospital desk searches patients, sorts the day's list by urgency and must stop a patient being booked twice in one slot.

Files: set3.py (all 5 tasks), output.txt.

## Run

```bash
python3 set3.py
```


---

# Set 3 - Hospital Appointment Desk

Run with `python3 set3.py`, output is saved in output.txt. The selection sort trace (task 2) is printed there too, I copied it below.

| Task | What I used | Time | Space | Why / result |
|---|---|---|---|---|
| 1 | linear search | O(n) | O(1) | 1000 look-ups on 20000 ids took about 100-150 ms |
| 1 | binary search | O(log n) | O(1) | about 1 ms, roughly 100x+ faster, but ids must be sorted |
| 2 | selection sort | O(n^2) always | O(1) | 1988 swaps (at most n-1) but about 2 million comparisons, about 0.1-0.2 s |
| 2 | quick sort | O(n log n) avg, O(n^2) worst | O(log n) | 14852 swaps, more than selection, but only about 0.002 s |
| 3 | set of (patient, slot) | O(1) per booking, O(n) total | O(n) | a list scan per booking is O(n^2), about 10^10 checks for 100000 bookings |
| 4 | queue (linked list) | O(1) | O(n) | walk-in tokens, first come first served |
| 4 | stack (list) | O(1) | O(n) | recent patients, last viewed comes back first |
| 5 | greedy by earliest end | O(n log n) | O(n) | best for the number of appointments |
| 5 | dp (weighted intervals) | O(n^2) as I wrote it | O(n) | needed when slots have different lengths, 100 minutes vs 40 for greedy |

Selection sort trace on (urgency, arrival) = [(3,10), (1,30), (2,5), (1,10)]

| pass | list after pass |
|---|---|
| 1 | (1,10) (1,30) (2,5) (3,10) |
| 2 | no change |
| 3 | no change |

In pass 1 the smallest (1,10) is swapped with (3,10) at the front. After that the rest is already in order.

For task 5 the greedy by earliest start picks only (0,150) and gets 1 appointment, greedy by earliest end gets 3.
