{{ config(materialized='view') }}

with source as (
    select * from {{ ref('add_to_bag_events') }}
),

cleaned as (
    select
        PARSE_DATE('%m-%d-%Y', trim(event_date)) as event_date,
        trim(sku) as sku,
        trim(channel) as channel,
        add_to_bag_count
    from source
)

select * from cleaned