-- SELECT 
--     job_id,
--     job_title,
--     salary_min,
--     salary_max,
--     dbt_valid_from,
--     dbt_valid_to
-- FROM dev.snapshots.job_postings_snapshot
-- WHERE dbt_valid_to IS NOT NULL 
SELECT
    company_name,
    COUNT(DISTINCT job_id) AS job_changed
FROM
    dev.snapshots.job_postings_snapshot
WHERE
    dbt_valid_to IS NOT NULL
GROUP BY
    company_name
ORDER BY
    job_changed DESC