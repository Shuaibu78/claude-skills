# Failure modes: data, concurrency, networks, deploys

Most of the bugs a style review misses live here. Sources: DDIA (Kleppmann) and Release It! 2nd ed. (Nygard). These rules apply equally to SQL, ORMs, HTTP clients, queues and caches.

## 1. Questions for every write, external call, job or consumer

1. **Hang:** what if this call never returns? Which timeout bounds it, and does the caller's overall deadline cover the callee timeouts plus retries?
2. **Unknown outcome:** what if it times out but succeeded on the other side? Is a retry safe (idempotent or deduplicated)?
3. **Crash halfway:** what if the process dies between step A and step B (deploy, OOM, eviction)? What state is left, who finishes or cleans it, and can it get stuck forever?
4. **Twice at once:** what if this runs twice concurrently (two requests, two pods, a retry plus the original)? What stops both from winning?
5. **Stale premise:** what if another request changes the data I read before I write?
6. **Volume:** what if this returns 0, 1 or 10 million rows? Is it paginated and bounded in memory and in response size?
7. **Slow dependency:** what if the dependency is slow rather than down, for an hour? Does this fail fast, trip a breaker, degrade, or pile up threads and connections?
8. **Spike:** what if a retry storm or a synchronised burst arrives (cron on the hour, cache expiry, mass email)?
9. **Mixed versions:** what if old and new code run side by side for ten minutes, against old data and the old schema?
10. **Staleness and clocks:** what if the replica or cache is stale, or a clock is skewed? Does anything compare timestamps from different machines?
11. **Bad reply:** what if the dependency returns malformed or empty data, an unexpected status, or HTML instead of JSON?
12. **Escaped side effect:** what if an email, charge or webhook fires and then the transaction rolls back, or the message is redelivered?
13. **Expired lock:** what if the lock or lease holder pauses past its expiry? Does the resource reject the stale writer?
14. **Silence:** if this fails, where does an operator see it, and at the right severity?

## 2. Rules

### Races and transactions [DDIA 7, 9]

- **Read-modify-write.** Flag when code loads a value (a counter, balance, status, stock, or a JSON or array column), changes it in app code, and saves it back with no atomic statement, row lock or version check. Concurrent requests lose updates. Fix with one of:
  - an atomic expression: `UPDATE … SET n = n + 1`, `$inc`, `INCR`;
  - `SELECT … FOR UPDATE` in the same transaction;
  - a version or compare-and-set (CAS) column.
- **Check-then-act / write skew.** Flag when a transaction does `SELECT exists/count WHERE …`, branches in code, then inserts or updates. Typical cases: "email not taken", "seat free", "at least one admin remains", "under quota". Snapshot isolation lets both transactions pass. Fix with one of:
  - a unique or exclusion constraint, or one conditional statement (`INSERT … WHERE NOT EXISTS`, `UPDATE … WHERE stock >= :n`);
  - `FOR UPDATE` on every row the decision reads (this locks nothing when zero rows match);
  - serializable isolation plus a retry.
- **Uniqueness lives in the database.** Use a unique index, catch the violation and map it to 409. `INSERT … ON CONFLICT`. Multi-column uniques with nullable columns need partial or `COALESCE` indexes, because NULLs are distinct.
- **`ON CONFLICT DO UPDATE` overwrites unconditionally.** If the update must be gated, do `insert … orIgnore` and then a locked read-and-update.
- **State transitions are CAS:** `UPDATE … SET status='running' WHERE id=? AND status='pending' RETURNING …`. Branch on the affected rows. After a lost race, re-read instead of silently dropping the work.
- **Lock the whole premise, in a consistent order, briefly.** Never hold a lock or transaction across an HTTP call, user think-time, a sleep or a publish.
- **Know the real isolation level.** Names differ between engines: PostgreSQL REPEATABLE READ catches lost updates but not write skew, and MySQL InnoDB RR catches neither. State the level and add explicit constraints or locks for each anomaly you need to rule out.
- **Multi-statement writes are atomic.** Validate before the first write so a request never half-applies.
- **Serializable means retry.** Use a bounded retry with backoff on serialization and deadlock errors. They should never surface as a 500.

### Idempotency, retries, side effects [DDIA 7, 11; RI 4, 5]

- **Every retry may be a duplicate.** Use an idempotency key under a unique constraint storing the result, a natural-key upsert, or a stored message id or offset that is checked before applying.
- **Retry only transient errors** (timeout, 429, 5xx, deadlock). Never 4xx, validation or constraint errors. Cap the attempts, use exponential backoff with jitter, then send to a dead letter or raise an alert.
- **Prefer delayed retry through a queue** over a tight loop in the request thread.
- **No external side effects inside a retryable or rollback-able transaction.** Use an outbox row written in the same transaction, sent by a worker that atomically claims it. Or claim first, then send with an idempotency key.
- **Ack after durable processing,** with a handler that is idempotent per message id. Exactly-once never covers external effects.
- **No dual writes** (DB, then cache, search, another service or a publish) from request code. Write one system of record and derive the rest via outbox or change data capture (CDC), or reconcile with a job.
- **Competing consumers reorder messages.** Partition by key, or carry a version and drop stale messages, or make the operation commutative.
- **Avoid last-write-wins by timestamp** for data that should merge (counters, sets).

### Timeouts and integration points [DDIA 8; RI 4, 5]

