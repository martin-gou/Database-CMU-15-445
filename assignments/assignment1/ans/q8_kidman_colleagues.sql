with nicole_title as (
    select distinct c.title_id
    from crew as c 
    join people as p 
        on c.person_id = p.person_id
    where p.name = "Nicole Kidman" and p.born = 1967
)
select distinct p.name 
from crew as c
join nicole_title as n 
    on n.title_id = c.title_id
join people as p 
    on p.person_id = c.person_id
where c.category = "actor" or c.category = "actress"
order by p.name;