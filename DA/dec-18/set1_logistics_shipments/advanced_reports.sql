use logistics;

-- task 1: ten join questions
-- delay = delivered_date - promised_date in days

-- query 1: shipments delayed more than 2 days with carrier name (inner join)
select s.ship_id, c.carrier_name, datediff(s.delivered_date, s.promised_date) as delay_days
from shipments s
inner join carriers c on c.carrier_id = s.carrier_id
where datediff(s.delivered_date, s.promised_date) > 2
order by s.ship_id;

-- query 2: hubs with no outbound shipments (left join, null check)
select h.hub_id, h.hub_name
from hubs h
left join shipments s on s.origin_hub_id = h.hub_id
where s.ship_id is null;

-- query 3: employees with their supervisors (self join, left so the top boss stays)
select e.emp_name as employee, b.emp_name as supervisor
from employees e
left join employees b on b.emp_id = e.supervisor_id
order by e.emp_id;

-- query 4: shipment count per customer, including customers with none (left join)
select c.cust_name, count(s.ship_id) as shipments
from customers c
left join shipments s on s.customer_id = c.customer_id
group by c.customer_id, c.cust_name
order by c.customer_id;

-- query 5: full join customers and shipments (mysql has no full join, so left join union right join)
select c.cust_name, s.ship_id
from customers c
left join shipments s on s.customer_id = c.customer_id
union
select c.cust_name, s.ship_id
from customers c
right join shipments s on s.customer_id = c.customer_id
order by ship_id, cust_name;

-- query 6: shipments with origin and destination hub names (two joins to the same table)
select s.ship_id, o.hub_name as origin, d.hub_name as destination
from shipments s
inner join hubs o on o.hub_id = s.origin_hub_id
inner join hubs d on d.hub_id = s.dest_hub_id
order by s.ship_id;

-- query 7: total and average cost per carrier (inner join)
select c.carrier_name, count(*) as shipments, sum(s.cost) as total_cost, round(avg(s.cost),2) as avg_cost
from carriers c
inner join shipments s on s.carrier_id = c.carrier_id
group by c.carrier_id, c.carrier_name;

-- query 8: shipments that have no delivered event (left join, null check)
select s.ship_id, s.customer_id
from shipments s
left join delivery_events e on e.ship_id = s.ship_id and e.event_type = 'DELIVERED'
where e.event_id is null;

-- query 9: event count and last event time per shipment (left join so ship 13 shows)
select s.ship_id, count(e.event_id) as events, max(e.event_time) as last_event
from shipments s
left join delivery_events e on e.ship_id = s.ship_id
group by s.ship_id
order by s.ship_id;

-- query 10: employees who work in a different hub than their supervisor (self join)
select e.emp_name, eh.hub_name as emp_hub, b.emp_name as supervisor, bh.hub_name as boss_hub
from employees e
inner join employees b on b.emp_id = e.supervisor_id
inner join hubs eh on eh.hub_id = e.hub_id
inner join hubs bh on bh.hub_id = b.hub_id
where e.hub_id <> b.hub_id;

-- task 2: subqueries

-- query 11: customers who shipped to every hub (double not exists)
select c.cust_name
from customers c
where not exists (
  select 1 from hubs h
  where not exists (
    select 1 from shipments s
    where s.customer_id = c.customer_id and s.dest_hub_id = h.hub_id
  )
);

-- query 12: same question with count, to cross check
select c.cust_name
from customers c
where (select count(distinct s.dest_hub_id) from shipments s where s.customer_id = c.customer_id)
    = (select count(*) from hubs);

-- query 13: carriers whose average delay is above the overall average
select c.carrier_name, round(avg(datediff(s.delivered_date, s.promised_date)),2) as avg_delay
from carriers c
inner join shipments s on s.carrier_id = c.carrier_id
where s.delivered_date is not null
group by c.carrier_id, c.carrier_name
having avg(datediff(s.delivered_date, s.promised_date)) >
  (select avg(datediff(delivered_date, promised_date)) from shipments where delivered_date is not null);

-- query 14: IN, customers who used carrier FastLine
select cust_name from customers
where customer_id in (select customer_id from shipments where carrier_id = 1);

-- query 15: EXISTS, hubs that received at least one shipment
select hub_name from hubs h
where exists (select 1 from shipments s where s.dest_hub_id = h.hub_id);

-- query 16: ANY, shipments costing more than any shipment of Birla Fabs (customer 2)
select ship_id, cost from shipments
where cost > any (select cost from shipments where customer_id = 2)
order by ship_id;

-- query 17: ALL, shipments costing more than all shipments of RoadKing (carrier 3)
select ship_id, cost from shipments
where cost > all (select cost from shipments where carrier_id = 3)
order by ship_id;

-- task 3: two subqueries rewritten as joins

-- query 18: query 14 as a join (distinct needed because a customer can have many shipments)
select distinct c.cust_name
from customers c
inner join shipments s on s.customer_id = c.customer_id
where s.carrier_id = 1;

-- query 19: query 13 as a join against a derived table with the overall average
select c.carrier_name, round(t.avg_delay,2) as avg_delay
from (
  select carrier_id, avg(datediff(delivered_date, promised_date)) as avg_delay
  from shipments where delivered_date is not null
  group by carrier_id
) t
inner join carriers c on c.carrier_id = t.carrier_id
inner join (
  select avg(datediff(delivered_date, promised_date)) as overall
  from shipments where delivered_date is not null
) o on t.avg_delay > o.overall;

-- task 4: second highest shipping cost per hub (origin hub), nested subquery
-- query 20
select h.hub_name, t.second_cost
from hubs h
inner join (
  select s.origin_hub_id, max(s.cost) as second_cost
  from shipments s
  where s.cost < (select max(cost) from shipments x where x.origin_hub_id = s.origin_hub_id)
  group by s.origin_hub_id
) t on t.origin_hub_id = h.hub_id
order by h.hub_id;
