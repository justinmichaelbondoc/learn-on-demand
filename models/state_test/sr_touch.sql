{{ config(materialized='table', pre_hook=["call system$wait(10)", "update {{ this.database }}.{{ this.schema }}.sr_stg set id = id"]) }}
-- Stands in for a background change to sr_stg that lands after sr_stg's own build, in the same run.
select count(*) as n, max(loaded_at) as max_loaded_at from {{ ref('sc_prestg') }}
