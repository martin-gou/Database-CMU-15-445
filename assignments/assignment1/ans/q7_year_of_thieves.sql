-- 1. 找到 "Army of Thieves" premiered year
-- where premiered year = that number
-- distinct title_id
-- count

with army_year as (
    select t.premiered
    from titles as t
    where t.primary_title = "Army of Thieves"
)
select count(distinct(title_id))
from titles as t
join army_year as a
    on a.premiered = t.premiered;
