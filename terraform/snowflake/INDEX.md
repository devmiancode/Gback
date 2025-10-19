# Índice de Documentación - Snowflake Terraform

Guía completa de navegación para la configuración de Snowflake con Terraform.

## 🚀 Empezar Aquí

**¿Primera vez con este proyecto?** → [QUICKSTART.md](QUICKSTART.md)
- Guía paso a paso de 15 minutos
- Instrucciones de instalación
- Primer deployment

## 📚 Documentación Principal

### Guías de Usuario

1. **[QUICKSTART.md](QUICKSTART.md)**
   - ⏱️ 15 minutos
   - 🎯 Deployment rápido de desarrollo
   - ✅ Verificación básica

2. **[README.md](README.md)**
   - 📖 Documentación completa
   - 🏗️ Estructura del proyecto
   - ⚙️ Configuración detallada
   - 🔧 Troubleshooting

3. **[ARCHITECTURE.md](ARCHITECTURE.md)**
   - 🏛️ Diseño de arquitectura
   - 📊 Diagramas de flujo
   - 🔄 Flujos de datos ETL
   - 🎨 Patrones de diseño

4. **[COMMANDS.md](COMMANDS.md)**
   - 💻 Referencia de comandos
   - 🔍 Terraform commands
   - 📝 Snowflake SQL queries
   - 🛠️ Workflows comunes

## 📁 Estructura de Archivos

```
terraform/snowflake/
│
├── 📄 Documentación
│   ├── INDEX.md           ← Estás aquí
│   ├── QUICKSTART.md      ← Empezar aquí
│   ├── README.md          ← Documentación completa
│   ├── ARCHITECTURE.md    ← Diseño y arquitectura
│   └── COMMANDS.md        ← Referencia de comandos
│
├── 🔧 Archivos Principales de Terraform
│   ├── main.tf            ← Orquestación principal
│   ├── variables.tf       ← Variables globales
│   ├── outputs.tf         ← Outputs globales
│   └── .gitignore         ← Archivos ignorados
│
├── 📦 Módulos
│   ├── warehouse/         ← Compute resources
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── database/          ← Database y schemas
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── etl/               ← Stages, Pipes, Tasks, Streams
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── security/          ← Roles y permisos
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── 🌍 Ambientes
│   ├── dev/
│   │   └── terraform.tfvars    ← Config desarrollo
│   │
│   └── prod/
│       └── terraform.tfvars    ← Config producción
│
├── 📜 Scripts
│   └── deploy.sh          ← Script de deployment
│
└── 📝 Ejemplos
    └── fastapi-integration.py  ← Integración con FastAPI
```

## 🎯 Casos de Uso Rápidos

### Quiero... Deployment Inicial

**1. Primera vez configurando Snowflake**
→ [QUICKSTART.md](QUICKSTART.md) - Sección "Paso 1-5"

### Quiero... Trabajar con ETL

