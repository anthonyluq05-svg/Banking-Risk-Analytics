USE BankingRiskAnalytics;
GO

SELECT
    COUNT(*) AS TotalClientes,
    SUM(DEFAULT_PAYMENT_NEXT_MONTH) AS TotalIncumplidos,
    CAST(
        AVG(CAST(DEFAULT_PAYMENT_NEXT_MONTH AS FLOAT)) * 100
        AS DECIMAL(5,2)
    ) AS TasaIncumplimiento
FROM dbo.ClientesCredito;