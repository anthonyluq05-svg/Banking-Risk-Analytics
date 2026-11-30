
USE BankingRiskAnalytics;
GO

SELECT TOP 20
    ID,
    PAY_0,
    DEFAULT_PAYMENT_NEXT_MONTH AS Incumplimiento,

    -- Tasa general de incumplimiento
    CAST(
        AVG(CAST(DEFAULT_PAYMENT_NEXT_MONTH AS FLOAT))
        OVER () * 100
        AS DECIMAL(5,2)
    ) AS TasaGeneral,

    -- Tasa de incumplimiento según PAY_0
    CAST(
        AVG(CAST(DEFAULT_PAYMENT_NEXT_MONTH AS FLOAT))
        OVER (PARTITION BY PAY_0) * 100
        AS DECIMAL(5,2)
    ) AS TasaPorEstado

FROM dbo.ClientesCredito
ORDER BY PAY_0, ID;
