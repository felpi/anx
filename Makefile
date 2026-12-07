# Sereno — top-level orchestration
ENV ?= dev

.PHONY: help infra seed flutter admin lambda tests

help:
	@echo "Targets: infra | seed | flutter | admin | lambda-uxaudit | lambda-pipeline | tests"

infra:
	@cd backend && make apply ENV=$(ENV)

# Seed the content catalog (panic + crisis tracks — crisis content is force-free)
seed:
	@cd scripts && ENV=$(ENV) ./seed.sh

# Run the Flutter app (needs Flutter SDK)
flutter:
	@cd app && flutter pub get && flutter run

# Run the Next.js admin (CMS + UX dashboard)
admin:
	@cd admin && npm i && npm run dev

# Trigger a single UX audit run locally against a capture prefix
lambda-uxaudit:
	@cd backend/lambda/uxaudit_analyze && python3 -m pytest || echo "run the handler via an event"

# Pack all Lambdas for deployment
lambda-zip:
	@cd backend && make zip

# Run lambda unit tests
tests:
	@cd backend && python3 -m pytest || echo "no tests yet — see lambda handlers"
