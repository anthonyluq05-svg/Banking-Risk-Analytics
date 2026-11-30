from pathlib import Path

import pandas as pd
import numpy as np
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL
import logging

BASE_DIR = Path(__file__).resolve().parent.parent

RUTA_EXCEL = BASE_DIR / "data" / "DATA PROYECTO.xlsx"

RUTA_LOGS = BASE_DIR / "logs"
RUTA_LOGS.mkdir(parents=True, exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
    handlers=[
        logging.FileHandler(RUTA_LOGS / "etl_banking.log", encoding="utf-8"),
        logging.StreamHandler(),
    ],
)

logger = logging.getLogger(__name__)


def extraer_datos():
    print("\nIniciando extracción de datos...")

    df = pd.read_excel(RUTA_EXCEL, sheet_name="Data", header=1)

    print("Registros extraídos:", len(df))
    print("Columnas encontradas:", len(df.columns))

    return df


def validar_datos(df):
    print("\nValidando datos originales...")

    if df.empty:
        raise ValueError("El archivo no contiene registros")

    if len(df.columns) != 25:
        raise ValueError("Se esperaban 25 columnas originales")

    if df["ID"].isnull().any():
        raise ValueError("Existen ID vacíos")

    if not df["ID"].is_unique:
        raise ValueError("Existen identificadores duplicados")

    if not df["default payment next month"].isin([0, 1]).all():
        raise ValueError("Valores inválidos en la variable objetivo")

    if df.isnull().sum().sum() > 0:
        raise ValueError("Existen valores nulos en los datos")

    if (df["LIMIT_BAL"] <= 0).any():
        raise ValueError("Existen límites de crédito inválidos")

    print("Validación inicial completada")


def transformar_datos(df):
    print("\nIniciando transformación de datos...")

    df_clean = df.copy()

    mapa_educacion = {1: "Posgrado", 2: "Universidad", 3: "Secundaria", 4: "Otros"}

    df_clean["EDUCATION_DESC"] = (
        df_clean["EDUCATION"].map(mapa_educacion).fillna("Código no documentado")
    )

    mapa_estado_civil = {1: "Casado", 2: "Soltero", 3: "Otros"}

    df_clean["MARRIAGE_DESC"] = (
        df_clean["MARRIAGE"].map(mapa_estado_civil).fillna("Código no documentado")
    )

    condiciones_pago = [
        df_clean["PAY_0"] <= 0,
        df_clean["PAY_0"] == 1,
        df_clean["PAY_0"] == 2,
        df_clean["PAY_0"] >= 3,
    ]

    categorias_pago = [
        "Sin retraso positivo registrado",
        "Retraso de 1 mes",
        "Retraso de 2 meses",
        "Retraso de 3 meses o más",
    ]

    df_clean["SEGMENTO_PAGO"] = np.select(
        condiciones_pago, categorias_pago, default="Sin clasificar"
    )

    df_clean["RATIO_FACTURACION"] = df_clean["BILL_AMT1"] / df_clean["LIMIT_BAL"] * 100

    ratio = df_clean["RATIO_FACTURACION"]

    condiciones_ratio = [
        ratio < 0,
        (ratio >= 0) & (ratio < 30),
        (ratio >= 30) & (ratio < 60),
        (ratio >= 60) & (ratio <= 100),
        ratio > 100,
    ]

    categorias_ratio = ["Negativo", "Bajo", "Medio", "Alto", "Superior al límite"]

    df_clean["SEGMENTO_RATIO"] = np.select(
        condiciones_ratio, categorias_ratio, default="Sin clasificar"
    )

    print("Transformación completada")
    print("Columnas generadas:", len(df_clean.columns))

    return df_clean


def validar_transformacion(df_clean):
    print("\nValidando transformación...")

    if len(df_clean.columns) != 30:
        raise ValueError("Se esperaban 30 columnas")

    if df_clean.isnull().sum().sum() > 0:
        raise ValueError("Existen valores nulos")

    if not np.isfinite(df_clean["RATIO_FACTURACION"]).all():
        raise ValueError("El ratio contiene valores no finitos")

    if (df_clean["SEGMENTO_PAGO"] == "Sin clasificar").any() or (
        df_clean["SEGMENTO_RATIO"] == "Sin clasificar"
    ).any():
        raise ValueError("Existen registros sin segmentar")

    total_clientes = len(df_clean)

    total_incumplidos = int(df_clean["default payment next month"].sum())

    tasa_incumplimiento = total_incumplidos / total_clientes * 100

    print("Validación final completada")

    print("\n========== INDICADORES ==========")
    print(f"Total clientes: {total_clientes:,}")
    print(f"Clientes incumplidos: {total_incumplidos:,}")
    print(f"Tasa de incumplimiento: {tasa_incumplimiento:.2f}%")
    print(f"Total columnas: {len(df_clean.columns)}")
    print("=================================")


