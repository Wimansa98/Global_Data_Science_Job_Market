/* 
Question 01: How was demand for data roles changed month by month?
             Is demand going up or down? 

APPROACH: Count job postings per role per month by DATE_TRUNC and GROUP BY
          Then compare each month with the previous month for each job role using window function LAG with PARTITION BY
          Export the result table to CSV for dashboard
*/

--- copy the output table to given .csv file
COPY (
    -- CTE - count postings per role per month
    WITH monthly AS (
        SELECT DATE_TRUNC('month', job_posted_date)::DATE AS month,
            job_title_short,
            COUNT(*) AS postings
        FROM job_postings_fact
        GROUP BY job_title_short, DATE_TRUNC('month', job_posted_date)
    )
    -- compare each month with the previous month, per role
    SELECT month,
        job_title_short,
        postings,
        LAG(postings) OVER (PARTITION BY job_title_short ORDER BY month) AS prev_month_postings,
        -- get the growth/decline
        postings - LAG(postings) OVER (PARTITION BY job_title_short ORDER BY month) AS monthly_changes
    FROM monthly
    ORDER BY job_title_short, month
) TO 'Data_Jobs/outputs/01_demand_trend.csv' (HEADER);