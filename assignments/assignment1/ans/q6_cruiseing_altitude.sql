with selected_people as (
    select distinct(c.title_id)
    from crew as c
        join people as p on c.person_id = p.person_id
    where p.name like "%Cruise%" and p.born = 1962
)
select t.primary_title, r.votes
from selected_people as p
join titles as t 
    on p.title_id = t.title_id 
join ratings as r 
    on r.title_id = p.title_id
order by r.votes desc
limit 10;
