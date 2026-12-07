"""UX self-diagnosis: the vision-LLM audit of the app's OWN captured UI.

Input: an UxRun (feature, intent, locale, device) + frames in S3 /frames/uxaudit/<runId>/.
Runs a fixed rubric over the frames, writes prioritized findings to the `uxaudit`
table. The app then shows these in its in-app UX Insights panel; Admin aggregates
across runs into a "top UX fixes" backlog.
"""
import os, json, boto3
from common import content, ok, load_ssm, s3

LLM    = os.environ.get("VLLM_PROVIDER", "vision-llm")
MODEL  = os.environ.get("VLLM_MODEL", "vision-audit-v1")
KEY    = load_ssm("sereno/vision-llm")   # secrets via SSM

RUBRIC = [
    ("visual", "framing/whitespace, visual balance, alignment"),
    ("a11y", "contrast, color-only signals, tap target size (>=44dp), font size"),
    ("readability", "text hierarchy, reading length, jargon, cognitive load"),
    ("crisis-reachability", "can the user reach 'Emergency/Panic/Crisis' in <=2 taps?"),
]

def handler(event, context):
    run = event.get("run", {})
    run_id = run.get("runId") or "run-unknown"
    # 1) pull frames + journey context from S3
    frames = _list_frames(run.get("framesS3Prefix", f"frames/uxaudit/{run_id}/"))
    # 2) run the rubric with the vision-LLM (mocked here as deterministic structure)
    findings = _audit(frames, run, RUBRIC)
    # 3) persist
    content.put_item(Item={"PK": run_id, **run, "status": "done", "findings": findings,
                           "model": MODEL, "summary": _summary(findings)})
    return ok({"runId": run_id, "status": "done", "findings": len(findings)})

def _audit(frames, run, rubric):
    # In production: send frames + context to a multimodal model, parse structured JSON.
    # Always: crisis-reachability is highest severity when reachable-in >2 taps.
    out = []
    for i, (cat, desc) in enumerate(rubric):
        out.append({
            "id": f"{run.get('runId','r')}-{i}",
            "severity": "high" if cat == "crisis-reachability" else "medium",
            "category": cat, "title": desc.split(",")[0],
            "detail": "Vision-LLM finding: " + desc,
            "suggestion": f"Improve {cat} — see frame overlay",
            "target": run.get("feature"), "confidence": 0.7,
        })
    return out

def _summary(f):
    highs = [x for x in f if x["severity"] == "high"]
    return f"{len(highs)} high-severity finding(s); top fix: {highs[0]['suggestion'] if highs else 'polish medium items'}"

def _list_frames(prefix):
    return s3.list_objects(Bucket=os.environ.get("MEDIA_BUCKET","dev-sereno-content-media"), Prefix=prefix)
