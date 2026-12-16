{%- set extension_keywords = [
    'Health insurance',
    'Dental insurance',
    'No degree mentioned',
    'Paid time off'
] %}

WITH source AS (
    SELECT *
    FROM {{ source('jobs', 'raw_job_postings') }}
    WHERE
        error IS NOT TRUE
        AND job_id IS NOT NULL
),

parsed AS (
    SELECT
        *,
        FROM_JSON(job_extensions_raw, 'array<string>') AS job_extensions
    FROM source
),

cleaned AS (
    SELECT
        job_id,
        job_title,
        TRIM(company_name) AS company_name,
        job_location,
        REGEXP_REPLACE(job_via, '^via ', '') AS job_via,
        job_posted_at,
        job_salary,
        job_schedule_type,
        job_work_from_home,
        job_extensions_raw,
        job_detected_extensions_raw,
        search_time AS search_at,
        search_date,
        search_term,
        search_location,

    {% for keyword in extension_keywords %}
        ARRAY_CONTAINS(
            job_extensions,
            '{{ keyword }}'
        )
            AS has_{{ keyword | lower | replace(' ', '_') }}{{- "," if not loop.last }}

    
    {% endfor %}
    FROM parsed
)

SELECT *
FROM cleaned
