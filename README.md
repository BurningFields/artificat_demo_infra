# artificat_demo_infra
Infrastructure that demonstrates the infrastructure improvements

## Overview

This repository contains Terraform infrastructure code to deploy an AWS Lambda function with a Lambda Layer containing the Pydantic library. The infrastructure is automatically deployed to AWS using GitHub Actions.

## Architecture

The infrastructure includes:

- **AWS Lambda Function**: A Python 3.11 Lambda function that uses Pydantic for data validation
- **AWS Lambda Layer**: A Lambda layer containing the Pydantic library and its dependencies
- **IAM Role**: Execution role for the Lambda function with basic execution permissions
- **GitHub Actions**: Automated deployment pipeline

## Prerequisites

- AWS Account with appropriate permissions
- GitHub repository with the following secrets configured:
  - `AWS_ACCESS_KEY_ID`: AWS access key ID
  - `AWS_SECRET_ACCESS_KEY`: AWS secret access key
- Terraform >= 1.0
- Python 3.11

## Project Structure

```
.
├── .github/
│   └── workflows/
│       └── deploy.yml          # GitHub Actions workflow for deployment
├── lambda/
│   ├── src/
│   │   └── lambda_function.py  # Lambda function code
│   └── layers/
│       └── pydantic/
│           ├── requirements.txt # Python dependencies for layer
│           ├── build_layer.sh  # Script to build the layer
│           └── python/         # (generated) Layer dependencies
└── terraform/
    ├── provider.tf             # AWS provider configuration
    ├── variables.tf            # Input variables
    ├── main.tf                 # Main Terraform resources
    └── outputs.tf              # Output values
```

## Local Development

### Building the Lambda Layer

To build the Lambda layer locally:

```bash
cd lambda/layers/pydantic
bash build_layer.sh
```

This will install Pydantic and its dependencies into the `python/` directory.

### Deploying with Terraform

1. Build the Lambda layer (see above)

2. Initialize Terraform:
```bash
cd terraform
terraform init
```

3. Review the planned changes:
```bash
terraform plan
```

4. Apply the infrastructure:
```bash
terraform apply
```

### Customizing Variables

You can customize the deployment by creating a `terraform.tfvars` file:

```hcl
aws_region           = "us-west-2"
lambda_function_name = "my-custom-lambda"
lambda_layer_name    = "my-pydantic-layer"
environment          = "production"
```

## GitHub Actions Deployment

The repository includes a GitHub Actions workflow that automatically:

1. Builds the Lambda layer with Pydantic
2. Runs Terraform format checks
3. Initializes and validates Terraform
4. Creates a Terraform plan
5. On merge to `main` branch: Applies the infrastructure changes

### Setting up GitHub Secrets

Configure the following secrets in your GitHub repository:

1. Go to Settings → Secrets and variables → Actions
2. Add the following repository secrets:
   - `AWS_ACCESS_KEY_ID`
   - `AWS_SECRET_ACCESS_KEY`

### Triggering Deployment

The workflow runs automatically on:
- Push to `main` branch (applies changes)
- Pull requests to `main` branch (plan only)
- Manual trigger via workflow dispatch

## Lambda Function Usage

The deployed Lambda function validates incoming data using Pydantic models.

### Example Request

```json
{
  "body": {
    "name": "John Doe",
    "email": "john.doe@example.com",
    "age": 30
  }
}
```

### Example Response (Success)

```json
{
  "success": true,
  "message": "User data validated successfully",
  "data": {
    "name": "John Doe",
    "email": "john.doe@example.com",
    "age": 30,
    "validated": true
  }
}
```

### Example Response (Validation Error)

```json
{
  "success": false,
  "message": "Validation failed",
  "data": {
    "errors": [
      {
        "loc": ["email"],
        "msg": "value is not a valid email address",
        "type": "value_error.email"
      }
    ]
  }
}
```

## Testing the Lambda Function

After deployment, you can test the function using AWS CLI:

```bash
aws lambda invoke \
  --function-name demo-lambda-function \
  --payload '{"body": {"name": "John Doe", "email": "john@example.com", "age": 30}}' \
  response.json

cat response.json
```

## Outputs

After successful deployment, Terraform will output:

- `lambda_function_arn`: ARN of the deployed Lambda function
- `lambda_function_name`: Name of the Lambda function
- `lambda_layer_arn`: ARN of the Lambda layer
- `lambda_layer_version`: Version number of the Lambda layer

## Clean Up

To destroy the infrastructure:

```bash
cd terraform
terraform destroy
```

## License

This project is for demonstration purposes.
