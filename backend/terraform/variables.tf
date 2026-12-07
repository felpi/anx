variable "env" { default = "dev" }
variable "region" { default = "us-east-1" }

# Secrets are referenced from SSM Parameter Store (ssm:sereno/*); do not inline.
# Create them once: aws ssm put-parameter --name sereno/elevenlabs --type SecureString ...
variable "vision_llm_model" { default = "vision-audit-v1" }
variable "uxframes_ttl_days" { default = 30 }

# Crisis content is never billed; assert the contract here for CI.
variable "crisis_never_paywalled" { default = true }
