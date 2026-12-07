#!/usr/bin/env bash
# One-command UX self-diagnosis loop: record the app's own UI, audit it, apply the
# suggested fixes, re-audit, and open the dashboard. (No vision-LLM key needed.)
set -e
cd "$(dirname "$0")/../uxaudit"
node shoot.js
node harness/run.js --iterate
node build_dashboard.js
echo
echo "Open dashboard.html in a browser, or run: node shoot.js to view shots/."
