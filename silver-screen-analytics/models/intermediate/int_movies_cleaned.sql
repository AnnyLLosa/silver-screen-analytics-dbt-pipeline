-- Business standardization of the movie catalogue (defaults, special characters, validation).
select
    movie_id,

    case
        when movie_title is null then 'Unknown Title'
        else replace(replace(movie_title, ',', ''), ':', ' -')
    end as movie_title,

    release_date,
    coalesce(genre, 'Unknown Genre')     as genre,
    coalesce(country, 'Unknown Country') as country,
    coalesce(studio, 'Unknown Studio')   as studio,

    case
        when director is null
          or upper(director) in ('UNKNOWN', 'NOT SPECIFIED')
        then 'Unknown Director'
        else director
    end as director,

    case
        when rating is null
          or upper(rating) in ('UNRATED', 'NOT RATED')
        then 'NR'
        else rating
    end as rating,

    -- Durations outside 1-240 minutes are treated as invalid
    case
        when duration_minutes between 1 and 240 then duration_minutes
        else null
    end as duration_minutes,

    budget_dollars,
    current_timestamp as loaded_at

from {{ ref('stg_movie_catalogue') }}
