# Security Module - Roles, Users, and Grants

# ============================================================
# Custom Roles
# ============================================================

resource "snowflake_role" "roles" {
  for_each = var.roles

  name    = each.key
  comment = each.value.comment
}

# ============================================================
# Database Grants
# ============================================================

# Grant USAGE on database to roles
resource "snowflake_database_grant" "usage" {
  for_each = var.roles

  database_name = var.database_name

  privilege = "USAGE"
  roles     = [snowflake_role.roles[each.key].name]

  with_grant_option = false
}

# Grant specific privileges for ETL role
resource "snowflake_database_grant" "etl_privileges" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ETL_ROLE") ? toset(["CREATE SCHEMA", "MONITOR"]) : toset([])

  database_name = var.database_name

  privilege = each.value
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ETL_ROLE"].name]

  with_grant_option = false
}

# ============================================================
# Schema Grants
# ============================================================

# Grant USAGE on all schemas to analytics role
resource "snowflake_schema_grant" "analytics_usage" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ANALYTICS_ROLE") ? toset(var.schemas) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "USAGE"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ANALYTICS_ROLE"].name]

  with_grant_option = false
}

# Grant ALL privileges on RAW and STAGING schemas to ETL role
resource "snowflake_schema_grant" "etl_all_privileges" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ETL_ROLE") ? toset(["RAW", "STAGING"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "ALL PRIVILEGES"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ETL_ROLE"].name]

  with_grant_option = false
}

# Grant USAGE on ANALYTICS schema to read-only role
resource "snowflake_schema_grant" "readonly_usage" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_READ_ONLY_ROLE") ? toset(["ANALYTICS"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "USAGE"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_READ_ONLY_ROLE"].name]

  with_grant_option = false
}

# ============================================================
# Table Grants
# ============================================================

# Grant SELECT on all tables in ANALYTICS schema to analytics role
resource "snowflake_table_grant" "analytics_select" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ANALYTICS_ROLE") ? toset(["ANALYTICS"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "SELECT"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ANALYTICS_ROLE"].name]

  on_future         = true
  with_grant_option = false
}

# Grant SELECT on existing tables
resource "snowflake_table_grant" "analytics_select_existing" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ANALYTICS_ROLE") ? toset(["ANALYTICS"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "SELECT"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ANALYTICS_ROLE"].name]

  on_all            = true
  with_grant_option = false
}

# Grant SELECT to read-only role
resource "snowflake_table_grant" "readonly_select" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_READ_ONLY_ROLE") ? toset(["ANALYTICS"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "SELECT"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_READ_ONLY_ROLE"].name]

  on_future         = true
  with_grant_option = false
}

resource "snowflake_table_grant" "readonly_select_existing" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_READ_ONLY_ROLE") ? toset(["ANALYTICS"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "SELECT"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_READ_ONLY_ROLE"].name]

  on_all            = true
  with_grant_option = false
}

# ============================================================
# Warehouse Grants
# ============================================================

# Grant USAGE on warehouse to all roles
resource "snowflake_warehouse_grant" "usage" {
  for_each = var.roles

  warehouse_name = var.warehouse_name

  privilege = "USAGE"
  roles     = [snowflake_role.roles[each.key].name]

  with_grant_option = false
}

# Grant OPERATE to ETL role (can start/stop warehouse)
resource "snowflake_warehouse_grant" "etl_operate" {
  count = contains(keys(var.roles), "GRUPOMEDIOS_ETL_ROLE") ? 1 : 0

  warehouse_name = var.warehouse_name

  privilege = "OPERATE"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ETL_ROLE"].name]

  with_grant_option = false
}

# ============================================================
# Stage Grants
# ============================================================

# Grant READ, WRITE on stages to ETL role
resource "snowflake_stage_grant" "etl_stages" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ETL_ROLE") ? toset(["RAW", "STAGING"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "READ"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ETL_ROLE"].name]

  on_future         = true
  with_grant_option = false
}

resource "snowflake_stage_grant" "etl_stages_write" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ETL_ROLE") ? toset(["RAW", "STAGING"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "WRITE"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ETL_ROLE"].name]

  on_future         = true
  with_grant_option = false
}

# ============================================================
# File Format Grants
# ============================================================

resource "snowflake_file_format_grant" "etl_file_formats" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ETL_ROLE") ? toset(["RAW", "STAGING"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "USAGE"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ETL_ROLE"].name]

  on_future         = true
  with_grant_option = false
}

# ============================================================
# Pipe Grants
# ============================================================

resource "snowflake_pipe_grant" "etl_pipes" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ETL_ROLE") ? toset(["RAW", "STAGING"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "OPERATE"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ETL_ROLE"].name]

  on_future         = true
  with_grant_option = false
}

resource "snowflake_pipe_grant" "etl_pipes_monitor" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ETL_ROLE") ? toset(["RAW", "STAGING"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "MONITOR"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ETL_ROLE"].name]

  on_future         = true
  with_grant_option = false
}

# ============================================================
# Task Grants
# ============================================================

resource "snowflake_task_grant" "etl_tasks" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ETL_ROLE") ? toset(["RAW", "STAGING", "ANALYTICS"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "OPERATE"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ETL_ROLE"].name]

  on_future         = true
  with_grant_option = false
}

resource "snowflake_task_grant" "etl_tasks_monitor" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ETL_ROLE") ? toset(["RAW", "STAGING", "ANALYTICS"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "MONITOR"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ETL_ROLE"].name]

  on_future         = true
  with_grant_option = false
}

# ============================================================
# Stream Grants
# ============================================================

resource "snowflake_stream_grant" "etl_streams" {
  for_each = contains(keys(var.roles), "GRUPOMEDIOS_ETL_ROLE") ? toset(["RAW", "STAGING"]) : toset([])

  database_name = var.database_name
  schema_name   = each.value

  privilege = "SELECT"
  roles     = [snowflake_role.roles["GRUPOMEDIOS_ETL_ROLE"].name]

  on_future         = true
  with_grant_option = false
}
