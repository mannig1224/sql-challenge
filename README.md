# sql_challenge

One of the regular types of problems we solve at DX is writing SQL to generate charts or tables to visualize the data.

![Team breakdown sentiment scores](image-1.png)

## Challenge

Your challenge will be to write the SQL that would provide the data to be able to build a table like we have above **in a single query**. Would recommend using CTEs to write this query

## The data that should be output:

- Snapshot Squad ID
- Snapshot squad Name
- listed snapshot squad names of the hierarchy above the team (parent snapshot squad, grandparent snapshot squad, great-grandparent snapshot squad)
- Sentiment score for a factor. The score is calculated by the percentage of people that gave a value of 3. People who marked na should not be included in the calculation.
- the number of people on a snapshot squad who marked 1 (bad)
- the number of people on a snapshot squad who marked 2 (so-so)
- the number of people on a snapshot squad who marked 3 (good)
- the total number of people on the snapshot squad, whether they answered with a value, N/A, or did not respond
- How the snapshot squad scored compared to the benchmark_factor of the default segment (benchmark_segments.id = 1) at the 50th percentile, 75th percentile, and 90th percentile
- the factor ID
- the factor name

Using the screenshot above with the `SecOps` team, a row would look like this:

```csv
snapshot_squad_id,snapshot_squad_name,parents,score,one_count,two_count,three_count,team_size,factor_id,factor_name
55427,SecOps, Payments > Security,100,0,0,3,5,223,Local environment setup
```

You should get the above data for the Ritual V3 account (ID 1726), the latest snapshot (ID 2849), and for the factor Local environment setup (ID 223). **There should only be one row for a snapshot squad ID.**

## A brief overview of the data model:

An `account` sends out a quarterly survey, which we call a `snapshot`. The `account` has set up `squads` that define the team hierarchy. We capture and effectively freeze that hierarchy by duplicating it at the time the survey begins into `snapshot_squads`. By having the `snapshot_squads`, an `account` can change their organizational hierarchy and team structure but still view their old surveys by the team structure they had in place at the time the survey was taken. We have a couple of tables, `squad_hierarchies` and `snapshot_squad_hierarchies`, that allow you to query all of the ancestors or descendants of a particular `squad` or `snapshot squad` as well as see what generation it is.

Anyone who is a member of a `squad` when the survey begins will be assigned a `snapshot_request`. The `snapshot_request` will reference the `snapshot_squad` that corresponds to the `squad` they are a member of at the time the survey began.

When a user begins the survey, we will create a `snapshot_response` for the user. This will serve as the parent object of all of their data for a particular `snapshot`. For each `factor` they answer Good (3), So-so (2) or Bad (1) to we will create a `snapshot_response_item`. Upon completion of the survey, we will put the `snapshot_response_id` on the `snapshot_request`.

![Survey rate example](image.png)

Last, add a `WHERE` clause for the above query. We allow end users to select teams at any level of hierarchy and that includes the teams beneath them. Notice how the selection of the Growth and Payments team includes 47 teams. Make it so that we can pass in the snapshot squad IDs of `57103` and `57101` and get just the teams that are below them -- we shouldn't have any teams that are under the `Product & Data Platform` hierarchy nor the `Data Engineering` team.

![47 teams](image-3.png)

Please reach out if you have questions regarding the requirements of the challenge or the data model is unclear.

## Database to connect to

Would recommend downloading a Database client such as Postico and connecting to the database to view the data

Postgres URL:
postgres://application:vNx3Y8VS35rL3DpVYKK8xRIrvztRQ3tjuLYI7NlnJc1RvOstI2hl1i9UbP1Vu13Z@p.qrlh6pf4gnbatm5vknauflcujq.db.postgresbridge.com:5432/postgres

If using ENV vars:
PGHOST="p.qrlh6pf4gnbatm5vknauflcujq.db.postgresbridge.com"
PGDATABASE="postgres"
PGUSER="application"
PGPASSWORD="vNx3Y8VS35rL3DpVYKK8xRIrvztRQ3tjuLYI7NlnJc1RvOstI2hl1i9UbP1Vu13Z"

