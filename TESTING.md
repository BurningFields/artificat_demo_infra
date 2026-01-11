# Lambda Function Test Examples

This document provides examples for testing the deployed Lambda function.

## Valid Request Examples

### Example 1: Complete User Data
```json
{
  "body": {
    "name": "John Doe",
    "email": "john.doe@example.com",
    "age": 30
  }
}
```

### Example 2: Without Age (Optional Field)
```json
{
  "body": {
    "name": "Jane Smith",
    "email": "jane.smith@example.com"
  }
}
```

## Invalid Request Examples (For Testing Validation)

### Example 3: Invalid Email Format
```json
{
  "body": {
    "name": "John Doe",
    "email": "not-an-email",
    "age": 30
  }
}
```

Expected Response:
```json
{
  "success": false,
  "message": "Validation failed",
  "data": {
    "errors": [
      {
        "type": "string_pattern_mismatch",
        "loc": ["email"],
        "msg": "String should match pattern '^[\\w\\.-]+@[\\w\\.-]+\\.\\w+$'",
        "input": "not-an-email"
      }
    ]
  }
}
```

### Example 4: Missing Required Field
```json
{
  "body": {
    "email": "john@example.com",
    "age": 30
  }
}
```

Expected Response:
```json
{
  "success": false,
  "message": "Validation failed",
  "data": {
    "errors": [
      {
        "type": "missing",
        "loc": ["name"],
        "msg": "Field required"
      }
    ]
  }
}
```

### Example 5: Invalid Age (Negative)
```json
{
  "body": {
    "name": "John Doe",
    "email": "john@example.com",
    "age": -5
  }
}
```

Expected Response:
```json
{
  "success": false,
  "message": "Validation failed",
  "data": {
    "errors": [
      {
        "type": "greater_than_equal",
        "loc": ["age"],
        "msg": "Input should be greater than or equal to 0"
      }
    ]
  }
}
```

## Testing with AWS CLI

After deployment, test the function using:

```bash
# Test with valid data
aws lambda invoke \
  --function-name demo-lambda-function \
  --payload '{"body": {"name": "John Doe", "email": "john@example.com", "age": 30}}' \
  --cli-binary-format raw-in-base64-out \
  response.json

# View the response
cat response.json
```

## Testing with Python boto3

```python
import boto3
import json

lambda_client = boto3.client('lambda', region_name='us-east-1')

# Test payload
payload = {
    "body": {
        "name": "John Doe",
        "email": "john@example.com",
        "age": 30
    }
}

# Invoke the function
response = lambda_client.invoke(
    FunctionName='demo-lambda-function',
    InvocationType='RequestResponse',
    Payload=json.dumps(payload)
)

# Parse and print the response
result = json.loads(response['Payload'].read())
print(json.dumps(result, indent=2))
```
