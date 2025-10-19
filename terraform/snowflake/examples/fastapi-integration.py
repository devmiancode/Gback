"""
Ejemplo de integración de Snowflake con FastAPI
Este archivo muestra cómo conectar tu backend con Snowflake
"""

from typing import List, Dict, Any, Optional
import snowflake.connector
from snowflake.connector import DictCursor
from contextlib import contextmanager
from pydantic import BaseModel
import os


# ============================================================
# Configuración de Snowflake
# ============================================================

class SnowflakeConfig(BaseModel):
    """Configuración para conexión a Snowflake"""
    account: str
    user: str
    password: str
    warehouse: str
    database: str
    schema: str
    role: str = "GRUPOMEDIOS_ANALYTICS_ROLE"


# ============================================================
# Cliente de Snowflake
# ============================================================

class SnowflakeClient:
    """Cliente para operaciones con Snowflake"""

    def __init__(self, config: SnowflakeConfig):
        self.config = config

    @contextmanager
    def get_connection(self):
        """Context manager para conexión a Snowflake"""
        conn = snowflake.connector.connect(
            account=self.config.account,
            user=self.config.user,
            password=self.config.password,
            warehouse=self.config.warehouse,
            database=self.config.database,
            schema=self.config.schema,
            role=self.config.role
        )
        try:
            yield conn
        finally:
            conn.close()

    def execute_query(
        self,
        query: str,
        params: Optional[Dict[str, Any]] = None
    ) -> List[Dict[str, Any]]:
        """
        Ejecuta una query y retorna resultados como lista de diccionarios

        Args:
            query: SQL query a ejecutar
            params: Parámetros para la query (opcional)

        Returns:
            Lista de diccionarios con los resultados
        """
        with self.get_connection() as conn:
            cursor = conn.cursor(DictCursor)
            try:
                if params:
                    cursor.execute(query, params)
                else:
                    cursor.execute(query)

                results = cursor.fetchall()
                return results
            finally:
                cursor.close()

    def execute_insert(
        self,
        query: str,
        params: Optional[Dict[str, Any]] = None
    ) -> int:
        """
        Ejecuta un INSERT/UPDATE/DELETE

        Args:
            query: SQL query a ejecutar
            params: Parámetros para la query (opcional)

        Returns:
            Número de filas afectadas
        """
        with self.get_connection() as conn:
            cursor = conn.cursor()
            try:
                if params:
                    cursor.execute(query, params)
                else:
                    cursor.execute(query)

                conn.commit()
                return cursor.rowcount
            finally:
                cursor.close()

    def load_data_from_stage(
        self,
        table_name: str,
        stage_name: str,
        file_format: str = "CSV_FORMAT"
    ) -> Dict[str, Any]:
        """
        Carga datos desde un stage a una tabla

        Args:
            table_name: Nombre de la tabla destino
            stage_name: Nombre del stage
            file_format: Formato del archivo

        Returns:
            Estadísticas de la carga
        """
        query = f"""
        COPY INTO {table_name}
        FROM @{stage_name}
        FILE_FORMAT = (FORMAT_NAME = '{file_format}')
        ON_ERROR = 'CONTINUE'
        """

        with self.get_connection() as conn:
            cursor = conn.cursor(DictCursor)
            try:
                cursor.execute(query)
                results = cursor.fetchall()

                # Resumen de la carga
                total_rows = sum(r.get("rows_loaded", 0) for r in results)
                total_errors = sum(r.get("errors_seen", 0) for r in results)

                return {
                    "success": True,
                    "rows_loaded": total_rows,
                    "errors": total_errors,
                    "details": results
                }
            finally:
                cursor.close()


# ============================================================
# Ejemplo de uso en FastAPI
# ============================================================

# En tu app/core/config.py, añade:
"""
class Settings(BaseSettings):
    # ... tus otras configuraciones

    # Snowflake
    SNOWFLAKE_ACCOUNT: str
    SNOWFLAKE_USER: str
    SNOWFLAKE_PASSWORD: str
    SNOWFLAKE_WAREHOUSE: str = "GRUPOMEDIOS_PROD_WH"
    SNOWFLAKE_DATABASE: str = "GRUPOMEDIOS_PROD_DB"
    SNOWFLAKE_SCHEMA: str = "ANALYTICS"
    SNOWFLAKE_ROLE: str = "GRUPOMEDIOS_ANALYTICS_ROLE"

    class Config:
        env_file = ".env"
"""

# En tu .env, añade:
"""
SNOWFLAKE_ACCOUNT=ABC12345.us-east-1
SNOWFLAKE_USER=api_user
SNOWFLAKE_PASSWORD=your_password
SNOWFLAKE_WAREHOUSE=GRUPOMEDIOS_PROD_WH
SNOWFLAKE_DATABASE=GRUPOMEDIOS_PROD_DB
SNOWFLAKE_SCHEMA=ANALYTICS
SNOWFLAKE_ROLE=GRUPOMEDIOS_ANALYTICS_ROLE
"""

# ============================================================
# Crear un servicio para Snowflake
# ============================================================

