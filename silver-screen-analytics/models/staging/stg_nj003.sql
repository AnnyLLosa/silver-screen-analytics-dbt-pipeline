-- Staging: NJ_003 delivers multi-product transactions (tickets, snacks, ...).
-- For tickets, `details` holds the movie_id.
with source as (

    select * from {{ source('silver_screen_09_2025', 'nj_003') }}

)

select
    timestamp,
    lower(trim(product_type))        as product_type,
    nullif(trim(details), '')        as details,
    cast(amount as integer)          as amount,
    {{ clean_money('total_value') }} as total_value
from source
