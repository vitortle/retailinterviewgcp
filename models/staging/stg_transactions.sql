{{ config(materialized='view') }}

with source as (
    select * from {{ ref('transactions') }}
),

cleaned as (
    select
        trim(transaction_id) as transaction_id,
        case 
            when trim(store_id) = '?' then null
            else trim(store_id)
        end as store_id,
        date(trim(transaction_date)) as transaction_date,
        trim(channel) as channel
    from source
)

select * from cleaned