- **Every call out of the process has connect and read timeouts.** So does every pool checkout and lock acquire. Default client timeouts are often infinite.
- **Size timeouts from observed latency** (percentiles). A chain of deadlines must nest: each inner timeout plus its retries fits inside the outer one, and the overall deadline matches what the client waits for. A `Promise.race` doesn't cancel the loser.
- **Integration points fail slowly and strangely:** hangs, half-open sockets, an HTML 404 instead of JSON, unknown statuses. Parse defensively and validate at the boundary before mapping replies to domain objects.
- **Circuit breaker** on flaky or critical dependencies where callers would otherwise pile up. It needs a distinct "open" error, a fallback the business has agreed, and visible state changes.
- **Fail fast:** validate input, permissions and dependency availability before taking connections or doing expensive work.
- **No locks held across I/O.** No hand-rolled pools, queues or locks; use proven primitives.
- **Pooled connections** need keepalive or a max lifetime below the idle timeout of any firewall or load balancer in between.

### Bounds and capacity [RI 4, 5]

- **Bound every query** (`LIMIT`, pagination, a server-enforced max page size), every in-memory collection, every queue or channel, and every fan-out (`Promise.all` over user-sized input). "Only zero, one and lots."
- **Don't rely on producers keeping data small.** Imports, bugs and abusers fill tables.
- **Back pressure inside the system, load shedding at the edge** (429/503 early). Don't keep working on requests whose caller has already timed out.
- **Bulkheads:** separate pools or queues per dependency or priority class, and per-tenant limits, so one slow thing can't starve everything.
- **Governors on bulk automation** (delete, scale down, mass send): batch sizes, rate caps, dry-run.
- **Steady state:** every table, log, cache, temp dir and session store has retention or a size limit.
- **Dogpile and self-denial:** jitter TTLs and schedules, single-flight cache refills, and send mass messages in waves.
- **Match capacities between tiers.** Rate-limit calls to a provider to the provider's capacity.

### Time and clocks [DDIA 8]

- **Never order events, resolve conflicts or expire leases with wall-clock times from different machines.** Use DB sequences or versions, a single writer, the database's own `now()` used consistently, or fencing tokens.
- **Durations use a monotonic clock.**
- **Processes can pause for seconds** (GC, VM suspend). "If I hold the lock, then write" needs a fencing token checked by the resource, or a conditional write on a version.
- **Cron on every pod is safe only if the claim is atomic,** not merely because a lock with a TTL exists.

### Replication and caches [DDIA 5, 9]

- **Read-your-writes:** after a write, the same user's next read goes to the primary, or the cache is updated or invalidated before returning.
- **Decisions that must be exact** (uniqueness, stock, balance, lock holder) read the primary or use an atomic conditional write, never a cache or replica.
- **Writing a blob or row and then enqueueing a message** can race against replica lag. Enqueue after a confirmed write, or retry on not-found.
- **After failover, ids and counters mirrored elsewhere may be reused.** Prefer non-reused ids (UUID/ULID).
- **The cache key includes every input that changes the output,** including the source version (`updatedAt`) and prompt or model versions. Use a shared cache when invalidation must cross processes.

### Deploys and evolution [DDIA 4; RI 13, 14]

- **Old and new code coexist in every rolling deploy.** Use expand, then contract:
  1. Add a nullable or defaulted column, table or field.
  2. Deploy code that reads both shapes.
  3. Backfill in batches.
  4. Switch the writers.
  5. Drop the old thing in a later release.

  Never drop or rename a column the previous release still maps.
- **Ship the write change before a data migration** that depends on it. Otherwise old pods re-create the old format.
- **Don't drop unknown fields:** partial updates beat whole-object saves when newer versions add fields.
- **Only add fields with defaults; never reuse a field name or tag with a new meaning.**
- **APIs are additive:** accept a superset of the old input and return a superset of the old output. Tightening validation on an existing field is a breaking change. When a break is unavoidable, version it and run old and new side by side.
- **Schemaless and JSON columns** need a version tag or a tolerant reader for every old shape.
- **Ids above 2^53 or money in JSON** travel as strings.
- **Large backfills** are batched; don't rewrite the whole table in one locking statement. Test migrations on production-like data (old rows, NULLs, legacy shapes).
- **Instances drain before shutdown and pass a readiness check before taking traffic.**

### Observability [RI 5, 8]

- **Health checks report real state:** version, whether the instance accepts work, and pool, breaker and queue status. A static 200 isn't a health check.
- **ERROR means an operator must act.** Breaker trips and an unreachable DB are errors. Validation failures and 404s are not.
- **Silent failure paths** (a swallowed catch, a parked job, a give-up after retries) report to error tracking. Alert only when something actually changed, and dedupe alerts.
- **Logging can't take the system down:** rotation, size caps, non-blocking sinks.
- **Test failure modes:** slow, empty, garbage and refused responses; production-sized data; runs long enough to cross idle timeouts.

## 3. When not to apply

- **Single-row invariants** are cheaper as a constraint or an atomic UPDATE. Use serializable isolation or materialised locks only when the premise spans rows.
- **Compensation can be enough:** some constraints (overbooking, a rare duplicate) can be handled by apology and compensation, if the business agrees and the path exists.
- **Circuit breakers add state and tuning.** Skip them for cheap, rarely failing calls already bounded by timeouts.
- **Wall-clock time is fine** for human-facing timestamps and coarse scheduling.
- **Single-node systems** don't need fencing or linearizability, but timeouts, bounds, atomic updates and idempotent retries still apply.
- **No universal timeout or retry number exists.** Measure: too short causes false failures, too long ties up resources.
