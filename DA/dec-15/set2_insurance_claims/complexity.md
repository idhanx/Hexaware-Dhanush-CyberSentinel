# Set 2 complexity

n = number of items, h = height of the BST, V and E = stages and edges, m = size of second list

| task | solution | time | extra space |
|---|---|---|---|
| 1 | BST insert / search | O(h), O(n) worst if ids come sorted, O(log n) if balanced | O(h) recursion for insert |
| 1 | inorder / preorder / postorder | O(n) | O(h) |
| 2 | duplicate check with hashed key | O(n) average | O(n) |
| 3 | shortest path with BFS | O(V + E) (path copying makes it a bit more) | O(V) |
| 3 | loop detection with DFS | O(V + E) | O(V) |
| 4 | longest run, sliding window | O(n) | O(1) |
| 5 | merge with two pointers | O(n + m) | O(n + m) for the result |

Which traversal gives sorted claims: inorder (left, node, right), because everything on the left is smaller and everything on the right is bigger.

Collisions in task 2: I build a key from the policy number (spaces removed, upper case) plus date and put it in a python dict. The dict hashes the key, and if two different keys land in the same slot it compares the actual keys (it uses open addressing inside, not chaining like in set 1), so two different claims never get mixed up. Only keys that are really equal are reported as duplicates.

Tests are in test_claims.py and cover empty input and duplicates for each task (see output.txt).
