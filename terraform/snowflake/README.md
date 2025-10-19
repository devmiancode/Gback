# Snowflake Terraform Configuration - GrupoMedios

Esta configuración de Terraform gestiona la infraestructura completa de Snowflake para GrupoMedios, incluyendo:
- **Data Warehouse**: Warehouses para procesamiento de consultas
- **ETL**: Stages, Pipes, Tasks y Streams para ingesta y transformación de datos
- **Seguridad**: Roles y permisos granulares

## Estructura del Proyecto

```
terraform/snowflake/
├── main.tf                    # Configuración principal que orquesta todos los módulos
├── variables.tf               # Variables globales
├── outputs.tf                 # Outputs de la configuración
├── modules/
│   ├── warehouse/             # Módulo de Warehouses (recursos de cómputo)
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── database/              # Módulo de Database y Schemas
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── etl/                   # Módulo ETL (Stages, Pipes, Tasks, Streams)
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── security/              # Módulo de Seguridad (Roles y Grants)
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── environments/
    ├── dev/
    │   └── terraform.tfvars   # Configuración para desarrollo
    └── prod/
        └── terraform.tfvars   # Configuración para producción
```

## Prerrequisitos

### 1. Instalar Terraform

```bash
# macOS
brew install terraform

# Verificar instalación
terraform version
```

### 2. Cuenta de Snowflake

Ya tienes una cuenta de Snowflake. Necesitarás:
- **Account Identifier**: Lo puedes encontrar en la URL de Snowflake (ej: `ABC12345.us-east-1`)
- **Usuario con rol ACCOUNTADMIN**: Para crear recursos
- **Contraseña**: Del usuario administrador

### 3. AWS S3 (Opcional para ETL)

Si vas a usar S3 para almacenar datos antes de cargarlos a Snowflake:
- Bucket S3 configurado
- IAM Role para Snowflake con permisos de lectura/escritura

## Configuración Inicial

### Paso 1: Configurar Credenciales de Snowflake

**Opción A: Variables de Entorno (Recomendado)**

```bash
export TF_VAR_snowflake_account="your_account_identifier"
export TF_VAR_snowflake_user="your_username"
export TF_VAR_snowflake_password="your_password"
```

**Opción B: Archivo terraform.tfvars (No recomendado para producción)**

Crea un archivo `terraform.tfvars` en el directorio raíz:

```hcl
snowflake_account  = "your_account_identifier"
snowflake_user     = "your_username"
snowflake_password = "your_password"
```

⚠️ **IMPORTANTE**: Nunca commitees credenciales al repositorio. Añade `*.tfvars` al `.gitignore`.

### Paso 2: Personalizar Configuración por Ambiente

Edita el archivo correspondiente a tu ambiente:

**Para Desarrollo**: [environments/dev/terraform.tfvars](environments/dev/terraform.tfvars)
**Para Producción**: [environments/prod/terraform.tfvars](environments/prod/terraform.tfvars)

Configura:
- Nombres de recursos
- Tamaños de warehouse
- Ubicaciones de S3
- ARN del IAM Role

## Uso

### Desplegar en Desarrollo

```bash
# 1. Navegar al directorio de Terraform
cd terraform/snowflake

# 2. Inicializar Terraform (solo la primera vez)
terraform init

# 3. Validar la configuración
terraform validate

# 4. Ver el plan de ejecución
terraform plan -var-file=environments/dev/terraform.tfvars

# 5. Aplicar los cambios
terraform apply -var-file=environments/dev/terraform.tfvars
```

### Desplegar en Producción

```bash
cd terraform/snowflake

terraform init

terraform plan -var-file=environments/prod/terraform.tfvars

# Revisar cuidadosamente el plan antes de aplicar
terraform apply -var-file=environments/prod/terraform.tfvars
```

### Destruir Recursos (⚠️ CUIDADO)

