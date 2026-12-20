USE CreditRiskAnalytics;
GO

-- 1. Kiem tra so dong va tinh duy nhat cua client_ID
SELECT 
	COUNT(*) as Total,
	COUNT(client_ID) AS non_null_client_IDs,
	COUNT(DISTINCT client_ID) AS unique_client_ids
FROM dbo.credit_risk_raw

-- 2. Kiem tra cac gia tri cua loan_status
SELECT
	loan_status,
	COUNT(*) AS Total_records
FROM dbo.credit_risk_raw
GROUP BY loan_status
ORDER BY loan_status;

-- 3. Kiem tra NULL o cac cot quan trong
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(person_age) AS missing_age,
    COUNT(*) - COUNT(person_income) AS missing_income,
    COUNT(*) - COUNT(person_emp_length) AS missing_emp_length,
    COUNT(*) - COUNT(loan_amnt) AS missing_loan_amount,
    COUNT(*) - COUNT(loan_int_rate) AS missing_interest_rate,
    COUNT(*) - COUNT(debt_to_income_ratio) AS missing_dti
FROM dbo.credit_risk_raw;

-- 4. So sanh default giua nhom thieu va co lai suat
SELECT
    CASE
        WHEN loan_int_rate IS NULL THEN 'Missing'
        ELSE 'Available'
    END AS interest_rate_status,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.credit_risk_raw
GROUP BY
    CASE
        WHEN loan_int_rate IS NULL THEN 'Missing'
        ELSE 'Available'
    END;

SELECT
    CASE
        WHEN person_emp_length IS NULL THEN 'Missing'
        ELSE 'Available'
    END AS employment_length_status,
    COUNT(*) AS total_records,
    SUM(loan_status) AS default_records,
    CAST(
        100.0 * SUM(loan_status) / COUNT(*)
        AS decimal(6, 2)
    ) AS default_rate_pct
FROM dbo.credit_risk_raw
GROUP BY
    CASE
        WHEN person_emp_length IS NULL THEN 'Missing'
        ELSE 'Available'
    END;

-- 6. Kiem tra pham vi tuoi va tham nien
SELECT
    MIN(person_age) AS min_age,
    MAX(person_age) AS max_age,
    MIN(person_emp_length) AS min_emp_length,
    MAX(person_emp_length) AS max_emp_length
FROM dbo.credit_risk_raw;

-- 7. Xem ho so co tuoi hoac tham nien dang ngo
SELECT
    client_ID,
    person_age,
    person_emp_length,
    person_age - person_emp_length AS implied_start_age,
    loan_status
FROM dbo.credit_risk_raw
WHERE person_age > 100
   OR person_emp_length > person_age
ORDER BY person_age DESC, person_emp_length DESC;

-- 8. Ra soat tuoi bat dau lam viec suy ra
SELECT
    client_ID,
    person_age,
    person_emp_length,
    person_age - person_emp_length AS implied_start_age
FROM dbo.credit_risk_raw
WHERE person_age <= 100
  AND person_emp_length IS NOT NULL
  AND person_age - person_emp_length < 14
ORDER BY implied_start_age, client_ID;

-- 9. Kiem tra pham vi cac gia tri tai chinh
SELECT
    MIN(person_income) AS min_income,
    MAX(person_income) AS max_income,
    MIN(loan_amnt) AS min_loan_amount,
    MAX(loan_amnt) AS max_loan_amount,
    MIN(loan_int_rate) AS min_interest_rate,
    MAX(loan_int_rate) AS max_interest_rate
FROM dbo.credit_risk_raw;

-- 10. Ra soat cac ho so thu nhap cao nhat
SELECT TOP (10)
    client_ID,
    person_age,
    person_income,
    employment_type,
    loan_amnt,
    loan_percent_income,
    loan_status
FROM dbo.credit_risk_raw
ORDER BY person_income DESC, client_ID;

-- 11. Kiem tra loan_percent_income co khop LTI lam tron khong
SELECT
    COUNT(*) AS checked_records,
    SUM(
        CASE
            WHEN ABS(
                loan_percent_income
                - ROUND(1.0 * loan_amnt / person_income, 2)
            ) > 0.000001
            THEN 1 ELSE 0
        END
    ) AS mismatch_records
