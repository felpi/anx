// Admin <-> AppSync content client. Authoring + generation trigger read/write the
// `content` table and invoke the pipeline. Crisis/panic saves are gated by a safety
// review (see docs/CONTENT_PIPELINE.md). Bilingual content is en/es per field.
import { gql } from "@apollo/client";
import type { LocalizableString } from "../lib/content-types";

export const LOCALIZE = 1; // placeholder for i18n helper imports

export const UPSERT_COURSE = gql`
  mutation UpsertCourse($input: CourseInput!) { upsertCourse(input: $input) { id status } }
`;

export const UPSERT_EPISODE = gql`
  mutation UpsertEpisode($input: EpisodeInput!) { upsertEpisode(input: $input) { id status } }
`;

export function saveCourse(course: any, locale: "en" | "es" = "en") {
  // In a real build, run via the AWS auth role in-process or a trusted service API.
  throw new Error("wire to AppSync mutation with trusted service role");
}

// Trigger the content pipeline for an episode (runs ElevenLabs + video stages).
export function triggerGeneration(episodeId: string, lang: "en" | "es" = "en") {
  // POST to the pipeline Step Function start; returns runId.
  return `/api/generate?episode=${episodeId}&lang=${lang}`;
}

// Safety gate that must run on every crisis/panic save before publish.
export function safetyReview(episode: { isCrisis?: boolean; isPanic?: boolean }) {
  if (episode.isCrisis || episode.isPanic) {
    return { required: true, reason: "crisis or panic content needs a clinical/safety review before publish" };
  }
  return { required: false };
}

export type { LocalizableString };
