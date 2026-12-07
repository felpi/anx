# Sereno backend — AppSync + DynamoDB + S3 + Cognito + Lambdas (content pipeline,
# entitlements, UX audit, RevenueCat webhook). One `make apply ENV=dev` stands it up.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
  # Backend: S3 state + dynamo lock per environment.
  backend "s3" {
    bucket         = "sereno-terraform-state"
    key            = "backend/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}

provider "aws" {
  region         = var.region
  default_tags = { project = "sereno", environment = var.env }
}

# ---- Content media bucket (ElevenLabs audio, AI video, UX frames) ----
resource "aws_s3_bucket" "content" {
  bucket = "${var.env}-sereno-content-media"
  versioning { enabled = true }

  server_side_encryption_configuration {
    rule { apply_server_side_encryption_by_default { sse_algorithm = "AES256" } }
  }
}
resource "aws_s3_bucket_policy" "content" {
  bucket = aws_s3_bucket.content.id
  policy = file("${path.module}/../s3/bucket-policy.json")
}
# UX audit frames auto-expire; media never deleted.
resource "aws_s3_bucket_lifecycle_policy" "uxframes" {
  bucket = aws_s3_bucket.content.id
  rule {
    id = "uxframes-expire"   prefix = "frames/uxaudit/"
    expiration { days = 30 }
  }
  rule {
    id = "media-versioning-retain"   prefix = "audio/"   enabled = true
    noncurrent_version_expiration { days = 365 }
  }
}

# ---- Cognito auth (accounts) ----
resource "aws_cognito_user_pool" "users" {
  name = "${var.env}-sereno-users"
  password_policy = { minimum_length = 8 }
}
resource "aws_cognito_user_pool_client" "app" {
  user_pool_id   = aws_cognito_user_pool.users.id
  name           = "SerenoApp"
  explicit_auth_type = "ALLOW_REFRESH_TOKEN_AUTH"
}

# ---- Content tables ----
module "content_table" {
  source = "./modules/content_table"
  name  = "${var.env}-sereno-content"
  env   = var.env
}
module "progress_table" { source = "./modules/progress_table"; name = "${var.env}-sereno-progress"; env = var.env }
module "entitlement_table" { source = "./modules/entitlement"; name = "${var.env}-sereno-entitlement"; env = var.env }
module "uxaudit_table" { source = "./modules/uxaudit"; name = "${var.env}-sereno-uxaudit"; env = var.env }

# ---- AppSync (GraphQL API for content + progress + server-side entitlement) ----
resource "aws_appsync_graphql_api" "api" {
  name           = "${var.env}-sereno-api"
  authentication_type = "API_KEY"   # + AMAZON_COGNITO_USER_POOLS via authorizer
}

# ---- Lambdas (content pipeline + entitlements + UX audit + webhook) ----
# Each handler is in ../lambda/<name>/handler.py, packaged to handler.zip and
# deployed via the lambda functions below.
resource "aws_lambda_function" "elevenlabs_generate" {
  filename        = "../lambda/content-pipeline/elevenlabs_generate/handler.zip"
  function_name   = "${var.env}-content-elevenlabs-generate"
  runtime         = "python3.12"
  handler         = "handler.handler"
  environment { variables = { ELEVENLABS_API_KEY = "ssm:sereno/elevenlabs" } }
}
resource "aws_lambda_function" "video_generate" {
  filename      = "../lambda/content-pipeline/video_generate/handler.zip"
  function_name = "${var.env}-content-video-generate"
  runtime       = "python3.12"
  handler       = "handler.handler"
}
resource "aws_lambda_function" "uxaudit_analyze" {
  filename      = "../lambda/uxaudit_analyze/handler.zip"
  function_name = "${var.env}-uxaudit-analyze"
  runtime       = "python3.12"
  handler       = "handler.handler"
  environment { variables = { VISION_LLM_KEY = "ssm:sereno/vision-llm" } }
}
resource "aws_lambda_function" "revenuecat_webhook" {
  filename      = "../lambda/revenuecat_webhook/handler.zip"
  function_name = "${var.env}-revenuecat-webhook"
  runtime       = "python3.12"
  handler       = "handler.handler"
  environment { variables = { REVENUECAT_WEBHOOK_SECRET = "ssm:sereno/revenuecat-webhook" } }
}
resource "aws_lambda_function" "entitlement_check" {
  filename      = "../lambda/entitlement_check/handler.zip"
  function_name = "${var.env}-entitlement-check"
  runtime       = "python3.12"
  handler       = "handler.handler"
}

# Step Functions stages: author -> generate (elevenlabs/video) -> finalise -> review-gate -> sync.
resource "aws_sfn_activity" "content_pipeline_stages" {
  for_each = toset(["elevenlabs", "video", "finalise", "review-gate", "sync"])
  name     = "${var.env}-cp-${each.value}"
}
