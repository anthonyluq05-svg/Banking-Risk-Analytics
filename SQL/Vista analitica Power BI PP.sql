
USE BankingRiskAnalytics;
GO


CREATE OR ALTER VIEW dbo.vw_ClientesRiesgo AS

WITH DatosPreparados AS (
    SELECT
        ID,
        LIMIT_BAL,
        AGE,
        SEX,
        EDUCATION,
        MARRIAGE,
        PAY_0,
        BILL_AMT1,
        PAY_AMT1,
        DEFAULT_PAYMENT_NEXT_MONTH,

        -- Nivel educativo
        CASE EDUCATION
            WHEN 1 THEN 'Posgrado'
            WHEN 2 THEN 'Universidad'
            WHEN 3 THEN 'Secundaria'
            WHEN 4 THEN 'Otros'
            ELSE 'Código no documentado'
        END AS EDUCATION_DESC,

        -- Estado civil
        CASE MARRIAGE
            WHEN 1 THEN 'Casado'
            WHEN 2 THEN 'Soltero'
            WHEN 3 THEN 'Otros'
            ELSE 'Código no documentado'
        END AS MARRIAGE_DESC,

        -- Segmentacion del historial de pagos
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
        END AS SEGMENTO_PAGO,

        -- Ratio de facturacion respecto al limite
        BILL_AMT1 * 100.0 /
        NULLIF(LIMIT_BAL, 0) AS RATIO_FACTURACION

    FROM dbo.ClientesCredito
)

SELECT
    *,

    -- Segmentacion del ratio financiero
    CASE
        WHEN RATIO_FACTURACION < 0
            THEN 'Negativo'
        WHEN RATIO_FACTURACION < 30
            THEN 'Bajo'
        WHEN RATIO_FACTURACION < 60
            THEN 'Medio'
        WHEN RATIO_FACTURACION <= 100
            THEN 'Alto'
        WHEN RATIO_FACTURACION > 100
            THEN 'Superior al límite'
        ELSE 'Sin clasificar'
    END AS SEGMENTO_RATIO

FROM DatosPreparados;
GO


SELECT TOP 10 *
FROM dbo.vw_ClientesRiesgo
ORDER BY ID;
GO


SELECT
    COUNT(*) AS TotalClientes,
    SUM(DEFAULT_PAYMENT_NEXT_MONTH) AS TotalIncumplidos,

    CAST(
        AVG(
            CAST(DEFAULT_PAYMENT_NEXT_MONTH AS FLOAT)
        ) * 100
        AS DECIMAL(5,2)
    ) AS TasaIncumplimiento

FROM dbo.vw_ClientesRiesgo;
GO


SELECT
    SEGMENTO_RATIO,
    COUNT(*) AS TotalClientes,
    SUM(DEFAULT_PAYMENT_NEXT_MONTH) AS ClientesIncumplidos,

    CAST(
        AVG(
            CAST(DEFAULT_PAYMENT_NEXT_MONTH AS FLOAT)
        ) * 100
        AS DECIMAL(5,2)
    ) AS TasaIncumplimiento

FROM dbo.vw_ClientesRiesgo

GROUP BY SEGMENTO_RATIO
ORDER BY TasaIncumplimiento DESC;
GO
