/* 
identify top 10 in-demand skills for data engineers

use four different tables; company dim, job posting fact, skills job dim, skills dim
*/

SELECT 
    sd.skills,
    COUNT(jpf.*) AS demand_count
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd 
    ON sjd.skill_id = sd.skill_id
GROUP BY 
    sd.skills
ORDER BY 
    demand_count DESC
LIMIT 10;

/* 
──────────┬──────────────┐
│  skills  │ demand_count │
│ varchar  │    int64     │
├──────────┼──────────────┤
│ python   │       759081 │
│ sql      │       758824 │
│ aws      │       302245 │
│ azure    │       280137 │
│ excel    │       245645 │
│ tableau  │       241876 │
│ r        │       237602 │
│ spark    │       222464 │
│ power bi │       205785 │
│ java     │       164723 │
---------------------------
*/