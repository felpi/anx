# Shared helpers for the Sereno Lambdas.
import os, json, boto3
from typing import Any

s3        = boto3.client("s3")
ddb       = boto3.resource("dynamodb")
table     = os.environ.get("TABLE_NAME") or "dev-sereno-content"
content   = ddb.Table(table)

def ok(payload: Any, status: int = 200):
    """Standard REST-ish 200 body (works for AppSync HTTP/lambda + webhook)."""
    return {"statusCode": status, "body": json.dumps(payload)}

def load_ssm(name: str) -> str:
    client = boto3.client("ssm")
    return client.get_parameter(Name=name, WithDecryption=True)["Parameter"]["Value"]
