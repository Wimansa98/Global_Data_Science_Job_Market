/*
QUESTION 3: Which skills pay the most? (top highest pay skills)

APPROACH: Keep only job postings with a yearly salary
          Join tables, and then calculate the median salary per skills, per role
          We use the median value to reduce the effect of extreme salaries (outliers)
          Remove all the skills with fewer job postings with salary (fewer than 25)
          Rank skills by median salary within each role and keep top 10
*/
-- Check the amount of salary data for each role 
SELECT
    job_title_short,
    COUNT(*) AS postings,
    COUNT(salary_year_avg) AS salary,
    ROUND(100.0 * COUNT(salary_year_avg)/COUNT(*), 1) AS salary_percentage
FROM job_postings_fact
GROUP BY job_title_short
ORDER BY salary DESC;

/*
┌───────────────────────────┬──────────┬────────┬───────────────────┐
│      job_title_short      │ postings │ salary │ salary_percentage │
│          varchar          │  int64   │ int64  │      double       │
├───────────────────────────┼──────────┼────────┼───────────────────┤
│ Data Analyst              │   408640 │  13600 │               3.3 │
│ Data Scientist            │   331002 │  12625 │               3.8 │
│ Data Engineer             │   391957 │  10551 │               2.7 │
│ Senior Data Engineer      │    91295 │   3283 │               3.6 │
│ Senior Data Scientist     │    70877 │   3271 │               4.6 │
│ Senior Data Analyst       │    59383 │   2603 │               4.4 │
│ Business Analyst          │   101167 │   1962 │               1.9 │
│ Software Engineer         │    92271 │   1578 │               1.7 │
│ Machine Learning Engineer │    39628 │   1334 │               3.4 │
│ Cloud Engineer            │    29710 │    219 │               0.7 │
└───────────────────────────┴──────────┴────────┴───────────────────┘
  10 rows                                                 4 columns

Key Findings: Only 1-5% of postings include yearly salaries.
              So pay results are based on job postings with salary data. 
*/

COPY (
    WITH skill_salaries AS (
        -- salary per skills, per role
        SELECT 
            jpf.job_title_short,
            sd.skills,
            COUNT(*) AS salary_postings,
            ROUND(MEDIAN(jpf.salary_year_avg),0) AS median_salary,
            RANK() OVER (PARTITION BY jpf.job_title_short ORDER BY ROUND(MEDIAN(jpf.salary_year_avg),0)) AS pay_rank
        FROM job_postings_fact AS jpf
        INNER JOIN skills_job_dim AS sjd
            ON jpf.job_id = sjd.job_id
        INNER JOIN skills_dim AS sd
            ON sjd.skill_id = sd.skill_id
        WHERE jpf.salary_year_avg IS NOT NULL
        GROUP BY jpf.job_title_short, sd.skills
        HAVING COUNT(*) > 25
    )

    SELECT *
    FROM skill_salaries
    WHERE pay_rank <=10
    ORDER BY job_title_short, pay_rank
) TO 'Data_Jobs/outputs/03_highest_paying_skills.csv' (HEADER);

/*
┌─────────────────┬───────────────┬─────────────────┬───────────────┬──────────┐
│ job_title_short │    skills     │ salary_postings │ median_salary │ pay_rank │
│     varchar     │    varchar    │      int64      │    double     │  int64   │
├─────────────────┼───────────────┼─────────────────┼───────────────┼──────────┤
│ Data Engineer   │ webex         │               1 │       50000.0 │        1 │
│ Data Engineer   │ symfony       │               1 │       64800.0 │        2 │
│ Data Engineer   │ colocation    │              15 │       65000.0 │        3 │
│ Data Engineer   │ ionic         │               1 │       70000.0 │        4 │
│ Data Engineer   │ ringcentral   │              12 │       84000.0 │        5 │
│ Data Engineer   │ vue.js        │               8 │       87050.0 │        6 │
│ Data Engineer   │ kali          │               1 │       89100.0 │        7 │
│ Data Engineer   │ trello        │               3 │       90000.0 │        8 │
│ Data Engineer   │ sheets        │              11 │       92500.0 │        9 │
│ Data Engineer   │ blazor        │               3 │       95000.0 │       10 │

Key Findings: Based on the above table, some highest-paying skills (ex: webex for Data Engineers - 01 job posting with salary) are often niche with modest demand 
              ,while the most in-demand skills (ex: matlab for Data Engineers - 76 job postings with salary) usually pay average salaries. 

So we remove skills with very few salary postings, which could give extreme median salaries by chance. (using HAVING())
*