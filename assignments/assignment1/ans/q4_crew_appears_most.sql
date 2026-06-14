-- group by name?
select people.name, count(*) as frequency from crew join people on crew.person_id = people.person_id group by crew.person_id order by frequency desc limit 20;