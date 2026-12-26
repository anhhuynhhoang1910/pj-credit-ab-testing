CREATE DATABASE CreditCardAB;
GO

USE CreditCardAB;
GO

-- Kiểm tra lại số dòng (phải ra đúng 14.822 dòng)
SELECT COUNT(*) AS total_rows FROM dbo.ab_clean_customers;
SELECT * FROM dbo.ab_summary_by_tier;
GO

-- Tạo View chuẩn để Power BI đọc trực tiếp
CREATE OR ALTER VIEW dbo.vw_ab_powerbi AS
SELECT
    customer_id,
    experiment_group,
    risk_tier,
    balance_vnd,
    CAST(paid_on_time AS INT) AS paid_on_time,
    CAST(complaint_or_optout AS INT) AS complaint_or_optout,
    assigned_date
FROM dbo.ab_clean_customers;
GO
