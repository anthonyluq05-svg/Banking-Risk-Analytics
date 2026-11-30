
# Banking Risk Analytics
## Análisis de Riesgo Crediticio e Incumplimiento de Pagos

Proyecto de análisis de datos orientado a identificar patrones
de incumplimiento crediticio mediante Python, SQL Server y Power BI.

## 1. Objetivo

Analizar el comportamiento de pago de 30,000 clientes,
identificar segmentos de mayor riesgo y desarrollar indicadores
que faciliten la interpretación del incumplimiento crediticio.

## 2. Tecnologías

- Python: Pandas y NumPy
- SQL Server: T-SQL
- Power BI: DAX y visualización de datos
- SQLAlchemy y PyODBC: conexión y carga de datos
- Git y GitHub: control de versiones

## 3. Fuente de datos

Dataset: Default of Credit Card Clients

Fuente: UCI Machine Learning Repository

https://archive.ics.uci.edu/dataset/350/default+of+credit+card+clients

El conjunto contiene 30,000 registros de clientes de tarjetas
de crédito de Taiwán correspondientes al año 2005.

La variable objetivo representa el incumplimiento
del pago en el mes siguiente.

## 4. Arquitectura del proyecto

Excel
  |
  v
Python (Extracción y validación)
  |
  v
Pandas (Transformación y segmentación)
  |
  v
SQL Server (Almacenamiento y vistas analíticas)
  |
  v
Power BI (Dashboard ejecutivo)

## 5. Indicadores principales

| Indicador | Resultado |
|---|---:|
| Total de clientes | 30,000 |
| Clientes con incumplimiento | 6,636 |
| Tasa de incumplimiento | 22.12% |

## 6. Análisis realizados

- Segmentación por historial de pagos.
- Análisis del límite de crédito.
- Evaluación del ratio de facturación.
- Análisis por educación y estado civil.
- Distribución demográfica por edad.
- Comparación de tasas de incumplimiento.

## 7. Dashboard Power BI

El reporte contiene tres páginas:

1. Resumen Ejecutivo
2. Análisis Financiero
3. Perfil de Clientes


### Resumen Ejecutivo

![Resumen Ejecutivo](docs/images/01_resumen_ejecutivo.png)

### Análisis Financiero

![Análisis Financiero](docs/images/02_analisis_financiero.png)

### Perfil de Clientes

![Perfil de Clientes](docs/images/03_perfil_clientes.png)


## 8. Automatización ETL

El script `src/etl_banking.py` permite:

- Extraer registros desde Excel.
- Validar la calidad de los datos.
- Generar variables analíticas.
- Conectarse a SQL Server.
- Insertar nuevos registros sin duplicar identificadores.
- Registrar ejecuciones y errores mediante logging.

La carga incremental actual identifica nuevos clientes por ID.
No actualiza automáticamente los registros existentes.

## 9. Instalación y ejecución

Instalar dependencias:

```bash
py -m pip install -r requirements.txt
```

Configurar una instancia local de SQL Server y crear
la base de datos BankingRiskAnalytics con su tabla
dbo.ClientesCredito.

Ejecutar el ETL:

```bash
py src/etl_banking.py
```

La configuración de conexión debe ajustarse al entorno local.

## 10. Resultados principales

El historial de pagos presenta una relación importante
con la tasa de incumplimiento del mes siguiente.

- Sin retraso positivo registrado: 13.83%
- Retraso de 1 mes: 33.95%
- Retraso de 2 meses: 69.14%
- Retraso de 3 meses o más: 71.92%

Los resultados son descriptivos y no constituyen
un modelo predictivo ni una evaluación causal.

## 11. Limitaciones

- Se utiliza un conjunto de datos histórico de 2005.
- Las conclusiones corresponden a la población estudiada.
- La carga incremental no implementa actualización de registros.
- El ETL requiere SQL Server y su controlador ODBC.
- El dataset utilizado es fijo y tiene 30,000 registros.

## 12. Autor

Anthony José Luque Layme

Estudiante de Ingeniería Industrial
Universidad Nacional Mayor de San Marcos
```

### Preparación del dataset

1. Descargar el dataset "Default of Credit Card Clients"
   desde UCI Machine Learning Repository.
2. Crear una carpeta llamada `data` en la raíz del proyecto.
3. Guardar el archivo Excel como `DATA PROYECTO.xlsx`.
4. Verificar que la hoja utilizada se llame `Data`.
5. Ejecutar `py src/etl_banking.py`.

Fuente:
https://archive.ics.uci.edu/dataset/350/default+of+credit+card+clients
