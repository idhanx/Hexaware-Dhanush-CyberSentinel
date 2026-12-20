# Set 1 decision table

| problem | data structure / pattern | reason |
|---|---|---|
| browse categories in sorted order, find a category | BST | inorder gives sorted names, search is O(h) |
| SKU look-up | hash table (chaining) / dict | average O(1) look-up by key |
| deployment order | directed graph + BFS (Kahn) / DFS | order depends on edges, topological order is what we need |
| circular dependency | DFS with 3 states | a back edge to a node still in the stack means a cycle |
| busiest 3 hour window | sliding window | add the new hour, drop the old one, O(n) instead of O(n*k) |
| gift card pairs in sorted list | two pointers | sorted list so move left or right pointer by the sum, O(n) |

Notes

My chaining table is much slower than dict (about 2.4 sec vs 0.005 sec for 100000 look-ups, see output.txt). The reason is my hash just adds the character codes, so SKUs like SKU-1234 and SKU-4321 land in the same bucket and the chains get long. dict uses a much better hash and resizes, so chains stay tiny.

The BST was built from the list in the given order. If the categories came sorted the tree would become a linked list and search would be O(n).

Cycle check: I added checkout -> inventory and Kahn's order came back None (not all services got printed), DFS also reported the cycle.
