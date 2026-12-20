import time
import random


# task 1 - bst of categories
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


def inorder(root, res):
    if root:
        inorder(root.left, res)
        res.append(root.val)
        inorder(root.right, res)


def preorder(root, res):
    if root:
        res.append(root.val)
        preorder(root.left, res)
        preorder(root.right, res)


def postorder(root, res):
    if root:
        postorder(root.left, res)
        postorder(root.right, res)
        res.append(root.val)


print("task 1 - category bst")
cats = ["Electronics", "Books", "Toys", "Apparel", "Garden", "Music", "Shoes", "Beauty",
        "Sports", "Pets", "Grocery", "Tools", "Furniture", "Jewelry", "Automotive"]
root = None
for c in cats:
    root = insert(root, c)

a, b, c2 = [], [], []
inorder(root, a)
preorder(root, b)
postorder(root, c2)
print("inorder  :", a)
print("preorder :", b)
print("postorder:", c2)
print("search Pets:", search(root, "Pets"))
print("search Cars:", search(root, "Cars"))
assert a == sorted(cats)
assert search(root, "Pets") and not search(root, "Cars")


# task 2 - hash table with chaining
class HashTable:
    def __init__(self, size=10):
        self.size = size
        self.table = [[] for _ in range(size)]

    def hash(self, key):
        total = 0
        for ch in key:
            total += ord(ch)
        return total % self.size

    def put(self, key, val):
        idx = self.hash(key)
        for pair in self.table[idx]:
            if pair[0] == key:
                pair[1] = val
                return
        self.table[idx].append([key, val])

    def get(self, key):
        idx = self.hash(key)
        for pair in self.table[idx]:
            if pair[0] == key:
                return pair[1]
        return None


print("\ntask 2 - hash table")
ht = HashTable(10)
ht.put("SKU-101", "Laptop")
ht.put("SKU-110", "Mouse")   # same letters swapped, so same sum -> collision
ht.put("SKU-205", "Desk")
print("hash SKU-101 =", ht.hash("SKU-101"), " hash SKU-110 =", ht.hash("SKU-110"))
print("bucket", ht.hash("SKU-101"), "->", ht.table[ht.hash("SKU-101")])
print("get SKU-101:", ht.get("SKU-101"), " get SKU-110:", ht.get("SKU-110"), " get SKU-999:", ht.get("SKU-999"))
assert ht.hash("SKU-101") == ht.hash("SKU-110")
assert ht.get("SKU-110") == "Mouse" and ht.get("SKU-999") is None

# compare time for 100000 skus
n = 100000
skus = ["SKU-" + str(i) for i in range(n)]
big = HashTable(1000)
d = {}
for s in skus:
    big.put(s, len(s))
    d[s] = len(s)

random.seed(1)
look = [random.choice(skus) for _ in range(n)]

st = time.time()
for s in look:
    big.get(s)
t1 = time.time() - st

st = time.time()
for s in look:
    d.get(s)
t2 = time.time() - st

print("100000 lookups, my hash table (1000 buckets): %.4f sec" % t1)
print("100000 lookups, built-in dict               : %.4f sec" % t2)
print("dict is about %.0f times faster" % (t1 / t2))


# task 3 - deployment order
print("\ntask 3 - deployment dependencies")
# service -> services that must be deployed after it
graph = {
    "inventory": ["pricing"],
    "pricing": ["cart"],
    "auth": ["cart", "orders"],
    "cart": ["checkout"],
    "orders": ["checkout"],
    "checkout": [],
}


def topo_bfs(g):
    indeg = {}
    for u in g:
        indeg.setdefault(u, 0)
        for v in g[u]:
            indeg[v] = indeg.get(v, 0) + 1
    q = [u for u in indeg if indeg[u] == 0]
    res = []
    while q:
        u = q.pop(0)
        res.append(u)
        for v in g[u]:
            indeg[v] -= 1
            if indeg[v] == 0:
                q.append(v)
    if len(res) != len(indeg):
        return None   # cycle
    return res


def topo_dfs(g):
    seen = set()
    res = []

    def dfs(u):
        seen.add(u)
        for v in g[u]:
            if v not in seen:
                dfs(v)
        res.append(u)

    for u in g:
        if u not in seen:
            dfs(u)
    res.reverse()
    return res


def has_cycle(g):
    # 0 = not visited, 1 = in stack, 2 = done
    state = {}

    def dfs(u):
        state[u] = 1
        for v in g[u]:
            if state.get(v, 0) == 1:
                return True
            if state.get(v, 0) == 0 and dfs(v):
                return True
        state[u] = 2
        return False

    for u in g:
        if state.get(u, 0) == 0 and dfs(u):
            return True
    return False


print("adjacency list:", graph)
print("order (BFS / kahn):", topo_bfs(graph))
print("order (DFS)       :", topo_dfs(graph))
print("cycle?", has_cycle(graph))
assert topo_bfs(graph).index("inventory") < topo_bfs(graph).index("cart")

# add a circular dependency: checkout -> inventory
graph2 = {k: list(v) for k, v in graph.items()}
graph2["checkout"].append("inventory")
print("after adding checkout -> inventory")
print("order (BFS / kahn):", topo_bfs(graph2))
print("cycle?", has_cycle(graph2))
assert has_cycle(graph2) and topo_bfs(graph2) is None


# task 4 - busiest 3 hour window
print("\ntask 4 - busiest 3 hour window")
rpm = [120, 90, 80, 70, 65, 75, 150, 300, 520, 610, 580, 540,
       500, 480, 450, 470, 560, 690, 720, 650, 480, 330, 220, 160]
# requests per minute for each hour, so an hour = value * 60
hours = [x * 60 for x in rpm]
k = 3
cur = sum(hours[:k])
best = cur
start = 0
for i in range(k, len(hours)):
    cur = cur + hours[i] - hours[i - k]
    if cur > best:
        best = cur
        start = i - k + 1
print("busiest window: hour %d to hour %d, total requests = %d" % (start, start + k, best))
assert start == 17 and best == (690 + 720 + 650) * 60


# task 5 - gift card pairs
print("\ntask 5 - gift card pairs")


def find_pairs(arr, target):
    res = []
    i = 0
    j = len(arr) - 1
    while i < j:
        s = arr[i] + arr[j]
        if s == target:
            res.append((arr[i], arr[j]))
            i += 1
            j -= 1
            # skip duplicates
            while i < j and arr[i] == arr[i - 1]:
                i += 1
            while i < j and arr[j] == arr[j + 1]:
                j -= 1
        elif s < target:
            i += 1
        else:
            j -= 1
    return res


orders = [10, 20, 25, 30, 35, 40, 40, 50, 60, 70]
print("orders:", orders)
print("gift card 70:", find_pairs(orders, 70))
print("gift card 80:", find_pairs(orders, 80))
print("gift card 500:", find_pairs(orders, 500))
assert find_pairs(orders, 70) == [(10, 60), (20, 50), (30, 40)]
assert find_pairs(orders, 80) == [(10, 70), (20, 60), (30, 50), (40, 40)]
assert find_pairs(orders, 500) == []
print("\nall asserts passed")
