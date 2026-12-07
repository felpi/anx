"""AI video/animation generation stage. Pluggable provider: text-to-video / image+motion.

Only runs for mediaType in {video} (or 'with-animation'). Muxes the narration audio
from the ElevenLabs stage over the generated video. Skipped for pure-audio episodes.
"""
import os, json
from common import content, s3, ok

BUCKET = os.environ.get("MEDIA_BUCKET", "dev-sereno-content-media")
# Provider is pluggable; see docs/CONTENT_PIPELINE.md.
import provider  # type: ignore[import-not-found]

def handler(event, context):
    ep = event.get("episode", {})
    item = content.get_item(Key={"PK": f"episode#{ep['id']}"}).get("Item")
    if not item:
        return ok({"error": "episode not found"}, 404)
    if item.get("mediaType") not in ("video", "with-animation"):
        return ok({"episode": ep["id"], "status": "review", "skipped": True})

    scene_out = provider.render_scene(item.get("sceneScript", []))   # -> {s3_key, poster_key, duration_sec}
    vkey = f"video/{item['courseId']}/{ep['id']}/clip.mp4"
    pkey = f"video/{item['courseId']}/{ep['id']}/poster.jpg"
    s3.put_object(Bucket=BUCKET, Key=vkey, Body=scene_out["s3_key"], ContentType="video/mp4")
    s3.put_object(Bucket=BUCKET, Key=pkey, Body=scene_out["poster_key"], ContentType="image/jpeg")

    item.setdefault("media", {})["video"] = {"s3_key": vkey, "poster_key": pkey, "durationSec": scene_out["durationSec"], "provider": os.environ.get("VIDEO_PROVIDER", "generic")}
    content.put_item(Item=item)   # stays in 'review' until human approves
    return ok({"episode": ep["id"], "video": vkey, "status": "review"})
