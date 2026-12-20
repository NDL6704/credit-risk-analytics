SELECT
    @@SERVERNAME AS server_name,
    SUSER_SNAME() AS login_name,
    DB_NAME() AS current_database;

CREATE DATABASE CreditRiskAnalytics;
GO

USE CreditRiskAnalytics;
GO

SELECT DB_NAME() AS current_database;

USE CreditRiskAnalytics;
GO

SELECT
    COUNT(*) AS total_rows,
    COUNT(loan_percent_income) AS non_null_values,
    COUNT(*) - COUNT(loan_percent_income) AS null_values
FROM dbo.credit_risk_raw;

SELECT
    client_ID,
    loan_amnt,
    person_income,
    loan_percent_income
FROM dbo.credit_risk_raw
WHERE loan_percent_income IS NULL
ORDER BY client_ID;

BEGIN TRANSACTION;

UPDATE dbo.credit_risk_raw
SET loan_percent_income = 0
WHERE loan_percent_income IS NULL
  AND client_ID IN (
      'CUST_17835', 'CUST_18918', 'CUST_27878',
      'CUST_30050', 'CUST_31917', 'CUST_31923',
      'CUST_31925', 'CUST_32298', 'CUST_32547'
  );

IF @@ROWCOUNT = 9
BEGIN
    COMMIT TRANSACTION;
    PRINT N'Đã khôi phục đúng 9 giá trị từ nguồn.';
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
    PRINT N'Số dòng khác 9. Đã hủy thay đổi để kiểm tra.';
END;

SELECT
    COUNT(*) AS total_rows,
    COUNT(loan_percent_income) AS non_null_values,
    COUNT(*) - COUNT(loan_percent_income) AS null_values
FROM dbo.credit_risk_raw;