/*
optimal skills balancing both demand and salary

ranking columns that combined demand and median count
this identify most valuable skills

no point of check skills count instead check salary count
because even the skills increase, salary doesnt
*/

SELECT 
    sd.skills,
    ROUND(MEDIAN(jpf.salary_year_avg),0) AS median_salary,
    -- COUNT(jpf.*) AS demand_salary,
    --- compress big numbers 
    ROUND(LN(COUNT(jpf.*)),1) AS ln_demand_count,
    MEDIAN(jpf.salary_year_avg) * LN(COUNT(jpf.*)) AS optimal_score
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE 
    jpf.salary_year_avg IS NOT NULL
GROUP BY 
    sd.skills
HAVING 
    COUNT(jpf.*) > 100
ORDER BY 
    optimal_score DESC
LIMIT 25;