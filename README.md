# Repro: child rebuilds inside lag tolerance after its parent table is changed outside dbt

A child model rebuilds inside its lag tolerance after its parent table gets a no-op update outside dbt. The parent is reused. It happens the first time the parent is changed outside dbt after a State build. A second outside change does not trigger it.

It reproduces with a custom materialization (`macros/ctas_standin.sql`, which only runs `create or replace table ... as select`) and with the built-in table materialization.

Snowflake, Fusion, dbt State on.

## Models

Repro:
- `sq_parent`: `ctas_standin` (custom), lag_tolerance 0s
- `sq_view`: dbt view over `sq_parent`
- `sq_child`: table over `sq_view`, lag_tolerance 24h
- `sq_child_ref`: table that refs `sq_parent` directly, lag_tolerance 24h

Same thing with the built-in table materialization:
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

Step 4, first outside change (sandbox account 12906):
- `sq_parent` reused, `sq_child` and `sq_child_ref` rebuilt (run 533439827). Explain on both children: SQ_PARENT "query or upstream query changed", "an upstream model query has changed [FAIL]", no lag tolerance line. On `sq_child`, SQ_VIEW shows "view ignored".
- `sb_parent` reused, `sb_child` rebuilt (run 533441703). Explain not checked for this run.

Repeat steps 3 and 4, second outside change:
- All parents and children reused. Children say "New changes detected within lag tolerance of 1day" (runs 533441703 for `sq_*`, 533441966 for all).
