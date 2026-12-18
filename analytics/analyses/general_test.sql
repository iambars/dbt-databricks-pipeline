SELECT
    COUNT(*) AS rows,
    COUNT(DISTINCT job_id) AS jobs
FROM
    dev.marts.fct_job_postings
    
-- 
-- 
SELECT
    COUNT(*) AS rows,
    COUNT(DISTINCT job_id) AS jobs
FROM
    dev.staging.stg_job_postings
-- 
-- 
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
-- 
-- 
SELECT
    *
FROM
    (DESCRIBE HISTORY dev.marts.fct_job_postings)
WHERE
    operation IN ('CREATE OR REPLACE TABLE AS SELECT', 'MERGE')
-- 
-- 
SELECT
    operation,
    operationMetrics['numOutputRows'] AS rows_written,
    operationMetrics['numSourceRows'] AS rows_merged_in,
    operationMetrics['numTargetRowsUpdate'] AS rows_updated,
    operationMetrics['numTargetRowsInserted'] AS rows_inserted
FROM
    (DESCRIBE HISTORY dev.marts.fct_job_postings)
WHERE
    operation IN ('CREATE OR REPLACE TABLE AS SELECT', 'MERGE')
ORDER BY version DESC
-- 
-- 
SELECT MAX(search_date)
FROM dev.marts.fct_job_postings
-- 
-- 
DELETE FROM dev.marts.fct_job_postings
WHERE search_date = '2026-06-30'
