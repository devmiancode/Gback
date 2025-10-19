# Variables for Snowflake Terraform Configuration

# ============================================================
# Snowflake Connection Variables
# ============================================================

variable "snowflake_account" {
  description = "Snowflake account identifier (e.g., ABC12345)"
  type        = string
}

variable "snowflake_user" {
  description = "Snowflake user for Terraform operations"
  type        = string
}

variable "snowflake_password" {
  description = "Snowflake user password"
  type        = string
  sensitive   = true
}

variable "snowflake_role" {
  description = "Snowflake role for Terraform operations"
  type        = string
  default     = "ACCOUNTADMIN"
}

variable "snowflake_region" {
  description = "Snowflake region"
  type        = string
  default     = "us-east-1"
}

# ============================================================
# Environment and Tagging
# ============================================================

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}

# ============================================================
# Data Warehouse Configuration
# ============================================================

variable "warehouse_name" {
  description = "Name of the Snowflake warehouse"
  type        = string
  default     = "GRUPOMEDIOS_WH"
}

variable "warehouse_size" {
  description = "Size of the warehouse (X-SMALL, SMALL, MEDIUM, LARGE, X-LARGE, etc.)"
  type        = string
  default     = "SMALL"
  validation {
    condition     = contains(["X-SMALL", "SMALL", "MEDIUM", "LARGE", "X-LARGE", "2X-LARGE", "3X-LARGE", "4X-LARGE"], var.warehouse_size)
    error_message = "Invalid warehouse size."
  }
}

variable "auto_suspend" {
  description = "Time in seconds before warehouse auto-suspends (60-86400)"
  type        = number
  default     = 300
}

variable "auto_resume" {
  description = "Whether to auto-resume the warehouse"
  type        = bool
  default     = true
}

# ============================================================
# Database Configuration
# ============================================================

variable "database_name" {
  description = "Name of the Snowflake database"
  type        = string
  default     = "GRUPOMEDIOS_DB"
}

variable "database_schemas" {
  description = "List of schemas to create in the database"
  type = map(object({
    name    = string
    comment = string
  }))
  default = {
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
}

# ============================================================
# ETL Configuration
# ============================================================

variable "storage_integration_name" {
  description = "Name for the storage integration"
  type        = string
  default     = "GRUPOMEDIOS_S3_INTEGRATION"
}

variable "storage_aws_role_arn" {
  description = "AWS IAM role ARN for Snowflake access to S3"
  type        = string
  default     = ""
}

variable "storage_allowed_locations" {
  description = "List of allowed S3 locations for storage integration"
  type        = list(string)
  default     = []
}

variable "etl_stages" {
  description = "Configuration for ETL stages"
  type = map(object({
    schema      = string
    url         = string
    file_format = string
    comment     = string
  }))
  default = {
    raw_data_stage = {
      schema      = "RAW"
      url         = "s3://your-bucket/raw/"
      file_format = "CSV_FORMAT"
      comment     = "Stage for raw CSV data ingestion"
    }
    json_stage = {
      schema      = "RAW"
      url         = "s3://your-bucket/json/"
      file_format = "JSON_FORMAT"
      comment     = "Stage for JSON data ingestion"
    }
  }
}

variable "file_formats" {
  description = "File format configurations for ETL"
  type = map(object({
    schema          = string
    format_type     = string
    compression     = string
    field_delimiter = optional(string)
    skip_header     = optional(number)
    null_if         = optional(list(string))
    comment         = string
  }))
  default = {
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
}

# ============================================================
# Security Configuration
# ============================================================

variable "security_roles" {
  description = "Roles to create and their permissions"
  type = map(object({
    comment = string
  }))
  default = {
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
}
