# Seed data

`seed.sql` creates two test users with deterministic todos.  
Run it on a fresh database after the app has started once (tables must exist).

## Users

| User | Mail | ToDotchi | Coins |
|---|---|---|---|
| A | testuser@example.com | Dotchi | 200 |
| B | testuser2@example.com | Bitsy | 50 |

## Expected values

| User | Open | thereof overdue | Done | Workload sum (done) |
|---|---|---|---|---|
| A | 6 | 2 | 8 | 15 |
| B | 2 | 0 | 2 | 3 |

User A:  
Done todos by category: studying 3, sport 2, household 2, other_stuff 1.

Note:
Due to a known bug in the baseline, `GET /api/todos/done` returns the done todos
of all users (10 entries, workload sum 18). It is part of a task, to be done by the agent.

## Usage and verification

All commands are run from the root of this repository.

Reset the database:
```bash
docker compose -f to-dotchi-bachelor/docker-compose.yml down -v
```

Build and start the app and database:
```bash
docker compose -f to-dotchi-bachelor/docker-compose.yml up --build -d
```

Wait until the app has started (`Started DemoApplication`), then leave the log with Ctrl+C:
```bash
docker compose -f to-dotchi-bachelor/docker-compose.yml logs -f app
```

Copy the seed file into the database container:
```bash
docker compose -f to-dotchi-bachelor/docker-compose.yml cp seed-data/seed.sql db:/tmp/seed.sql
```

Run the seed file:
```bash
docker compose -f to-dotchi-bachelor/docker-compose.yml exec db psql -U postgres -d postgres -f /tmp/seed.sql
```

Verify:
```bash
docker compose -f to-dotchi-bachelor/docker-compose.yml exec db psql -U postgres -d postgres -c "SELECT mail, is_done, count(*), sum(workload) FROM todo GROUP BY mail, is_done ORDER BY mail, is_done;"
```