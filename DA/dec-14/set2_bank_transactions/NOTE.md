# Retail Banking Transaction Review

The bank reviews the day's card transactions: look up by transaction id, ordered statements and an early warning for duplicate postings.

Files: set2.py (all 5 tasks), output.txt.

## Run

```bash
python3 set2.py
```


---

# Set 2 - Retail Banking Transaction Review

Run with `python3 set2.py`, output is saved in output.txt.

| Method | Best | Average | Worst | Space | Why I chose it |
|---|---|---|---|---|---|
| linear search | O(1) | O(n) | O(n) | O(1) | simple, no sorting needed. measured 1 / about 51000 / 100000 comparisons |
| binary search | O(1) | O(log n) | O(log n) | O(1) | ids are sorted. measured 1 / 15.6 / 17 comparisons |
| insertion sort | O(n) | O(n^2) | O(n^2) | O(1) | stable, ok for a small or almost sorted statement |
| merge sort | O(n log n) | O(n log n) | O(n log n) | O(n) | stable and always fast, good for big statements |
| dict duplicate check | O(1) per txn | O(1) per txn | O(n) per txn if many hash collisions | O(n) | key (account, amount, merchant), value is last time, then check gap <= 60 s |
| queue (linked list) | O(1) | O(1) | O(1) | O(n) | review backlog is first in first out |
| stack (list) | O(1) | O(1) | O(1) | O(n) | reversing the last adjustment is last in first out |
| min/max brute force | O(n) | O(n) | O(n) | O(1) | 2 comparisons per item, faster in python (about 6-10 ms) |
| min/max divide and conquer | O(n) | O(n) | O(n) | O(log n) | fewer comparisons (165534 vs 199998) but slower in python (about 11-13 ms) because of recursion |

Stability: a stable sort keeps equal items in the order they came in. T1, T3 and T5 all have time 1000, so with insertion or merge sort they stay T1, T3, T5 like in the ledger. If the sort was not stable the order could change and the running balance would not match.
