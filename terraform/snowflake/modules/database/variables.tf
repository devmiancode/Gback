# Variables for Database Module

variable "database_name" {
  description = "Name of the database"
  type        = string
}

variable "comment" {
  description = "Comment for the database"
  type        = string
  default     = "Managed by Terraform"
}

variable "data_retention_days" {
  description = "Number of days to retain time travel data"
  type        = number
  default     = 7
}

variable "schema_data_retention_days" {
  description = "Number of days to retain time travel data for schemas"
  type        = number
  default     = 7
}

variable "is_transient" {
  description = "Whether schemas are transient (no fail-safe, lower cost)"
  type        = bool
  default     = false
}

variable "schemas" {
  description = "Map of schemas to create"
  type = map(object({
    name    = string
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
