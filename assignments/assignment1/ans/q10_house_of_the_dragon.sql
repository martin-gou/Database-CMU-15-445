with tv_title_id as (
    select titles.title_id
    from titles 
    where titles.type='tvSeries' and titles.primary_title = 'House of the Dragon'
),
title_names as (
    select distinct(a.title) as title
    from akas as a
    join tv_title_id as t
        on a.title_id = t.title_id
    order by title asc
)
select GROUP_CONCAT(t.title, ', ') concate_name
from title_names as t;