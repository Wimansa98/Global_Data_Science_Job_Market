/*
Purpose: Understand the data_jobs database before analysis
         (structure, size, date coverage, salary coverage)
*/

--- Date Coverage
--- The database covers 2023 to mid-2025
SELECT MIN(job_posted_date) , MAX(job_posted_date)
FROM job_postings_fact;
/*
┌──────────────────────┬──────────────────────┐
│ min(job_posted_date) │ max(job_posted_date) │
│      timestamp       │      timestamp       │
├──────────────────────┼──────────────────────┤
│ 2023-01-01 00:00:04  │ 2025-06-30 07:16:42  │
└──────────────────────┴──────────────────────┘
*/

--- Top countries by postings and salary coverage
--- The finding shows the top 10 countries with number of job postings and how many postings has covered salary range
SELECT job_country, 
    COUNT(*) AS jobs,
    COUNT(salary_year_avg) AS with_salary
FROM job_postings_fact
GROUP BY job_country
ORDER BY jobs DESC
LIMIT 10;

/*
┌────────────────┬────────┬─────────────┐
│  job_country   │  jobs  │ with_salary │
│    varchar     │ int64  │    int64    │
├────────────────┼────────┼─────────────┤
│ United States  │ 464483 │       39448 │
│ India          │ 112904 │        1214 │
│ United Kingdom │ 104187 │         513 │
│ France         │  74291 │         269 │
│ Germany        │  51857 │         343 │
│ Spain          │  47061 │         188 │
│ Canada         │  43796 │        1012 │
│ Singapore      │  39409 │         157 │
│ Netherlands    │  36413 │         120 │
│ Sudan          │  32574 │        2797 │
└────────────────┴────────┴─────────────┘
*/

--- Australian roles and salary coverage
--- According to the results, salary listed on <1% of AU postings, 
--- so pay analysis uses global data
SELECT job_title_short, 
    COUNT(*) AS jobs,
    COUNT(salary_year_avg) AS with_salary,
    COUNT(salary_rate) AS rate
FROM job_postings_fact
WHERE job_country = 'Australia'
GROUP BY job_title_short
ORDER BY jobs DESC;

/*
┌───────────────────────────┬───────┬─────────────┬───────┐
│      job_title_short      │ jobs  │ with_salary │ rate  │
│          varchar          │ int64 │    int64    │ int64 │
├───────────────────────────┼───────┼─────────────┼───────┤
│ Data Engineer             │  7655 │          42 │    86 │
│ Data Analyst              │  2659 │           9 │    23 │
│ Software Engineer         │  2492 │           9 │    28 │
│ Senior Data Engineer      │  2318 │          12 │    18 │
│ Data Scientist            │  2195 │          11 │    28 │
│ Business Analyst          │  1366 │           8 │    13 │
│ Cloud Engineer            │   968 │           1 │     5 │
│ Machine Learning Engineer │   671 │          11 │    15 │
│ Senior Data Scientist     │   634 │           7 │    10 │
│ Senior Data Analyst       │   482 │           3 │     4 │
└───────────────────────────┴───────┴─────────────┴───────┘
*/

--- Skill categories
SELECT type,
    COUNT(*)
FROM skills_dim
GROUP BY type;

/*
┌───────────────┬──────────────┐
│     type      │ count_star() │
│    varchar    │    int64     │
├───────────────┼──────────────┤
│ cloud         │           19 │
│ webframeworks │           32 │
│ other         │           22 │
│ async         │           17 │
│ sync          │           12 │
│ analyst_tools │           29 │
│ programming   │           55 │
│ os            │           13 │
│ databases     │           18 │
│ libraries     │           45 │
└───────────────┴──────────────┘
*/