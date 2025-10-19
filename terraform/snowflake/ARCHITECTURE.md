# Arquitectura de Snowflake - GrupoMedios

## Visión General

Esta configuración implementa una arquitectura moderna de Data Warehouse y ETL en Snowflake utilizando Terraform como Infraestructura como Código (IaC).

## Diagrama de Arquitectura

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           FUENTES DE DATOS                              │
├─────────────────────────────────────────────────────────────────────────┤
│  PostgreSQL  │  APIs Externas  │  Archivos CSV/JSON  │  Aplicaciones   │
└──────┬────────────────┬──────────────────┬──────────────────┬───────────┘
       │                │                  │                  │
       └────────────────┴──────────────────┴──────────────────┘
                                  │
                                  ▼
                    ┌─────────────────────────────┐
                    │       AWS S3 BUCKET         │
                    │   (Almacenamiento Temporal) │
                    └─────────────┬───────────────┘
                                  │
                        Storage Integration
                                  │
                                  ▼
       ┌──────────────────────────────────────────────────────────┐
       │                    SNOWFLAKE                             │
       │                                                          │
       │  ┌────────────────────────────────────────────────────┐ │
       │  │              WAREHOUSE (Compute)                   │ │
       │  │  • GRUPOMEDIOS_WH (Principal)                      │ │
       │  │  • Auto-suspend/resume para optimizar costos       │ │
       │  └────────────────────────────────────────────────────┘ │
       │                                                          │
       │  ┌────────────────────────────────────────────────────┐ │
       │  │              DATABASE: GRUPOMEDIOS_DB              │ │
       │  │                                                    │ │
       │  │  ┌──────────────────────────────────────────────┐ │ │
       │  │  │  SCHEMA: RAW                                 │ │ │
       │  │  │  • Datos sin procesar                        │ │ │
       │  │  │  • File Formats (CSV, JSON, Parquet)         │ │ │
       │  │  │  • Stages (conexión a S3)                    │ │ │
       │  │  │  • Snowpipes (auto-ingesta)                  │ │ │
       │  │  └──────────────────────────────────────────────┘ │ │
       │  │                       │                            │ │
       │  │                       │ Task 1                     │ │
       │  │                       ▼                            │ │
       │  │  ┌──────────────────────────────────────────────┐ │ │
       │  │  │  SCHEMA: STAGING                             │ │ │
       │  │  │  • Datos limpios y validados                 │ │ │
       │  │  │  • Transformaciones intermedias              │ │ │
       │  │  │  • Streams (CDC)                             │ │ │
       │  │  └──────────────────────────────────────────────┘ │ │
       │  │                       │                            │ │
       │  │                       │ Task 2                     │ │
       │  │                       ▼                            │ │
       │  │  ┌──────────────────────────────────────────────┐ │ │
       │  │  │  SCHEMA: ANALYTICS                           │ │ │
       │  │  │  • Modelos analíticos                        │ │ │
       │  │  │  • Vistas agregadas                          │ │ │
       │  │  │  • Datos listos para BI                      │ │ │
       │  │  └──────────────────────────────────────────────┘ │ │
       │  │                                                    │ │
       │  │  ┌──────────────────────────────────────────────┐ │ │
       │  │  │  SCHEMA: LOGS                                │ │ │
       │  │  │  • Auditoría de ETL                          │ │ │
       │  │  │  • Data quality checks                       │ │ │
       │  │  └──────────────────────────────────────────────┘ │ │
       │  └────────────────────────────────────────────────────┘ │
       │                                                          │
       │  ┌────────────────────────────────────────────────────┐ │
       │  │              SECURITY (Roles)                      │ │
       │  │  • ETL_ROLE: Carga y transformación               │ │
       │  │  • ANALYTICS_ROLE: Análisis de datos              │ │
       │  │  • READ_ONLY_ROLE: Solo lectura                   │ │
       │  └────────────────────────────────────────────────────┘ │
       └──────────────────────┬───────────────────────────────────┘
                              │
              ┌───────────────┴───────────────┐
              │                               │
              ▼                               ▼
    ┌─────────────────┐            ┌──────────────────┐
    │  BI TOOLS       │            │  APLICACIONES    │
    │  • Tableau      │            │  • FastAPI       │
    │  • Power BI     │            │  • Scripts       │
    │  • Looker       │            │  • Notebooks     │
    └─────────────────┘            └──────────────────┘
