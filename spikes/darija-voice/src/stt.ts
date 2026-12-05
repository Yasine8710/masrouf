// Speech-to-text providers compared in the spike. Each takes a 16 kHz mono
// 16-bit WAV and returns the transcript. Add a provider by adding an entry.

export interface SttResult {
  text: string;
  ms: number;
}

export interface SttProvider {
  name: string;
  /** Env vars that must be set for this provider to run. */
  env: string[];
  transcribe(wav: Uint8Array<ArrayBuffer>): Promise<string>;
}

const env = (k: string) => process.env[k] ?? "";

// Words that recognizers get wrong without help (used where the API takes hints).
const HINTS = ["dinar", "alf", "alaf", "mia", "mitin", "melyoun", "louage", "taxi", "STEG", "SONEDE", "9ahwa", "masrouf"];

function toBase64(bytes: Uint8Array): string {
  return Buffer.from(bytes).toString("base64");
}

async function failIfNotOk(res: Response, provider: string) {
  if (!res.ok) throw new Error(`${provider} HTTP ${res.status}: ${(await res.text()).slice(0, 300)}`);
}

export const PROVIDERS: SttProvider[] = [
  {
    // Google Cloud Speech-to-Text, Tunisian Arabic with French as an alternative language.
    name: "google",
    env: ["GOOGLE_STT_API_KEY"],
    async transcribe(wav) {
      const res = await fetch(
        `https://speech.googleapis.com/v1p1beta1/speech:recognize?key=${encodeURIComponent(env("GOOGLE_STT_API_KEY"))}`,
        {
          method: "POST",
          headers: { "content-type": "application/json" },
          body: JSON.stringify({
            config: {
              encoding: "LINEAR16",
              sampleRateHertz: 16000,
              languageCode: env("GOOGLE_STT_LANGUAGE") || "ar-TN",
              alternativeLanguageCodes: ["fr-FR"],
              speechContexts: [{ phrases: HINTS }],
            },
            audio: { content: toBase64(wav) },
          }),
        },
      );
      await failIfNotOk(res, "google");
      const data = await res.json() as { results?: { alternatives?: { transcript?: string }[] }[] };
      return (data.results ?? []).map((r) => r.alternatives?.[0]?.transcript ?? "").join(" ").trim();
    },
  },
  {
    // Azure AI Speech, short-audio REST API, Tunisian Arabic.
    name: "azure",
    env: ["AZURE_SPEECH_KEY", "AZURE_SPEECH_REGION"],
    async transcribe(wav) {
      const lang = env("AZURE_SPEECH_LANGUAGE") || "ar-TN";
      const res = await fetch(
        `https://${env("AZURE_SPEECH_REGION")}.stt.speech.microsoft.com/speech/recognition/conversation/cognitiveservices/v1?language=${lang}&format=simple`,
        {
          method: "POST",
          headers: {
            "Ocp-Apim-Subscription-Key": env("AZURE_SPEECH_KEY"),
            "content-type": "audio/wav; codecs=audio/pcm; samplerate=16000",
          },
          body: wav,
        },
      );
      await failIfNotOk(res, "azure");
      const data = await res.json() as { RecognitionStatus?: string; DisplayText?: string };
      return data.RecognitionStatus === "Success" ? (data.DisplayText ?? "").trim() : "";
    },
  },
  {
    // OpenAI transcription; multilingual, takes a free-text prompt as a hint.
    name: "openai",
    env: ["OPENAI_API_KEY"],
    async transcribe(wav) {
      const form = new FormData();
      form.append("file", new Blob([wav], { type: "audio/wav" }), "audio.wav");
      form.append("model", env("OPENAI_STT_MODEL") || "gpt-4o-transcribe");
      form.append("prompt", `Tunisian Darija mixed with French, about spending money. Words: ${HINTS.join(", ")}.`);
      const res = await fetch("https://api.openai.com/v1/audio/transcriptions", {
        method: "POST",
        headers: { authorization: `Bearer ${env("OPENAI_API_KEY")}` },
        body: form,
      });
      await failIfNotOk(res, "openai");
      const data = await res.json() as { text?: string };
      return (data.text ?? "").trim();
    },
  },
];

export function availableProviders(names?: string[]): SttProvider[] {
  return PROVIDERS.filter((p) => (!names || names.includes(p.name)) && p.env.every((k) => env(k)));
}

/** Duration in seconds of a PCM WAV file, from its header. */
export function wavDurationSeconds(wav: Uint8Array): number {
  const view = new DataView(wav.buffer, wav.byteOffset, wav.byteLength);
  const tag = (o: number) => String.fromCharCode(wav[o], wav[o + 1], wav[o + 2], wav[o + 3]);
  if (wav.byteLength < 44 || tag(0) !== "RIFF" || tag(8) !== "WAVE") throw new Error("not a WAV file");
  let byteRate = 0;
  let offset = 12;
  while (offset + 8 <= wav.byteLength) {
    const id = tag(offset);
    const size = view.getUint32(offset + 4, true);
    if (id === "fmt ") byteRate = view.getUint32(offset + 16, true);
    if (id === "data") {
      if (!byteRate) throw new Error("WAV data chunk before fmt chunk");
      return size / byteRate;
    }
    offset += 8 + size + (size % 2);
  }
  throw new Error("WAV file has no data chunk");
}
