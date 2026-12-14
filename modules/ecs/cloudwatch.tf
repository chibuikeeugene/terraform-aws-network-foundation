resource "aws_cloudwatch_log_group" "payment_api" {
  name = "/ecs/${var.project_name}-${var.environment}-payment-api"
  retention_in_days = 7
  tags = var.tags
}