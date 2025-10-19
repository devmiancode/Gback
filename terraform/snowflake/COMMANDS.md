# Comandos Útiles - Snowflake Terraform

Referencia rápida de comandos para gestionar tu infraestructura de Snowflake.

## Comandos Terraform

### Inicialización y Validación

```bash
# Inicializar Terraform (primera vez o después de cambiar providers)
terraform init

# Actualizar providers a última versión
terraform init -upgrade

# Validar configuración de archivos .tf
terraform validate

# Formatear archivos .tf
terraform fmt -recursive

# Verificar qué archivos necesitan formateo
terraform fmt -check -recursive
```

### Planificación y Aplicación

```bash
# Ver plan para desarrollo
terraform plan -var-file=environments/dev/terraform.tfvars

# Ver plan para producción
terraform plan -var-file=environments/prod/terraform.tfvars

# Guardar plan en archivo
terraform plan -var-file=environments/dev/terraform.tfvars -out=dev.tfplan

# Aplicar cambios en desarrollo
terraform apply -var-file=environments/dev/terraform.tfvars

# Aplicar plan guardado (sin confirmación)
terraform apply dev.tfplan

# Aplicar cambios automáticamente (sin confirmación - ⚠️ CUIDADO)
terraform apply -var-file=environments/dev/terraform.tfvars -auto-approve
```

### Inspección de Estado

```bash
# Ver estado actual
terraform show

# Ver estado en formato JSON
terraform show -json

# Listar recursos gestionados
terraform state list

# Ver detalles de un recurso específico
terraform state show module.warehouse.snowflake_warehouse.main

# Ver outputs
terraform output

# Ver output específico
terraform output warehouse_name

# Ver output en formato JSON
terraform output -json
```

### Operaciones de Estado

```bash
# Mover recurso en el estado (renombrar)
terraform state mv module.old_name module.new_name

# Eliminar recurso del estado (sin destruir en Snowflake)
terraform state rm module.warehouse.snowflake_warehouse.main

# Importar recurso existente
terraform import module.warehouse.snowflake_warehouse.main GRUPOMEDIOS_WH

# Refrescar estado desde Snowflake
terraform refresh -var-file=environments/dev/terraform.tfvars
```

### Targeting (Operaciones Selectivas)

```bash
# Aplicar solo warehouse module
terraform apply -var-file=environments/dev/terraform.tfvars -target=module.warehouse

# Destruir solo database module
terraform destroy -var-file=environments/dev/terraform.tfvars -target=module.database

# Plan solo para módulo ETL
terraform plan -var-file=environments/dev/terraform.tfvars -target=module.etl
```

### Destrucción

```bash
# Destruir todos los recursos (⚠️ PELIGROSO)
terraform destroy -var-file=environments/dev/terraform.tfvars

# Destruir recursos específicos
terraform destroy -var-file=environments/dev/terraform.tfvars -target=module.etl

# Destruir automáticamente (⚠️ MUY PELIGROSO)
terraform destroy -var-file=environments/dev/terraform.tfvars -auto-approve
```

### Debugging

```bash
# Modo verbose
TF_LOG=DEBUG terraform apply -var-file=environments/dev/terraform.tfvars

# Log a archivo
TF_LOG=DEBUG TF_LOG_PATH=terraform.log terraform apply -var-file=environments/dev/terraform.tfvars

# Ver gráfico de dependencias
terraform graph | dot -Tpng > graph.png
```

## Comandos Snowflake SQL

### Información de Warehouses

```sql
-- Ver todos los warehouses
SHOW WAREHOUSES;

-- Ver warehouse específico
SHOW WAREHOUSES LIKE 'GRUPOMEDIOS%';

-- Describir warehouse
DESCRIBE WAREHOUSE GRUPOMEDIOS_DEV_WH;

-- Ver uso de warehouse (últimos 7 días)
SELECT *
FROM TABLE(INFORMATION_SCHEMA.WAREHOUSE_METERING_HISTORY(
  DATE_RANGE_START => DATEADD('day', -7, CURRENT_DATE())
))
WHERE WAREHOUSE_NAME = 'GRUPOMEDIOS_DEV_WH'
ORDER BY START_TIME DESC;

-- Ver créditos consumidos por warehouse
SELECT
  WAREHOUSE_NAME,
  SUM(CREDITS_USED) as TOTAL_CREDITS,
  SUM(CREDITS_USED_COMPUTE) as COMPUTE_CREDITS,
  SUM(CREDITS_USED_CLOUD_SERVICES) as CLOUD_SERVICES_CREDITS
FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE START_TIME >= DATEADD('month', -1, CURRENT_TIMESTAMP())
GROUP BY WAREHOUSE_NAME
ORDER BY TOTAL_CREDITS DESC;
```

### Información de Database y Schemas

