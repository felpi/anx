// Shared content types (mirror backend schema + LocalizableString).

export interface LocalizableString { en?: string; es?: string; }

export interface Topic { id: string; name: LocalizableString; icon?: string; }

export type MediaType = "audio" | "video" | "article" | "interactive";
export type ContentStatus = "draft" | "generating" | "review" | "published" | "archived";

export interface Episode {
  id: string;
  title: LocalizableString;
  summary?: LocalizableString;
  mediaType: MediaType;
  durationSec?: number;
  transcript?: LocalizableString;
  audioS3Key?: string;
  videoS3Key?: string;
  videoPosterS3Key?: string;
  narrationVoiceEn?: string; // ElevenLabs voice id
  narrationVoiceEs?: string;
  groundingType?: "box-breathing" | "5-4-3-2-1" | string;
  isCrisis?: boolean;
  isPanic?: boolean;
  free?: boolean;
  requiresEntitlement?: string | null;
  sceneScript?: any[];
  status?: ContentStatus;
}

export interface Course {
  id: string;
  topicId: string;
  title: LocalizableString;
  description: LocalizableString;
  durationMin: number;
  episodes: Episode[];
  isCrisis?: boolean;
  isPanic?: boolean;
  isFree?: boolean;
  requiresEntitlement?: string | null;
  status: ContentStatus;
  contentVersion: number;
}

export interface UxFinding {
  id: string; severity: "low" | "medium" | "high";
  category: string; title: string; detail: string; suggestion: string;
  target?: string; confidence: number;
}
