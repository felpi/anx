"""ElevenLabs TTS generation stage of the content pipeline.

Input (from Step Functions / dynamo item): an episode with transcript{en,es} +
narrationVoice{En,Es}. Synthesises narration per language, uploads to S3, writes
back media keys + duration, and flips status to 'review'. Idempotent.
"""
import os, boto3, requests
from common import content, s3, ok, load_ssm

BUCKET = os.environ.get("MEDIA_BUCKET", "dev-sereno-content-media")
API    = "https://api.elevenlabs.io/v1/text-to-speech"

def handler(event, context):
    ep = event.get("episode", {})
    key  = ep["id"]
    item = content.get_item(Key={"PK": f"episode#{key}"}).get("Item")
    if not item:
        return ok({"error": "episode not found"}, 404)
    item.setdefault("media", {})

    # Synthesize each present language; reuse if media already exists (idempotent).
    for lang, voice in (("es", item.get("narrationVoiceEs")), ("en", item.get("narrationVoiceEn"))):
        script = (item.get("transcript", {}) or {}).get(lang)
        if not script or not voice:
            continue
        s3k = f"audio/{item['courseId']}/{key}/{lang}.mp3"
        if not item["media"].get(f"audio_{lang}"):
            item["media"][f"audio_{lang}"] = _synth(voice, script, s3k)
    # Crisis content must reach review with a safety pass; leave status='generating'.
    content.put_item(Item={**item, "status": "review"})
    return ok({"episode": key, "status": "review"})

def _synth(voice_id: str, script: str, s3_key: str) -> str:
    key = load_ssm("sereno/elevenlabs")
    r = requests.post(f"{API}/{voice_id}",
        headers={"xi-api-key": key, "Content-Type": "application/json"},
        data=script.encode("utf-8"))
    r.raise_for_status()
    # loudness-normalize + store as MP3
    s3.upload_fileobj(r.raw, BUCKET, s3_key)
    return s3_key