```sql
-- Ver databases
SHOW DATABASES LIKE 'GRUPOMEDIOS%';

-- Usar database
USE DATABASE GRUPOMEDIOS_DEV_DB;

-- Ver schemas
SHOW SCHEMAS IN DATABASE GRUPOMEDIOS_DEV_DB;

-- Ver tablas en schema
SHOW TABLES IN SCHEMA RAW;

-- Ver tamaño de tablas
SELECT
  TABLE_CATALOG,
  TABLE_SCHEMA,
  TABLE_NAME,
  ROW_COUNT,
  BYTES / (1024*1024*1024) as SIZE_GB
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'RAW'
ORDER BY BYTES DESC;
```

### Stages y File Formats

```sql
-- Ver stages
SHOW STAGES IN SCHEMA RAW;

-- Describir stage
DESCRIBE STAGE RAW.raw_csv_stage;

-- Listar archivos en stage
LIST @RAW.raw_csv_stage;

-- Ver file formats
SHOW FILE FORMATS IN SCHEMA RAW;

-- Describir file format
DESCRIBE FILE FORMAT RAW.CSV_FORMAT;
```

### Pipes

```sql
-- Ver pipes
SHOW PIPES IN SCHEMA RAW;

-- Describir pipe
DESCRIBE PIPE RAW.auto_ingest_csv;

-- Ver estado de pipe
SELECT SYSTEM$PIPE_STATUS('RAW.auto_ingest_csv');

-- Ver historial de carga de pipe
SELECT *
FROM TABLE(INFORMATION_SCHEMA.PIPE_USAGE_HISTORY(
  DATE_RANGE_START => DATEADD('day', -7, CURRENT_DATE()),
  PIPE_NAME => 'RAW.auto_ingest_csv'
))
ORDER BY START_TIME DESC;

-- Pausar pipe
ALTER PIPE RAW.auto_ingest_csv SET PIPE_EXECUTION_PAUSED = TRUE;

-- Reanudar pipe
ALTER PIPE RAW.auto_ingest_csv SET PIPE_EXECUTION_PAUSED = FALSE;

-- Refrescar pipe manualmente
ALTER PIPE RAW.auto_ingest_csv REFRESH;
```

### Tasks

```sql
-- Ver tasks
SHOW TASKS IN SCHEMA RAW;

-- Describir task
DESCRIBE TASK RAW.LOAD_RAW_DATA_DAILY;

-- Ver historial de ejecución de tasks
SELECT *
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(
  SCHEDULED_TIME_RANGE_START => DATEADD('day', -1, CURRENT_TIMESTAMP()),
  RESULT_LIMIT => 100
))
WHERE NAME = 'LOAD_RAW_DATA_DAILY'
ORDER BY SCHEDULED_TIME DESC;

-- Habilitar task
ALTER TASK RAW.LOAD_RAW_DATA_DAILY RESUME;

-- Deshabilitar task
ALTER TASK RAW.LOAD_RAW_DATA_DAILY SUSPEND;

-- Ejecutar task manualmente
EXECUTE TASK RAW.LOAD_RAW_DATA_DAILY;

-- Ver próxima ejecución programada
SELECT
  NAME,
  STATE,
  SCHEDULE,
  NEXT_SCHEDULED_TIME
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY())
WHERE NAME = 'LOAD_RAW_DATA_DAILY'
LIMIT 1;
```

### Streams

```sql
-- Ver streams
SHOW STREAMS IN SCHEMA RAW;

-- Describir stream
DESCRIBE STREAM RAW.my_stream;

-- Ver datos en stream
SELECT * FROM RAW.my_stream;

-- Ver metadata del stream
SELECT SYSTEM$STREAM_HAS_DATA('RAW.my_stream');
```

### Roles y Permisos

```sql
-- Ver roles
SHOW ROLES LIKE 'GRUPOMEDIOS%';

-- Ver usuarios con rol específico
SHOW GRANTS OF ROLE GRUPOMEDIOS_ETL_ROLE;

-- Ver permisos de un usuario
SHOW GRANTS TO USER my_user;

-- Ver permisos en un objeto
SHOW GRANTS ON TABLE RAW.MY_TABLE;

-- Cambiar a un rol
USE ROLE GRUPOMEDIOS_ANALYTICS_ROLE;

-- Ver rol actual
SELECT CURRENT_ROLE();
```

### Storage Integration

```sql
-- Ver storage integrations
SHOW INTEGRATIONS;

-- Describir storage integration
DESCRIBE INTEGRATION GRUPOMEDIOS_DEV_S3_INTEGRATION;

-- Ver ARN y External ID para configurar AWS
DESC STORAGE INTEGRATION GRUPOMEDIOS_DEV_S3_INTEGRATION;
```

### Monitoreo y Debugging

