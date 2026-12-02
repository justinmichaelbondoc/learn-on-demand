{{ config(materialized='view') }}

select
    1::integer as id,
    'original'::varchar as original_col,
    'added'::varchar as new_col,
    'added_after_cache_warmup'::varchar as cached_new_col


