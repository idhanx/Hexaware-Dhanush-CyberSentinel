import random
import time
from collections import deque

random.seed(2)


# my own stack and queue
class Stack:
    def __init__(self):
        self.items = []

    def push(self, x):
        self.items.append(x)

    def pop(self):
        if len(self.items) == 0:
            return None
        return self.items.pop()

    def size(self):
        return len(self.items)


class Node:
    def __init__(self, val):
        self.val = val
        self.next = None


class Queue:
    def __init__(self):
        self.front = None
        self.back = None
        self.count = 0

    def enqueue(self, x):
        node = Node(x)
        if self.back is None:
            self.front = node
        else:
            self.back.next = node
        self.back = node
        self.count += 1

    def dequeue(self):
        if self.front is None:
            return None
        node = self.front
        self.front = node.next
        if self.front is None:
            self.back = None
        self.count -= 1
        return node.val

    def size(self):
        return self.count


# task 1 (returns number of comparisons)
def linear_count(arr, key):
    cnt = 0
    for x in arr:
        cnt += 1
        if x == key:
            break
    return cnt


def binary_count(arr, key):
    low = 0
    high = len(arr) - 1
    cnt = 0
    while low <= high:
        mid = (low + high) // 2
        cnt += 1
        if arr[mid] == key:
            break
        elif arr[mid] < key:
            low = mid + 1
        else:
            high = mid - 1
    return cnt


# task 2, each row is (time, id, amount)
def insertion_sort(arr):
    arr = arr[:]
    for i in range(1, len(arr)):
        cur = arr[i]
        j = i - 1
        # only > so equal ones are not moved (stable)
        while j >= 0 and arr[j][0] > cur[0]:
            arr[j + 1] = arr[j]
            j -= 1
        arr[j + 1] = cur
    return arr


def merge_sort(arr):
    if len(arr) <= 1:
        return arr
    mid = len(arr) // 2
    left = merge_sort(arr[:mid])
    right = merge_sort(arr[mid:])
    res = []
    i = 0
    j = 0
    while i < len(left) and j < len(right):
        # <= takes the left one first for equal times (stable)
        if left[i][0] <= right[j][0]:
            res.append(left[i])
            i += 1
        else:
            res.append(right[j])
            j += 1
    res = res + left[i:] + right[j:]
    return res


# task 3, txn is (id, account, amount, merchant, seconds)
def find_dups(txns):
    last = {}
    dups = []
    for t in txns:
        key = (t[1], t[2], t[3])
        if key in last and t[4] - last[key] <= 60:
            dups.append((t[0], key, t[4] - last[key]))
        last[key] = t[4]
    return dups


# task 5
def brute_minmax(arr):
    mn = arr[0]
    mx = arr[0]
    cnt = 0
    for x in arr[1:]:
        cnt += 1
        if x < mn:
            mn = x
        cnt += 1
        if x > mx:
            mx = x
    return mn, mx, cnt


def dc_minmax(arr, low, high, cnt):
    # one element
    if low == high:
        return arr[low], arr[low]
    # two elements
    if high == low + 1:
        cnt[0] += 1
        if arr[low] < arr[high]:
            return arr[low], arr[high]
        return arr[high], arr[low]
    mid = (low + high) // 2
    mn1, mx1 = dc_minmax(arr, low, mid, cnt)
    mn2, mx2 = dc_minmax(arr, mid + 1, high, cnt)
    cnt[0] += 2
    return min(mn1, mn2), max(mx1, mx2)


print("Task 1: search in 100000 sorted ids")
ids = list(range(100000, 300000, 2))
best_key = ids[(len(ids) - 1) // 2]
keys = random.sample(ids, 200)
bin_avg = sum([binary_count(ids, k) for k in keys]) / 200
lin_avg = sum([linear_count(ids, k) for k in keys]) / 200
print("case     binary  linear")
print("best     ", binary_count(ids, best_key), "     ", linear_count(ids, best_key))
print("average  ", round(bin_avg, 1), "  ", round(lin_avg))
print("worst    ", binary_count(ids, 100001), "    ", linear_count(ids, 100001))
print("best for binary is the middle element, worst is a missing id")
print("best for linear is the first element (1 comparison), worst is last or missing")
print("binary never goes above 17 because log2(100000) is about 16.6")

print("\nTask 2: sort statement by posting date")
stmt = [(1000, "T1", 50), (1005, "T2", 20), (1000, "T3", 75), (990, "T4", 10), (1000, "T5", 5)]
print("input    :", stmt)
print("insertion:", insertion_sort(stmt))
print("merge    :", merge_sort(stmt))
print("T1, T3, T5 have the same time (1000) and stay in the same order as posted.")
print("That is stability. If a sort is not stable it could give T5, T1, T3 and then the")
print("running balance of the statement would be wrong for the same timestamp.")
big = []
for i in range(3000):
    big.append((random.randint(0, 20000), "T" + str(i), i))
start = time.time()
a = insertion_sort(big)
t_ins = time.time() - start
start = time.time()
b = merge_sort(big)
t_mer = time.time() - start
print("3000 rows, insertion:", round(t_ins, 3), "s, merge:", round(t_mer, 4), "s")
print("same result:", a == b == sorted(big, key=lambda r: r[0]))

print("\nTask 3: duplicate postings within 60 seconds")
txns = [(1, "A1", 250.0, "Amazon", 1000), (2, "A2", 99.0, "Uber", 1010),
        (3, "A1", 250.0, "Amazon", 1045), (4, "A1", 250.0, "Amazon", 1200),
        (5, "A2", 99.0, "Uber", 1100), (6, "A1", 250.0, "Zomato", 1050)]
print("duplicates (txn id, key, gap in seconds):")
for d in find_dups(txns):
    print(d)
print("txn 3 is a duplicate of txn 1 (45 s). txn 4 is 155 s later and txn 5 is 90 s later so not duplicates.")
print("used a dict with (account, amount, merchant) as key and last time as value")
print("one lookup per transaction so O(n) total, a pairwise check would be O(n^2)")

print("\nTask 4: queue and stack")
q = Queue()
for t in ["TXN-101", "TXN-102", "TXN-103"]:
    q.enqueue(t)
print("backlog size:", q.size())
print("reviewed in order:", q.dequeue(), q.dequeue(), q.dequeue())
s = Stack()
for adj in ["+10 fee waiver", "-5 correction", "+2 interest"]:
    s.push(adj)
print("reverse last adjustment:", s.pop())
print("reverse next one:", s.pop())
print("left in stack:", s.size())
dq = deque(["a", "b"])
ls = ["x", "y"]
print("built in check:", dq.popleft(), ls.pop())

print("\nTask 5: highest and lowest amount")
amts = []
for i in range(100000):
    amts.append(round(random.uniform(1, 99999), 2))
start = time.time()
mn1, mx1, c1 = brute_minmax(amts)
t1 = time.time() - start
cnt = [0]
start = time.time()
mn2, mx2 = dc_minmax(amts, 0, len(amts) - 1, cnt)
t2 = time.time() - start
print("brute force : min", mn1, "max", mx1, "comparisons", c1, "time", round(t1 * 1000, 1), "ms")
print("divide conquer: min", mn2, "max", mx2, "comparisons", cnt[0], "time", round(t2 * 1000, 1), "ms")
print("same answer:", (mn1, mx1) == (mn2, mx2))
print("divide and conquer uses fewer comparisons (less than 2n) but in python the")
print("recursion makes it slower. both are O(n).")
