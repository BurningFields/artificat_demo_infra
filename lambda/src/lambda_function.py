"""
AWS Lambda function demonstrating Pydantic usage.
This function validates incoming data using Pydantic models.
"""
import json
import os
from typing import Optional
from pydantic import BaseModel, Field, ValidationError


class UserRequest(BaseModel):
    """Pydantic model for user request validation."""
    name: str = Field(..., min_length=1, max_length=100, description="User's name")
    email: str = Field(..., pattern=r'^[\w\.-]+@[\w\.-]+\.\w+$', description="User's email")
    age: Optional[int] = Field(None, ge=0, le=150, description="User's age")


class ApiResponse(BaseModel):
    """Pydantic model for API response."""
    success: bool
    message: str
    data: Optional[dict] = None


def lambda_handler(event, context):
    """
    Lambda function handler that validates input using Pydantic.
    
    Args:
        event: Lambda event object containing the request data
        context: Lambda context object
        
    Returns:
        dict: API Gateway compatible response
    """
    print(f"Environment: {os.environ.get('ENVIRONMENT', 'unknown')}")
    print(f"Received event: {json.dumps(event)}")
    
    try:
        # Parse request body
        if isinstance(event.get('body'), str):
            body = json.loads(event['body'])
        else:
            body = event.get('body', event)
        
        # Validate input with Pydantic
        user_request = UserRequest(**body)
        
        # Process validated data
        response_data = {
            "name": user_request.name,
            "email": user_request.email,
            "age": user_request.age,
            "validated": True
        }
        
        # Create response using Pydantic model
        response = ApiResponse(
            success=True,
            message="User data validated successfully",
            data=response_data
        )
        
        return {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json'
            },
            'body': response.model_dump_json()
        }
        
    except ValidationError as e:
        # Handle validation errors
        error_response = ApiResponse(
            success=False,
            message="Validation failed",
            data={"errors": e.errors()}
        )
        
        return {
            'statusCode': 400,
            'headers': {
                'Content-Type': 'application/json'
            },
            'body': error_response.model_dump_json()
        }
        
    except Exception as e:
        # Handle unexpected errors
        error_response = ApiResponse(
            success=False,
            message=f"Internal error: {str(e)}"
        )
        
        return {
            'statusCode': 500,
            'headers': {
                'Content-Type': 'application/json'
            },
            'body': error_response.model_dump_json()
        }
