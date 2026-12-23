use air_db;

-- task 3: rank passengers by fare in each flight
select f.flight_no, p.pax_name, b.fare,
       rank() over (partition by b.flight_id order by b.fare desc) as rnk,
       dense_rank() over (partition by b.flight_id order by b.fare desc) as dense_rnk
from bookings b
join flights f on f.flight_id = b.flight_id
join passengers p on p.pax_id = b.pax_id
order by f.flight_no, b.fare desc, p.pax_name;

-- task 4: same thing as cte + running total of revenue per flight
with fare_list as (
  select b.booking_id, b.flight_id, f.flight_no, p.pax_name, b.fare
  from bookings b
  join flights f on f.flight_id = b.flight_id
  join passengers p on p.pax_id = b.pax_id
),
ranked as (
  select *,
         rank() over (partition by flight_id order by fare desc) as rnk,
         dense_rank() over (partition by flight_id order by fare desc) as dense_rnk
  from fare_list
)
select flight_no, pax_name, fare, rnk, dense_rnk,
       -- rows between is needed, otherwise ties get the same running total
       sum(fare) over (partition by flight_id order by fare desc, booking_id
                       rows between unbounded preceding and current row) as running_revenue
from ranked
order by flight_no, fare desc, booking_id;
