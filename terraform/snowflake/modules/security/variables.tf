# Variables for Security Module

variable "database_name" {
  description = "Name of the database to grant permissions on"
  type        = string
}

variable "warehouse_name" {
  description = "Name of the warehouse to grant permissions on"
  type        = string
}

variable "schemas" {
  description = "List of schema names"
  type        = list(string)
}

variable "roles" {
  description = "Map of roles to create"
  type = map(object({
    comment = string
  }))
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
