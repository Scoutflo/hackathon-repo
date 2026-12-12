resource "aws_cloudwatch_log_group" "s09" {
  name = "/app/orders-api"
  tags = { Name = "orders-api-logs", Scenario = "S09", Env = "prod" }
}
