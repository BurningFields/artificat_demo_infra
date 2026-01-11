variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "demo-lambda-function"
}

variable "lambda_layer_name" {
  description = "Name of the Lambda layer"
  type        = string
  default     = "pydantic-layer"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}
