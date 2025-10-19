# ETL Module - Stages, Pipes, Tasks, and Streams for data ingestion

# ============================================================
# Storage Integration - Connect Snowflake to S3/Cloud Storage
# ============================================================

resource "snowflake_storage_integration" "main" {
  count = var.storage_aws_role_arn != "" ? 1 : 0

  name    = var.storage_integration_name
  comment = "Storage integration for ETL data ingestion from S3"

  type = "EXTERNAL_STAGE"

  enabled = true

  storage_allowed_locations = var.storage_allowed_locations
  storage_blocked_locations = var.storage_blocked_locations

  storage_provider         = "S3"
  storage_aws_role_arn     = var.storage_aws_role_arn
  storage_aws_object_acl   = "bucket-owner-full-control"
}

# ============================================================
# File Formats - Define how to parse incoming data
# ============================================================

resource "snowflake_file_format" "formats" {
  for_each = var.file_formats

  database = var.database_name
  schema   = each.value.schema
  name     = each.key
  comment  = each.value.comment

  format_type = each.value.format_type
  compression = each.value.compression

  # CSV-specific options
  field_delimiter            = try(each.value.field_delimiter, null)
  skip_header                = try(each.value.skip_header, null)
  null_if                    = try(each.value.null_if, null)
  field_optionally_enclosed_by = try(each.value.field_optionally_enclosed_by, null)

  # JSON-specific options
  strip_outer_array = each.value.format_type == "JSON" ? try(each.value.strip_outer_array, false) : null

  # Common options
  trim_space = try(each.value.trim_space, false)
  error_on_column_count_mismatch = try(each.value.error_on_column_count_mismatch, true)
}

# ============================================================
# Stages - Landing zones for data files
# ============================================================

resource "snowflake_stage" "stages" {
  for_each = var.stages

  database = var.database_name
  schema   = each.value.schema
  name     = each.key
  comment  = each.value.comment

  url = each.value.url

  storage_integration = var.storage_aws_role_arn != "" ? snowflake_storage_integration.main[0].name : null

  file_format = "format_name = ${var.database_name}.${each.value.schema}.${each.value.file_format}"

  depends_on = [snowflake_file_format.formats]
}

# ============================================================
# Snowpipes - Automated data ingestion
# ============================================================

resource "snowflake_pipe" "pipes" {
  for_each = var.pipes

  database = var.database_name
  schema   = each.value.schema
  name     = each.key
  comment  = each.value.comment

  copy_statement = each.value.copy_statement

  auto_ingest = each.value.auto_ingest

  # AWS SNS topic for auto-ingest notifications
  aws_sns_topic_arn = try(each.value.aws_sns_topic_arn, null)

  depends_on = [snowflake_stage.stages]
}

# ============================================================
# Streams - Change Data Capture for incremental processing
# ============================================================

resource "snowflake_stream" "streams" {
  for_each = var.streams

  database = var.database_name
  schema   = each.value.schema
  name     = each.key
  comment  = each.value.comment

  on_table = "${var.database_name}.${each.value.schema}.${each.value.table_name}"

  append_only = try(each.value.append_only, false)
  show_initial_rows = try(each.value.show_initial_rows, false)
}

# ============================================================
# Tasks - Scheduled ETL jobs
# ============================================================

resource "snowflake_task" "tasks" {
  for_each = var.tasks

  database  = var.database_name
  schema    = each.value.schema
  name      = each.key
  comment   = each.value.comment

  warehouse = var.warehouse_name

  sql_statement = each.value.sql_statement

  # Scheduling
  enabled = try(each.value.enabled, false)

  schedule = try(each.value.schedule, null)

  # If this task depends on another task
  after = try(each.value.after, null)

  # Conditional execution based on stream
  when = try(each.value.when, null)

  # Session parameters
  session_parameters = try(each.value.session_parameters, {})

  # User task managed initial warehouse size
  user_task_managed_initial_warehouse_size = try(each.value.user_task_managed_initial_warehouse_size, null)
}

# ============================================================
# Example: Common ETL Task Patterns
# ============================================================

# Task to load data from stage to RAW table
resource "snowflake_task" "load_raw_data" {
  count = var.create_example_tasks ? 1 : 0

  database = var.database_name
  schema   = "RAW"
  name     = "LOAD_RAW_DATA_DAILY"
  comment  = "Daily task to load new data from stage to raw tables"

  warehouse = var.warehouse_name

  schedule = "USING CRON 0 2 * * * UTC"  # Run at 2 AM UTC daily

  sql_statement = <<-SQL
    -- Example: Copy data from stage
    -- COPY INTO RAW.YOUR_TABLE
    -- FROM @RAW.YOUR_STAGE
    -- FILE_FORMAT = (FORMAT_NAME = 'CSV_FORMAT')
    -- ON_ERROR = 'CONTINUE';

    SELECT 'Task placeholder - customize with your COPY INTO statement';
  SQL

  enabled = false  # Start disabled, enable after customization

  session_parameters = {
    QUERY_TAG = "ETL_LOAD_RAW"
  }
}

# Task to transform data from RAW to STAGING
resource "snowflake_task" "transform_to_staging" {
  count = var.create_example_tasks ? 1 : 0

  database = var.database_name
  schema   = "STAGING"
  name     = "TRANSFORM_RAW_TO_STAGING"
  comment  = "Transform data from RAW to STAGING"

  warehouse = var.warehouse_name

  # Run after the raw load task completes
  after = var.create_example_tasks ? snowflake_task.load_raw_data[0].name : null

  sql_statement = <<-SQL
    -- Example: Transform and load to staging
    -- INSERT INTO STAGING.YOUR_TABLE
    -- SELECT
    --   column1,
    --   UPPER(column2) as column2,
    --   CURRENT_TIMESTAMP() as processed_at
    -- FROM RAW.YOUR_TABLE
    -- WHERE processed_at > (SELECT MAX(processed_at) FROM STAGING.YOUR_TABLE);

    SELECT 'Task placeholder - customize with your transformation logic';
  SQL

  enabled = false

  session_parameters = {
    QUERY_TAG = "ETL_TRANSFORM_STAGING"
  }
}

# Task to create analytics views
resource "snowflake_task" "create_analytics_views" {
  count = var.create_example_tasks ? 1 : 0

  database = var.database_name
  schema   = "ANALYTICS"
  name     = "CREATE_ANALYTICS_VIEWS"
  comment  = "Create/refresh analytics views from staging data"

  warehouse = var.warehouse_name

  after = var.create_example_tasks ? snowflake_task.transform_to_staging[0].name : null

  sql_statement = <<-SQL
    -- Example: Create or replace analytics view
    -- CREATE OR REPLACE VIEW ANALYTICS.YOUR_VIEW AS
    -- SELECT
    --   date_column,
    --   category,
    --   SUM(amount) as total_amount,
    --   COUNT(*) as record_count
    -- FROM STAGING.YOUR_TABLE
    -- GROUP BY date_column, category;

    SELECT 'Task placeholder - customize with your analytics logic';
  SQL

  enabled = false

  session_parameters = {
    QUERY_TAG = "ETL_ANALYTICS"
  }
}
