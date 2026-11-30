
USE BankingRiskAnalytics;
GO

WITH RiesgoPorCliente AS (
    SELECT
        ID,
        PAY_0,
        DEFAULT_PAYMENT_NEXT_MONTH,

        AVG(CAST(DEFAULT_PAYMENT_NEXT_MONTH AS FLOAT))
            OVER () * 100 AS TasaGeneral,

        AVG(CAST(DEFAULT_PAYMENT_NEXT_MONTH AS FLOAT))
            OVER (PARTITION BY PAY_0) * 100 AS TasaPorEstado

    FROM dbo.ClientesCredito
)

SELECT
    PAY_0,
    COUNT(*) AS TotalClientes,
    SUM(DEFAULT_PAYMENT_NEXT_MONTH) AS ClientesIncumplidos,

    CAST(MAX(TasaGeneral) AS DECIMAL(6,2))
        AS TasaGeneral,

    CAST(MAX(TasaPorEstado) AS DECIMAL(6,2))
        AS TasaPorEstado,

    CAST(
        MAX(TasaPorEstado) - MAX(TasaGeneral)
        AS DECIMAL(6,2)
    ) AS DiferenciaPuntosPorcentuales

FROM RiesgoPorCliente

GROUP BY PAY_0
ORDER BY PAY_0;
