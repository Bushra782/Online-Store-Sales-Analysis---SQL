# Online-Store-Sales-Analysis-SQL
SQL analysis of a fictional online store's sales, customers and products using PostgreSQL.

# Database
| Table       | Rows  | Links to             |
|---          |---    |---                   |
| categories  | 6     |                      |
| products    | 27    | categories           |
| customers   | 120   |                      |
| employees   | 12    | employees (manager)  |
| orders      | 600   | customers, employees |
| order_items | 1,189 | orders, products     |
| payments    | 566   | orders               |

## Skills used
Filtering and sorting, GROUP BY and HAVING, inner, left and self joins, date and time functions, subqueries, CASE, CTEs and window functions (RANK, LAG, running total).

## Key findings
Revenue means the value of delivered orders.

1. Electronics earns the most: 701,415, or 36% of revenue. Toys earns the least (2.8%).
2. January to November revenue rose from 164,941 (2024) to 566,750 (2025) and 1,071,454 (2026). The customer base also grew as people signed up.
3. UPI is the leading payment method, with about 49% of the amount collected.
4. 74 of 600 orders (12.3%) were cancelled or returned.
5. The top 10 customers bring in about 21.5% of revenue.
