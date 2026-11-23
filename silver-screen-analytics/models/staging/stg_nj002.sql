-- Staging: NJ_002 delivers daily aggregates per movie.
with source as (

    select * from {{ source('silver_screen_09_2025', 'nj_002') }}

)

select
    trim(movie_id)                    as movie_id,
    date,
    cast(ticket_amount as integer)    as ticket_amount,
    {{ clean_money('total_earned') }} as total_earned
from source
where movie_id is not null
  and trim(movie_id) != ''
