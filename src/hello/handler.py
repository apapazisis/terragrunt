import json
import os


def lambda_handler(event, context):
    return {
        "statusCode": 200,
        "body": json.dumps(
            {
                "message": "Hello from Lambda",
                "environment": os.environ.get("ENVIRONMENT", "unknown"),
            }
        ),
    }
