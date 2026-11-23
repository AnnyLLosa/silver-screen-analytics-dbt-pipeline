-- Staging: one row per rental invoice.
with source as (

    select * from {{ source('silver_screen_09_2025', 'invoices') }}

)

select
    invoice_id,
    trim(movie_id)                   as movie_id,
    cast(month as date)              as month,
    nullif(trim(location), '')       as location,
    {{ clean_money('rental_cost') }} as rental_cost,
    nullif(trim(studio), '')         as studio,
    cast(release_date as date)       as release_date
from source
where movie_id is not null
  and trim(movie_id) != ''
