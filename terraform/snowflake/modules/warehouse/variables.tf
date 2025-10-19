# Variables for Warehouse Module

variable "warehouse_name" {
  description = "Name of the warehouse"
  type        = string
}

variable "warehouse_size" {
  description = "Size of the warehouse"
  type        = string
  default     = "SMALL"
}

variable "auto_suspend" {
  description = "Time in seconds before auto-suspend"
  type        = number
  default     = 300
}

variable "auto_resume" {
  description = "Auto-resume enabled"
  type        = bool
  default     = true
}

variable "max_cluster_count" {
  description = "Maximum number of clusters"
  type        = number
  default     = 1
}

variable "min_cluster_count" {
  description = "Minimum number of clusters"
  type        = number
  default     = 1
}

variable "scaling_policy" {
  description = "Scaling policy (STANDARD or ECONOMY)"
  type        = string
  default     = "STANDARD"
}

variable "enable_query_acceleration" {
  description = "Enable query acceleration"
  type        = bool
  default     = false
}

variable "query_acceleration_max_scale_factor" {
  description = "Max scale factor for query acceleration"
  type        = number
  default     = 8
}

variable "resource_monitor" {
  description = "Resource monitor name"
  type        = string
  default     = null
}

variable "initially_suspended" {
  description = "Start warehouse in suspended state"
  type        = bool
  default     = false
}

variable "create_separate_etl_warehouse" {
  description = "Create a separate warehouse for ETL workloads"
  type        = bool
  default     = false
}

variable "etl_warehouse_size" {
  description = "Size of the ETL warehouse"
  type        = string
  default     = "MEDIUM"
}

variable "create_separate_analytics_warehouse" {
  description = "Create a separate warehouse for analytics"
  type        = bool
  default     = false
}

variable "analytics_warehouse_size" {
  description = "Size of the analytics warehouse"
  type        = string
  default     = "SMALL"
}

variable "analytics_max_cluster_count" {
  description = "Max clusters for analytics warehouse"
  type        = number
  default     = 3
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
