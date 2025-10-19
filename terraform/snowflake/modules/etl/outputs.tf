# Outputs for ETL Module

output "storage_integration_name" {
  description = "Name of the storage integration"
  value       = var.storage_aws_role_arn != "" ? snowflake_storage_integration.main[0].name : null
}

output "storage_integration_external_id" {
  description = "External ID for AWS IAM trust policy"
  value       = var.storage_aws_role_arn != "" ? snowflake_storage_integration.main[0].storage_aws_external_id : null
  sensitive   = true
}

output "storage_integration_user_arn" {
  description = "ARN of Snowflake user for S3 access"
  value       = var.storage_aws_role_arn != "" ? snowflake_storage_integration.main[0].storage_aws_iam_user_arn : null
}

output "file_format_names" {
  description = "Names of created file formats"
  value       = [for ff in snowflake_file_format.formats : ff.name]
}

output "stage_names" {
  description = "Names of created stages"
  value       = [for stage in snowflake_stage.stages : stage.name]
}

output "pipe_names" {
  description = "Names of created pipes"
  value       = [for pipe in snowflake_pipe.pipes : pipe.name]
}

output "pipe_notification_channels" {
  description = "SNS topic ARNs for pipe notifications"
  value       = { for k, pipe in snowflake_pipe.pipes : k => pipe.notification_channel }
}

output "stream_names" {
  description = "Names of created streams"
  value       = [for stream in snowflake_stream.streams : stream.name]
}

output "task_names" {
  description = "Names of created tasks"
  value       = [for task in snowflake_task.tasks : task.name]
}
