# Join choice note (set 1)

I picked the join type by asking one thing: which rows must stay in the result even if there is no match.

| query | join used | why |
|---|---|---|
| 1 delayed shipments with carrier | inner | every shipment has a carrier, I only want rows that match |
| 2 hubs with no outbound shipments | left + is null | I need the hubs that have NO match, so I keep all hubs and filter the nulls |
| 3 employee and supervisor | self left join | Asha has no supervisor, inner join would drop her |
| 4 shipments per customer | left | Zenith Metals has 0 shipments but should still show with 0 |
| 5 customers vs shipments | left union right (full) | I wanted both sides: customer with no shipment and shipment with no customer (ship 13). MySQL has no FULL JOIN so I did left join UNION right join. UNION (not UNION ALL) removes the matched rows that come twice |
| 6 origin and destination names | inner x2 | same hubs table joined twice with different aliases |
| 7 cost per carrier | inner | only carriers with shipments matter here |
| 8 shipments with no delivered event | left + is null | the delivered condition is in the ON clause, if I put it in WHERE the left join would turn into an inner join |
| 9 events per shipment | left | ship 13 has no events, count shows 0 |
| 10 employee in other hub than boss | self inner | employees without a boss can't be compared so inner is fine |

## subquery vs join (task 3)
Query 14 (IN) and query 18 (join) give the same names. The IN one reads better for me because it says "customers whose id is in the FastLine shipments". The join needs distinct, or a customer with many shipments shows many times.

Query 13 (subquery in having) and query 19 (derived tables joined) give the same carriers. Here the subquery is easier to read. The join version has two derived tables and is longer. The join form can be faster on big data, but MySQL 8 usually plans both the same, so I would keep the readable one.

## embedding vs $lookup (task 5)
Embedding is better when the child data is always read with the parent and stays small, like the events of one shipment (3 or 4 events). One read, no join. $lookup is better when the child collection is big or used on its own, or when it is shared (customers have many shipments, a carrier has thousands). Then embedding makes the parent document too big and duplicates data. $lookup is also slower than a SQL join on large data, so for hot paths I would embed.
