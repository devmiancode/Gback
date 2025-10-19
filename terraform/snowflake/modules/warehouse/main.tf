# Warehouse Module - Compute resources for queries and ETL

resource "snowflake_warehouse" "main" {
  name    = var.warehouse_name
  comment = "Main warehouse for ${var.environment} - ETL and Analytics workloads"

  # Size configuration
  warehouse_size = var.warehouse_size

  # Auto-suspend and auto-resume
  auto_suspend = var.auto_suspend
  auto_resume  = var.auto_resume

  # Multi-cluster configuration (for scaling)
  max_cluster_count = var.max_cluster_count
  min_cluster_count = var.min_cluster_count
  scaling_policy    = var.scaling_policy

  # Query acceleration
  enable_query_acceleration     = var.enable_query_acceleration
  query_acceleration_max_scale_factor = var.query_acceleration_max_scale_factor

  # Resource monitoring
  resource_monitor = var.resource_monitor

  # Initial state
  initially_suspended = var.initially_suspended
}

# Separate warehouse for ETL workloads (optional)
resource "snowflake_warehouse" "etl" {
  count = var.create_separate_etl_warehouse ? 1 : 0

  name    = "${var.warehouse_name}_ETL"
  comment = "Dedicated ETL warehouse for ${var.environment}"

  warehouse_size = var.etl_warehouse_size
  auto_suspend   = 60  # Suspend faster for ETL jobs
  auto_resume    = true

  max_cluster_count = 1
  min_cluster_count = 1

  initially_suspended = true
}

# Separate warehouse for Analytics/BI (optional)
resource "snowflake_warehouse" "analytics" {
  count = var.create_separate_analytics_warehouse ? 1 : 0

  name    = "${var.warehouse_name}_ANALYTICS"
  comment = "Dedicated Analytics warehouse for ${var.environment}"

  warehouse_size = var.analytics_warehouse_size
  auto_suspend   = 300  # Keep alive longer for interactive queries
  auto_resume    = true

  # Multi-cluster for concurrent users
  max_cluster_count = var.analytics_max_cluster_count
  min_cluster_count = 1
  scaling_policy    = "STANDARD"

  initially_suspended = true
}
