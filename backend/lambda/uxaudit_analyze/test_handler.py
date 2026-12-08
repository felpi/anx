"""End-to-end test for the uxaudit_analyze Lambda: it runs the REAL vision model over a
real captured screenshot (and demonstrates the rubric fallback). Run:
  python3 test_handler.py            # real model
  FLEX_RUBRIC_ONLY=1 python3 test_handler.py   # force rubric fallback
"""
import os, sys, json, base64, importlib, pathlib
_here = pathlib.Path(__file__).resolve().parent
# handler.py does `from common import content, ok` — common.py lives in ../lambda-shared/
sys.path.insert(0, str(_here.parent / "lambda-shared"))
sys.path.insert(0, str(_here))

# Lambda runtime provides boto3/requests; for a local run stub them so the import chain
# (handler -> common -> boto3) resolves without installing AWS SDK.
import types
for _mod in ("boto3", "boto3.session"):
    sys.modules.setdefault(_mod, types.ModuleType(_mod))
sys.modules["boto3"].client = lambda *a, **k: None
sys.modules["boto3"].resource = lambda *a, **k: None

h = importlib.import_module("handler")

SHOT = sys.argv[1] if len(sys.argv) > 1 else None
# default to a captured screenshot relative to repo
if not SHOT:
    repo = pathlib.Path(__file__).resolve().parents[3]
    SHOT = str(repo / "uxaudit" / "shots" / "1-Emergency_Panic.png")

def main():
    with open(SHOT, "rb") as f:
        b64 = base64.b64encode(f.read()).decode()
    event = {
        "input": {"run": {
            "runId": "test-1", "locale": "en", "device": "mac",
            "feature": "Emergency/Panic", "intent": "reach crisis help in <=2 taps",
            "frames": [{"b64": b64, "name": pathlib.Path(SHOT).name}],
            "screenModel": {},
        }}
    }
    if os.environ.get("FLEX_RUBRIC_ONLY"):
        # Force the deterministic fallback to verify the loop never dies.
        r = h.rubric_fallback({})
        out = {"usedRealVisionModel": False, "findings": r["findings"], "summary": r["summary"]}
    else:
        raw = h.handler(event, None)
        out = json.loads(raw["body"])
    print(json.dumps(out, indent=2)[:1200])
    print(f"\nRESULT: real_vision_model={out.get('usedRealVisionModel')} "
          f"findings={len(out.get('findings', []))} model={os.environ.get('OPENAI_MODEL','?')}")

if __name__ == "__main__":
    main()
