import csv
import random
import time
import os
from collections import deque

random.seed(1)
folder = os.path.dirname(os.path.abspath(__file__))
path = os.path.join(folder, "orders.csv")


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


def make_file(n):
    # make orders.csv with n orders and a few duplicates
    f = open(path, "w", newline="")
    w = csv.writer(f)
    w.writerow(["orderId", "customerId", "amount", "createdAt"])
    for i in range(1, n + 1):
        sec = i * 86400 // n
        time_str = "2026-10-14 %02d:%02d:%02d" % (sec // 3600, sec % 3600 // 60, sec % 60)
        w.writerow([i, random.randint(1, 8000), round(random.uniform(5, 2000), 2), time_str])
    # same customer and amount in same minute
    for k in range(5):
        m = random.randint(1, 1400)
        t1 = "2026-10-14 %02d:%02d:10" % (m // 60, m % 60)
        t2 = "2026-10-14 %02d:%02d:40" % (m // 60, m % 60)
        w.writerow([n + 1 + k * 2, 99000 + k, 123.45, t1])
        w.writerow([n + 2 + k * 2, 99000 + k, 123.45, t2])
    f.close()


def load_file():
    orders = []
    f = open(path)
    for row in csv.DictReader(f):
        orders.append([int(row["orderId"]), int(row["customerId"]), float(row["amount"]), row["createdAt"]])
    f.close()
    return orders


# task 1
def linear_search(arr, key):
    for i in range(len(arr)):
        if arr[i][0] == key:
            return i
    return -1


def binary_search(arr, key):
    low = 0
    high = len(arr) - 1
    while low <= high:
        mid = (low + high) // 2
        if arr[mid][0] == key:
            return mid
        elif arr[mid][0] < key:
            low = mid + 1
        else:
            high = mid - 1
    return -1


# task 2
def bubble_sort(arr, show=0):
    arr = arr[:]
    n = len(arr)
    for i in range(n - 1):
        swapped = False
        for j in range(n - 1 - i):
            # descending so swap if next is bigger
            if arr[j] < arr[j + 1]:
                arr[j], arr[j + 1] = arr[j + 1], arr[j]
                swapped = True
        if i < show:
            print("pass", i + 1, arr)
        if not swapped:
            break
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
        if left[i] >= right[j]:
            res.append(left[i])
            i += 1
        else:
            res.append(right[j])
            j += 1
    res = res + left[i:] + right[j:]
    return res


# task 3
def find_duplicates(orders):
    seen = {}
    dups = []
    for o in orders:
        # key is customer, amount and minute (first 16 chars of time)
        key = (o[1], o[2], o[3][:16])
        if key in seen:
            dups.append((seen[key], o[0]))
        else:
            seen[key] = o[0]
    return dups


# task 5
def greedy_change(coins, amount):
    coins = sorted(coins, reverse=True)
    res = []
    for c in coins:
        while amount >= c:
            amount -= c
            res.append(c)
    return res


def dp_change(coins, amount):
    big = 999999
    dp = [0] + [big] * amount
    last = [0] * (amount + 1)
    for a in range(1, amount + 1):
        for c in coins:
            if c <= a and dp[a - c] + 1 < dp[a]:
                dp[a] = dp[a - c] + 1
                last[a] = c
    res = []
    while amount > 0:
        res.append(last[amount])
        amount -= last[amount]
    return res


# make the file only if it is not there, then load it from the file
if not os.path.exists(path):
    make_file(50000)
orders = load_file()
print("loaded", len(orders), "orders")

print("\nTask 1: linear vs binary search (50000 orders)")
keys = [random.randint(1, 50000) for i in range(200)]
start = time.time()
for k in keys:
    linear_search(orders, k)
lin_time = time.time() - start
start = time.time()
for k in keys:
    binary_search(orders, k)
bin_time = time.time() - start
print("200 lookups, linear:", round(lin_time * 1000, 2), "ms")
print("200 lookups, binary:", round(bin_time * 1000, 3), "ms")
print("binary is about", round(lin_time / bin_time), "times faster")
print("linear checks around 25000 records on average, binary only about 16 (log2 of 50000)")

print("\nTask 2: sort by amount (descending)")
print("first 3 passes of bubble sort on [40, 15, 90, 25, 60]")
bubble_sort([40, 15, 90, 25, 60], 3)
amts = [o[2] for o in orders[:10000]]
start = time.time()
a = bubble_sort(amts)
t_bubble = time.time() - start
start = time.time()
b = merge_sort(amts)
t_merge = time.time() - start
start = time.time()
c = sorted(amts, reverse=True)
t_built = time.time() - start
print("10000 records")
print("bubble sort O(n^2):", round(t_bubble, 3), "s")
print("merge sort O(n log n):", round(t_merge, 4), "s")
print("built in sorted:", round(t_built, 5), "s")
print("all three same result:", a == b == c)

print("\nTask 3: duplicate orders")
d = find_duplicates(orders)
print("found", len(d), "duplicates (first order, duplicate order)")
print(d)
print("time O(n), space O(n) because of the dict")

print("\nTask 4: stack and queue")
st = Stack()
for e in ["change qty", "change address", "add coupon"]:
    st.push(e)
print("undo:", st.pop())
print("undo:", st.pop())
q = Queue()
for o in orders[:4]:
    q.enqueue(o[0])
print("dispatch line size:", q.size())
print("dispatched:", q.dequeue(), q.dequeue())
print("left in line:", q.size())

# built in versions
bs = []
bs.append("change qty")
bs.append("change address")
bq = deque([1, 2, 3])
print("built in list as stack:", bs.pop())
print("built in deque as queue:", bq.popleft())
n = 100000
q = Queue()
start = time.time()
for i in range(n):
    q.enqueue(i)
for i in range(n):
    q.dequeue()
t_mine = time.time() - start
dq = deque()
start = time.time()
for i in range(n):
    dq.append(i)
for i in range(n):
    dq.popleft()
t_dq = time.time() - start
print("100000 enqueue and dequeue, my queue:", round(t_mine, 3), "s, deque:", round(t_dq, 3), "s")
print("both are O(1) but deque is written in C so it is faster")

print("\nTask 5: refund with fewest notes/coins")
inr = [2000, 500, 200, 100, 50, 20, 10, 5, 2, 1]
r = greedy_change(inr, 3786)
print("greedy 3786:", r, "->", len(r), "notes")
bad = [1, 3, 4]
g = greedy_change(bad, 6)
d = dp_change(bad, 6)
print("coins [1, 3, 4] amount 6")
print("greedy:", g, "->", len(g), "coins")
print("dp:", d, "->", len(d), "coins")
print("greedy fails here, dp finds 3 + 3")
