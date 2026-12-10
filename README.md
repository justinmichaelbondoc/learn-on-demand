# Repro: child rebuilds inside lag tolerance after a custom-materialization parent is changed outside dbt

A child model rebuilds inside its lag tolerance and Explain says "an upstream model query has changed". The parent is reused and reports its own query as unchanged. It happens when the parent uses a custom materialization and its table is changed outside dbt. With the built-in table materialization, State rebuilds the parent instead and the child is reused.

The custom materialization here only runs `create or replace table ... as select`, the same statement the built-in table runs. See `macros/ctas_standin.sql`.

Snowflake, Fusion, dbt State on.

## Models

Repro:
- `sq_parent`: `ctas_standin` (custom), lag_tolerance 0s
- `sq_view`: dbt view over `sq_parent`
- `sq_child`: table over `sq_view`, lag_tolerance 24h
- `sq_child_ref`: table that refs `sq_parent` directly, lag_tolerance 24h

Control, with the built-in table materialization:
- `sb_parent`: table, lag_tolerance 0s
- `sb_child`: table that refs `sb_parent`, lag_tolerance 24h

Both parents read the source table `st_raw_events`.

## Steps

1. Create the raw table and one row: `dbt run-operation st_add_raw_row`
2. Run `dbt build --select sq_parent sq_view sq_child sq_child_ref sb_parent sb_child`. Repeat until every model is reused.
3. Change both parent tables outside a State build. Run these from a job with State off, or run the SQL by hand:
   - `dbt run-operation sq_noop_update` (`update sq_parent set id = id`)
   - `dbt run-operation sb_noop_update` (`update sb_parent set id = id`)
4. Run the build again.

## Expected

Every child is reused in step 4. Nothing they read has new data and they have a 24h lag tolerance.

## Actual

- `sq_parent` is reused. `sq_child` and `sq_child_ref` rebuild. Explain on both: SQ_PARENT "query or upstream query changed", "an upstream model query has changed [FAIL]", no lag tolerance line. On `sq_child`, SQ_VIEW shows "view ignored".
- Control: `sb_parent` is rebuilt by State. `sb_child` is reused, "within lag tolerance".
