# Production Environment Configuration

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

environment = "prod"

tags = {
  Environment = "prod"
  ManagedBy   = "Terraform"
  Project     = "GrupoMedios"
  Team        = "DataEngineering"
  CostCenter  = "Analytics"
}

# ============================================================
# Warehouse Configuration
# ============================================================

warehouse_name = "GRUPOMEDIOS_PROD_WH"
warehouse_size = "MEDIUM"   # Larger size for production
auto_suspend   = 300        # 5 minutes
auto_resume    = true

# ============================================================
# Database Configuration
# ============================================================

database_name = "GRUPOMEDIOS_PROD_DB"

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

storage_integration_name = "GRUPOMEDIOS_PROD_S3_INTEGRATION"

# Set these values based on your S3 setup
storage_aws_role_arn = ""  # Example: "arn:aws:iam::123456789012:role/snowflake-prod-role"

storage_allowed_locations = [
  # Example: "s3://grupomedios-prod-data/raw/",
  # Example: "s3://grupomedios-prod-data/staging/"
]

etl_stages = {
  raw_csv_stage = {
    schema      = "RAW"
    url         = ""  # Example: "s3://grupomedios-prod-data/raw/csv/"
    file_format = "CSV_FORMAT"
    comment     = "Stage for raw CSV data ingestion"
  }
  raw_json_stage = {
    schema      = "RAW"
    url         = ""  # Example: "s3://grupomedios-prod-data/raw/json/"
    file_format = "JSON_FORMAT"
    comment     = "Stage for JSON data ingestion"
  }
  raw_parquet_stage = {
    schema      = "RAW"
    url         = ""  # Example: "s3://grupomedios-prod-data/raw/parquet/"
    file_format = "PARQUET_FORMAT"
    comment     = "Stage for Parquet data ingestion"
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
  GRUPOMEDIOS_ETL_ROLE = {
    comment = "Role for ETL processes"
  }
  GRUPOMEDIOS_ANALYTICS_ROLE = {
    comment = "Role for analytics and BI tools"
  }
  GRUPOMEDIOS_READ_ONLY_ROLE = {
    comment = "Read-only role for reports"
  }
}
