{{ config(materialized='view') }}

with source as (
    select * from {{ ref('pdp_views') }}
),

cleaned as (
    select
        date(trim(view_date)) as view_date,
        trim(sku) as sku,
        trim(channel) as channel,
        view_count
    from source
)

select * from cleaned