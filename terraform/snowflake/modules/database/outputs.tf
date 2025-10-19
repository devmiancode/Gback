# Outputs for Database Module

output "database_name" {
  description = "Name of the created database"
  value       = snowflake_database.main.name
}

output "database_id" {
  description = "ID of the created database"
  value       = snowflake_database.main.id
}

output "schema_names" {
  description = "List of created schema names"
  value       = [for schema in snowflake_schema.schemas : schema.name]
}

output "schema_full_names" {
  description = "Map of schema keys to full qualified names"
  value       = { for k, schema in snowflake_schema.schemas : k => "${snowflake_database.main.name}.${schema.name}" }
}
