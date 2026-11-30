    
USE BankingRiskAnalytics;
GO

SELECT
    EDUCATION,
    COUNT(*) AS TotalClientes,
    SUM(DEFAULT_PAYMENT_NEXT_MONTH) AS ClientesIncumplidos,
    CAST(
        AVG(
            CAST(DEFAULT_PAYMENT_NEXT_MONTH AS FLOAT)
        ) * 100
        AS DECIMAL(5,2)
    ) AS TasaIncumplimiento
FROM dbo.ClientesCredito
GROUP BY EDUCATION
ORDER BY EDUCATION;
