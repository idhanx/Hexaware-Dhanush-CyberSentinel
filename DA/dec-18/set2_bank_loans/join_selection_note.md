# Join selection note (set 2)

My rule: inner join when I only want rows that match on both sides, left join when one side must stay even with no match, and exists / not exists when I only need to know if a match is there.

| query | what I used | why |
|---|---|---|
| 1 overdue loans | left join + group by | a loan with zero repayments must still count (paid = 0). Inner join would lose it |
| 2 customers in 2+ branches | inner + count distinct | only customers with loans matter |
| 3 guarantors who are borrowers | self join on customers (guarantor and loan owner are both rows of customers) | one table plays two roles |
| 4 branches with no loans | left join + is null | need the unmatched side |
| 6 customers with no loans | left join + is null | same reason |
| 9 borrower and guarantor | inner for borrower, left x2 for guarantor | loans without a guarantor should still show |
| 10 loans per branch | left | Velachery has 0 loans but must show |
| 11 exposure vs bank average | uncorrelated subquery | the average is one number, runs once |
| 12 exposure vs branch average | correlated subquery | the average changes for every branch, so it needs the outer branch_id and runs per group |
| 13, 14 no repayment in 60 days | exists / not exists | I only check if any recent row is there. A left join would give duplicates and need distinct. Not exists is also safe if a column is null |
| 15 branch max above avg of maxes | nested subquery | average of max needs an inner group by first, then outer avg |

## notes
Query 13 is by customer (Bala and Divya). Arun has one loan with no recent payment (loan 2) but his loan 1 was paid on 2026-06-05, so he is not in the customer list. Query 14 shows that loan level result.

The 60 day cutoff is 2026-05-01 because I fixed today as 2026-06-30 so the output stays the same every run.

Correlated vs uncorrelated: for 11 the subquery is run one time. For 12 it is run for each group, but with this small data it does not matter. On big data I would rewrite 12 as a join with a derived table of branch averages.

## embedding vs $lookup (mongo)
Repayments grow all the time (one per month), so I did not embed them inside the loan. Customer details are small but shared between loans, so I use $lookup. Guarantors could be embedded in the loan since a loan has only 1 or 2 of them.
