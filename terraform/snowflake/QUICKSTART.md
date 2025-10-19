# Guía Rápida - Snowflake con Terraform

Esta guía te ayudará a configurar Snowflake en **menos de 15 minutos**.

## 📋 Paso 1: Preparar Credenciales de Snowflake

Desde tu cuenta de Snowflake que ya tienes:

1. Anota tu **Account Identifier**:
   - Ve a tu URL de Snowflake: `https://ABC12345.snowflakecomputing.com`
   - Tu account identifier es: `ABC12345`
   - O formato completo: `ABC12345.us-east-1` (incluye la región)

2. Crea un usuario para Terraform (o usa uno existente con rol ACCOUNTADMIN):
   ```sql
   -- En Snowflake UI, ejecuta:
   CREATE USER terraform_user PASSWORD='SecurePassword123!';
   GRANT ROLE ACCOUNTADMIN TO USER terraform_user;
   ```

## 📦 Paso 2: Instalar Terraform

```bash
# macOS
brew install terraform

# Verificar instalación
terraform version
# Debe mostrar: Terraform v1.x.x
```

## 🔐 Paso 3: Configurar Variables de Entorno

```bash
# Agrega estas líneas a tu ~/.zshrc o ~/.bashrc
export TF_VAR_snowflake_account="ABC12345.us-east-1"
export TF_VAR_snowflake_user="terraform_user"
export TF_VAR_snowflake_password="SecurePassword123!"

# Recargar configuración
source ~/.zshrc  # o source ~/.bashrc
```

**Verifica que estén configuradas:**
```bash
echo $TF_VAR_snowflake_account
```

## ⚙️ Paso 4: Personalizar Configuración

Edita [environments/dev/terraform.tfvars](environments/dev/terraform.tfvars):

```hcl
# Busca estas líneas y actualízalas según tu región de Snowflake
snowflake_region = "us-east-1"  # Cambia si es necesario

# Si NO vas a usar S3 por ahora, deja estos valores vacíos:
storage_aws_role_arn = ""
storage_allowed_locations = []

# Puedes comentar la sección etl_stages si no usarás S3 aún:
# etl_stages = {}
```

## 🚀 Paso 5: Desplegar

```bash
# Navegar al directorio
cd terraform/snowflake

# 1. Inicializar Terraform (solo primera vez)
terraform init

# 2. Ver qué se va a crear (sin hacer cambios)
terraform plan -var-file=environments/dev/terraform.tfvars

# 3. Crear los recursos
terraform apply -var-file=environments/dev/terraform.tfvars

# Terraform preguntará: "Do you want to perform these actions?"
# Escribe: yes
```

## ✅ Verificar que Funcionó

1. **Ve a tu cuenta de Snowflake UI**

2. **Verifica Warehouses:**
   - Ve a "Admin" → "Warehouses"
   - Deberías ver: `GRUPOMEDIOS_DEV_WH`

3. **Verifica Database:**
   - Ve a "Data" → "Databases"
   - Deberías ver: `GRUPOMEDIOS_DEV_DB`
   - Expande y verás los schemas: `RAW`, `STAGING`, `ANALYTICS`, `LOGS`

4. **Verifica Roles:**
   - Ve a "Admin" → "Roles"
   - Deberías ver:
     - `GRUPOMEDIOS_DEV_ETL_ROLE`
     - `GRUPOMEDIOS_DEV_ANALYTICS_ROLE`
     - `GRUPOMEDIOS_DEV_READ_ONLY_ROLE`

## 🧪 Probar la Configuración

Ejecuta este query en Snowflake UI:

