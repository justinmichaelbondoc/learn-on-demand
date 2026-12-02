{{ config(materialized='view') }}

select
    id,
    original_col,
    new_col,
    cached_new_col

from {{ ref('cache_repro_upstream') }}
