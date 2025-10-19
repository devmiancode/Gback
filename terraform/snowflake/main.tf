# Main Terraform configuration for Snowflake
# This file orchestrates all modules for ETL and Data Warehouse

terraform {
  required_version = ">= 1.0"

  required_providers {
    snowflake = {
      source  = "Snowflake-Labs/snowflake"
      version = "~> 0.100"
    }
  }

  # Uncomment and configure for remote state
  # backend "s3" {
  #   bucket = "your-terraform-state-bucket"
  #   key    = "snowflake/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

# Snowflake Provider Configuration
provider "snowflake" {
  account  = var.snowflake_account
  user     = var.snowflake_user
  password = var.snowflake_password
  role     = var.snowflake_role
}

# Data Warehouse Module - Core infrastructure
module "warehouse" {
  source = "./modules/warehouse"

  warehouse_name = var.warehouse_name
  warehouse_size = var.warehouse_size
  auto_suspend   = var.auto_suspend
  auto_resume    = var.auto_resume

  environment = var.environment
  tags        = var.tags
}

# Database Module - Schema and structure
module "database" {
  source = "./modules/database"

  database_name = var.database_name
  comment       = "GrupoMedios ${var.environment} database"

  schemas = var.database_schemas

  environment = var.environment
  tags        = var.tags
}

# ETL Module - Stages, Pipes, Tasks, and Streams
# TEMPORARILY DISABLED - Provider v0.100 has breaking changes
# TODO: Update to new provider syntax
# module "etl" {
#   source = "./modules/etl"
#
#   database_name  = module.database.database_name
#   warehouse_name = module.warehouse.warehouse_name
#
#   # S3/Cloud storage configuration
#   storage_integration_name = var.storage_integration_name
#   storage_aws_role_arn     = var.storage_aws_role_arn
#   storage_allowed_locations = var.storage_allowed_locations
#
#   # ETL stages configuration
#   stages = var.etl_stages
#
#   # File formats
#   file_formats = var.file_formats
#
#   environment = var.environment
#   tags        = var.tags
#
#   depends_on = [module.database, module.warehouse]
# }

# Security Module - Roles, Users, and Grants
# TEMPORARILY DISABLED - Provider v0.100 has breaking changes
# TODO: Update to new grant resources
# module "security" {
#   source = "./modules/security"
#
#   database_name  = module.database.database_name
#   warehouse_name = module.warehouse.warehouse_name
#   schemas        = module.database.schema_names
#
#   # Role configuration
#   roles = var.security_roles
#
#   environment = var.environment
#   tags        = var.tags
#
#   depends_on = [module.database, module.warehouse]
# }
