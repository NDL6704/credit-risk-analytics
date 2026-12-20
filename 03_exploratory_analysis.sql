USE CreditRiskAnalytics;
GO

-- 1. So sanh default theo loan grade
SELECT
    loan_grade,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
GROUP BY loan_grade
ORDER BY loan_grade;

-- 2. So sanh C va D theo muc dich vay
SELECT
    loan_intent,
    loan_grade,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
WHERE loan_grade IN ('C', 'D')
GROUP BY loan_intent, loan_grade
ORDER BY loan_intent, loan_grade;

-- 3. So sanh ganh no cua C/D o hai muc dich can dieu tra
SELECT
    loan_intent,
    loan_grade,
    COUNT(*) AS total_records,
    CAST(AVG(loan_to_income_ratio) AS decimal(8, 4)) AS avg_lti,
    CAST(AVG(debt_to_income_ratio) AS decimal(8, 4)) AS avg_dti,
    CAST(AVG(loan_int_rate) AS decimal(6, 2)) AS avg_interest_rate,
    COUNT(loan_int_rate) AS interest_rate_records
FROM dbo.v_credit_risk_analysis
WHERE loan_grade IN ('C', 'D')
  AND loan_intent IN ('DEBTCONSOLIDATION', 'MEDICAL')
GROUP BY loan_intent, loan_grade
ORDER BY loan_intent, loan_grade;

-- 4. So sanh C/D trong cung muc dich va dai LTI
WITH segmented AS (
    SELECT
        loan_intent,
        loan_grade,
        loan_status,
        CASE
            WHEN loan_to_income_ratio < 0.10 THEN '1. <10%'
            WHEN loan_to_income_ratio < 0.20 THEN '2. 10-<20%'
            WHEN loan_to_income_ratio < 0.30 THEN '3. 20-<30%'
            ELSE '4. >=30%'
        END AS lti_band
    FROM dbo.v_credit_risk_analysis
    WHERE loan_grade IN ('C', 'D')
      AND loan_intent IN ('DEBTCONSOLIDATION', 'MEDICAL')
      AND loan_to_income_ratio IS NOT NULL
)
SELECT
    loan_intent,
    lti_band,
    loan_grade,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY loan_intent, lti_band, loan_grade
ORDER BY loan_intent, lti_band, loan_grade;

-- 5. So sanh C/D theo tien su default
SELECT
    loan_intent,
    loan_grade,
    cb_person_default_on_file,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
WHERE loan_grade IN ('C', 'D')
  AND loan_intent IN ('DEBTCONSOLIDATION', 'MEDICAL')
GROUP BY
    loan_intent,
    loan_grade,
    cb_person_default_on_file
ORDER BY
    loan_intent,
    cb_person_default_on_file,
    loan_grade;

-- 6. So sanh C/D cung muc dich, dai LTI va tien su default
WITH segmented AS (
    SELECT
        loan_intent,
        loan_grade,
        cb_person_default_on_file,
        loan_status,
        CASE
            WHEN loan_to_income_ratio < 0.10 THEN '1. <10%'
            WHEN loan_to_income_ratio < 0.20 THEN '2. 10-<20%'
            WHEN loan_to_income_ratio < 0.30 THEN '3. 20-<30%'
            ELSE '4. >=30%'
        END AS lti_band
    FROM dbo.v_credit_risk_analysis
    WHERE loan_grade IN ('C', 'D')
      AND loan_intent IN ('DEBTCONSOLIDATION', 'MEDICAL')
      AND loan_to_income_ratio IS NOT NULL
)
SELECT
    loan_intent,
    lti_band,
    cb_person_default_on_file,
    loan_grade,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY
    loan_intent,
    lti_band,
    cb_person_default_on_file,
    loan_grade
ORDER BY
    loan_intent,
    lti_band,
    cb_person_default_on_file,
    loan_grade;

-- 7. Tong quan default theo quoc gia
SELECT
    country,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
GROUP BY country
ORDER BY country;

-- 8. So sanh quoc gia trong tung loan grade
SELECT
    loan_grade,
    country,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
