# task 1 - bst of hub codes
class Node:
    def __init__(self, val):
        self.val = val
        self.left = None
        self.right = None


def insert(root, val):
    if root is None:
        return Node(val)
    if val < root.val:
        root.left = insert(root.left, val)
    elif val > root.val:
        root.right = insert(root.right, val)
    return root


def search(root, val):
    while root:
        if val == root.val:
            return True
        if val < root.val:
            root = root.left
        else:
            root = root.right
    return False


def height(root):
    # empty tree = 0, single node = 1
    if root is None:
        return 0
    return 1 + max(height(root.left), height(root.right))


def build(codes):
    root = None
    for c in codes:
        root = insert(root, c)
    return root


print("task 1 - hub bst")
mixed = ["HYD", "BLR", "MUM", "AHM", "CHE", "KOL", "PUN"]
srt = sorted(mixed)
r1 = build(mixed)
r2 = build(srt)
print("insert order :", mixed)
print("height       :", height(r1))
print("sorted order :", srt)
print("height       :", height(r2))
print("search PUN:", search(r1, "PUN"), " search XYZ:", search(r1, "XYZ"))
assert height(r1) == 3
assert height(r2) == 7
assert height(None) == 0
assert search(r1, "PUN") and not search(r1, "XYZ")


# task 2 - parcels scanned twice at same hub
print("\ntask 2 - duplicate scans")
scans = [
    ("TRK1001", "DEL"),
    ("TRK1002", "DEL"),
    ("TRK1001", "MUM"),   # same parcel, other hub, fine
    ("TRK1002", "DEL"),   # scanned twice at DEL
    ("TRK1003", "BLR"),
    ("TRK1003", "BLR"),   # twice at BLR
    ("TRK1003", "BLR"),   # third time
]


def double_scans(scans):
    seen = {}      # (parcel, hub) -> count
    for p, h in scans:
        key = (p, h)
        if key in seen:
            seen[key] += 1
        else:
            seen[key] = 1
    res = []
    for key in seen:
        if seen[key] > 1:
            res.append((key[0], key[1], seen[key]))
    return res


d = double_scans(scans)
for x in d:
    print("parcel %s scanned %d times at %s" % (x[0], x[2], x[1]))
assert d == [("TRK1002", "DEL", 2), ("TRK1003", "BLR", 3)]
assert double_scans([]) == []

# tracking number lookup
parcels = {"TRK1001": "DEL", "TRK1002": "DEL", "TRK1003": "BLR"}
print("last hub of TRK1003:", parcels.get("TRK1003"), " TRK9999:", parcels.get("TRK9999"))


# task 3 - hub network
print("\ntask 3 - hub network")
net = {
    "DEL": ["JAI", "LKO", "AHM", "HYD"],
    "JAI": ["DEL", "AHM"],
    "LKO": ["DEL", "KOL"],
    "AHM": ["DEL", "JAI", "MUM"],
    "MUM": ["AHM", "PUN"],
    "PUN": ["MUM", "HYD"],
    "HYD": ["DEL", "PUN", "BLR", "CHE"],
    "BLR": ["HYD", "CHE"],
    "CHE": ["HYD", "BLR", "KOL"],
    "KOL": ["LKO", "CHE"],
}
for h in net:
    print(h, "->", net[h])


def fewest_hops(g, a, b):
    q = [[a]]
    seen = {a}
    while q:
        path = q.pop(0)
        if path[-1] == b:
            return path
        for v in g[path[-1]]:
            if v not in seen:
                seen.add(v)
                q.append(path + [v])
    return None


def reachable(g, start):
    seen = []

    def dfs(u):
        seen.append(u)
        for v in g[u]:
            if v not in seen:
                dfs(v)

    dfs(start)
    return seen


p = fewest_hops(net, "MUM", "KOL")
print("fewest hops MUM -> KOL:", p, "hops =", len(p) - 1)
p2 = fewest_hops(net, "JAI", "BLR")
print("fewest hops JAI -> BLR:", p2, "hops =", len(p2) - 1)
rc = reachable(net, "DEL")
print("reachable from DEL (dfs order):", rc)
assert len(p) - 1 == 4
assert len(p2) - 1 == 3
assert sorted(rc) == sorted(net.keys())

# a hub that is not connected
net["GOA"] = []
print("reachable from GOA:", reachable(net, "GOA"))
print("route DEL -> GOA:", fewest_hops(net, "DEL", "GOA"))
assert fewest_hops(net, "DEL", "GOA") is None
assert "GOA" not in reachable(net, "DEL")
del net["GOA"]


# task 4 - best 4 hour average
print("\ntask 4 - best 4 hour window")
parcels_hr = [40, 35, 30, 28, 45, 80, 120, 160, 190, 210, 180, 150,
              140, 130, 150, 170, 200, 220, 180, 120, 90, 70, 60, 50]
k = 4
cur = sum(parcels_hr[:k])
best = cur
start = 0
for i in range(k, len(parcels_hr)):
    cur += parcels_hr[i] - parcels_hr[i - k]
    if cur > best:
        best = cur
        start = i - k + 1
print("best window: hour %d to %d, total %d, average %.2f" % (start, start + k, best, best / k))
assert start == 15 and best == 170 + 200 + 220 + 180


# task 5 - palindrome of hub codes
print("\ntask 5 - route palindrome")


def get_codes(route):
    # split on anything that is not a letter or digit
    codes = []
    cur = ""
    for ch in route:
        if ch.isalnum():
            cur += ch.lower()
        elif cur != "":
            codes.append(cur)
            cur = ""
    if cur != "":
        codes.append(cur)
    return codes


def is_pal(route):
    codes = get_codes(route)
    i = 0
    j = len(codes) - 1
    while i < j:
        if codes[i] != codes[j]:
            return False
        i += 1
        j -= 1
    return True


tests = ["DEL-MUM-DEL", "del > Mum > DEL", "BLR, DEL, DEL ,blr", "DEL-MUM-BLR", "DEL-MUM-LED", "", " - , ", "x"]
for t in tests:
    print(repr(t), "->", is_pal(t))
assert is_pal("DEL-MUM-DEL") is True
assert is_pal("del > Mum > DEL") is True
assert is_pal("BLR, DEL, DEL ,blr") is True
assert is_pal("DEL-MUM-BLR") is False
assert is_pal("DEL-MUM-LED") is False
assert is_pal("") is True
assert is_pal(" - , ") is True
print("\nall asserts passed")
