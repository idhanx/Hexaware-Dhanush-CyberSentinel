import random
import time

random.seed(3)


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

    def peek(self):
        if len(self.items) == 0:
            return None
        return self.items[-1]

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


# task 1
def linear_search(arr, key):
    for i in range(len(arr)):
        if arr[i] == key:
            return i
    return -1


def binary_search(arr, key):
    low = 0
    high = len(arr) - 1
    while low <= high:
        mid = (low + high) // 2
        if arr[mid] == key:
            return mid
        elif arr[mid] < key:
            low = mid + 1
        else:
            high = mid - 1
    return -1


# task 2, appointment is (urgency, arrival minute, id), urgency 1 is most urgent
def selection_sort(arr):
    arr = arr[:]
    swaps = 0
    for i in range(len(arr) - 1):
        small = i
        for j in range(i + 1, len(arr)):
            if arr[j][:2] < arr[small][:2]:
                small = j
        if small != i:
            arr[i], arr[small] = arr[small], arr[i]
            swaps += 1
    return arr, swaps


swap_count = 0


def quick_sort(arr, low, high):
    global swap_count
    if low >= high:
        return
    # take middle as pivot and move it to the end
    mid = (low + high) // 2
    arr[mid], arr[high] = arr[high], arr[mid]
    swap_count += 1
    pivot = arr[high][:2]
    i = low
    for j in range(low, high):
        if arr[j][:2] < pivot:
            arr[i], arr[j] = arr[j], arr[i]
            swap_count += 1
            i += 1
    arr[i], arr[high] = arr[high], arr[i]
    swap_count += 1
    quick_sort(arr, low, i - 1)
    quick_sort(arr, i + 1, high)


# task 3
def double_booked(bookings):
    seen = set()
    res = []
    for b in bookings:
        if b in seen:
            res.append(b)
        else:
            seen.add(b)
    return res


# task 5, slots are (start, end)
def greedy_finish(slots):
    # pick the one that ends first each time
    slots = sorted(slots, key=lambda x: x[1])
    res = []
    last_end = -1
    for s in slots:
        if s[0] >= last_end:
            res.append(s)
            last_end = s[1]
    return res


def greedy_start(slots):
    # pick the one that starts first each time
    slots = sorted(slots)
    res = []
    last_end = -1
    for s in slots:
        if s[0] >= last_end:
            res.append(s)
            last_end = s[1]
    return res


def dp_schedule(slots, by_minutes):
    slots = sorted(slots, key=lambda x: x[1])
    n = len(slots)
    dp = [0] * (n + 1)
    for i in range(1, n + 1):
        s, e = slots[i - 1]
        if by_minutes:
            val = e - s
        else:
            val = 1
        # find last slot that ends before this one starts
        p = 0
        for k in range(i - 1, 0, -1):
            if slots[k - 1][1] <= s:
                p = k
                break
        dp[i] = max(dp[i - 1], dp[p] + val)
    # go back to find which slots were picked
    res = []
    i = n
    while i > 0:
        s, e = slots[i - 1]
        if dp[i] == dp[i - 1]:
            i -= 1
        else:
            res.append((s, e))
            p = 0
            for k in range(i - 1, 0, -1):
                if slots[k - 1][1] <= s:
                    p = k
                    break
            i = p
    res.reverse()
    return dp[n], res


print("Task 1: 20000 patients, 1000 look-ups")
ids = sorted(random.sample(range(1000000, 10000000), 20000))
keys = random.choices(ids, k=1000)
start = time.time()
for k in keys:
    linear_search(ids, k)
t_lin = time.time() - start
start = time.time()
for k in keys:
    binary_search(ids, k)
t_bin = time.time() - start
print("linear:", round(t_lin * 1000, 1), "ms")
print("binary:", round(t_bin * 1000, 2), "ms")
print("binary is about", round(t_lin / t_bin), "times faster")
print("linear checks about 10000 ids per look-up, binary about 15 (log2 of 20000)")
print("binary needs the ids sorted first, that is a one time cost")

print("\nTask 2: sort by urgency then arrival time")
appts = []
for i in range(2000):
    appts.append((random.randint(1, 5), random.randint(480, 1020), i))
start = time.time()
s1, sw1 = selection_sort(appts)
t1 = time.time() - start
s2 = appts[:]
start = time.time()
quick_sort(s2, 0, len(s2) - 1)
t2 = time.time() - start
print("2000 appointments")
print("selection sort: swaps", sw1, "time", round(t1, 3), "s")
print("quick sort    : swaps", swap_count, "time", round(t2, 4), "s")
keys1 = [x[:2] for x in s1]
keys2 = [x[:2] for x in s2]
print("same order:", keys1 == keys2 == sorted([x[:2] for x in appts]))
print("selection sort always does n(n-1)/2 comparisons but very few swaps")
print("quick sort does more swaps but far fewer comparisons so it is much faster")
print("\ntrace of selection sort on (urgency, arrival): [(3,10), (1,30), (2,5), (1,10)]")
a = [(3, 10), (1, 30), (2, 5), (1, 10)]
print("start :", a)
for i in range(len(a) - 1):
    small = i
    for j in range(i + 1, len(a)):
        if a[j] < a[small]:
            small = j
    a[i], a[small] = a[small], a[i]
    print("pass", i + 1, ":", a)

print("\nTask 3: double booked slots")
bookings = []
for i in range(100000):
    bookings.append(("P" + str(random.randint(1, 50000)), random.randint(1, 40)))
bookings.append(("P7", 5))
bookings.append(("P7", 5))
start = time.time()
d = double_booked(bookings)
t = time.time() - start
print(len(bookings), "bookings checked in", round(t * 1000), "ms")
print("double booked:", len(d), "found, first few:", d[:5])
print("a set gives O(1) check for each booking, O(n) for all")
print("a list scan for each booking would be O(n^2), about 10^10 checks for 100000 bookings")

print("\nTask 4: walk-in queue and recent patients stack")
q = Queue()
for tok in ["W-01", "W-02", "W-03"]:
    q.enqueue(tok)
print("called:", q.dequeue(), q.dequeue())
print("still waiting:", q.size())
h = Stack()
for p in ["P101", "P202", "P303"]:
    h.push(p)
print("last viewed:", h.peek())
print("go back:", h.pop(), "then", h.pop())

print("\nTask 5: max appointments in a shift (minutes from 9:00)")
slots = [(0, 150), (10, 60), (30, 90), (60, 120), (90, 150), (120, 180)]
print("slots:", slots)
print("greedy by earliest end  :", greedy_finish(slots))
print("greedy by earliest start:", greedy_start(slots))
n, res = dp_schedule(slots, False)
print("dp:", n, res)
print("starting with the earliest slot takes the long (0, 150) one and only gets 1")
w = [(0, 100), (10, 20), (20, 30), (30, 40), (40, 50)]
print("\nnow slots with different durations, want most doctor minutes:", w)
g = greedy_finish(w)
print("greedy by earliest end:", g, "minutes", sum([e - s for s, e in g]))
best, res = dp_schedule(w, True)
print("dp:", best, "minutes", res)
print("greedy by end time is best for the count but dp is needed when slots have different values")
