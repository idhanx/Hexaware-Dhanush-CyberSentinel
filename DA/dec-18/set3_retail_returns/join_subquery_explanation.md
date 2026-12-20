# Join and subquery choices (set 3)

## joins
Query 1 (return rate): I sum sold qty and returned qty in two small derived tables first and then join them. If I joined sales and returns directly and then summed, the rows multiply and the rate becomes wrong. Products with no returns are kept with a left join (they get 0).
Queries 2, 7: left join and then "is null" to find rows with no match (returns with no refund, products never returned).
Query 4: self join of employees, left join so Gita (no manager) is still listed.
Query 6 uses the store_refunds view (stores left join returns left join refunds), so stores with no refund show 0 and not missing.
Query 10: MySQL has no FULL JOIN, so I did left join UNION right join. It shows returns 6 and 8 with no refund and the goodwill refund 7 with no return.

## in / not in / not exists
Query 12 gives zero rows. The reason is refund 7 has return_id null. `6 not in (1,2,null)` is unknown and not true, so no row passes (query 13 shows it, 1 without null and NULL with null). The right answer is returns 6 and 8.
Fix 1 is NOT EXISTS (query 14), it only checks if a matching row is there so null does not matter. Fix 2 is to filter nulls in the subquery (query 15). I prefer NOT EXISTS because it is safe even if someone adds nulls later. IN is fine because null in the list does not hurt a true match.

## any and all
Each store is compared with the other stores of its region (o.store_id <> s.store_id).
Query 16 (> any) means higher than the smallest other store, so it removes the lowest store of the region. Central and Harbour show.
Query 17 (> all) means highest in region. Desert Point is the only store in West, the subquery is an empty set, and `> all` of empty set is true, so it shows with 0. I would add a count check if I did not want that.
Query 18 (< all) has the same effect for the lowest store and Desert Point again.

## nested subqueries (task 4)
Query 19 has three levels: average refund, then returns with a bigger refund, then products. Result Laptop and Headset (refunds 1500 and 600, average is 514.29).
Query 20: max store refund, then the store, then customers who returned there. Central is the top store, so Mohan and Quinn (Quinn's return has no refund but it was in Central).
I could write both as joins but the nested form reads in the same order as the question.

## mongo $lookup vs the sql joins
| question | sql | mongo |
|---|---|---|
| returns with feedback | left join returns_feedback | $lookup, empty array if no feedback (same as left join with nulls) |
| returns with no feedback | where fb.fb_id is null | $match on feedback size 0 after lookup |
| products with return details | inner/left join | $lookup then $unwind (unwind drops empty ones, like inner join, unless preserveNullAndEmptyArrays) |
So $lookup is a left outer join by default. The sql version is shorter for multi table joins, mongo needs one $lookup per table. For feedback I would embed it in the return document if it is always read together (one feedback per return), and keep $lookup for when it is a separate big collection.
