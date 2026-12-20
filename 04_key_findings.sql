USE CreditRiskAnalytics;
GO

-- 1. Quy mô và mức đóng góp default theo grade
WITH grade_summary AS (
    SELECT
        loan_grade,
        COUNT(*) AS total_records,
        SUM(loan_status) AS default_records
    FROM dbo.v_credit_risk_analysis
    GROUP BY loan_grade
)
SELECT
    loan_grade,
    total_records,

    CAST(
        100.0 * total_records
        / SUM(total_records) OVER ()
        AS decimal(6, 2)
    ) AS portfolio_share_pct,

    default_records,

    CAST(
        100.0 * default_records
        / NULLIF(total_records, 0)
        AS decimal(6, 2)
    ) AS default_rate_pct,

    CAST(
        100.0 * default_records
        / NULLIF(SUM(default_records) OVER (), 0)
        AS decimal(6, 2)
    ) AS default_contribution_pct

FROM grade_summary
ORDER BY loan_grade;

-- 2. So sánh LTI quanh 30% trong từng grade
;WITH summary AS (
    SELECT
        loan_grade,

        SUM(CASE WHEN loan_to_income_ratio < 0.30
                 THEN 1 ELSE 0 END) AS records_below_30,

        SUM(CASE WHEN loan_to_income_ratio < 0.30
                 THEN loan_status ELSE 0 END) AS defaults_below_30,

        SUM(CASE WHEN loan_to_income_ratio >= 0.30
                 THEN 1 ELSE 0 END) AS records_from_30,

        SUM(CASE WHEN loan_to_income_ratio >= 0.30
                 THEN loan_status ELSE 0 END) AS defaults_from_30

    FROM dbo.v_credit_risk_analysis
    WHERE loan_to_income_ratio >= 0.25
      AND loan_to_income_ratio < 0.35
    GROUP BY loan_grade
),
rates AS (
    SELECT
        *,
        100.0 * defaults_below_30
            / NULLIF(records_below_30, 0) AS rate_below_30,

        100.0 * defaults_from_30
            / NULLIF(records_from_30, 0) AS rate_from_30
    FROM summary
)
SELECT
    loan_grade,
    records_below_30,
    CAST(rate_below_30 AS decimal(6, 2))
        AS default_rate_25_to_30_pct,

    records_from_30,
    CAST(rate_from_30 AS decimal(6, 2))
        AS default_rate_30_to_35_pct,

    CAST(rate_from_30 - rate_below_30 AS decimal(6, 2))
        AS gap_percentage_points

FROM rates
ORDER BY loan_grade;

-- 3. Phân khúc nhà ở bên trong Grade D
;WITH home_summary AS (
    SELECT
        person_home_ownership,
        COUNT(*) AS total_records,
        SUM(loan_status) AS default_records
    FROM dbo.v_credit_risk_analysis
    WHERE loan_grade = 'D'
    GROUP BY person_home_ownership
)
SELECT
    person_home_ownership,
    total_records,

    CAST(
        100.0 * total_records
        / SUM(total_records) OVER ()
        AS decimal(6, 2)
    ) AS share_of_grade_d_pct,

    default_records,

    CAST(
        100.0 * default_records
        / NULLIF(total_records, 0)
        AS decimal(6, 2)
    ) AS default_rate_pct,

    CAST(
        100.0 * default_records
        / NULLIF(SUM(default_records) OVER (), 0)
        AS decimal(6, 2)
    ) AS share_of_grade_d_defaults_pct

FROM home_summary
ORDER BY default_records DESC;

-- 4. Kiem tra lai dai LTI 30–<35% bang decimal
;WITH base AS (
    SELECT
        loan_grade,
        loan_status,
        CAST(
            CAST(loan_amnt AS decimal(18, 6))
            / NULLIF(person_income, 0)
            AS decimal(18, 6)
        ) AS lti_ratio
    FROM dbo.v_credit_risk_analysis
)
SELECT
    loan_grade,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM base
WHERE lti_ratio >= 0.30
  AND lti_ratio < 0.35
GROUP BY loan_grade
ORDER BY loan_grade;