# Database Module - Database and schema structure

resource "snowflake_database" "main" {
  name    = var.database_name
  comment = var.comment

  data_retention_time_in_days = var.data_retention_days
}

# Create schemas within the database
resource "snowflake_schema" "schemas" {
  for_each = var.schemas

  database = snowflake_database.main.name
  name     = each.value.name
  comment  = each.value.comment

  is_transient = var.is_transient
}

# Create common tables/views structure (optional examples)
# These can be customized based on your specific needs

# Example: Audit log table in LOGS schema
resource "snowflake_table" "audit_log" {
  count = contains([for s in var.schemas : s.name], "LOGS") ? 1 : 0

  database = snowflake_database.main.name
  schema   = "LOGS"
  name     = "AUDIT_LOG"
  comment  = "Audit log for ETL operations and data changes"

  column {
    name     = "LOG_ID"
    type     = "NUMBER(38,0)"
    nullable = false
  }

  column {
    name     = "TIMESTAMP"
    type     = "TIMESTAMP_NTZ"
    nullable = false
  }

  column {
    name     = "SOURCE_SYSTEM"
    type     = "VARCHAR(255)"
    nullable = true
  }

  column {
    name     = "TABLE_NAME"
    type     = "VARCHAR(255)"
    nullable = true
  }

  column {
    name     = "OPERATION"
    type     = "VARCHAR(50)"
    nullable = true
  }

  column {
    name     = "ROWS_AFFECTED"
    type     = "NUMBER(38,0)"
    nullable = true
  }

  column {
    name     = "STATUS"
    type     = "VARCHAR(50)"
    nullable = true
  }

  column {
    name     = "ERROR_MESSAGE"
    type     = "VARCHAR(5000)"
    nullable = true
  }

  column {
    name     = "METADATA"
    type     = "VARIANT"
    nullable = true
  }

  depends_on = [snowflake_schema.schemas]
}

# Example: Data quality checks table
resource "snowflake_table" "data_quality_checks" {
  count = contains([for s in var.schemas : s.name], "LOGS") ? 1 : 0

  database = snowflake_database.main.name
  schema   = "LOGS"
  name     = "DATA_QUALITY_CHECKS"
  comment  = "Track data quality validations"

  column {
    name     = "CHECK_ID"
    type     = "NUMBER(38,0)"
    nullable = false
  }

  column {
    name     = "CHECK_TIMESTAMP"
    type     = "TIMESTAMP_NTZ"
    nullable = false
  }

  column {
    name     = "TABLE_NAME"
    type     = "VARCHAR(255)"
    nullable = false
  }

  column {
    name     = "CHECK_TYPE"
    type     = "VARCHAR(100)"
    nullable = false
  }

  column {
    name     = "CHECK_RESULT"
    type     = "VARCHAR(50)"
    nullable = false
  }

  column {
    name     = "ROWS_CHECKED"
    type     = "NUMBER(38,0)"
    nullable = true
  }

  column {
    name     = "ROWS_FAILED"
    type     = "NUMBER(38,0)"
    nullable = true
  }

  column {
    name     = "DETAILS"
    type     = "VARIANT"
    nullable = true
  }

  depends_on = [snowflake_schema.schemas]
}