```sql
-- Cambiar a tu warehouse
USE WAREHOUSE GRUPOMEDIOS_DEV_WH;

-- Usar tu database
USE DATABASE GRUPOMEDIOS_DEV_DB;

-- Crear una tabla de prueba en RAW
CREATE TABLE RAW.TEST_TABLE (
  id NUMBER,
  name VARCHAR(100),
  created_at TIMESTAMP
);

-- Insertar datos de prueba
INSERT INTO RAW.TEST_TABLE VALUES
  (1, 'Test 1', CURRENT_TIMESTAMP()),
  (2, 'Test 2', CURRENT_TIMESTAMP());

-- Consultar datos
SELECT * FROM RAW.TEST_TABLE;

-- Ver información del warehouse
SHOW WAREHOUSES LIKE 'GRUPOMEDIOS_DEV_WH';
```

## 📊 Próximos Pasos

### Opción 1: Configurar ETL con S3

Si tienes un bucket S3 y quieres cargar datos desde ahí:

1. **Crea un IAM Role en AWS** con permisos a tu bucket S3
2. **Actualiza** [environments/dev/terraform.tfvars](environments/dev/terraform.tfvars):
   ```hcl
   storage_aws_role_arn = "arn:aws:iam::123456789012:role/snowflake-role"

   storage_allowed_locations = [
     "s3://tu-bucket/raw/"
   ]

   etl_stages = {
     raw_csv_stage = {
       schema      = "RAW"
       url         = "s3://tu-bucket/raw/"
       file_format = "CSV_FORMAT"
       comment     = "Stage for CSV data"
     }
   }
   ```
3. **Vuelve a aplicar**: `terraform apply -var-file=environments/dev/terraform.tfvars`

### Opción 2: Crear Tasks para Transformaciones

Añade tasks a tu configuración para automatizar transformaciones. Ver [README.md](README.md#crear-tasks-para-transformaciones).

### Opción 3: Conectar BI Tools

Usa las credenciales y el warehouse `GRUPOMEDIOS_DEV_WH` para conectar herramientas como:
- Tableau
- Power BI
- Metabase
- Looker

Configuración de conexión:
- **Account**: `ABC12345.us-east-1` (tu account identifier)
- **Warehouse**: `GRUPOMEDIOS_DEV_WH`
- **Database**: `GRUPOMEDIOS_DEV_DB`
- **Schema**: `ANALYTICS` (para reportes)
- **Role**: `GRUPOMEDIOS_DEV_ANALYTICS_ROLE`

## 🔧 Comandos Útiles

```bash
# Ver outputs de Terraform
terraform output

# Ver información específica
terraform output warehouse_name
terraform output database_name

# Ver estado actual
terraform show

# Formatear archivos .tf
terraform fmt

# Validar configuración
terraform validate
```

## 🆘 Problemas Comunes

### Error: "Invalid account identifier"

```bash
# Verifica el formato correcto
# Debe ser: ACCOUNT.REGION (ej: ABC12345.us-east-1)
# O solo: ACCOUNT (ej: ABC12345)
echo $TF_VAR_snowflake_account
```

### Error: "Object does not exist"

Si Terraform dice que un recurso no existe pero lo ves en Snowflake:
```bash
# Importar recursos existentes
terraform import module.warehouse.snowflake_warehouse.main GRUPOMEDIOS_DEV_WH
```

### Error: "Insufficient privileges"

Tu usuario necesita rol `ACCOUNTADMIN`:
```sql
-- En Snowflake UI como admin
GRANT ROLE ACCOUNTADMIN TO USER terraform_user;
```

## 🧹 Limpiar Todo (Destruir Recursos)

**⚠️ CUIDADO**: Esto eliminará TODOS los recursos creados.

```bash
terraform destroy -var-file=environments/dev/terraform.tfvars

# Terraform preguntará confirmación
# Escribe: yes
```

## 📚 Más Información

- Ver documentación completa: [README.md](README.md)
- Arquitectura de módulos: [README.md#estructura-del-proyecto](README.md#estructura-del-proyecto)
- Configuración de seguridad: [README.md#roles-y-permisos](README.md#roles-y-permisos)

---

**¿Necesitas ayuda?** Revisa el [README.md](README.md) completo o contacta al equipo de Data Engineering.
