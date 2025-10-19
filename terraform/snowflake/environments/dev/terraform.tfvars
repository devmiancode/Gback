# Development Environment Configuration

# ============================================================
# Snowflake Connection (Use environment variables for sensitive data)
# export TF_VAR_snowflake_account="your_account"
# export TF_VAR_snowflake_user="your_user"
# export TF_VAR_snowflake_password="your_password"
# ============================================================

snowflake_region = "us-east-1"
snowflake_role   = "ACCOUNTADMIN"

# ============================================================
# Environment
# ============================================================

environment = "dev"

tags = {
  Environment = "dev"
  ManagedBy   = "Terraform"
  Project     = "GrupoMedios"
  Team        = "DataEngineering"
}

# ============================================================
# Warehouse Configuration
# ============================================================

warehouse_name = "GRUPOMEDIOS_DEV_WH"
warehouse_size = "X-SMALL"  # Smaller size for dev
auto_suspend   = 60         # Suspend quickly in dev to save costs
auto_resume    = true

# ============================================================
# Database Configuration
# ============================================================

database_name = "GRUPOMEDIOS_DEV_DB"

database_schemas = {
  raw = {
    name    = "RAW"
    comment = "Raw data landing zone for ETL ingestion"
  }
  staging = {
    name    = "STAGING"
    comment = "Staging area for data transformation"
  }
  analytics = {
    name    = "ANALYTICS"
    comment = "Analytics-ready data for reporting"
  }
  logs = {
    name    = "LOGS"
    comment = "Application and ETL logs"
  }
}

# ============================================================
# ETL Configuration
# ============================================================

storage_integration_name = "GRUPOMEDIOS_DEV_S3_INTEGRATION"

# Set these values based on your S3 setup
storage_aws_role_arn = ""  # Example: "arn:aws:iam::123456789012:role/snowflake-dev-role"

storage_allowed_locations = [
  # Example: "s3://grupomedios-dev-data/raw/",
  # Example: "s3://grupomedios-dev-data/staging/"
]

etl_stages = {
  raw_csv_stage = {
    schema      = "RAW"
    url         = ""  # Example: "s3://grupomedios-dev-data/raw/csv/"
    file_format = "CSV_FORMAT"
    comment     = "Stage for raw CSV data ingestion"
  }
  raw_json_stage = {
    schema      = "RAW"
    url         = ""  # Example: "s3://grupomedios-dev-data/raw/json/"
    file_format = "JSON_FORMAT"
    comment     = "Stage for JSON data ingestion"
  }
}

file_formats = {
  CSV_FORMAT = {
    schema          = "RAW"
    format_type     = "CSV"
    compression     = "AUTO"
    field_delimiter = ","
    skip_header     = 1
    null_if         = ["NULL", "null", ""]
    comment         = "Standard CSV format with header"
  }
  JSON_FORMAT = {
    schema      = "RAW"
    format_type = "JSON"
    compression = "AUTO"
    comment     = "Standard JSON format"
  }
  PARQUET_FORMAT = {
    schema      = "RAW"
    format_type = "PARQUET"
    compression = "AUTO"
    comment     = "Parquet format for optimized storage"
  }
}

# ============================================================
# Security Configuration
# ============================================================

security_roles = {
  GRUPOMEDIOS_DEV_ETL_ROLE = {
    comment = "Role for ETL processes in development"
  }
  GRUPOMEDIOS_DEV_ANALYTICS_ROLE = {
    comment = "Role for analytics and BI tools in development"
  }
  GRUPOMEDIOS_DEV_READ_ONLY_ROLE = {
    comment = "Read-only role for reports in development"
  }
}
