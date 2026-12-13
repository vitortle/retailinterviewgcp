{{ config(materialized='view') }}

with source as (
    select * from {{ ref('product_attributes') }}
),

cleaned as (
    select
        trim(sku) as sku,
        trim(product_name) as product_name,
        trim(department) as department,
        trim(colour) as colour,
        trim(size) as size,
        trim(collection) as collection
    from source
)

select * from cleaned