SELECT
    COUNT(*) AS rows,
    COUNT(DISTINCT job_id) AS jobs
FROM
    dev.marts.fct_job_postings
SELECT
    COUNT(*) AS rows,
    COUNT(DISTINCT job_id) AS jobs
FROM
    dev.staging.stg_job_postings
SELECT
    job_id,
    job_title,
    COUNT(*) OVER (
        PARTITION BY
            job_id
    ) AS occurrence_count,
    company_name,
    source_platform,
    search_date
FROM
    dev.staging.stg_job_postings QUALIFY occurrence_count > 1
ORDER BY
    job_id