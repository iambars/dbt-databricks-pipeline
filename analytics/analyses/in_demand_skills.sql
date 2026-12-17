-- Skill demand across the star schema (fct ⋈ bridge ⋈ dim_skill).
-- Optional filter: job_title (e.g., Data Analyst).
-- Run:
-- dbt compile --select in_demand_skills --vars '{job_title: "Data Analyst"}'

WITH job_postings AS (
    SELECT job_id
    FROM {{ ref('fct_job_postings') }}

    {% if var('job_title', none) %}
    WHERE search_term = '{{ var("job_title") }}'
    {% endif %}
),

bridge AS (
    SELECT *
    FROM {{ ref('bridge_job_skills') }}
),

skills AS (
    SELECT *
    FROM {{ ref('dim_skill') }}
),

total_postings AS (
    SELECT COUNT(DISTINCT job_id) AS total_jobs
    FROM job_postings
)

SELECT
    skills.display_name,
    skills.category,
    COUNT(DISTINCT job_postings.job_id) AS demand_count,
    total_postings.total_jobs,
    ROUND(
        COUNT(DISTINCT job_postings.job_id) * 100.0
        / NULLIF(total_postings.total_jobs, 0),
        1
    ) AS demand_pct
FROM bridge
INNER JOIN skills
    USING (skill_id)
INNER JOIN job_postings
    USING (job_id)
CROSS JOIN total_postings
GROUP BY
    skills.skill_id,
    skills.display_name,
    skills.category,
    total_postings.total_jobs
ORDER BY demand_count DESC
