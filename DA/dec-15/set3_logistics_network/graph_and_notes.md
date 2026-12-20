# Set 3 graph and notes

## hub network (10 hubs, undirected routes)

```mermaid
graph LR
  DEL --- JAI
  DEL --- LKO
  DEL --- AHM
  DEL --- HYD
  JAI --- AHM
  AHM --- MUM
  MUM --- PUN
  PUN --- HYD
  HYD --- BLR
  HYD --- CHE
  BLR --- CHE
  LKO --- KOL
  KOL --- CHE
```

Plain version:

```
        JAI
       /   \
 LKO--DEL--AHM--MUM--PUN
  |   |                |
 KOL  +-------HYD------+
  |            / \
  +-----CHE---+  BLR      (CHE-BLR also connected)
```

Adjacency list (same as in set3.py)

```
DEL -> JAI, LKO, AHM, HYD
JAI -> DEL, AHM
LKO -> DEL, KOL
AHM -> DEL, JAI, MUM
MUM -> AHM, PUN
PUN -> MUM, HYD
HYD -> DEL, PUN, BLR, CHE
BLR -> HYD, CHE
CHE -> HYD, BLR, KOL
KOL -> LKO, CHE
```

DEL is the central depot.

## why I chose each algorithm

1. BST for hub codes: search and insert are O(h). With my mixed order the height is 3, but if the codes are inserted already sorted every node only goes to the right and the height is 7 (same as the number of nodes), so it is just a linked list and search becomes O(n). A balanced tree (AVL etc.) or shuffling the input would avoid it.
2. Hash map for tracking numbers: look-up by key is O(1) on average, which a list or BST cannot do. For the double scan check I use (parcel, hub) as the key and count it, so one pass is enough, O(n). Same parcel at a different hub is not counted.
3. BFS for fewest hops: BFS visits hubs level by level, so the first time it reaches the target it is the shortest route in hops. DFS would not guarantee that. For "everything reachable from DEL" I used DFS because we only need to visit each hub once, any order is fine, and it is short with recursion. Both are O(V + E). Result: MUM to KOL takes 4 hops, JAI to BLR takes 3, and all 10 hubs are reachable from DEL.
4. Sliding window for the 4 hour average: moving the window by one hour only needs one add and one subtract, so it is O(n) instead of O(n*k). The window length is fixed, so highest total is also highest average. Best window is hour 15 to 19 (170, 200, 220, 180) with average 192.5.
5. Two pointers for the palindrome: I first split the route into hub codes (lowercase, separators removed), then compare from both ends moving inward. O(n) time, no reversed copy needed. I checked it at hub code level, so DEL-MUM-DEL is a palindrome but DEL-MUM-LED is not.
