# Shared helpers for the Sereno Lambdas.
# (Also importable locally with boto3 stubbed — used by the Lambda tests.)
import os, json
from typing import Any

try:
    import boto3
except Exception:
    boto3 = None

TABLE = os.environ.get("TABLE_NAME") or "dev-sereno-content"

def _ddb_table():
    """Lazily resolve the content table (None if boto3 is unavailable/stubbed for tests)."""
    if boto3 is None:
        return None
    try:
        return boto3.resource("dynamodb").Table(os.environ.get("TABLE_NAME", TABLE))
    except Exception:
        return None

# `content` is a live handle in production; None in local/stub mode.
content = _ddb_table() if boto3 is not None else None
# s3 handle is used by the content-pipeline handlers; None in local/stub mode.
s3 = boto3.client("s3") if boto3 is not None else None

def ok(payload: Any, status: int = 200):
    """Standard REST-ish 200 body (works for AppSync HTTP/lambda + webhook)."""
    return {"statusCode": status, "body": json.dumps(payload)}

def load_ssm(name: str) -> str:
    client = boto3.client("ssm")  # boto3 present in a real Lambda
    return client.get_parameter(Name=name, WithDecryption=True)["Parameter"]["Value"]