```sql
-- Ver queries recientes
SELECT
  QUERY_ID,
  QUERY_TEXT,
  USER_NAME,
  ROLE_NAME,
  WAREHOUSE_NAME,
  START_TIME,
  END_TIME,
  TOTAL_ELAPSED_TIME/1000 as SECONDS,
  ROWS_PRODUCED
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE START_TIME >= DATEADD('hour', -1, CURRENT_TIMESTAMP())
ORDER BY START_TIME DESC
LIMIT 100;

-- Ver queries más costosas (últimas 24 horas)
SELECT
  QUERY_ID,
  QUERY_TEXT,
  USER_NAME,
  WAREHOUSE_NAME,
  TOTAL_ELAPSED_TIME/1000 as SECONDS,
  BYTES_SCANNED / (1024*1024*1024) as GB_SCANNED
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE START_TIME >= DATEADD('day', -1, CURRENT_TIMESTAMP())
  AND TOTAL_ELAPSED_TIME > 10000
ORDER BY TOTAL_ELAPSED_TIME DESC
LIMIT 20;

-- Ver errores en carga de datos
SELECT
  TIMESTAMP,
  ERROR_MESSAGE,
  FILE_NAME,
  LINE_NUMBER,
  CHARACTER,
  REJECTED_RECORD
FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
  TABLE_NAME => 'RAW.MY_TABLE',
  START_TIME => DATEADD('day', -1, CURRENT_TIMESTAMP())
))
WHERE STATUS = 'LOAD_FAILED';

-- Ver uso de storage
SELECT
  TABLE_CATALOG,
  TABLE_SCHEMA,
  SUM(BYTES) / (1024*1024*1024) as TOTAL_GB
FROM INFORMATION_SCHEMA.TABLES
GROUP BY TABLE_CATALOG, TABLE_SCHEMA
ORDER BY TOTAL_GB DESC;
```

## Scripts de Utilidad

### Script de Deployment

```bash
# Usar el script incluido
cd terraform/snowflake

# Plan para dev
./scripts/deploy.sh dev plan

# Apply para dev
./scripts/deploy.sh dev apply

# Destroy para dev
./scripts/deploy.sh dev destroy

# Plan para prod
./scripts/deploy.sh prod plan

# Apply para prod
./scripts/deploy.sh prod apply
```

### Variables de Entorno

```bash
# Configurar credenciales
export TF_VAR_snowflake_account="ABC12345.us-east-1"
export TF_VAR_snowflake_user="terraform_user"
export TF_VAR_snowflake_password="YourPassword123"

# Verificar que estén configuradas
env | grep TF_VAR_snowflake

# Desconfigurar (para seguridad)
unset TF_VAR_snowflake_password
```

### Backup de Estado

```bash
# Backup manual del estado
cp terraform.tfstate terraform.tfstate.backup.$(date +%Y%m%d_%H%M%S)

# Ver backups
ls -lah terraform.tfstate.backup.*
```

## Workflows Comunes

### Workflow 1: Primer Deployment

```bash
cd terraform/snowflake

# 1. Configurar credenciales
export TF_VAR_snowflake_account="..."
export TF_VAR_snowflake_user="..."
export TF_VAR_snowflake_password="..."

# 2. Inicializar
terraform init

# 3. Validar
terraform validate

# 4. Plan
terraform plan -var-file=environments/dev/terraform.tfvars

# 5. Apply
terraform apply -var-file=environments/dev/terraform.tfvars
```

### Workflow 2: Actualizar Configuración

```bash
# 1. Editar archivos .tf o .tfvars

# 2. Formatear
terraform fmt -recursive

# 3. Validar
terraform validate

# 4. Ver cambios
terraform plan -var-file=environments/dev/terraform.tfvars

# 5. Aplicar
terraform apply -var-file=environments/dev/terraform.tfvars
```

### Workflow 3: Agregar Nuevo Recurso

```bash
# 1. Editar módulo correspondiente

# 2. Plan solo para ese módulo
terraform plan -var-file=environments/dev/terraform.tfvars -target=module.etl

# 3. Apply solo ese módulo
terraform apply -var-file=environments/dev/terraform.tfvars -target=module.etl
```

### Workflow 4: Disaster Recovery

```bash
# 1. Tener backup de estado (terraform.tfstate)

# 2. Si perdiste estado, recrear desde cero
terraform init
terraform import module.warehouse.snowflake_warehouse.main GRUPOMEDIOS_WH
terraform import module.database.snowflake_database.main GRUPOMEDIOS_DB

# 3. O usar backup
cp terraform.tfstate.backup.20250101 terraform.tfstate
terraform refresh -var-file=environments/dev/terraform.tfvars
```

---

**Tip**: Guarda este archivo como referencia rápida. La mayoría de operaciones diarias se hacen con estos comandos.
