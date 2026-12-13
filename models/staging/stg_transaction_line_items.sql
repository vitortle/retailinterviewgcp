{{ config(materialized='view') }}

with source as (
    select * from {{ ref('transaction_line_items') }}
),

cleaned as (
    select
        trim(transaction_id) as transaction_id,
        transaction_line_item_id,
        trim(sku) as sku,
        gross_sales_quantity,
        unit_price,
        trim(line_status) as line_status
    from source
)

select * from cleaned