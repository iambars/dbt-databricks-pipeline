
{#-
    Parse the minimum or maximum salary from job_salary.

    Expected input examples:
      USD 15K – 120K a year
      PHP 50,000 – 80,000
      USD 1.5M – 2M
      USD 100K

    Currency extraction is handled separately by salary_currency.

    Supports:
      - En-dash salary ranges
      - Single salary values (both bounds)
      - K/M suffixes
      - Thousands separators and decimals
      - Currency prefixes (ignored)

    Uses TRY_CAST to safely handle unrecognized salary formats
    under ANSI mode. Invalid values return NULL.
-#}
{% macro parse_salary(part) -%}

    {# Select the requested salary segment #}
    {%- set segment = (
        "split(job_salary, '–')[0]"
        if part == 'min'
        else "element_at(split(job_salary, '–'), -1)"
    ) -%}

    {# Extract numeric amount and optional multiplier #}
    {%- set amount = "REGEXP_EXTRACT(" ~ segment ~ ", '([0-9][0-9,.]*)', 1)" -%}
    {%- set suffix = "REGEXP_EXTRACT(" ~ segment ~ ", '[0-9][0-9,.]*([KkMm])', 1)" -%}

    {# Normalize and scale salary amount #}
    TRY_CAST(
        REPLACE({{ amount }}, ',', '')
        AS DECIMAL(15, 2)
    )
    *
    CASE UPPER({{ suffix }})
        WHEN 'K' THEN 1000
        WHEN 'M' THEN 1000000
        ELSE 1
    END

{%- endmacro %}
