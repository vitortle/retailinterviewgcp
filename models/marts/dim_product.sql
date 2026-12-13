{{ config(materialized='table') }}

with products as (
    select * from {{ ref('stg_product_attributes') }}
)

select
    sku,
    product_name,
    department,
    colour,
    size,
    collection
from products