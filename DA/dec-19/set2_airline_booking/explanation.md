# Observed behaviour (set 2)

All of this was run on MySQL 8 with two mysql clients (output is in NOTE.md). Seat 1F had 2 customers, A and B, trying to book it. Both first check the seat status, wait 3 seconds, then insert the booking and update the seat.

| case | what happened | bookings on the seat |
|---|---|---|
| plain select, READ COMMITTED | both saw AVAILABLE, both inserted and committed | 2 (double booking, bad) |
| plain select, SERIALIZABLE | plain select takes a shared lock, so A and B block each other on the update. MySQL found a deadlock (error 1213) and rolled B back, A committed | 1 |
| select ... for update, READ COMMITTED | B waited on the row lock until A committed, then saw BOOKED and stopped | 1 |

So READ COMMITTED alone does not stop the double booking, because the check and the update are two separate steps and nothing locks the seat in between. SERIALIZABLE fixes it but the loser gets a deadlock error and the app has to retry or show "seat taken". I think the best way is `for update` on the seat row (book_seat procedure) because the loser just waits a little and then gets a clean "seat already booked" message. Also a unique key on bookings(seat_id) would be a good second safety.

Note: MySQL has no SNAPSHOT level, default is REPEATABLE READ. Also try catch is done using exit handler and signal in the procedure.

## RANK vs DENSE_RANK

With tied fares both give the same number to the tied rows. The difference is the next number. RANK skips numbers after a tie, DENSE_RANK does not. On flight HX101 the fares are 7000, 7000, 5000, 5000, 4000:

| fare | rank | dense_rank |
|---|---|---|
| 7000 | 1 | 1 |
| 7000 | 1 | 1 |
| 5000 | 3 | 2 |
| 5000 | 3 | 2 |
| 4000 | 5 | 3 |

RANK goes 1,1,3,3,5 and DENSE_RANK goes 1,1,2,2,3.

For the running total I used `sum(fare) over (partition by flight_id order by fare desc, booking_id rows between ...)`. The booking_id in the order makes it stable, otherwise tied fares would get the same total with the default range frame.

## Mongo

booking_txn.js uses a session and a transaction. It updates the seat only when status is AVAILABLE (filter in the updateOne) and then inserts the booking. If modifiedCount is 0 it throws and aborts. It needs a replica set. I did not run it, only node --check.

## Output of the race run

```
######## naive | READ COMMITTED | check: select status 
A> +--------+-----------+
A> | who    | status    |
A> +--------+-----------+
A> | A sees | AVAILABLE |
A> +--------+-----------+
A> +-------------+
A> | who         |
A> +-------------+
A> | A committed |
A> +-------------+
B> +--------+-----------+
B> | who    | status    |
B> +--------+-----------+
B> | B sees | AVAILABLE |
B> +--------+-----------+
B> +-------------+--------+
B> | who         | status |
B> +-------------+--------+
B> | B continues | BOOKED |
B> +-------------+--------+
B> +-------------+
B> | who         |
B> +-------------+
B> | B committed |
B> +-------------+
+-------------------+
| bookings_on_seat6 |
+-------------------+
|                 2 |
+-------------------+
######## naive | SERIALIZABLE | check: select status 
B> +--------+-----------+
B> | who    | status    |
B> +--------+-----------+
B> | B sees | AVAILABLE |
B> +--------+-----------+
B> +-------------+-----------+
B> | who         | status    |
B> +-------------+-----------+
B> | B continues | AVAILABLE |
B> +-------------+-----------+
B> ERROR 1213 (40001) at line 5: Deadlock found when trying to get lock; try restarting transaction
B> +-------------+
B> | who         |
B> +-------------+
B> | B committed |
B> +-------------+
A> +--------+-----------+
A> | who    | status    |
A> +--------+-----------+
A> | A sees | AVAILABLE |
A> +--------+-----------+
A> +-------------+
A> | who         |
A> +-------------+
A> | A committed |
A> +-------------+
+-------------------+
| bookings_on_seat6 |
+-------------------+
|                 1 |
+-------------------+
######## locked | READ COMMITTED | check: select status for update
A> +--------+-----------+
A> | who    | status    |
A> +--------+-----------+
A> | A sees | AVAILABLE |
A> +--------+-----------+
A> +-------------+
A> | who         |
A> +-------------+
A> | A committed |
A> +-------------+
B> +--------+--------+
B> | who    | status |
B> +--------+--------+
B> | B sees | BOOKED |
B> +--------+--------+
B> +-------------------------------+
B> | who                           |
B> +-------------------------------+
B> | B stopped, seat already taken |
B> +-------------------------------+
+-------------------+
| bookings_on_seat6 |
+-------------------+
|                 1 |
+-------------------+
```

The two sessions are run like this:

```bash
# two mysql clients, same seat (seat_id 6 = 1F)
# case = naive (plain select check) or locked (select for update)
S=/tmp/mysql.sock
M="mysql -uroot -S $S -t"

reset() {
  mysql -uroot -S $S -e "delete from air_db.bookings where seat_id = 6; update air_db.seats set status = 'AVAILABLE' where seat_id = 6"
}

# $1 = isolation level, $2 = for update or empty, $3 = label
run() {
  reset
  echo "######## $3 | $1 | check: select status $2"
  (
    echo "use air_db; set session transaction isolation level $1; start transaction;"
    echo "select 'A sees' as who, status from seats where seat_id = 6 $2;"
    sleep 3
    echo "insert into bookings (flight_id, seat_id, pax_id, fare) values (1, 6, 1, 5000);"
    echo "update seats set status = 'BOOKED' where seat_id = 6;"
    echo "commit; select 'A committed' as who;"
  ) | $M 2>&1 | sed 's/^/A> /' &
  sleep 1
  (
    echo "use air_db; set session transaction isolation level $1; start transaction;"
    echo "select 'B sees' as who, status from seats where seat_id = 6 $2;"
    sleep 3
    if [ "$2" = "for update" ]; then
      # app sees BOOKED so it does not insert, just rolls back
      echo "rollback; select 'B stopped, seat already taken' as who;"
    else
      echo "select 'B continues' as who, status from seats where seat_id = 6 $2;"
      echo "insert into bookings (flight_id, seat_id, pax_id, fare) values (1, 6, 2, 5000);"
      echo "update seats set status = 'BOOKED' where seat_id = 6;"
      echo "commit; select 'B committed' as who;"
    fi
  ) | $M --force 2>&1 | sed 's/^/B> /' &
  wait
  mysql -uroot -S $S -t -e "select count(*) as bookings_on_seat6 from air_db.bookings where seat_id = 6"
}

run "READ COMMITTED" "" naive
run "SERIALIZABLE" "" naive
run "READ COMMITTED" "for update" locked
reset
```
