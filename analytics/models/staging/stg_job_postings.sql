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

enriched AS (
    SELECT
        *,
        {{ parse_salary('min') }} AS salary_min, 
        {{ parse_salary('max') }} AS salary_max,

        -- Currency
        CASE
            WHEN job_salary IS NOT NULL THEN
                COALESCE(
                    NULLIF(
                        TRIM(REGEXP_EXTRACT(job_salary, '^([^0-9]+)', 1)),
                        ''
                    ),
                    'USD'
                )
        END AS salary_currency,

        -- Salary period
        NULLIF(
            REGEXP_EXTRACT(
                LOWER(job_salary),
                'an? (year|hour|month|day|week)$',
                1
            ),
            ''
        ) AS salary_period
    FROM parsed
),

cleaned AS (
    SELECT
        job_id,
        job_title,
        TRIM(company_name) AS company_name,
        job_location,
        REGEXP_REPLACE(job_via, '(?i)^via ', '') AS source_platform,
        job_posted_at,
        job_schedule_type,
        job_work_from_home,
        search_time AS searched_at,
        search_date,
        search_term,
        search_location,

        -- Salary attributes
        job_salary,
        salary_currency,
        salary_min,
        salary_max,
        (salary_min + salary_max) / 2.0 AS salary_avg,
        salary_period,

        -- Job extension flags
    {% for keyword in extension_keywords %} 
        ARRAY_CONTAINS(
            job_extensions,
            '{{ keyword | replace("'", "''")}}'
        ) AS has_{{ slugify(keyword) }}{{- "," if not loop.last }}

    
    {% endfor %}
    FROM enriched
)

SELECT *
FROM cleaned
