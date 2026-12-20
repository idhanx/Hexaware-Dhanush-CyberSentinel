# task 1 - bst of claim ids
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
    # equal id is ignored, no duplicates in tree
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


# task 2 - duplicate claims using hashing
def make_key(policy, date):
    # ignore case and spaces
    p = policy.replace(" ", "").upper()
    d = date.replace(" ", "")
    return p + "|" + d


def find_dups(claims):
    # python set uses hashing, collisions are handled inside it
    seen = {}
    dups = []
    for i in range(len(claims)):
        key = make_key(claims[i][0], claims[i][1])
        if key in seen:
            dups.append((seen[key], i))
        else:
            seen[key] = i
    return dups


# task 3 - approval stages graph
def shortest_path(g, start, end):
    if start not in g or end not in g:
        return None
    q = [[start]]
    seen = {start}
    while q:
        path = q.pop(0)
        u = path[-1]
        if u == end:
            return path
        for v in g[u]:
            if v not in seen:
                seen.add(v)
                q.append(path + [v])
    return None


def has_loop(g):
    state = {}

    def dfs(u):
        state[u] = 1
        for v in g.get(u, []):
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


# task 4 - longest run of days over 100
def longest_run(arr, limit=100):
    best = 0
    left = 0
    for right in range(len(arr)):
        if arr[right] <= limit:
            left = right + 1    # window broken, start after this day
        if right - left + 1 > best:
            best = right - left + 1
    return best


# task 5 - merge two sorted lists
def merge(a, b):
    res = []
    i = 0
    j = 0
    while i < len(a) and j < len(b):
        if a[i] <= b[j]:
            res.append(a[i])
            i += 1
        else:
            res.append(b[j])
            j += 1
    # add whatever is left
    while i < len(a):
        res.append(a[i])
        i += 1
    while j < len(b):
        res.append(b[j])
        j += 1
    return res