The description tells me the story:

Teams exist in snapshot_squads.

Relationships are stored in snapshot_squad_hierarchies.

People get snapshot_requests tied to teams.

If they answer, they generate snapshot_responses.

Each response has multiple snapshot_response_items.

Answers reference factors.

Benchmarks are in benchmark_factors.

So the joins just follow the natural flow of the story:
👉 team → members → their answers → the factor → compare to benchmark.

                ┌─────────────────────────┐
                │        accounts         │
                └─────────────┬───────────┘
                              │ (sends out)
                              ▼
                ┌─────────────────────────┐
                │        snapshots        │
                │  id = 2849 (example)    │
                └─────────────┬───────────┘
                              │ (freezes org chart)
                              ▼
                ┌─────────────────────────┐
                │     snapshot_squads     │
                │  id = 55427 ("SecOps")  │
                └─────────────┬───────────┘
                              │ (hierarchy)
                              ▼
                ┌─────────────────────────┐
                │ snapshot_squad_hierarchies │
                │ ancestor_id / descendant_id│
                │ generation (1,2,3...)      │
                └─────────────┬───────────┘
                              │
                              ▼
                ┌─────────────────────────┐
                │     snapshot_squads     │
                │   (parents, ancestors)  │
                └─────────────────────────┘


                ┌─────────────────────────┐
                │   snapshot_requests     │
                │ snapshot_squad_id → team│
                │ user got survey invite  │
                └─────────────┬───────────┘
                              │ (if answered)
                              ▼
                ┌─────────────────────────┐
                │   snapshot_responses    │
                │ one per person per snap │
                └─────────────┬───────────┘
                              │ (answers)
                              ▼
                ┌─────────────────────────┐
                │ snapshot_response_items │
                │ factor_id → question    │
                │ value = 1,2,3,NA        │
                └─────────────┬───────────┘
                              │ (lookup factor text)
                              ▼
                ┌─────────────────────────┐
                │         factors         │
                │ id = 223 "Local env"    │
                └─────────────┬───────────┘
                              │ (compare)
                              ▼
                ┌─────────────────────────┐
                │    benchmark_factors    │
                │ segment_id=1 (default)  │
                │ percentiles: p50,p75,p90│
                └─────────────────────────┘

What SELECT Does in Context

When you write a query, the order you type it isn’t exactly the order SQL processes it.

SQL actually runs like this:

FROM ... → decide the source table(s).

JOIN ... → pull in other tables and match rows together.

WHERE ... → filter rows.

GROUP BY ... / HAVING ... → aggregate if needed.

SELECT ... → then decide which columns/expressions to show.

ORDER BY ... → sort the result.

🧩 Plain English Breakdown

Start with all squads from snapshot 2849

Look at the snapshot_squads table.

Only include the rows where snapshot_id = 2849.

This gives you the frozen teams for that survey.

Call this table ss (short for “snapshot squad”).

Find each squad’s ancestors in the hierarchy table

Look at the snapshot_squad_hierarchies table (aliased as h).

Match rows where the squad’s ID (ss.id) equals the descendant_id in h.

This says: “Find all the ancestors (parents, grandparents, etc.) for this squad.”

You also get the generations number telling you how far up the ancestor is.

Look up the ancestor names

Ancestors are stored as IDs in the hierarchy table, which isn’t very useful.

So join the snapshot_squads table again, but this time call it parent_ss.

Match where the ancestor ID (h.ancestor_id) equals a squad’s ID (parent_ss.id).

Now you can get the ancestor’s name (parent_ss.name).

Select the columns you want to show

The child squad’s ID (ss.id) → call it snapshot_squad_id.

The child squad’s name (ss.name) → call it snapshot_squad_name.

The ancestor squad’s name (parent_ss.name) → call it parent_name.

The distance up the tree (h.generations).

Sort the results

Order everything alphabetically by the child squad’s name.

Within each squad, order by generations (so direct parent comes before grandparent, etc.).

✅ The Question This Query Answers

👉 “For every team in snapshot 2849, who are its parents and grandparents, and how many levels away are they?”
