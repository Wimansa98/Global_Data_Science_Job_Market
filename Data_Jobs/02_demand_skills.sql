/*
Question 02: Which skills are in demand for each data role?
             What do employers ask for?

APPROACH: Count total postings per role (total_postings_per_role CTE)
          Join tables using their primary key (skills_demand CTE)
          Count postings per skills, per role
          Rank skills within each role (RANK and PARTITION BY)
          Get the top 10 skills for each role (percentages)
*/

-- 
COPY (
    WITH skills_demand AS(
        SELECT 
            jpf.job_title_short,
            sd.skills,
            COUNT(*) AS demand_counts,
            RANK() OVER(PARTITION BY jpf.job_title_short ORDER BY COUNT(*) DESC) AS skills_rank
        FROM job_postings_fact AS jpf
        INNER JOIN skills_job_dim AS sjd
            ON jpf.job_id = sjd.job_id
        INNER JOIN skills_dim AS sd
            ON sjd.skill_id = sd.skill_id
        GROUP BY 
            jpf.job_title_short, sd.skills
    ),
    -- total postings per role 
    -- purpose: to calculate the skill percentage per role
    total_postings_per_role AS (
        SELECT
            job_title_short,
            COUNT(*) AS total_postings
        FROM job_postings_fact
        GROUP BY job_title_short
    )

    SELECT 
        sd.job_title_short,
        sd.skills,
        sd.demand_counts,
        total_postings_per_role.total_postings,
        -- get the % of postings for each role
        ROUND(100.0 * sd.demand_counts / total_postings_per_role.total_postings, 1) AS skill_percentage,
        sd.skills_rank
    FROM skills_demand AS sd
    INNER JOIN total_postings_per_role
        ON sd.job_title_short = total_postings_per_role.job_title_short
    -- get the top ranking 
    WHERE sd.skills_rank <= 10
    ORDER BY sd.job_title_short, sd.skills_rank
) TO 'Data_Jobs/outputs/02_demand_skills.csv' (HEADER);
