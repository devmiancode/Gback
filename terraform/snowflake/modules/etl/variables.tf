# Variables for ETL Module

variable "database_name" {
  description = "Name of the database"
  type        = string
}

variable "warehouse_name" {
  description = "Name of the warehouse for ETL tasks"
  type        = string
}

# ============================================================
# Storage Integration Variables
# ============================================================

variable "storage_integration_name" {
  description = "Name of the storage integration"
  type        = string
}

variable "storage_aws_role_arn" {
  description = "AWS IAM role ARN for Snowflake access"
  type        = string
  default     = ""
}

variable "storage_allowed_locations" {
  description = "List of allowed storage locations"
  type        = list(string)
  default     = []
}

variable "storage_blocked_locations" {
  description = "List of blocked storage locations"
  type        = list(string)
  default     = []
}

# ============================================================
# File Format Variables
# ============================================================

variable "file_formats" {
  description = "Map of file formats to create"
  type = map(object({
    schema                         = string
    format_type                    = string
    compression                    = string
    field_delimiter                = optional(string)
    skip_header                    = optional(number)
    null_if                        = optional(list(string))
    field_optionally_enclosed_by   = optional(string)
    strip_outer_array              = optional(bool)
    trim_space                     = optional(bool)
    error_on_column_count_mismatch = optional(bool)
    comment                        = string
  }))
  default = {}
}

# ============================================================
# Stage Variables
# ============================================================

variable "stages" {
  description = "Map of stages to create"
  type = map(object({
    schema      = string
    url         = string
    file_format = string
    comment     = string
  }))
  default = {}
}

# ============================================================
# Pipe Variables
# ============================================================

variable "pipes" {
  description = "Map of pipes for automated ingestion"
  type = map(object({
    schema            = string
    copy_statement    = string
    auto_ingest       = bool
    aws_sns_topic_arn = optional(string)
    comment           = string
  }))
  default = {}
}

# ============================================================
# Stream Variables
# ============================================================

variable "streams" {
  description = "Map of streams for CDC"
  type = map(object({
    schema            = string
    table_name        = string
    append_only       = optional(bool)
    show_initial_rows = optional(bool)
    comment           = string
  }))
  default = {}
}

# ============================================================
# Task Variables
# ============================================================

variable "tasks" {
  description = "Map of tasks for scheduled ETL"
  type = map(object({
    schema                                   = string
    sql_statement                            = string
    schedule                                 = optional(string)
    after                                    = optional(string)
    when                                     = optional(string)
    enabled                                  = optional(bool)
    session_parameters                       = optional(map(string))
    user_task_managed_initial_warehouse_size = optional(string)
    comment                                  = string
  }))
  default = {}
}

variable "create_example_tasks" {
  description = "Create example ETL tasks as templates"
  type        = bool
  default     = false
}

# ============================================================
# Common Variables
# ============================================================

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
