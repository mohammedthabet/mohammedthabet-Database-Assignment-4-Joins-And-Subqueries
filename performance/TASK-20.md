
# Task 20 — Developer A vs. Developer B

## 1. Same result?

- Rows returned by A: 15,044
- Rows returned by B: 15,044
- Rows only in A: 0
- Rows only in B: 0

Both queries return identical results. I verified this using EXCEPT in both directions and compared the row counts.

## 2. Actual execution plans

### Developer A

![Developer A plan](screenshots/01-dev-a-actual-plan.png)

### Developer B

![Developer B plan](screenshots/02-dev-b-actual-plan.png)

Both queries produced the same observed execution plan shape, although their SQL syntax is different.

## 3. Operators

| Logical operator | Physical operator | Explanation |
|---|---|---|
| Index Scan | Nonclustered Index Scan | Reads the index on Enrollments to obtain student identifiers. The optimizer can use the relevant index rather than reading the entire base table. |
| Aggregate | Stream Aggregate | Groups enrollment student identifiers, reducing duplicate values before joining. |
| Repartition Streams | Parallelism | Redistributes enrollment rows between parallel workers. |
| Bitmap Create | Bitmap | Creates a bitmap filter to reduce unnecessary processing of nonmatching keys. |
| Index Scan | Nonclustered Index Scan | Reads the StudentProfiles index to obtain student identifiers and student numbers. |
| Repartition Streams | Parallelism | Redistributes student rows between parallel workers. |
| Right Semi Join | Hash Match | Returns matching students without producing multiple copies for multiple matching enrollments. Hashing supports efficient matching of large equality-join inputs. |
| Sort | Sort | Produces the requested ordering by StudentNumber and Id. |
| Gather Streams | Parallelism | Combines the parallel output streams into a single result stream. |

The SELECT node represents the statement root that returns the final result.

SQL Server selected parallel execution and hash-based matching for the observed data volumes and available indexes.

## 4. Duplicate enrollments

Developer A uses INNER JOIN followed logically by DISTINCT.

Developer B uses EXISTS, which expresses the requirement to find students with at least one matching enrollment.

In both actual plans, SQL Server uses Stream Aggregate and a Hash Match Right Semi Join. The aggregate reduces duplicate enrollment keys, and the semi join ensures that repeated enrollment matches do not multiply the student rows.

Both approaches therefore return 15,044 distinct students.

## 5. Seek / Scan / Sort / Aggregate

Both plans contain:

- Nonclustered Index Scan on Enrollments.
- Nonclustered Index Scan on StudentProfiles.
- Stream Aggregate.
- Sort.
- Hash Match Right Semi Join.
- Parallelism operators and a bitmap filter.

Neither observed plan contains an Index Seek or a Table Scan.

## 6. STATISTICS IO and TIME

### Developer A

![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)

### Developer B

![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)

| Metric | Developer A | Developer B |
|---|---:|---:|
| Enrollments logical reads | 4311 | 4311 |
| StudentProfiles logical reads | 587 | 587 |
| Total logical reads | 4898 | 4898 |
| Physical reads | 0 | 0 |
| Initial CPU time (ms) | 109 | 91 |
| Initial elapsed time (ms) | 192 | 187 |

Both queries performed the same number of logical reads. Zero physical reads indicate that no physical page reads were reported during these executions.

## 7. Five runs after warm-up

Both queries were warmed up before measurement. The execution order was alternated across five runs under the same test conditions, with actual plan capture disabled during the repeated timing measurements.

All measurements are in milliseconds.

| Run | Order | A CPU | A elapsed | B CPU | B elapsed |
|---|---|---:|---:|---:|---:|
| 1 | A → B | 108 | 155 | 78 | 183 |
| 2 | B → A | 95 | 130 | 15 | 129 |
| 3 | A → B | 125 | 130 | 0 | 130 |
| 4 | B → A | 95 | 129 | 93 | 125 |
| 5 | A → B | 78 | 132 | 109 | 133 |
| Avg | — | 100.2 | 135.2 | 59.0 | 140.0 |

![Five runs results](screenshots/05-five-runs-results.png)

The screenshot summarizes the recorded STATISTICS TIME measurements. CPU values varied considerably, including one reported zero CPU measurement for B.

## 8. Comparison

| Metric | Developer A | Developer B |
|---|---|---|
| Returned rows | 15044 | 15044 |
| Logical reads | 4898 | 4898 |
| Physical reads | 0 | 0 |
| Average CPU time (ms) | 100.2 | 59.0 |
| Average elapsed time (ms) | 135.2 | 140.0 |
| Main logical operators | Aggregate, Right Semi Join, Sort | Aggregate, Right Semi Join, Sort |
| Main physical operators | Index Scan, Stream Aggregate, Hash Match, Sort, Parallelism | Index Scan, Stream Aggregate, Hash Match, Sort, Parallelism |
| Estimated subtree cost | 4.59575 | 4.5954 |
| Final conclusion | Slightly lower average elapsed time | Lower measured average CPU time |

## 9. Conclusion

Developer A was slightly faster based on the five-run average elapsed time: 135.2 ms compared with 140.0 ms for Developer B.

The difference was only 4.8 ms, approximately 3.4% of Developer B's average elapsed time. Developer B recorded lower average CPU time, although the CPU measurements showed substantial variation.

Both queries had identical logical reads and produced the same observed execution plan shape. Therefore, the measurements do not establish a decisive performance advantage for either query.

The result could change as data volume, data distribution, indexes, statistics, available memory, parallelism, or server workload changes. A different execution plan could favor either query.

I would prefer EXISTS for expressing this particular business requirement because it clearly communicates that each student needs at least one matching enrollment. Performance should be verified using actual execution plans and measurements rather than assuming EXISTS or DISTINCT is always faster.