FROM dbo.credit_risk_raw
WHERE person_income > 0
  AND loan_amnt IS NOT NULL
  AND loan_percent_income IS NOT NULL;

-- 12. Xem chi tiet cac truong hop khong khop
WITH comparison AS (
    SELECT
        client_ID,
        loan_amnt,
        person_income,
        loan_percent_income AS source_ratio,
        1.0 * loan_amnt / person_income AS calculated_lti,
        ROUND(1.0 * loan_amnt / person_income, 2) AS rounded_lti
    FROM dbo.credit_risk_raw
    WHERE person_income > 0
      AND loan_amnt IS NOT NULL
      AND loan_percent_income IS NOT NULL
)
SELECT TOP (20)
    *,
    source_ratio - rounded_lti AS difference
FROM comparison
WHERE ABS(source_ratio - rounded_lti) > 0.000001
ORDER BY ABS(source_ratio - rounded_lti) DESC, client_ID;

-- 13. Doi chieu loan_to_income_ratio voi cong thuc LTI
SELECT
    COUNT(*) AS checked_records,
    COUNT(*) - COUNT(loan_to_income_ratio) AS missing_lti,
    SUM(
        CASE
            WHEN ABS(
                loan_to_income_ratio
                - 1.0 * loan_amnt / person_income
            ) > 0.000001
            THEN 1 ELSE 0
        END
    ) AS mismatch_records
FROM dbo.credit_risk_raw
WHERE person_income > 0
  AND loan_amnt IS NOT NULL;

-- 14. Kiem tra pham vi DTI va credit utilization
SELECT
    MIN(debt_to_income_ratio) AS min_dti,
    MAX(debt_to_income_ratio) AS max_dti,
    MIN(credit_utilization_ratio) AS min_utilization,
    MAX(credit_utilization_ratio) AS max_utilization,
    COUNT(*) - COUNT(credit_utilization_ratio) AS missing_utilization,
    SUM(CASE
        WHEN debt_to_income_ratio < 0 THEN 1 ELSE 0
    END) AS negative_dti,
    SUM(CASE
        WHEN credit_utilization_ratio < 0
          OR credit_utilization_ratio > 1
        THEN 1 ELSE 0
    END) AS utilization_out_of_range
FROM dbo.credit_risk_raw;

-- 15. Kiem tra gia thuyet cong thuc DTI
SELECT
    COUNT(*) AS checked_records,
    SUM(
        CASE
            WHEN ABS(
                debt_to_income_ratio
                - (1.0 * loan_amnt + other_debt) / person_income
            ) > 0.000001
            THEN 1 ELSE 0
        END
    ) AS mismatch_records
FROM dbo.credit_risk_raw
WHERE person_income > 0
  AND loan_amnt IS NOT NULL
  AND other_debt IS NOT NULL
  AND debt_to_income_ratio IS NOT NULL;

-- 16. Kiem tra cac nhom loan_grade
SELECT
    loan_grade,
    COUNT(*) AS total_records
FROM dbo.credit_risk_raw
GROUP BY loan_grade
ORDER BY loan_grade;

-- 17. Kiem tra cac ky han vay
SELECT
    loan_term_months,
    COUNT(*) AS total_records
FROM dbo.credit_risk_raw
GROUP BY loan_term_months
ORDER BY loan_term_months;

-- 18. Kiem tra quoc gia
SELECT
    country,
    COUNT(*) AS total_records
FROM dbo.credit_risk_raw
GROUP BY country
ORDER BY country;

-- 19. Kiem tra muc dich vay
SELECT
    loan_intent,
    COUNT(*) AS total_records
FROM dbo.credit_risk_raw
GROUP BY loan_intent
ORDER BY loan_intent;

-- 20. Kiem tra loai viec lam
SELECT
    employment_type,
    COUNT(*) AS total_records
FROM dbo.credit_risk_raw
GROUP BY employment_type
ORDER BY employment_type;

-- 21. Kiem tra so huu nha
SELECT
    person_home_ownership,
    COUNT(*) AS total_records
FROM dbo.credit_risk_raw
GROUP BY person_home_ownership
ORDER BY person_home_ownership;

-- Employment: 4 nhom, khong NULL.
-- Home ownership: co them OTHER (107 ho so), can bo sung dictionary.

