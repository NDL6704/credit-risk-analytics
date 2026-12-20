USE CreditRiskAnalytics;
GO

CREATE OR ALTER VIEW dbo.v_credit_risk_analysis AS
SELECT
    r.*,

    -- Co thieu tham nien tu nguon
    CASE
        WHEN person_emp_length IS NULL THEN 1
        ELSE 0
    END AS flag_emp_length_missing,

    -- Co tham nien khong hop le
    CASE
        WHEN person_emp_length < 0
          OR person_emp_length > person_age
        THEN 1 ELSE 0
    END AS flag_emp_length_invalid,

    -- Tham nien dung cho phan tich
    CASE
        WHEN person_emp_length < 0
          OR person_emp_length > person_age
        THEN NULL
        ELSE person_emp_length
    END AS emp_length_clean,

    -- Tuoi tren 100 duoc gan co ra soat theo quy uoc project
    CASE
        WHEN person_age > 100 THEN 1
        ELSE 0
    END AS flag_age_review,

    CASE
        WHEN person_age > 100 THEN NULL
        ELSE person_age
    END AS age_clean,

    CASE
        WHEN loan_int_rate IS NULL THEN 1
        ELSE 0
    END AS flag_interest_rate_missing

FROM dbo.credit_risk_raw AS r;
GO

SELECT
    COUNT(*) AS total_records,
    SUM(flag_emp_length_missing) AS missing_from_source,
    SUM(flag_emp_length_invalid) AS invalid_records,
    COUNT(*) - COUNT(emp_length_clean) AS clean_null_records
FROM dbo.v_credit_risk_analysis;

SELECT
    COUNT(*) AS total_records,
    SUM(flag_age_review) AS age_review_records,
    COUNT(*) - COUNT(age_clean) AS clean_age_nulls,
    SUM(flag_interest_rate_missing) AS missing_interest_rate
FROM dbo.v_credit_risk_analysis;