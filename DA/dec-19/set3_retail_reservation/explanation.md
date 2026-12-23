# Explanation note (set 3)

Done on MySQL 8. The try/catch part is a stored procedure with an exit handler and signal. Output of the real runs is in NOTE.md.

## Rollback proof (task 1)

Stock before: Phone 25, Headset 40, Tablet 5, orders 6.

| step | phone | headset | tablet | orders |
|---|---|---|---|---|
| good order (phone x3, headset x5) | 22 | 35 | 5 | 7 |
| bad order (headset x2, tablet x9) | 22 | 35 | 5 | 7 |

In the bad order the headset stock was already reduced by 2 when the tablet line failed, but the handler did a rollback so headset is back at 35 and there is no new order or order lines (lines stay at 20). The `stock >= qty` check in the update also makes sure stock never goes negative even if two orders come together. When payment fails the stock is released by adding the qty back and marking the order CANCELLED (phone back to 25, headset 40).

## Task 2

Correlated subquery: for each product the inner query calculates the avg stock of its own category. Electronics avg is 19 so Tablet 5, Laptop 10 and Monitor 15 come out. Furniture avg is 13.33 so Desk 8 and Shelf 12 come out.

## Tasks 3 and 4

Top 3 per category uses row_number with partition by category. row_number never gives ties, so if two products have the same sales one of them is picked randomly, I would use rank if the business wants ties shown. Month change uses lag over partition by product ordered by month, change = sales minus lag. First month of a product is NULL because there is no previous month. A month with no sales for a product has no row at all (e.g. Chair has no January), so lag compares with the last month that had sales and not strictly the previous calendar month.

## Task 5, mongo transaction or not

| situation | what to use |
|---|---|
| change stock of one product (check and decrement) | single document updateOne with filter stock >= qty and $inc. It is atomic by itself, no transaction needed, fast |
| reserve stock if the product doc also holds the reserved count | same, one document |
| order + order lines + stock of many products must all succeed or all fail | multi document transaction (needs a replica set, a bit slower, can have write conflicts and need retry) |

In mongo the order lines can be embedded inside the order document, so insert order is also one document. Only the stock decrement across several product documents really needs a transaction, because each product is its own document. stock_update.js shows the single document $inc. I did not run the js files (no mongod running), only node --check.