def conectar_sql_server():
    print("\nConectando a SQL Server...")

    conexion_url = URL.create(
        "mssql+pyodbc",
        host="localhost",
        database="BankingRiskAnalytics",
        query={"driver": "ODBC Driver 17 for SQL Server", "Trusted_Connection": "yes"},
    )

    engine = create_engine(conexion_url)

    with engine.connect() as conexion:
        resultado = conexion.execute(text("SELECT 1")).scalar()

    if resultado != 1:
        raise ConnectionError("No se pudo verificar la conexión")

    print("Conexión exitosa con BankingRiskAnalytics")

    return engine


def verificar_sql_server(engine):
    print("\nVerificando registros en SQL Server...")

    consulta = text("""
        SELECT
            COUNT(*) AS TotalClientes,
            SUM(DEFAULT_PAYMENT_NEXT_MONTH) AS Incumplidos
        FROM dbo.ClientesCredito
    """)

    with engine.connect() as conexion:
        resultado = conexion.execute(consulta).mappings().one()

    print("Clientes en SQL Server:", resultado["TotalClientes"])
    print("Incumplimientos:", resultado["Incumplidos"])


def cargar_datos(df, engine):
    print("\nIniciando carga de datos...")

    # Preparar las 25 columnas originales
    df_sql = df.copy()

    df_sql = df_sql.rename(
        columns={"default payment next month": "DEFAULT_PAYMENT_NEXT_MONTH"}
    )

    # Una transacción para comparar e insertar
    with engine.begin() as conexion:
        consulta = text("""
            SELECT ID, DEFAULT_PAYMENT_NEXT_MONTH
            FROM dbo.ClientesCredito
        """)

        existentes = pd.read_sql(consulta, conexion)

        # Verificar que ningún ID existente tenga
        # una clasificación de incumplimiento distinta
        comparacion = df_sql[["ID", "DEFAULT_PAYMENT_NEXT_MONTH"]].merge(
            existentes, on="ID", how="inner", suffixes=("_EXCEL", "_SQL")
        )

        diferencias = comparacion[
            comparacion["DEFAULT_PAYMENT_NEXT_MONTH_EXCEL"]
            != comparacion["DEFAULT_PAYMENT_NEXT_MONTH_SQL"]
        ]

        if not diferencias.empty:
            raise ValueError(
                "Existen clientes con distintos valores "
                "de incumplimiento entre Excel y SQL Server"
            )

        # Identificar solamente los clientes nuevos
        ids_existentes = set(existentes["ID"])

        df_nuevos = df_sql[~df_sql["ID"].isin(ids_existentes)].copy()

        cantidad_nuevos = len(df_nuevos)

        if cantidad_nuevos == 0:
            print("No existen clientes nuevos.")
            print("No se realizaron inserciones.")
        else:
            df_nuevos.to_sql(
                name="ClientesCredito",
                con=conexion,
                schema="dbo",
                if_exists="append",
                index=False,
                chunksize=1000,
            )

            print(f"Clientes insertados: {cantidad_nuevos}")

    print("Carga finalizada correctamente")


def main():
    logger.info("Iniciando proceso ETL")

    try:
        # Extracción
        df = extraer_datos()
        logger.info("Extracción: %s registros", len(df))

        # Validación
        validar_datos(df)
        logger.info("Validación inicial correcta")

        # Transformación
        df_clean = transformar_datos(df)
        validar_transformacion(df_clean)

        logger.info("Transformación completada: %s columnas", len(df_clean.columns))

        # Conexión y carga
        engine = conectar_sql_server()

        try:
            logger.info("Conexión SQL Server correcta")

            verificar_sql_server(engine)

            cargar_datos(df, engine)

            verificar_sql_server(engine)

            logger.info("Carga SQL Server completada")

        finally:
            engine.dispose()

        logger.info("ETL finalizado correctamente")

    except Exception:
        logger.exception("Error durante la ejecución del ETL")
        raise


if __name__ == "__main__":
    main()
