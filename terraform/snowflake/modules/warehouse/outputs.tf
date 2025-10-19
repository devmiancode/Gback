# Outputs for Warehouse Module

output "warehouse_name" {
  description = "Name of the main warehouse"
  value       = snowflake_warehouse.main.name
}

output "warehouse_size" {
  description = "Size of the warehouse"
  value       = snowflake_warehouse.main.warehouse_size
}

output "etl_warehouse_name" {
  description = "Name of the ETL warehouse (if created)"
  value       = var.create_separate_etl_warehouse ? snowflake_warehouse.etl[0].name : null
}

output "analytics_warehouse_name" {
  description = "Name of the analytics warehouse (if created)"
  value       = var.create_separate_analytics_warehouse ? snowflake_warehouse.analytics[0].name : null
}
