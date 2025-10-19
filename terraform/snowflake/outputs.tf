# Outputs for Snowflake Terraform Configuration

# ============================================================
# Warehouse Outputs
# ============================================================

output "warehouse_name" {
  description = "Name of the created warehouse"
  value       = module.warehouse.warehouse_name
}

output "warehouse_size" {
  description = "Size of the warehouse"
  value       = module.warehouse.warehouse_size
}

# ============================================================
# Database Outputs
# ============================================================

output "database_name" {
  description = "Name of the created database"
  value       = module.database.database_name
}

output "schema_names" {
  description = "List of created schema names"
  value       = module.database.schema_names
}

# ============================================================
# ETL Outputs - DISABLED
# ============================================================

# output "storage_integration_name" {
#   description = "Name of the storage integration"
#   value       = module.etl.storage_integration_name
# }

# output "storage_integration_external_id" {
#   description = "External ID for AWS IAM role trust relationship"
#   value       = module.etl.storage_integration_external_id
#   sensitive   = true
# }

# output "storage_integration_user_arn" {
#   description = "ARN of Snowflake user for S3 access"
#   value       = module.etl.storage_integration_user_arn
# }

# output "stage_names" {
#   description = "Names of created stages"
#   value       = module.etl.stage_names
# }

# output "file_format_names" {
#   description = "Names of created file formats"
#   value       = module.etl.file_format_names
# }

# ============================================================
# Security Outputs - DISABLED
# ============================================================

# output "role_names" {
#   description = "List of created role names"
#   value       = module.security.role_names
# }

# ============================================================
# Connection Information
# ============================================================

output "connection_info" {
  description = "Connection information for applications"
  value = {
    account   = var.snowflake_account
    warehouse = module.warehouse.warehouse_name
    database  = module.database.database_name
    schemas   = module.database.schema_names
    region    = var.snowflake_region
  }
}
