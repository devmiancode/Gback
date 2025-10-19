# Outputs for Security Module

output "role_names" {
  description = "List of created role names"
  value       = [for role in snowflake_role.roles : role.name]
}

output "role_ids" {
  description = "Map of role names to IDs"
  value       = { for k, role in snowflake_role.roles : k => role.id }
}
