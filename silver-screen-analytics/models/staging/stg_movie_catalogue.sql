-- Staging: light cleaning only (trim, rename, cast). Business rules live in int_movies_cleaned.
with source as (

    select * from {{ source('silver_screen_09_2025', 'movie_catalogue') }}

)

select
    trim(movie_id)                                  as movie_id,
    nullif(trim(movie_title), '')                   as movie_title,
    nullif(trim(genre), '')                         as genre,
    nullif(trim(country), '')                       as country,
    nullif(trim(studio), '')                        as studio,
    nullif(trim(director), '')                      as director,
    nullif(trim(rating), '')                        as rating,
    cast(split_part(release_date, ' ', 1) as date)  as release_date,
    cast(minutes as integer)                        as duration_minutes,
    {{ clean_money('budget') }}                     as budget_dollars
from source
where movie_id is not null
  and trim(movie_id) != ''