**2. Configurar carga de datos desde S3**
→ [README.md - Configurar Storage Integration](README.md#configurar-storage-integration-con-aws-s3)

**3. Crear un Snowpipe para ingesta automática**
→ [README.md - Crear Snowpipe](README.md#crear-snowpipe-para-ingesta-automática)

**4. Programar transformaciones con Tasks**
→ [README.md - Crear Tasks](README.md#crear-tasks-para-transformaciones)

**5. Entender el flujo completo de ETL**
→ [ARCHITECTURE.md - Flujos de Datos](ARCHITECTURE.md#flujos-de-datos)

### Quiero... Integrar con mi Aplicación

**6. Conectar FastAPI con Snowflake**
→ [examples/fastapi-integration.py](examples/fastapi-integration.py)

**7. Queries SQL útiles para mi API**
→ [COMMANDS.md - Comandos Snowflake SQL](COMMANDS.md#comandos-snowflake-sql)

### Quiero... Gestión y Monitoreo

**8. Ver costos de warehouses**
→ [COMMANDS.md - Información de Warehouses](COMMANDS.md#información-de-warehouses)

**9. Monitorear Pipes y Tasks**
→ [COMMANDS.md - Pipes](COMMANDS.md#pipes) y [Tasks](COMMANDS.md#tasks)

**10. Troubleshooting de errores**
→ [README.md - Troubleshooting](README.md#troubleshooting)

### Quiero... Operaciones de Terraform

**11. Ver qué cambios se aplicarán**
```bash
terraform plan -var-file=environments/dev/terraform.tfvars
```
→ [COMMANDS.md - Planificación y Aplicación](COMMANDS.md#planificación-y-aplicación)

**12. Aplicar cambios solo a un módulo**
```bash
terraform apply -target=module.etl -var-file=environments/dev/terraform.tfvars
```
→ [COMMANDS.md - Targeting](COMMANDS.md#targeting-operaciones-selectivas)

**13. Ver estado actual**
```bash
terraform show
terraform output
```
→ [COMMANDS.md - Inspección de Estado](COMMANDS.md#inspección-de-estado)

## 🔍 Buscar por Tema

### Temas de Arquitectura

| Tema | Documento | Sección |
|------|-----------|---------|
| Diseño general | [ARCHITECTURE.md](ARCHITECTURE.md) | Visión General |
| Schemas (RAW/STAGING/ANALYTICS) | [ARCHITECTURE.md](ARCHITECTURE.md) | Database y Schemas |
| Flujo de datos ETL | [ARCHITECTURE.md](ARCHITECTURE.md) | Flujos de Datos |
| Seguridad y roles | [ARCHITECTURE.md](ARCHITECTURE.md) | Security (RBAC) |
| Optimización de costos | [ARCHITECTURE.md](ARCHITECTURE.md) | Costos y Optimización |

### Temas de Configuración

| Tema | Documento | Sección |
|------|-----------|---------|
| Credenciales de Snowflake | [QUICKSTART.md](QUICKSTART.md) | Paso 1, 3 |
| Variables de entorno | [README.md](README.md) | Configuración Inicial |
| Configuración por ambiente | [README.md](README.md) | Paso 2 |
| Storage Integration (S3) | [README.md](README.md) | Configurar Storage Integration |
| File formats | [ARCHITECTURE.md](ARCHITECTURE.md) | ETL Components |

### Temas de Operación

| Tema | Documento | Sección |
|------|-----------|---------|
| Comandos Terraform | [COMMANDS.md](COMMANDS.md) | Comandos Terraform |
| Comandos Snowflake SQL | [COMMANDS.md](COMMANDS.md) | Comandos Snowflake SQL |
| Scripts de deployment | [COMMANDS.md](COMMANDS.md) | Scripts de Utilidad |
| Workflows comunes | [COMMANDS.md](COMMANDS.md) | Workflows Comunes |

### Temas de Desarrollo

| Tema | Documento | Archivo |
|------|-----------|---------|
| Integrar con FastAPI | [examples/](examples/) | fastapi-integration.py |
| Cliente de Snowflake | [examples/fastapi-integration.py](examples/fastapi-integration.py) | Líneas 1-100 |
| Servicios en FastAPI | [examples/fastapi-integration.py](examples/fastapi-integration.py) | Líneas 150-250 |
| Endpoints de API | [examples/fastapi-integration.py](examples/fastapi-integration.py) | Líneas 250-350 |

## 📋 Checklist de Tareas

### Setup Inicial
- [ ] Instalar Terraform
- [ ] Obtener credenciales de Snowflake
- [ ] Configurar variables de entorno
- [ ] Personalizar terraform.tfvars
- [ ] Ejecutar terraform init
- [ ] Ejecutar primer terraform apply
- [ ] Verificar recursos en Snowflake UI

### Configuración ETL
- [ ] Crear bucket S3
- [ ] Configurar IAM role
- [ ] Actualizar storage_aws_role_arn
- [ ] Crear stages
- [ ] Configurar Snowpipes
- [ ] Probar carga de datos
- [ ] Crear tasks de transformación

### Integración con Aplicaciones
- [ ] Instalar snowflake-connector-python
- [ ] Crear servicio de Snowflake
- [ ] Implementar endpoints de API
- [ ] Probar queries desde FastAPI
- [ ] Configurar logging

### Producción
- [ ] Revisar configuración de prod
- [ ] Configurar remote state
- [ ] Aplicar configuración a prod
- [ ] Configurar monitoreo
- [ ] Documentar procesos ETL

## 🆘 Ayuda Rápida

### Errores Comunes

**Error: Invalid credentials**
→ [README.md - Troubleshooting](README.md#error-invalid-credentials)

**Error: Storage integration access denied**
→ [README.md - Troubleshooting](README.md#error-storage-integration-access-denied)

**Error: Warehouse does not exist**
→ [README.md - Troubleshooting](README.md#error-warehouse-does-not-exist)

### Preguntas Frecuentes

**¿Cuánto cuesta Snowflake?**
→ [ARCHITECTURE.md - Costos y Optimización](ARCHITECTURE.md#costos-y-optimización)

**¿Cómo funcionan los schemas RAW/STAGING/ANALYTICS?**
→ [ARCHITECTURE.md - Database y Schemas](ARCHITECTURE.md#database-y-schemas)

**¿Cómo conecto mi BI tool?**
→ [README.md - Próximos Pasos - Opción 3](README.md#opción-3-conectar-bi-tools)

**¿Cómo cargo datos desde S3?**
→ [README.md - Configurar Storage Integration](README.md#configurar-storage-integration-con-aws-s3)

## 🔗 Enlaces Externos

- [Snowflake Documentation](https://docs.snowflake.com/)
- [Terraform Snowflake Provider](https://registry.terraform.io/providers/Snowflake-Labs/snowflake/latest/docs)
- [Terraform Documentation](https://www.terraform.io/docs)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)

## 📝 Notas

- **Mantener actualizado**: Este documento se actualiza con cada cambio importante
- **Versionamiento**: Versión actual basada en Terraform Provider Snowflake ~> 0.92
- **Contribuciones**: Para sugerencias, contactar al equipo de Data Engineering

---

**Última actualización**: 2025-10-18
**Versión**: 1.0.0
**Mantenido por**: Data Engineering Team - GrupoMedios
