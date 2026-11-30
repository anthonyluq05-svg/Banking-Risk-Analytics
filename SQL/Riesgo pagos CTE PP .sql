
USE BankingRiskAnalytics;
GO

WITH ClientesSegmentados AS (
    SELECT
        ID,
        DEFAULT_PAYMENT_NEXT_MONTH,
        CASE
            WHEN PAY_0 <= 0
                THEN 'Sin retraso positivo registrado'
            WHEN PAY_0 = 1
                THEN 'Retraso de 1 mes'
            WHEN PAY_0 = 2
                THEN 'Retraso de 2 meses'
            WHEN PAY_0 >= 3
                THEN 'Retraso de 3 meses o más'
            ELSE 'Sin clasificar'
        END AS SegmentoPago
    FROM dbo.ClientesCredito
)
SELECT
    SegmentoPago,
    COUNT(*) AS TotalClientes,
    SUM(DEFAULT_PAYMENT_NEXT_MONTH) AS ClientesIncumplidos,
    CAST(
        AVG(CAST(DEFAULT_PAYMENT_NEXT_MONTH AS FLOAT)) * 100
        AS DECIMAL(5,2)
    ) AS TasaIncumplimiento
FROM ClientesSegmentados
GROUP BY SegmentoPago
ORDER BY TasaIncumplimiento DESC;