GROUP BY loan_grade, country
ORDER BY loan_grade, country;

-- 9. Default theo loai viec lam
SELECT
    employment_type,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
GROUP BY employment_type
ORDER BY default_rate_pct DESC;

-- 10. Default theo so huu nha
SELECT
    person_home_ownership,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
GROUP BY person_home_ownership
ORDER BY default_rate_pct DESC;

-- 11. Default theo so huu nha trong tung grade
SELECT
    loan_grade,
    person_home_ownership,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
GROUP BY loan_grade, person_home_ownership
ORDER BY loan_grade, person_home_ownership;

-- 12. Grade D theo so huu nha va muc dich vay
SELECT
    loan_intent,
    person_home_ownership,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
WHERE loan_grade = 'D'
GROUP BY loan_intent, person_home_ownership
ORDER BY loan_intent, person_home_ownership;

-- 13. Kiem tra mau default o C/D/E
SELECT
    loan_intent,
    person_home_ownership,
    loan_grade,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
WHERE loan_grade IN ('C', 'D', 'E')
  AND loan_intent IN ('DEBTCONSOLIDATION', 'MEDICAL')
  AND person_home_ownership IN ('MORTGAGE', 'OWN', 'RENT')
GROUP BY loan_intent, person_home_ownership, loan_grade
ORDER BY loan_intent, person_home_ownership, loan_grade;

-- 14. Doi soat raw va view cho Grade C + OWN
SELECT
    'raw' AS data_source,
    loan_intent,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records
FROM dbo.credit_risk_raw
WHERE loan_grade = 'C'
  AND person_home_ownership = 'OWN'
GROUP BY loan_intent

UNION ALL

SELECT
    'view' AS data_source,
    loan_intent,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records
FROM dbo.v_credit_risk_analysis
WHERE loan_grade = 'C'
  AND person_home_ownership = 'OWN'
GROUP BY loan_intent

ORDER BY loan_intent, data_source;

-- 15. Default theo dai LTI tren toan danh muc
WITH segmented AS (
    SELECT
        loan_status,
        CASE
            WHEN loan_to_income_ratio IS NULL THEN '0. Missing'
            WHEN loan_to_income_ratio < 0.10 THEN '1. <10%'
            WHEN loan_to_income_ratio < 0.20 THEN '2. 10-<20%'
            WHEN loan_to_income_ratio < 0.30 THEN '3. 20-<30%'
            ELSE '4. >=30%'
        END AS lti_band
    FROM dbo.v_credit_risk_analysis
)
SELECT
    lti_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY lti_band
ORDER BY lti_band;

-- 16. Kiem tra chi tiet vung LTI 20-40%
WITH segmented AS (
    SELECT
        loan_status,
        CASE
            WHEN loan_to_income_ratio < 0.25 THEN '1. 20-<25%'
            WHEN loan_to_income_ratio < 0.30 THEN '2. 25-<30%'
            WHEN loan_to_income_ratio < 0.35 THEN '3. 30-<35%'
            ELSE '4. 35-<40%'
        END AS lti_band
    FROM dbo.v_credit_risk_analysis
    WHERE loan_to_income_ratio >= 0.20
      AND loan_to_income_ratio < 0.40
)
SELECT
    lti_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY lti_band
ORDER BY lti_band;

-- 17. So sanh hai dai LTI quanh 30% trong tung grade
WITH segmented AS (
    SELECT
        loan_grade,
        loan_status,
        CASE
            WHEN loan_to_income_ratio < 0.30 THEN '1. 25-<30%'
            ELSE '2. 30-<35%'
        END AS lti_band
    FROM dbo.v_credit_risk_analysis
    WHERE loan_to_income_ratio >= 0.25
      AND loan_to_income_ratio < 0.35
)
SELECT
    loan_grade,
    lti_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY loan_grade, lti_band
ORDER BY loan_grade, lti_band;

-- 18. Default theo ky han vay
SELECT
    loan_term_months,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
