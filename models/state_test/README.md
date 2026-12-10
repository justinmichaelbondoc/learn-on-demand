# Repro: child rebuilds inside lag tolerance after a custom-materialization parent is changed outside dbt

A child model rebuilds inside its lag tolerance and Explain says "an upstream model query has changed". The parent is reused and reports its own query as unchanged. It happens when the parent uses a custom materialization and its table is changed outside dbt. With the built-in incremental materialization, State rebuilds the parent instead and the child is reused.

Snowflake, Fusion, dbt State on.

## Models

Repro:
- `sv_parent`: `incremental_merge_standin` (custom, see `macros/incremental_merge_standin.sql`), lag_tolerance 0s
- `sv_view`: dbt view over `sv_parent`
- `sv_child`: table over `sv_view`, lag_tolerance 24h

Control, same shape with the built-in incremental materialization:
- `sz_parent`, `sz_view`, `sz_child`

Both parents read the source table `st_raw_events`.

## Steps

1. Create the raw table and one row: `dbt run-operation st_add_raw_row`
2. Run `dbt build --select sv_parent sv_view sv_child sz_parent sz_view sz_child`. Repeat until every model is reused (three runs).
3. Add a row: `dbt run-operation st_add_raw_row`
4. Run the build. Both parents rebuild. Both children are reused, "within lag tolerance".
5. Change both parent tables outside a State build. Run these from a job with State off, or run the SQL by hand:
   - `dbt run-operation sv_noop_update` (`update sv_parent set id = id`)
   - `dbt run-operation sz_noop_update` (`update sz_parent set id = id`)
6. Run the build again.

## Expected

Both children are reused in step 6. Nothing they read has new data and they have a 24h lag tolerance.

## Actual

- `sv_parent` is reused. `sv_child` rebuilds. Explain on `sv_child`: SV_PARENT "query or upstream query changed", SV_VIEW "view ignored", "an upstream model query has changed [FAIL]", no lag tolerance line.
- Control: `sz_parent` is rebuilt by State. `sz_child` is reused, "within lag tolerance".
