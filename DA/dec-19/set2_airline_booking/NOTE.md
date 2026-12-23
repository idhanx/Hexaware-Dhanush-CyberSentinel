# Airline Seat Booking

Reserve a seat and record the booking in one transaction, even if two people pick the same seat.

Files: schema_seed.sql, booking_transaction.sql, ranking_report.sql, booking_txn.js, explanation.md.

## Run

```bash
mysql -u root -p < schema_seed.sql
mysql -u root -p < booking_transaction.sql
mysql -u root -p < ranking_report.sql
mongosh --file booking_txn.js   # needs a replica set
```

## Mongo output (booking_txn.js)

```
Arun: booked HX101-1F
Meena: failed - seat already booked
[
  {
    _id: 'HX101-1F',
    flight: 'HX101',
    seat: '1F',
    status: 'BOOKED'
  },
  {
    _id: 'HX101-1E',
    flight: 'HX101',
    seat: '1E',
    status: 'BOOKED'
  }
]
[
  {
    _id: ObjectId('6b27c0d3041dae824fb2b85b'),
    seat: 'HX101-1F',
    pax: 'Arun',
    fare: 5000,
    bookedAt: ISODate('2026-12-20T11:49:39.954Z')
  }
]
```

## SQL output (booking_transaction.sql)

```
+--------+------+
| result | seat |
+--------+------+
| BOOKED | 2D   |
+--------+------+
+-----------------------------+
| result                      |
+-----------------------------+
| BOOKING FAILED, ROLLED BACK |
+-----------------------------+
ERROR 1644 (45000) at line 41: seat already booked
+-----------------------------+
| result                      |
+-----------------------------+
| BOOKING FAILED, ROLLED BACK |
+-----------------------------+
ERROR 1644 (45000) at line 42: seat does not exist
+---------+-----------+---------+--------+
| seat_id | flight_id | seat_no | status |
+---------+-----------+---------+--------+
|       7 |         2 | 2A      | BOOKED |
|       8 |         2 | 2B      | BOOKED |
|       9 |         2 | 2C      | BOOKED |
|      10 |         2 | 2D      | BOOKED |
+---------+-----------+---------+--------+
+----------------+
| bookings_on_2D |
+----------------+
|              1 |
+----------------+
```

## SQL output (ranking_report.sql)

```
+-----------+----------+---------+-----+-----------+
| flight_no | pax_name | fare    | rnk | dense_rnk |
+-----------+----------+---------+-----+-----------+
| HX101     | Meena    | 7000.00 |   1 |         1 |
| HX101     | Ravi     | 7000.00 |   1 |         1 |
| HX101     | Arun     | 5000.00 |   3 |         2 |
| HX101     | Kiran    | 5000.00 |   3 |         2 |
| HX101     | Divya    | 4000.00 |   5 |         3 |
| HX202     | Vikram   | 9000.00 |   1 |         1 |
| HX202     | Latha    | 8000.00 |   2 |         2 |
| HX202     | Sana     | 8000.00 |   2 |         2 |
+-----------+----------+---------+-----+-----------+
+-----------+----------+---------+-----+-----------+-----------------+
| flight_no | pax_name | fare    | rnk | dense_rnk | running_revenue |
+-----------+----------+---------+-----+-----------+-----------------+
| HX101     | Meena    | 7000.00 |   1 |         1 |         7000.00 |
| HX101     | Ravi     | 7000.00 |   1 |         1 |        14000.00 |
| HX101     | Arun     | 5000.00 |   3 |         2 |        19000.00 |
| HX101     | Kiran    | 5000.00 |   3 |         2 |        24000.00 |
| HX101     | Divya    | 4000.00 |   5 |         3 |        28000.00 |
| HX202     | Vikram   | 9000.00 |   1 |         1 |         9000.00 |
| HX202     | Sana     | 8000.00 |   2 |         2 |        17000.00 |
| HX202     | Latha    | 8000.00 |   2 |         2 |        25000.00 |
+-----------+----------+---------+-----+-----------+-----------------+
```
