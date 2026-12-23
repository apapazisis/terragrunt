locals {
  in_vpc = var.vpc_id != null
}

data "aws_partition" "current" {}

# ---------------------------------------------------------------------------------------------------------------------
# CODE PACKAGE: zip the source folder. A code change changes the hash, which triggers a new deployment.
# ---------------------------------------------------------------------------------------------------------------------

data "archive_file" "this" {
  type        = "zip"
  source_dir  = var.source_dir
  output_path = "${path.module}/.build/${var.function_name}.zip"
}

# ---------------------------------------------------------------------------------------------------------------------
# IAM ROLE: what the function is allowed to do
# ---------------------------------------------------------------------------------------------------------------------

resource "aws_iam_role" "this" {
  name = "${var.function_name}-lambda"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = var.tags
}

# Write logs to CloudWatch.
resource "aws_iam_role_policy_attachment" "logs" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Create network interfaces in the VPC subnets.
resource "aws_iam_role_policy_attachment" "vpc" {
  count = local.in_vpc ? 1 : 0

  role       = aws_iam_role.this.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# ---------------------------------------------------------------------------------------------------------------------
# LOGS: created here (not by Lambda) so retention is set and the group is deleted on destroy
# ---------------------------------------------------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "this" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = var.log_retention_days

  tags = var.tags
}

# ---------------------------------------------------------------------------------------------------------------------
# SECURITY GROUP: only when in a VPC. Outbound only, nothing can connect to the function.
# ---------------------------------------------------------------------------------------------------------------------

resource "aws_security_group" "this" {
  count = local.in_vpc ? 1 : 0

  name        = "${var.function_name}-lambda"
  description = "Lambda ${var.function_name}: outbound only"
  vpc_id      = var.vpc_id

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.function_name}-lambda" })
}

# ---------------------------------------------------------------------------------------------------------------------
# FUNCTION
# ---------------------------------------------------------------------------------------------------------------------

resource "aws_lambda_function" "this" {
  function_name = var.function_name
  role          = aws_iam_role.this.arn
  handler       = var.handler
  runtime       = var.runtime
  memory_size   = var.memory_size
  timeout       = var.timeout

  filename         = data.archive_file.this.output_path
  source_code_hash = data.archive_file.this.output_base64sha256

  dynamic "environment" {
    for_each = length(var.environment_variables) > 0 ? [1] : []
    content {
      variables = var.environment_variables
    }
  }

  dynamic "vpc_config" {
    for_each = local.in_vpc ? [1] : []
    content {
      subnet_ids         = var.subnet_ids
      security_group_ids = [aws_security_group.this[0].id]
    }
  }

  tags = var.tags

  depends_on = [
    aws_cloudwatch_log_group.this,
    aws_iam_role_policy_attachment.logs,
    aws_iam_role_policy_attachment.vpc,
  ]
}
