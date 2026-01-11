output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.demo_function.arn
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.demo_function.function_name
}

output "lambda_layer_arn" {
  description = "ARN of the Lambda layer"
  value       = aws_lambda_layer_version.pydantic_layer.arn
}

output "lambda_layer_version" {
  description = "Version of the Lambda layer"
  value       = aws_lambda_layer_version.pydantic_layer.version
}