# Archivo: app/services/snowflake_service.py
"""
from app.core.config import settings

class SnowflakeService:
    def __init__(self):
        self.config = SnowflakeConfig(
            account=settings.SNOWFLAKE_ACCOUNT,
            user=settings.SNOWFLAKE_USER,
            password=settings.SNOWFLAKE_PASSWORD,
            warehouse=settings.SNOWFLAKE_WAREHOUSE,
            database=settings.SNOWFLAKE_DATABASE,
            schema=settings.SNOWFLAKE_SCHEMA,
            role=settings.SNOWFLAKE_ROLE
        )
        self.client = SnowflakeClient(self.config)

    def get_analytics_data(self, limit: int = 100) -> List[Dict[str, Any]]:
        query = f\"\"\"
        SELECT *
        FROM ANALYTICS.YOUR_VIEW
        LIMIT {limit}
        \"\"\"
        return self.client.execute_query(query)

    def get_metrics_by_date(self, start_date: str, end_date: str):
        query = \"\"\"
        SELECT
            DATE_TRUNC('day', date_column) as date,
            COUNT(*) as total_count,
            SUM(amount) as total_amount
        FROM ANALYTICS.METRICS
        WHERE date_column BETWEEN %(start_date)s AND %(end_date)s
        GROUP BY date
        ORDER BY date
        \"\"\"
        return self.client.execute_query(
            query,
            {"start_date": start_date, "end_date": end_date}
        )

    def log_api_request(self, endpoint: str, user_id: int, response_time: float):
        query = \"\"\"
        INSERT INTO LOGS.API_REQUESTS (endpoint, user_id, response_time, timestamp)
        VALUES (%(endpoint)s, %(user_id)s, %(response_time)s, CURRENT_TIMESTAMP())
        \"\"\"
        return self.client.execute_insert(
            query,
            {
                "endpoint": endpoint,
                "user_id": user_id,
                "response_time": response_time
            }
        )
"""

# ============================================================
# Ejemplo de endpoint en FastAPI
# ============================================================

# Archivo: app/api/v1/endpoints/analytics.py
"""
from fastapi import APIRouter, Depends, Query
from typing import List
from datetime import date
from app.services.snowflake_service import SnowflakeService
from app.schemas.analytics import AnalyticsResponse, MetricsResponse

router = APIRouter()


def get_snowflake_service() -> SnowflakeService:
    return SnowflakeService()


@router.get("/analytics/data", response_model=List[AnalyticsResponse])
async def get_analytics_data(
    limit: int = Query(100, ge=1, le=1000),
    service: SnowflakeService = Depends(get_snowflake_service)
):
    \"\"\"
    Obtener datos analíticos desde Snowflake
    \"\"\"
    data = service.get_analytics_data(limit=limit)
    return data


@router.get("/analytics/metrics", response_model=List[MetricsResponse])
async def get_metrics(
    start_date: date = Query(...),
    end_date: date = Query(...),
    service: SnowflakeService = Depends(get_snowflake_service)
):
    \"\"\"
    Obtener métricas por rango de fechas
    \"\"\"
    data = service.get_metrics_by_date(
        start_date=start_date.isoformat(),
        end_date=end_date.isoformat()
    )
    return data


@router.post("/analytics/refresh")
async def refresh_analytics(
    service: SnowflakeService = Depends(get_snowflake_service)
):
    \"\"\"
    Trigger manual para refrescar datos analíticos
    \"\"\"
    # Ejecutar una task o procedimiento almacenado
    query = "CALL REFRESH_ANALYTICS_PROCEDURE()"
    service.client.execute_query(query)
    return {"status": "success", "message": "Analytics refresh triggered"}
"""

# ============================================================
# Instalación de dependencias
# ============================================================

# Añade a requirements.txt:
"""
snowflake-connector-python==3.6.0
"""

# ============================================================
# Ejemplo de Task ETL que escribe a Snowflake
# ============================================================

# Archivo: app/tasks/etl_tasks.py
"""
from app.services.snowflake_service import SnowflakeService
import pandas as pd

def extract_and_load_to_snowflake():
    \"\"\"
    Task ejemplo que extrae datos de PostgreSQL y los carga a Snowflake
    \"\"\"
    service = SnowflakeService()

    # 1. Extraer datos de tu PostgreSQL
    # (usando tu repositorio actual)
    from app.db.session import SessionLocal
    db = SessionLocal()
    data = db.execute("SELECT * FROM your_table").fetchall()
    db.close()

    # 2. Convertir a DataFrame
    df = pd.DataFrame(data)

    # 3. Cargar a Snowflake
    # Opción A: Usando pandas write_to_snowflake
    from snowflake.connector.pandas_tools import write_pandas

    with service.client.get_connection() as conn:
        write_pandas(
            conn=conn,
            df=df,
            table_name="RAW_DATA_FROM_POSTGRES",
            schema="RAW"
        )

    # Opción B: Insertar fila por fila (menos eficiente)
    for _, row in df.iterrows():
        query = \"\"\"
        INSERT INTO RAW.YOUR_TABLE (col1, col2, col3)
        VALUES (%(col1)s, %(col2)s, %(col3)s)
        \"\"\"
        service.client.execute_insert(query, row.to_dict())

    print(f"Loaded {len(df)} rows to Snowflake")
"""

# ============================================================
# Mejores Prácticas
# ============================================================

"""
1. Usar connection pooling para múltiples requests
2. Implementar retry logic para queries fallidas
3. Usar query caching cuando sea apropiado
4. Monitorear costos de warehouse
5. Implementar logging de queries para debugging
6. Usar parámetros en queries para prevenir SQL injection
7. Cerrar conexiones en finally blocks
8. Usar roles con permisos mínimos necesarios
"""