```bash
# Solo en desarrollo
terraform destroy -var-file=environments/dev/terraform.tfvars

# NUNCA ejecutes esto en producción sin confirmación del equipo
```

## Arquitectura de Datos

### Esquemas (Schemas)

1. **RAW**: Zona de aterrizaje para datos crudos
   - Sin transformaciones
   - Mantiene datos originales
   - Usado por procesos ETL

2. **STAGING**: Área de preparación
   - Datos limpios y validados
   - Transformaciones intermedias
   - Punto de partida para analytics

3. **ANALYTICS**: Datos listos para consumo
   - Modelos analíticos
   - Vistas y tablas agregadas
   - Acceso para BI tools

4. **LOGS**: Auditoría y monitoreo
   - Logs de ETL
   - Validaciones de calidad de datos
   - Histórico de operaciones

### Flujo ETL Típico

```
S3 Bucket → Stage → RAW Schema → STAGING Schema → ANALYTICS Schema → BI Tools
    ↓          ↓         ↓              ↓                ↓
  Files    Snowpipe    Task 1         Task 2          Views
```

## Roles y Permisos

### Roles Creados

1. **GRUPOMEDIOS_ETL_ROLE**
   - Permisos completos en RAW y STAGING
   - Puede ejecutar y monitorear Tasks, Pipes
   - Acceso a Stages para carga de datos

2. **GRUPOMEDIOS_ANALYTICS_ROLE**
   - SELECT en todas las tablas de ANALYTICS
   - Uso de Warehouse para queries
   - Para analistas y científicos de datos

3. **GRUPOMEDIOS_READ_ONLY_ROLE**
   - Solo SELECT en ANALYTICS
   - Para reportes y dashboards
   - Sin permisos de modificación

## Configuración de ETL

### Configurar Storage Integration con AWS S3

