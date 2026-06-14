-- 第一步找到所有人，然后找到人参演的所有movie，
-- 第二部 group by 人名，然后算avg，然后在什么ntile
with people_title as (
    select p.person_id, p.name, c.title_id
    from people as p 
    join crew as c
        on p.person_id = c.person_id
    join titles as t 
        on c.title_id = t.title_id
    where p.born = 1955 and t.type = 'movie'
),
avg_table as (
    select p.name, round(AVG(r.rating),2) as avg_rating
    from people_title as p 
    join ratings as r 
        on r.title_id = p.title_id
    group by p.person_id
    order by avg_rating desc
),
decile_table as (
    select avg_table.name, avg_rating, 
    NTILE(10) over(
        order by avg_rating asc
    ) decile_rank
from avg_table
)
select d.name, avg_rating
from decile_table as d
where d.decile_rank = 9
order by avg_rating desc, d.name asc
;