```

## Componentes Principales

### 1. **Warehouses (Cómputo)**

Los warehouses son clusters de cómputo que ejecutan queries y operaciones ETL.

**Características:**
- **Auto-suspend**: Se suspenden automáticamente cuando no están en uso (ahorro de costos)
- **Auto-resume**: Se activan automáticamente cuando llega una query
- **Escalamiento**: Pueden aumentar/disminuir tamaño según carga
- **Separación**: Puedes tener warehouses diferentes para ETL y Analytics

**Configurado:**
```
GRUPOMEDIOS_WH
├── Size: SMALL (dev) / MEDIUM (prod)
├── Auto-suspend: 300 segundos
└── Auto-resume: Habilitado
```

### 2. **Database y Schemas**

Organización lógica de datos en capas (medallion architecture simplificada):

#### **RAW** (Bronze Layer)
- Datos sin procesar, tal como llegan
- Sin transformaciones
- Mantiene datos históricos originales
- **Casos de uso**: Auditoría, reprocesamiento

#### **STAGING** (Silver Layer)
- Datos limpios y validados
- Transformaciones básicas aplicadas
- Normalización de formatos
- **Casos de uso**: Preparación para analytics

#### **ANALYTICS** (Gold Layer)
- Modelos de negocio
- Agregaciones y métricas
- Datos optimizados para consultas
- **Casos de uso**: BI, dashboards, reportes

#### **LOGS**
- Auditoría de procesos ETL
- Validaciones de calidad de datos
- Monitoreo de operaciones

### 3. **ETL Components**

#### **File Formats**
Define cómo interpretar archivos:
```sql
CSV_FORMAT: Archivos CSV con encabezado
JSON_FORMAT: Archivos JSON
PARQUET_FORMAT: Archivos Parquet optimizados
```

#### **Stages**
Puntos de conexión a almacenamiento externo (S3):
```sql
@RAW.raw_csv_stage → s3://bucket/raw/csv/
@RAW.json_stage → s3://bucket/raw/json/
```

#### **Snowpipes**
Ingesta automática cuando llegan archivos nuevos:
```sql
Archivo cargado a S3
    ↓
SNS notifica a Snowflake
    ↓
Snowpipe carga automáticamente
    ↓
Datos aparecen en tabla RAW
```

#### **Tasks**
Trabajos programados para transformaciones:
```sql
Task 1: RAW → STAGING (cada hora)
Task 2: STAGING → ANALYTICS (cada 6 horas)
Task 3: Validaciones de calidad (diario)
```

#### **Streams**
Change Data Capture para procesar solo cambios:
```sql
Stream detecta nuevas filas en RAW
    ↓
Task procesa solo esas filas
    ↓
Actualiza STAGING incrementalmente
```

### 4. **Security (RBAC)**

Roles basados en principio de menor privilegio:

#### **ETL_ROLE**
```
Permisos:
✓ ALL en schemas RAW, STAGING
✓ OPERATE en Pipes, Tasks, Streams
✓ READ/WRITE en Stages
✓ USAGE en Warehouse
```

#### **ANALYTICS_ROLE**
```
Permisos:
✓ SELECT en schema ANALYTICS
✓ USAGE en Warehouse
✗ No puede modificar datos
```

#### **READ_ONLY_ROLE**
```
Permisos:
✓ SELECT en schema ANALYTICS
✓ USAGE en Warehouse
✗ No puede crear objetos
✗ No puede modificar datos
```

## Flujos de Datos

### Flujo 1: Carga Batch desde S3

```
1. Datos cargados a S3
   ↓
2. Snowpipe detecta nuevos archivos (SNS)
   ↓
