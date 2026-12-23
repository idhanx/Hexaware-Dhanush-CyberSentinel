use retail_db;
-- run this on a fresh schema_seed.sql, so only the jan-mar orders are there

-- task 3: top 3 products by sales in each category
with sales as (
  select p.product_id, p.pname, p.category, sum(l.qty * l.unit_price) as total_sales
  from products p
  join order_lines l on l.product_id = p.product_id
  group by p.product_id, p.pname, p.category
),
ranked as (
  select *,
         row_number() over (partition by category order by total_sales desc) as rn
  from sales
)
select category, rn, pname, total_sales
from ranked
where rn <= 3
order by category, rn;

-- task 4: month on month change of sales per product
with monthly as (
  select l.product_id, date_format(o.order_date, '%Y-%m') as mon,
         sum(l.qty * l.unit_price) as sales
  from order_lines l
  join orders o on o.order_id = l.order_id
  group by l.product_id, date_format(o.order_date, '%Y-%m')
)
select p.pname, m.mon, m.sales,
       lag(m.sales) over (partition by m.product_id order by m.mon) as prev_sales,
       m.sales - lag(m.sales) over (partition by m.product_id order by m.mon) as change_amt,
       lead(m.sales) over (partition by m.product_id order by m.mon) as next_sales
from monthly m
join products p on p.product_id = m.product_id
order by p.pname, m.mon;
