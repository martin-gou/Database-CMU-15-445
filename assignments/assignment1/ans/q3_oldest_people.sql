-- if not considering NULL
-- select name, (died-born) as age from people order by (died-born) desc limit 20;
select name, coalesce(died,2022)-born as age from people where born >= 1900 order by age desc, name asc  limit 20;