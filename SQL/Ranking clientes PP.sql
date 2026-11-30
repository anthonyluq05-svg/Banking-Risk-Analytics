
USE BankingRiskAnalytics;
GO

SELECT TOP 20
    ID,
    LIMIT_BAL,
    AGE,
    PAY_0,
    ROW_NUMBER() OVER (
        ORDER BY LIMIT_BAL DESC, ID ASC
    ) AS PosicionCliente
FROM dbo.ClientesCredito
ORDER BY PosicionCliente;


SELECT TOP 20
    ID,
    LIMIT_BAL,

    ROW_NUMBER() OVER (
        ORDER BY LIMIT_BAL DESC, ID ASC
    ) AS NumeroFila,

    RANK() OVER (
        ORDER BY LIMIT_BAL DESC
    ) AS RankingCredito

FROM dbo.ClientesCredito
ORDER BY LIMIT_BAL DESC, ID ASC;


SELECT TOP 20
    ID,
    PAY_0,
    LIMIT_BAL,

    CAST(
        AVG(CAST(LIMIT_BAL AS FLOAT)) OVER (
            PARTITION BY PAY_0
        )
        AS DECIMAL(18,2)
    ) AS PromedioLimitePorEstado

FROM dbo.ClientesCredito
ORDER BY PAY_0, ID;
