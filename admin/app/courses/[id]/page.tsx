"use client";
// Course/episode editor. Bilingual en/es per field, ElevenLabs voice pick per
// author, AI video/animation from scene script, and a safety gate that forces a
// clinical review before any crisis/panic content is published.
import { useState } from "react";
import type { Episode } from "../../lib/content-types";

const ELV_VOICES_EN = ["elevenlabs-voice-calm", "elevenlabs-voice-hope", "elevenlabs-voice-calmer"];
const ELV_VOICES_ES = ["elevenlabs-es-calm", "elevenlabs-es-hope"];

export default function EpisodeEditor() {
  const [ep, setEp] = useState<Episode>({
    id: "new", title: { en: "", es: "" }, summary: { en: "", es: "" },
    mediaType: "audio", isCrisis: false, isPanic: false, free: true,
    narrationVoiceEn: ELV_VOICES_EN[0], narrationVoiceEs: ELV_VOICES_ES[0],
  });

  const needsSafety = ep.isCrisis || ep.isPanic;
  // Crisis/panic must always be free + unpaywalled; warn if the author overrides.
  const willFree = needsSafety ? true : !!ep.free;

  function set<K extends keyof Episode>(k: K, v: Episode[K]) { setEp({ ...ep, [k]: v }); }

  return (
    <div style={{ maxWidth: 700, margin: "0 auto", padding: 20, fontFamily: "system-ui" }}>
      <h1>Edit episode</h1>

      {needsSafety && (
        <div style={{ background: "#fee", border: "1px solid red", padding: 12, marginBottom: 16 }}>
          <b>Safety review required.</b> Crisis/panic content is free + unpaywalled and
          must pass a clinical/safety review before it can be published.
        </div>
      )}

      <label>title (EN)</label>
      <input value={ep.title?.en ?? ""} onChange={(e) => set("title", { ...(ep.title!), en: e.target.value })} />
      <label>title (ES)</label>
      <input value={ep.title?.es ?? ""} onChange={(e) => set("title", { ...(ep.title!), es: e.target.value })} />

      <label>media type</label>
      <select value={ep.mediaType} onChange={(e) => set("mediaType", e.target.value as any)}>
        <option value="audio">Audio (ElevenLabs narration)</option>
        <option value="video">Video / animation (AI-generated)</option>
        <option value="article">Article</option>
        <option value="interactive">Interactive (e.g. 5-4-3-2-1 grounding)</option>
      </select>

      {ep.mediaType === "video" && (
        <label>scene script (JSON, AI video input)</label>
        <textarea rows={4} defaultValue="[]" onChange={(e) => set("sceneScript", JSON.parse(e.target.value || "[]"))} />
      )}

      {(ep.mediaType === "audio" || ep.mediaType === "video") && (
        <>
          <label>narration voice EN (ElevenLabs)</label>
          <select value={ep.narrationVoiceEn} onChange={(e) => set("narrationVoiceEn", e.target.value)}>
            {ELV_VOICES_EN.map((v) => <option key={v}>{v}</option>)}
          </select>
          <label>narration voice ES (ElevenLabs)</label>
          <select value={ep.narrationVoiceEs} onChange={(e) => set("narrationVoiceEs", e.target.value)}>
            {ELV_VOICES_ES.map((v) => <option key={v}>{v}</option>)}
          </select>
        </>
      )}

      <label>transcript EN / ES</label>
      <textarea rows={3} onChange={(e) => set("transcript", { ...(ep.transcript ?? {} as any), en: e.target.value })} />

      <div style={{ display: "flex", gap: 16 }}>
        <label><input type="checkbox" checked={ep.isCrisis!} onChange={(e) => set("isCrisis", e.target.checked)} /> is crisis</label>
        <label><input type="checkbox" checked={ep.isPanic!}  onChange={(e) => set("isPanic", e.target.checked)} /> is panic</label>
        <label><input type="checkbox" checked={willFree} disabled={needsSafety} onChange={(e) => set("free", e.target.checked)} /> free/paywalled</label>
      </div>

      <p>Will publish as: <b>{willFree ? "free (crisis-safe)" : "paywalled"}</b></p>

      <div style={{ display: "flex", gap: 12, marginTop: 24 }}>
        <button onClick={() => alert("save -> generate via /api/generate")}>Save + generate media</button>
        <button onClick={() => alert("submit to human review; then pipeline sets status=published on approval")}>Save for review</button>
      </div>
    </div>
  );
}