3. COPY INTO carga datos a RAW
   ↓
4. Task programada transforma RAW → STAGING
   ↓
5. Task crea agregaciones en ANALYTICS
   ↓
6. BI tools consumen desde ANALYTICS
```

### Flujo 2: Ingesta desde FastAPI

```
1. FastAPI recibe datos
   ↓
2. Valida y procesa
   ↓
3. Inserta a PostgreSQL (transaccional)
   ↓
4. Task nocturna sincroniza PostgreSQL → Snowflake RAW
   ↓
5. Transformaciones ETL automáticas
   ↓
6. Datos disponibles en ANALYTICS al día siguiente
```

### Flujo 3: Streaming (Futuro)

```
1. Eventos en tiempo real → Kafka/Kinesis
   ↓
2. Connector carga a Snowflake RAW
   ↓
3. Stream detecta cambios
   ↓
4. Task ejecuta cuando hay datos nuevos
   ↓
5. ANALYTICS actualizado en minutos
```

## Terraform Modules

### Módulo: **warehouse**
- Crea compute warehouses
- Configura auto-suspend/resume
- Define tamaños por ambiente

### Módulo: **database**
- Crea database y schemas
- Define tablas de sistema (logs, auditoría)
- Configura retención de datos

### Módulo: **etl**
- Storage integration con S3
- File formats
- Stages
- Pipes
- Tasks
- Streams

### Módulo: **security**
- Roles personalizados
- Grants granulares
- Permisos por schema
- Permisos por warehouse

## Ambientes

### Development
```yaml
Warehouse: X-SMALL (ahorro de costos)
Auto-suspend: 60 segundos
Database: GRUPOMEDIOS_DEV_DB
Propósito: Pruebas, desarrollo de ETL
```

### Production
```yaml
Warehouse: MEDIUM
Auto-suspend: 300 segundos
Database: GRUPOMEDIOS_PROD_DB
Propósito: Datos de producción, BI, analytics
```

## Costos y Optimización

### Factores de Costo

1. **Compute (Warehouses)**
   - Se cobra por segundo de uso
   - Auto-suspend minimiza costos
   - Tamaño afecta costo por segundo

2. **Storage**
   - Se cobra por TB/mes
   - Compresión automática reduce costos
   - Time Travel consume storage

3. **Data Transfer**
   - Egress de datos (hacia fuera) tiene costo
   - Dentro de región: sin costo

### Optimizaciones Implementadas

✓ Auto-suspend agresivo en dev (60s)
✓ Warehouses dimensionados por ambiente
✓ Uso de file formats comprimidos
✓ Clustering keys en tablas grandes (futuro)
✓ Materialized views para queries frecuentes (futuro)

## Próximos Pasos

### Fase 1: Implementación Base ✅
- [x] Warehouses
- [x] Database y schemas
- [x] Roles y permisos
- [x] File formats

### Fase 2: ETL Básico (Próximo)
- [ ] Configurar S3 buckets
- [ ] Crear stages funcionales
- [ ] Implementar primer Snowpipe
- [ ] Crear tasks de transformación

### Fase 3: Integraciones
- [ ] Conectar FastAPI con Snowflake
- [ ] Sincronización PostgreSQL → Snowflake
- [ ] Conectar BI tools (Tableau/Power BI)
- [ ] APIs de lectura desde ANALYTICS

### Fase 4: Avanzado
- [ ] Implementar data quality checks
- [ ] Crear data catalog
- [ ] Monitoring y alertas
- [ ] Optimización de queries

## Recursos

- [Documentación Completa](README.md)
- [Guía Rápida](QUICKSTART.md)
- [Ejemplo de Integración FastAPI](examples/fastapi-integration.py)
- [Snowflake Docs](https://docs.snowflake.com/)
- [Terraform Provider](https://registry.terraform.io/providers/Snowflake-Labs/snowflake/latest/docs)

---

**Arquitectura diseñada para**: Escalabilidad, Separación de responsabilidades, Costos optimizados, Mantenibilidad
