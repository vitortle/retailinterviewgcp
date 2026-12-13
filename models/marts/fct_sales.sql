{{ config(materialized='table') }}

with transactions as (
    select * from {{ ref('stg_transactions') }}
),

line_items as (
    select * from {{ ref('stg_transaction_line_items') }}
),

products as (
    select * from {{ ref('stg_product_attributes') }}
),

stores as (
    select * from {{ ref('stg_store_locations') }}
),

sales as (
    select
        li.transaction_id,
        li.transaction_line_item_id,
        t.transaction_date,
        t.store_id,
        t.channel,
        li.sku,
        p.product_name,
        p.department,
        p.colour,
        p.size,
        p.collection,
        s.store_name,
        s.state,
        s.region,
        s.banner,
        li.gross_sales_quantity,
        li.unit_price,
        li.gross_sales_quantity * li.unit_price as gross_revenue,
        li.line_status
    from line_items li
    inner join transactions t
        on li.transaction_id = t.transaction_id
    left join products p
        on li.sku = p.sku
    left join stores s
        on t.store_id = s.store_id
    where t.store_id is not null
)

select * from sales