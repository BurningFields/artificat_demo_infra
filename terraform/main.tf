data "archive_file" "lambda_layer" {
  type        = "zip"
  source_dir  = "${path.module}/../lambda/layers/pydantic"
  output_path = "${path.module}/lambda_layer.zip"
}

data "archive_file" "lambda_function" {
  type        = "zip"
  source_dir  = "${path.module}/../lambda/src"
  output_path = "${path.module}/lambda_function.zip"
}

resource "aws_iam_role" "lambda_execution_role" {
  name = "${var.lambda_function_name}-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_layer_version" "pydantic_layer" {
  filename            = data.archive_file.lambda_layer.output_path
  layer_name          = var.lambda_layer_name
  compatible_runtimes = ["python3.11", "python3.10", "python3.9"]
  source_code_hash    = data.archive_file.lambda_layer.output_base64sha256

  description = "Lambda layer containing Pydantic library"
}

resource "aws_lambda_function" "demo_function" {
  filename         = data.archive_file.lambda_function.output_path
  function_name    = var.lambda_function_name
  role            = aws_iam_role.lambda_execution_role.arn
  handler         = "lambda_function.lambda_handler"
  source_code_hash = data.archive_file.lambda_function.output_base64sha256
  runtime         = "python3.11"
  timeout         = 30
  memory_size     = 256

  layers = [aws_lambda_layer_version.pydantic_layer.arn]

  environment {
    variables = {
      ENVIRONMENT = var.environment
    }
  }

  tags = {
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