GROUP BY loan_term_months
ORDER BY loan_term_months;

-- 19. Default theo dai lai suat
WITH segmented AS (
    SELECT
        loan_status,
        CASE
            WHEN loan_int_rate IS NULL THEN '0. Missing'
            WHEN loan_int_rate < 10 THEN '1. <10%'
            WHEN loan_int_rate < 15 THEN '2. 10-<15%'
            WHEN loan_int_rate < 20 THEN '3. 15-<20%'
            ELSE '4. >=20%'
        END AS interest_rate_band
    FROM dbo.v_credit_risk_analysis
)
SELECT
    interest_rate_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY interest_rate_band
ORDER BY interest_rate_band;

-- 20. Phan bo lai suat trong tung grade
SELECT
    loan_grade,
    COUNT(*) AS total_records,
    COUNT(loan_int_rate) AS interest_rate_records,
    CAST(MIN(loan_int_rate) AS decimal(6, 2)) AS min_rate,
    CAST(AVG(loan_int_rate) AS decimal(6, 2)) AS avg_rate,
    CAST(MAX(loan_int_rate) AS decimal(6, 2)) AS max_rate
FROM dbo.v_credit_risk_analysis
GROUP BY loan_grade
ORDER BY loan_grade;

-- 21. Ra soat lai suat quanh 6% theo grade
SELECT
    loan_grade,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
WHERE ABS(loan_int_rate - 6.0) < 0.000001
GROUP BY loan_grade
ORDER BY loan_grade;

-- 22. Default theo quy mo khoan vay
WITH segmented AS (
    SELECT
        loan_status,
        CASE
            WHEN loan_amnt IS NULL THEN '0. Missing'
            WHEN loan_amnt < 5000 THEN '1. <5,000 USD'
            WHEN loan_amnt < 10000 THEN '2. 5,000-<10,000 USD'
            WHEN loan_amnt < 20000 THEN '3. 10,000-<20,000 USD'
            ELSE '4. >=20,000 USD'
        END AS loan_amount_band
    FROM dbo.v_credit_risk_analysis
)
SELECT
    loan_amount_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY loan_amount_band
ORDER BY loan_amount_band;

-- 23. Default theo quy mo khoan vay va LTI
WITH segmented AS (
    SELECT
        loan_status,
        CASE
            WHEN loan_amnt < 5000 THEN '1. <5,000 USD'
            WHEN loan_amnt < 10000 THEN '2. 5,000-<10,000 USD'
            WHEN loan_amnt < 20000 THEN '3. 10,000-<20,000 USD'
            ELSE '4. >=20,000 USD'
        END AS loan_amount_band,
        CASE
            WHEN loan_to_income_ratio < 0.10 THEN '1. <10%'
            WHEN loan_to_income_ratio < 0.20 THEN '2. 10-<20%'
            WHEN loan_to_income_ratio < 0.30 THEN '3. 20-<30%'
            ELSE '4. >=30%'
        END AS lti_band
    FROM dbo.v_credit_risk_analysis
    WHERE loan_amnt IS NOT NULL
      AND loan_to_income_ratio IS NOT NULL
)
SELECT
    lti_band,
    loan_amount_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY lti_band, loan_amount_band
ORDER BY lti_band, loan_amount_band;

-- 24. Default theo thu nhap nam
WITH segmented AS (
    SELECT
        loan_status,
        CASE
            WHEN person_income IS NULL THEN '0. Missing'
            WHEN person_income < 20000 THEN '1. <20,000 USD'
            WHEN person_income < 40000 THEN '2. 20,000-<40,000 USD'
            WHEN person_income < 60000 THEN '3. 40,000-<60,000 USD'
            WHEN person_income < 100000 THEN '4. 60,000-<100,000 USD'
            ELSE '5. >=100,000 USD'
        END AS income_band
    FROM dbo.v_credit_risk_analysis
)
SELECT
    income_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY income_band
ORDER BY income_band;

