// Speech-to-text for voice entry. The provider is picked with the STT_PROVIDER
// secret (google | azure | openai), chosen by the Darija spike (#11), so we can
// switch without an app release. Input: 16 kHz mono 16-bit PCM WAV.
import { encodeBase64 } from "jsr:@std/encoding@1/base64";
import { HttpError } from "./http.ts";

export type SttProviderName = "google" | "azure" | "openai";

const env = (k: string) => Deno.env.get(k) ?? "";

// Words recognizers get wrong without help (used where the API takes hints).
const HINTS = ["dinar", "alf", "alaf", "mia", "mitin", "melyoun", "louage", "taxi", "STEG", "SONEDE", "9ahwa", "masrouf"];

async function check(res: Response, provider: string): Promise<void> {
  if (!res.ok) {
    console.error(`${provider} STT HTTP ${res.status}: ${(await res.text()).slice(0, 300)}`);
    throw new HttpError(502, "stt_unavailable", "Voice recognition is unavailable right now. Type it instead.");
  }
}

const providers: Record<SttProviderName, (wav: Uint8Array<ArrayBuffer>) => Promise<string>> = {
  async google(wav) {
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
          audio: { content: encodeBase64(wav) },
        }),
      },
    );
    await check(res, "google");
    const data = await res.json() as { results?: { alternatives?: { transcript?: string }[] }[] };
    return (data.results ?? []).map((r) => r.alternatives?.[0]?.transcript ?? "").join(" ").trim();
  },

  async azure(wav) {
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
    await check(res, "azure");
    const data = await res.json() as { RecognitionStatus?: string; DisplayText?: string };
    return data.RecognitionStatus === "Success" ? (data.DisplayText ?? "").trim() : "";
  },

  async openai(wav) {
    const form = new FormData();
    form.append("file", new Blob([wav], { type: "audio/wav" }), "audio.wav");
    form.append("model", env("OPENAI_STT_MODEL") || "gpt-4o-transcribe");
    form.append("prompt", `Tunisian Darija mixed with French, about spending money. Words: ${HINTS.join(", ")}.`);
    const res = await fetch("https://api.openai.com/v1/audio/transcriptions", {
      method: "POST",
      headers: { authorization: `Bearer ${env("OPENAI_API_KEY")}` },
      body: form,
    });
    await check(res, "openai");
    const data = await res.json() as { text?: string };
    return (data.text ?? "").trim();
  },
};

export function sttProvider(): SttProviderName {
  const name = (env("STT_PROVIDER") || "google") as SttProviderName;
  if (!(name in providers)) throw new Error(`STT_PROVIDER must be one of ${Object.keys(providers).join(", ")}`);
  return name;
}

export function transcribe(wav: Uint8Array<ArrayBuffer>, provider: SttProviderName = sttProvider()): Promise<string> {
  return providers[provider](wav);
}

export interface WavInfo {
  sampleRate: number;
  channels: number;
  bitsPerSample: number;
  seconds: number;
}

/** Reads a PCM WAV header. Throws a 400 for anything that isn't a WAV file. */
export function readWav(wav: Uint8Array): WavInfo {
  const bad = () => new HttpError(400, "bad_audio", "Audio must be a 16 kHz mono WAV recording.");
  const tag = (o: number) => String.fromCharCode(wav[o], wav[o + 1], wav[o + 2], wav[o + 3]);
  if (wav.byteLength < 44 || tag(0) !== "RIFF" || tag(8) !== "WAVE") throw bad();
  const view = new DataView(wav.buffer, wav.byteOffset, wav.byteLength);
  let fmt: Omit<WavInfo, "seconds"> & { byteRate: number } | null = null;
  let offset = 12;
  while (offset + 8 <= wav.byteLength) {
    const id = tag(offset);
    const size = view.getUint32(offset + 4, true);
    if (id === "fmt " && offset + 24 <= wav.byteLength) {
      fmt = {
        channels: view.getUint16(offset + 10, true),
        sampleRate: view.getUint32(offset + 12, true),
        byteRate: view.getUint32(offset + 16, true),
        bitsPerSample: view.getUint16(offset + 22, true),
      };
    }
    if (id === "data") {
      if (!fmt || !fmt.byteRate) throw bad();
      const dataBytes = Math.min(size, wav.byteLength - offset - 8);
      return { sampleRate: fmt.sampleRate, channels: fmt.channels, bitsPerSample: fmt.bitsPerSample, seconds: dataBytes / fmt.byteRate };
    }
    offset += 8 + size + (size % 2);
  }
  throw bad();
}
