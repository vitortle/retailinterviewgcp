{{ config(materialized='view') }}

with source as (
    select * from {{ ref('store_locations') }}
),

cleaned as (
    select
        trim(store_id) as store_id,
        trim(store_name) as store_name,
        trim(state) as state,
        trim(region) as region,
        trim(banner) as banner
    from source
)

select * from cleaned