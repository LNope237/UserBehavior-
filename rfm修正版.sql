use shop;
drop table rfm;
drop table rfm_score;
create table rfm as
(select user_id,
 datediff('2017-12-03',max(date(from_unixtime(behavior_time)))) as r,
 count(*) as f,
 count(distinct product_id) as m
 from buy
 group by user_id
);
CREATE TABLE rfm_score AS
(SELECT user_id, R, F, M,
	6 - NTILE(5) OVER (ORDER BY R ASC) AS r_score,
       NTILE(5) OVER (ORDER BY F ASC)     AS f_score,
       NTILE(5) OVER (ORDER BY M ASC)     AS m_score
FROM rfm
);

SELECT s.user_id, s.R, s.F, s.M, s.r_score, s.f_score, s.m_score,
       CASE
         WHEN s.r_score>=4 AND s.f_score>=4 AND s.m_score>=4 THEN '重要价值'
         WHEN s.r_score<4 AND s.f_score>=4 AND s.m_score>=4  THEN '重要保持'
         WHEN s.r_score>=4 AND s.f_score<4 AND s.m_score>=4  THEN '重要发展'
         WHEN s.r_score>=4 AND s.f_score>=4 AND s.m_score<4   THEN '一般价值'
         WHEN s.r_score<4  AND s.f_score<4 AND s.m_score>=4 THEN '重要挽留'
         WHEN s.r_score<4  AND s.f_score>=4 AND s.m_score<4  THEN '一般保持'
         WHEN s.r_score>=4  AND s.f_score<4 AND s.m_score<4  THEN '一般发展'
         ELSE '一般挽留'
       END AS segment
FROM rfm_score s
ORDER BY s.r_score DESC, s.f_score DESC;


