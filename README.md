# RD-1309632: stale upstream view schema repro

Minimal Snowflake project for reproducing `dbt0227` after changing an upstream view's columns in Studio. Reproduced on dbt v2 Stable 2.0.13.

## Project contents

- `models/cache_repro_upstream.sql`: self-contained view built from literal values.
- `models/cache_repro_downstream.sql`: view that directly refs upstream and explicitly selects its columns.
- `dbt_project.yml`: strict analysis by default; no active schema-refresh override.

The project name remains `jaffle_shop` and the profile remains `default` to preserve existing environment compatibility. No source data, seeds, macros, or external packages are required. Use a development schema for these experiments.

## General repro steps

The checked-in views share `id`, `original_col`, `new_col`, and `cached_new_col`. For each new reproduction, choose a fresh column name that has never been cached, such as `ticket_test_col_1`.

Run each command separately and wait for completion. Do not clean the cache between steps.

1. Build both views to establish a working baseline:

   ```text
   dbt build --select cache_repro_upstream+ --no-defer
   ```

2. Build downstream alone to warm the schema cache for the unselected upstream relation:

   ```text
   dbt build --select cache_repro_downstream --no-defer
   ```

3. Add a new literal column to the upstream view's select list, preserving its existing columns. For example, add `'test'::varchar as ticket_test_col_1` with the required comma.
4. Build only upstream:

   ```text
   dbt build --select cache_repro_upstream --no-defer
   ```

5. Add `ticket_test_col_1` to the downstream select list.
6. Build only downstream:

   ```text
   dbt build --select cache_repro_downstream --no-defer
   ```

Observed: the upstream build succeeds, but downstream fails during static analysis in approximately 0.03–0.04 seconds with `dbt0227`, reporting that the new column is missing from the locally cached upstream schema. A direct Snowflake query confirmed the column existed. The downstream build log identified upstream as a `Frontier` schema-store entry.

## Testing against baseline

Starting from the failing state, run:

```text
dbt build --select cache_repro_downstream --no-defer --static-analysis baseline
```

Observed: the build succeeds with no warnings reported. Repeating with `--static-analysis strict` fails with the same `dbt0227`. Baseline bypasses the blocking analysis check; it does not repair the stale cache.

The same result was verified through `dbt_project.yml`: change `models.+static_analysis` from `strict` to `baseline`, then run the downstream-only build without an analysis-mode flag. Changing YAML back to `strict` reproduces the failure. Only the model-level project default was changed; other resource types were not part of this experiment.

Restore `strict` before the next experiment. Baseline provides weaker pre-execution validation, so genuine SQL errors may reach Snowflake instead of being caught earlier.

## Testing upstream and downstream in one build

Starting from the failing state, with strict analysis and no schema-refresh override:

```text
dbt build --select cache_repro_upstream+ --no-defer --static-analysis strict
```

Observed: both views succeed without warnings, cache cleaning, or relaxed analysis. This is the preferred workflow workaround verified for this repro. It builds a larger dependency slice than a downstream-only build. This test established that the combined build succeeds; it did not establish whether subsequent downstream-only builds have a refreshed cache.

## Testing schema_refresh_interval

Experimental finding only: public documentation for this setting could not be located during investigation. Confirm support with dbt Support before recommending it as a supported workaround.

Starting from a failing strict build, add the following under `models`, alongside the existing strict setting:

```yaml
models:
  +static_analysis: strict
  jaffle_shop:
    cache_repro_upstream:
      +sync:
        schema_refresh_interval: "0s"
```

Run the downstream-only strict build without cleaning or rebuilding upstream. Observed: the upstream frontier entry shows `interval: Some(0ns)`, a `hydrating schema` phase occurs, and downstream builds successfully. This refreshes the cached schema and clears the preserved failure. More frequent warehouse metadata requests can add latency.

The setting belongs on the upstream model whose schema is read as a frontier relation. The override is intentionally not enabled in the checked-in repro configuration.

## Resetting an experiment

Remove only the temporary test column from both views, restore strict analysis, remove any experimental TTL override, then build the pair together. Use a fresh column name for the next reproduction. These experiments do not require `dbt clean`.

## References

- [Static-analysis configuration](https://docs.getdbt.com/reference/resource-configs/static-analysis)
- [Per-run analysis override](https://docs.getdbt.com/reference/global-configs/static-analysis-flag)
