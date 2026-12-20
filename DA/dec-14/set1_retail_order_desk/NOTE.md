# Retail Order Desk

An online retailer handles about 50,000 orders a day. Agents search an order by id, the warehouse ranks orders for dispatch and finance flags duplicates.

Files: set1.py, orders.csv (50,000 orders, made by the script the first time), output.txt.

## Run

```bash
python3 set1.py
```


---

# Set 1 - Retail Order Desk

Run with `python3 set1.py`. It makes orders.csv (50000 orders + 5 duplicate pairs) and prints everything, saved in output.txt.

| Task | What I used | Time | Space | Why |
|---|---|---|---|---|
| 1 | linear search | O(n) | O(1) | works on any data, but checks about 25000 records on average |
| 1 | binary search | O(log n) | O(1) | orderId is already sorted, so about 16 checks. 200 lookups were about 320x faster |
| 2 | bubble sort | O(n^2) (best O(n)) | O(1) | simple, but 1.6 s for 10000 records |
| 2 | merge sort | O(n log n) | O(n) | same speed for every input, 0.008 s |
| 2 | built in sorted | O(n log n) | O(n) | fastest (0.0007 s), I would use this in real code |
| 3 | dict with (customer, amount, minute) key | O(n) | O(n) | one lookup per order, comparing every pair would be O(n^2) |
| 4 | stack (list) | O(1) push/pop | O(n) | undo should remove the last edit first, so LIFO |
| 4 | queue (linked list) | O(1) | O(n) | dispatch is first come first served. list.pop(0) would be O(n) |
| 5 | greedy change | O(k) | O(1) | takes the biggest note each time, fine for INR notes |
| 5 | dp change | O(amount x k) | O(amount) | needed when greedy fails, like coins 1,3,4 for 6 |

Built in list and deque give the same big O as my stack and queue, deque is just faster because it is in C.

Duplicate check uses the minute (first 16 chars of the time), so two orders 20 seconds apart but across a minute change would be missed. For a strict 60 second rule I would store the last time per key like in set 2.
