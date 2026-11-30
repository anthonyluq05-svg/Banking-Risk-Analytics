
-- ==========================================
-- BANKING RISK ANALYTICS
-- CREACIÓN DE BASE DE DATOS Y TABLA
-- ==========================================

-- 1. Crear la base de datos si no existe

IF DB_ID('BankingRiskAnalytics') IS NULL
BEGIN
    CREATE DATABASE BankingRiskAnalytics;
END;
GO

-- 2. Seleccionar la base de datos

USE BankingRiskAnalytics;
GO

-- 3. Crear la tabla solo si no existe

IF OBJECT_ID('dbo.ClientesCredito', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ClientesCredito (

        ID INT NOT NULL PRIMARY KEY,

        LIMIT_BAL BIGINT,
        SEX INT,
        EDUCATION INT,
        MARRIAGE INT,
        AGE INT,

        PAY_0 INT,
        PAY_2 INT,
        PAY_3 INT,
        PAY_4 INT,
        PAY_5 INT,
        PAY_6 INT,

        BILL_AMT1 BIGINT,
        BILL_AMT2 BIGINT,
        BILL_AMT3 BIGINT,
        BILL_AMT4 BIGINT,
        BILL_AMT5 BIGINT,
        BILL_AMT6 BIGINT,

        PAY_AMT1 BIGINT,
        PAY_AMT2 BIGINT,
        PAY_AMT3 BIGINT,
        PAY_AMT4 BIGINT,
        PAY_AMT5 BIGINT,
        PAY_AMT6 BIGINT,

        DEFAULT_PAYMENT_NEXT_MONTH INT
    );

    PRINT 'Tabla ClientesCredito creada correctamente';
END
ELSE
BEGIN
    PRINT 'La tabla ClientesCredito ya existe';
END;
GO

-- 4. Comprobar la estructura

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'ClientesCredito'
ORDER BY ORDINAL_POSITION;
GO