-- 22. Kiem tra tien su default
SELECT
    cb_person_default_on_file,
    COUNT(*) AS total_records
FROM dbo.credit_risk_raw
GROUP BY cb_person_default_on_file
ORDER BY cb_person_default_on_file;

-- 23. Kiem tra pham vi lich su tin dung
SELECT
    MIN(cb_person_cred_hist_length) AS min_history_years,
    MAX(cb_person_cred_hist_length) AS max_history_years,
    MIN(open_accounts) AS min_open_accounts,
    MAX(open_accounts) AS max_open_accounts,
    MIN(past_delinquencies) AS min_delinquencies,
    MAX(past_delinquencies) AS max_delinquencies,
    COUNT(*) - COUNT(cb_person_cred_hist_length) AS missing_history,
    COUNT(*) - COUNT(open_accounts) AS missing_accounts,
    COUNT(*) - COUNT(past_delinquencies) AS missing_delinquencies
FROM dbo.credit_risk_raw;

-- 24. Kiem tra lich su tin dung co vuot tuoi khong
SELECT
    client_ID,
    person_age,
    cb_person_cred_hist_length,
    person_age - cb_person_cred_hist_length AS implied_credit_start_age
FROM dbo.credit_risk_raw
WHERE cb_person_cred_hist_length > person_age
ORDER BY client_ID;

-- 25. Kiem tra gioi tinh
SELECT gender, COUNT(*) AS total_records
FROM dbo.credit_risk_raw
GROUP BY gender
ORDER BY gender;

-- 26. Kiem tra tinh trang hon nhan
SELECT marital_status, COUNT(*) AS total_records
FROM dbo.credit_risk_raw
GROUP BY marital_status
ORDER BY marital_status;

-- 27. Kiem tra trinh do hoc van
SELECT education_level, COUNT(*) AS total_records
FROM dbo.credit_risk_raw
GROUP BY education_level
ORDER BY education_level;

-- 28. Kiem tra du lieu dia ly
SELECT
    SUM(CASE
        WHEN NULLIF(LTRIM(RTRIM(state)), '') IS NULL
        THEN 1 ELSE 0
    END) AS missing_state,
    SUM(CASE
        WHEN NULLIF(LTRIM(RTRIM(city)), '') IS NULL
        THEN 1 ELSE 0
    END) AS missing_city,
    COUNT(*) - COUNT(city_latitude) AS missing_latitude,
    COUNT(*) - COUNT(city_longitude) AS missing_longitude,
    SUM(CASE
        WHEN city_latitude < -90 OR city_latitude > 90
        THEN 1 ELSE 0
    END) AS invalid_latitude,
    SUM(CASE
        WHEN city_longitude < -180 OR city_longitude > 180
        THEN 1 ELSE 0
    END) AS invalid_longitude
FROM dbo.credit_risk_raw;

-- 29. Kiem tra tinh nhat quan toa do theo dia diem
SELECT
    country,
    state,
    city,
    COUNT(*) AS total_records,
    COUNT(DISTINCT city_latitude) AS latitude_versions,
    COUNT(DISTINCT city_longitude) AS longitude_versions
FROM dbo.credit_risk_raw
GROUP BY country, state, city
HAVING COUNT(DISTINCT city_latitude) > 1
    OR COUNT(DISTINCT city_longitude) > 1
ORDER BY country, state, city;

-- 29. Kiem tra tinh nhat quan toa do theo dia diem
SELECT
    country,
    state,
    city,
    COUNT(*) AS total_records,
    COUNT(DISTINCT city_latitude) AS latitude_versions,
    COUNT(DISTINCT city_longitude) AS longitude_versions
FROM dbo.credit_risk_raw
GROUP BY country, state, city
HAVING COUNT(DISTINCT city_latitude) > 1
    OR COUNT(DISTINCT city_longitude) > 1
ORDER BY country, state, city;

-- 30. Kiem tra no khac
SELECT
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(other_debt) AS missing_other_debt,
    MIN(other_debt) AS min_other_debt,
    MAX(other_debt) AS max_other_debt,
    SUM(CASE
        WHEN other_debt < 0 THEN 1 ELSE 0
    END) AS negative_other_debt
FROM dbo.credit_risk_raw;