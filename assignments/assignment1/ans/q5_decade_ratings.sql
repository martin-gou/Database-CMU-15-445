-- select (((t.premiered/10)*10) ||'s') as decade, round(avg(r.rating),2), max(r.rating), min(r.rating), count(r.title_id)
-- from titles as t join ratings as r on t.title_id = r.title_id where t.premiered is not NULL
-- group by decade order by avg(r.rating) desc, decade asc;

WITH decade_ratings AS (
    SELECT
        (t.premiered / 10) * 10 AS decade_start,
        r.rating
    FROM titles AS t
    JOIN ratings AS r
        ON t.title_id = r.title_id
    WHERE t.premiered IS NOT NULL
)
SELECT
    decade_start || 's' AS decade,
    ROUND(AVG(rating), 2) AS avg_rating,
    MAX(rating) AS top_rating,
    MIN(rating) AS min_rating,
    COUNT(*) AS num_releases
FROM decade_ratings
GROUP BY decade_start
ORDER BY avg_rating DESC, decade_start ASC;