-- 25. Default theo dai DTI
WITH segmented AS (
    SELECT
        loan_status,
        CASE
            WHEN debt_to_income_ratio IS NULL THEN '0. Missing'
            WHEN debt_to_income_ratio < 0.20 THEN '1. <20%'
            WHEN debt_to_income_ratio < 0.40 THEN '2. 20-<40%'
            WHEN debt_to_income_ratio < 0.60 THEN '3. 40-<60%'
            ELSE '4. >=60%'
        END AS dti_band
    FROM dbo.v_credit_risk_analysis
)
SELECT
    dti_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY dti_band
ORDER BY dti_band;

-- 26. Default theo so lan cham tra truoc day
SELECT
    past_delinquencies,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
GROUP BY past_delinquencies
ORDER BY past_delinquencies;

-- 27. Default theo muc su dung tin dung
WITH segmented AS (
    SELECT
        loan_status,
        CASE
            WHEN credit_utilization_ratio IS NULL THEN '0. Missing'
            WHEN credit_utilization_ratio < 0.30 THEN '1. <30%'
            WHEN credit_utilization_ratio < 0.60 THEN '2. 30-<60%'
            WHEN credit_utilization_ratio < 0.80 THEN '3. 60-<80%'
            ELSE '4. >=80%'
        END AS utilization_band
    FROM dbo.v_credit_risk_analysis
)
SELECT
    utilization_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY utilization_band
ORDER BY utilization_band;

-- 28. Default theo do dai lich su tin dung
;WITH segmented AS (
    SELECT
        loan_status,
        CASE
            WHEN cb_person_cred_hist_length IS NULL THEN '0. Missing'
            WHEN cb_person_cred_hist_length < 5 THEN '1. <5 years'
            WHEN cb_person_cred_hist_length < 10 THEN '2. 5-<10 years'
            WHEN cb_person_cred_hist_length < 15 THEN '3. 10-<15 years'
            ELSE '4. >=15 years'
        END AS credit_history_band
    FROM dbo.v_credit_risk_analysis
)
SELECT
    credit_history_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY credit_history_band
ORDER BY credit_history_band;

-- 29. Default theo tham nien lam viec
;WITH segmented AS (
    SELECT
        loan_status,
        CASE
            WHEN flag_emp_length_invalid = 1 THEN '0a. Invalid'
            WHEN flag_emp_length_missing = 1 THEN '0b. Missing'
            WHEN emp_length_clean < 2 THEN '1. 0-<2 years'
            WHEN emp_length_clean < 5 THEN '2. 2-<5 years'
            WHEN emp_length_clean < 10 THEN '3. 5-<10 years'
            ELSE '4. >=10 years'
        END AS employment_length_band
    FROM dbo.v_credit_risk_analysis
)
SELECT
    employment_length_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY employment_length_band
ORDER BY employment_length_band;

-- 30. Default theo nhom tuoi
WITH segmented AS (
    SELECT
        loan_status,
        CASE
            WHEN age_clean IS NULL THEN '0. Unknown/review'
            WHEN age_clean < 25 THEN '1. <25'
            WHEN age_clean < 35 THEN '2. 25-<35'
            WHEN age_clean < 45 THEN '3. 35-<45'
            WHEN age_clean < 55 THEN '4. 45-<55'
            ELSE '5. >=55'
        END AS age_band
    FROM dbo.v_credit_risk_analysis
)
SELECT
    age_band,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM segmented
GROUP BY age_band
ORDER BY age_band;

-- 31. Default theo tien su default tren toan danh muc
SELECT
    cb_person_default_on_file,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
GROUP BY cb_person_default_on_file
ORDER BY cb_person_default_on_file;

-- 32. Co cau grade va default theo tien su
SELECT
    cb_person_default_on_file,
    loan_grade,
    COUNT(*) AS total_records,
    CAST(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (
            PARTITION BY cb_person_default_on_file
        )
        AS decimal(6, 2)
    ) AS grade_share_pct,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.v_credit_risk_analysis
GROUP BY cb_person_default_on_file, loan_grade
ORDER BY cb_person_default_on_file, loan_grade;