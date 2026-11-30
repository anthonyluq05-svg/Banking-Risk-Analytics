
USE BankingRiskAnalytics;
GO

SELECT
    ID,
    PAY_0,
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
ORDER BY ID;
