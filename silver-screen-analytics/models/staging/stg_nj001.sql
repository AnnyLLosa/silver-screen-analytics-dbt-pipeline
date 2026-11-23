-- Staging: NJ_001 delivers one row per individual transaction.
with source as (

    select * from {{ source('silver_screen_09_2025', 'nj_001') }}

)

select
    trim(movie_id)                         as movie_id,
    timestamp,
    cast(ticket_amount as integer)         as ticket_amount,
    {{ clean_money('transaction_total') }} as transaction_total
from source
where movie_id is not null
  and trim(movie_id) != ''
