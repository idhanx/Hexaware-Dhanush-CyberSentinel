use retailreturns;

-- task 1: ten join questions

-- query 1: products with return rate above 10 percent (sold and returned qty summed separately first)
select p.product_name, sl.sold, coalesce(rt.returned,0) as returned,
  round(coalesce(rt.returned,0) * 100 / sl.sold, 1) as return_pct
from products p
inner join (select product_id, sum(qty) as sold from sales group by product_id) sl on sl.product_id = p.product_id
left join (select product_id, sum(qty) as returned from returns group by product_id) rt on rt.product_id = p.product_id
where coalesce(rt.returned,0) * 100 / sl.sold > 10;

-- query 2: customers with returns but no refund (left join, null check)
select distinct c.cust_name, r.return_id
from returns r
inner join customers c on c.customer_id = r.customer_id
left join refunds f on f.return_id = r.return_id
where f.refund_id is null;

-- query 3: store with the highest refund value
select store_name, total_refund
from store_refunds
where total_refund = (select max(total_refund) from store_refunds);

-- query 4: employees and their managers (self join, left so Gita stays)
select e.emp_name as employee, m.emp_name as manager
from employees e
left join employees m on m.emp_id = e.manager_id
order by e.emp_id;

-- query 5: every return with product, customer and store (inner joins)
select r.return_id, p.product_name, c.cust_name, s.store_name, r.reason
from returns r
inner join products p on p.product_id = r.product_id
inner join customers c on c.customer_id = r.customer_id
inner join stores s on s.store_id = r.store_id
order by r.return_id;

-- query 6: refund total per store, stores with no refund also shown (left join inside the view)
select store_name, region, total_refund from store_refunds order by store_id;

-- query 7: products that were never returned (left join, null check)
select p.product_name
from products p
left join returns r on r.product_id = p.product_id
where r.return_id is null;

-- query 8: returns and refunded money per reason (left join so unrefunded returns still count)
select r.reason, count(*) as returns, coalesce(sum(f.amount),0) as refunded
from returns r
left join refunds f on f.return_id = r.return_id
group by r.reason;

-- query 9: returns with feedback rating, no feedback shows null (left join)
select r.return_id, fb.rating, fb.comment
from returns r
left join returns_feedback fb on fb.return_id = r.return_id
order by r.return_id;

-- query 10: full join of returns and refunds (mysql has no full join: left join union right join)
-- shows returns without refund and the goodwill refund without a return
select r.return_id, f.refund_id, f.amount
from returns r
left join refunds f on f.return_id = r.return_id
union
select r.return_id, f.refund_id, f.amount
from returns r
right join refunds f on f.return_id = r.return_id
order by refund_id, return_id;

-- task 2: IN / NOT IN and the null pitfall

-- query 11: IN, returns that have a refund
select return_id from returns
where return_id in (select return_id from refunds);

-- query 12: NOT IN, returns without refund. WRONG: refund 7 has return_id null so this gives no rows
select return_id from returns
where return_id not in (select return_id from refunds);

-- query 13: why, a comparison with null is unknown (neither true nor false)
select 6 not in (1,2,3) as without_null, 6 not in (1,2,null) as with_null;

-- query 14: fix 1, NOT EXISTS gives the right answer (returns 6 and 8)
select r.return_id from returns r
where not exists (select 1 from refunds f where f.return_id = r.return_id);

-- query 15: fix 2, filter the nulls out inside the subquery
select return_id from returns
where return_id not in (select return_id from refunds where return_id is not null);

-- task 3: any and all, each store against the other stores in its region

-- query 16: stores with refunds higher than at least one other store of the region (any)
select s.store_name, s.region, s.total_refund
from store_refunds s
where s.total_refund > any (
  select o.total_refund from store_refunds o where o.region = s.region and o.store_id <> s.store_id
);

-- query 17: stores with refunds higher than every other store of the region (all)
-- Desert Point is alone in West, all over an empty set is true, so it shows up
select s.store_name, s.region, s.total_refund
from store_refunds s
where s.total_refund > all (
  select o.total_refund from store_refunds o where o.region = s.region and o.store_id <> s.store_id
);

-- query 18: stores with refunds lower than every other store of the region, empty set rule again
select s.store_name, s.region, s.total_refund
from store_refunds s
where s.total_refund < all (
  select o.total_refund from store_refunds o where o.region = s.region and o.store_id <> s.store_id
);

-- task 4: two nested subqueries

-- query 19: products that had a return with a refund above the average refund (three levels)
select product_name from products
where product_id in (
  select product_id from returns
  where return_id in (
    select return_id from refunds
    where amount > (select avg(amount) from refunds)
  )
);

-- query 20: customers who returned something at the store(s) with the highest refund value
select cust_name from customers
where customer_id in (
  select customer_id from returns
  where store_id in (
    select store_id from store_refunds
    where total_refund = (select max(total_refund) from store_refunds)
  )
);