1. **Crear IAM Role en AWS**:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:GetObjectVersion",
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::your-bucket-name/*",
        "arn:aws:s3:::your-bucket-name"
      ]
    }
  ]
}
```

2. **Actualizar terraform.tfvars**:

```hcl
storage_aws_role_arn = "arn:aws:iam::123456789012:role/snowflake-role"

storage_allowed_locations = [
  "s3://your-bucket-name/raw/",
  "s3://your-bucket-name/staging/"
]

etl_stages = {
  raw_csv_stage = {
    schema      = "RAW"
    url         = "s3://your-bucket-name/raw/csv/"
    file_format = "CSV_FORMAT"
    comment     = "Stage for CSV data"
  }
}
```

3. **Aplicar configuración**:

```bash
terraform apply -var-file=environments/dev/terraform.tfvars
```

4. **Obtener información de integración**:

```bash
terraform output storage_integration_user_arn
terraform output storage_integration_external_id
```

5. **Actualizar Trust Policy del IAM Role** con los valores obtenidos.

### Crear Snowpipe para Ingesta Automática

Añade a tu `terraform.tfvars`:

```hcl
pipes = {
  auto_ingest_csv = {
    schema         = "RAW"
    auto_ingest    = true
    aws_sns_topic_arn = "arn:aws:sns:us-east-1:123456789012:snowflake-topic"
    copy_statement = <<-SQL
      COPY INTO RAW.MY_TABLE
      FROM @RAW.raw_csv_stage
      FILE_FORMAT = (FORMAT_NAME = 'CSV_FORMAT')
      ON_ERROR = 'CONTINUE'
    SQL
    comment        = "Auto-ingest pipe for CSV files"
  }
}
```

### Crear Tasks para Transformaciones

Añade a tu `terraform.tfvars`:

```hcl
tasks = {
  daily_transform = {
    schema        = "STAGING"
    schedule      = "USING CRON 0 2 * * * UTC"
    enabled       = true
    sql_statement = <<-SQL
      INSERT INTO STAGING.CLEAN_DATA
      SELECT
        column1,
        UPPER(column2) as column2,
        CURRENT_TIMESTAMP() as processed_at
      FROM RAW.RAW_DATA
      WHERE created_at > (
        SELECT COALESCE(MAX(processed_at), '1970-01-01')
        FROM STAGING.CLEAN_DATA
      )
    SQL
    comment       = "Daily data transformation task"
  }
}
```

## Monitoreo y Mantenimiento

### Ver Estado de Pipes

```sql
-- En Snowflake
SELECT * FROM TABLE(INFORMATION_SCHEMA.PIPE_USAGE_HISTORY(
  DATE_RANGE_START => DATEADD('day', -7, CURRENT_DATE()),
  PIPE_NAME => 'GRUPOMEDIOS_DEV_DB.RAW.AUTO_INGEST_CSV'
));
```

### Ver Ejecución de Tasks

```sql
SELECT *
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(
  SCHEDULED_TIME_RANGE_START => DATEADD('day', -1, CURRENT_TIMESTAMP()),
  RESULT_LIMIT => 100
))
WHERE NAME = 'DAILY_TRANSFORM'
ORDER BY SCHEDULED_TIME DESC;
```

### Monitorear Costos de Warehouse

```sql
SELECT
  WAREHOUSE_NAME,
  SUM(CREDITS_USED) as TOTAL_CREDITS
FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE START_TIME >= DATEADD('day', -30, CURRENT_DATE())
GROUP BY WAREHOUSE_NAME
ORDER BY TOTAL_CREDITS DESC;
```

## Mejores Prácticas

### 1. Gestión de Estado de Terraform

Configura remote state en [main.tf](main.tf:13-17):

```hcl
backend "s3" {
  bucket = "your-terraform-state-bucket"
  key    = "snowflake/terraform.tfstate"
  region = "us-east-1"
  encrypt = true
  dynamodb_table = "terraform-state-lock"
}
```

### 2. Seguridad

- ✅ Usa variables de entorno para credenciales
- ✅ Implementa principio de menor privilegio en roles
- ✅ Habilita MFA en cuenta de Snowflake
- ✅ Revisa logs de auditoría regularmente
- ❌ No commitees credenciales al repositorio
- ❌ No uses ACCOUNTADMIN para operaciones diarias

### 3. Optimización de Costos

- Ajusta `auto_suspend` según patrones de uso
- Usa warehouse size apropiado por ambiente
- Implementa Resource Monitors
- Revisa query performance regularmente

### 4. Datos y Transformaciones

- Mantén datos raw sin modificar
- Documenta todas las transformaciones
- Implementa validaciones de calidad
- Usa transacciones para operaciones críticas

## Troubleshooting

### Error: "Invalid credentials"

```bash
# Verificar variables de entorno
echo $TF_VAR_snowflake_account
echo $TF_VAR_snowflake_user

# Verificar en Snowflake UI que el usuario tiene rol ACCOUNTADMIN
```

### Error: "Storage integration access denied"

```bash
# 1. Obtener información de integración
terraform output storage_integration_user_arn
terraform output storage_integration_external_id

# 2. Verificar Trust Policy del IAM Role en AWS
# 3. Verificar permisos del bucket S3
```

### Error: "Warehouse does not exist"

```bash
# Aplicar en orden
terraform apply -target=module.warehouse
terraform apply -target=module.database
terraform apply
```

## Recursos Adicionales

- [Documentación de Terraform Snowflake Provider](https://registry.terraform.io/providers/Snowflake-Labs/snowflake/latest/docs)
- [Snowflake Best Practices](https://docs.snowflake.com/en/user-guide/best-practices)
- [ETL Design Patterns](https://docs.snowflake.com/en/user-guide-data-load)

## Soporte

Para preguntas o problemas:
1. Revisa esta documentación
2. Consulta logs de Terraform: `terraform show`
3. Revisa logs en Snowflake UI
4. Contacta al equipo de Data Engineering

---

**Última actualización**: 2025-10-18
**Mantenido por**: Data Engineering Team - GrupoMedios
