from claims import *

# ---- task 1
print("task 1 - claim bst")
ids = [5005, 5002, 5009, 5001, 5003, 5007, 5011, 5003]   # 5003 twice
root = None
for x in ids:
    root = insert(root, x)
a, b, c = [], [], []
inorder(root, a)
preorder(root, b)
postorder(root, c)
print("inorder  :", a)
print("preorder :", b)
print("postorder:", c)
print("search 5007:", search(root, 5007), " search 5100:", search(root, 5100))
print("inorder gives the claims in sorted order")
assert a == [5001, 5002, 5003, 5005, 5007, 5009, 5011]   # duplicate stored once
assert b == [5005, 5002, 5001, 5003, 5009, 5007, 5011]
assert c == [5001, 5003, 5002, 5007, 5011, 5009, 5005]
assert search(root, 5007) and not search(root, 5100)
# empty tree
assert search(None, 1) is False
e = []
inorder(None, e)
assert e == []

# ---- task 2
print("\ntask 2 - duplicate claims")
claims = [
    ("pol-1001", "2026-03-01"),
    ("POL-1001", "2026-03-01"),     # case differs
    ("POL 1002", "2026-03-02"),
    ("pol1002", "2026-03-02"),      # spacing differs
    ("POL-1003", "2026-03-05"),
    ("POL-1001", "2026-03-04"),     # same policy, other date, not a dup
]
d = find_dups(claims)
print("duplicate pairs (index, index):", d)
assert d == [(0, 1), (2, 3)]
assert find_dups([]) == []
assert find_dups([("A1", "2026-01-01")]) == []
# same claim three times gives two pairs against the first one
assert find_dups([("a1", "d"), ("A1", "d"), ("a 1", "d")]) == [(0, 1), (0, 2)]

# ---- task 3
print("\ntask 3 - approval stages")
g = {
    "registration": ["assessment"],
    "assessment": ["surveyor", "settlement"],
    "surveyor": ["settlement"],
    "settlement": [],
}
p = shortest_path(g, "registration", "settlement")
print("shortest registration -> settlement:", p)
print("shortest surveyor -> settlement:", shortest_path(g, "surveyor", "settlement"))
print("settlement -> registration:", shortest_path(g, "settlement", "registration"))
print("loop in normal flow?", has_loop(g))
assert p == ["registration", "assessment", "settlement"]
assert shortest_path(g, "settlement", "registration") is None
assert shortest_path(g, "registration", "registration") == ["registration"]
assert shortest_path({}, "a", "b") is None
assert has_loop(g) is False
assert has_loop({}) is False

g2 = {k: list(v) for k, v in g.items()}
g2["surveyor"].append("assessment")      # sent back for reassessment
print("after surveyor -> assessment, loop?", has_loop(g2))
assert has_loop(g2) is True
assert has_loop({"a": ["a"]}) is True      # self loop

# ---- task 4
print("\ntask 4 - longest run of days over 100")
days = [90, 120, 130, 80, 101, 150, 160, 170, 99, 105]
print(days, "->", longest_run(days))
assert longest_run(days) == 4     # 101,150,160,170
assert longest_run([]) == 0
assert longest_run([100, 100, 50]) == 0        # exactly 100 does not count
assert longest_run([101, 102, 103]) == 3
assert longest_run([101, 101, 101, 50, 101]) == 3   # duplicates

# ---- task 5
print("\ntask 5 - merge two sorted lists")
n = [101, 105, 110, 120]
m = [102, 105, 111]
r = merge(n, m)
print(n, "+", m, "->", r)
assert r == [101, 102, 105, 105, 110, 111, 120]     # duplicate 105 kept twice
assert merge([], []) == []
assert merge([], [3, 4]) == [3, 4]
assert merge([1, 2], []) == [1, 2]
assert merge([1, 1], [1]) == [1, 1, 1]

print("\nall tests passed")
