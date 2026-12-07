# Sereno backend — stand up the whole cloud in one command per environment.
# Requires: terraform, a configured AWS profile with an allowlisted account.

ENV ?= dev

.PHONY: all apply destroy plan vars secrets lint

help:
	@echo "make apply ENV=dev   | make plan | make destroy | make secrets | make lint"

apply:
	@echo ">> terraform apply -env=$(ENV) (non-interactive)"
	@cd terraform && terraform init -backend=true && \
	   terraform plan -var "env=$(ENV)" -out tf.plan && \
	   terraform apply -auto-approve tf.plan

plan:
	@cd terraform && terraform plan -var "env=$(ENV)"

destroy:
	@cd terraform && terraform destroy -auto-approve -var "env=$(ENV)"

# Pack each Lambda into handler.zip (runtime dependencies vendored, kept small).
zip:
	@find ../lambda -name handler.py -exec dirname {} \; | while read d; do \
	  (cd ../lambda/"$$d" && zip -r handler.zip handler.py requirements.txt -x '*/__pycache__/*' 2>/dev/null); \
	done

# Create the SSM secure parameters the Lambdas reference (you paste the secrets).
secrets:
	@aws ssm put-parameter --name sereno/elevenlabs --type SecureString --value "$${ELEVENLABS_API_KEY}" 2>/dev/null || echo "set ELEVENLABS_API_KEY then re-run"
	@aws ssm put-parameter --name sereno/vision-llm --type SecureString --value "$${VISION_LLM_KEY}" 2>/dev/null || echo "set VISION_LLM_KEY then re-run"
	@aws ssm put-parameter --name sereno/revenuecat-webhook --type SecureString --value "$${RC_WEBHOOK_SECRET}" 2>/dev/null || echo "set RC_WEBHOOK_SECRET then re-run"

lint:
	@cd terraform && terraform fmt -check && terraform validate
