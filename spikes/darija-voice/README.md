# Spike: can we understand Darija voice input? (#11)

Time box: 3 days. Answers, before we build voice entry (#12):

1. Which speech-to-text service understands Tunisian Darija (mixed with French and Arabic) well enough?
2. Can an LLM turn the transcript into a correct transaction (amount, category, date, type)?
3. What does one voice entry cost?

The pipeline is the same as the one planned for the app: **audio → speech-to-text → Claude extracts the transaction → user confirms**.
The write-up is in [RESULTS.md](RESULTS.md).

## What's here

| File | What it is |
|---|---|
| `phrases.json` | 40 test phrases (Darija in Latin and Arabic script, French, Arabic, mixed) with the expected result. Covers the traps: `alf` = 1 dinar, `mia` = 100 millimes, `melyoun` = 1000 dinars, `87 dinar w 400`, several items in one sentence, no amount, "el bera7" (yesterday). |
| `src/stt.ts` | Speech-to-text providers: Google Cloud (`ar-TN` + French), Azure AI Speech (`ar-TN`), OpenAI (`gpt-4o-transcribe`). Add one by adding an entry. |
| `src/extract.ts` | The Claude prompt + JSON schema that turns a transcript into transactions. Voice entry (#12) reuses it. |
| `src/score.ts` | Word error rate and per-field accuracy. |
| `src/run.ts` | The runner: `stt`, `extract`, `report`. |
| `prices.json` | Prices used for cost per entry. Check them before quoting numbers. |

## 1. Record the phrases

Everyone on the team records every phrase in `phrases.json`. Read the `say` text the way you'd actually say it; small wording changes are fine (that's realistic). Record in a normal place (a café, the street), not only a quiet room.

Save each one as `recordings/<your-name>/<id>.wav`, e.g. `recordings/salma/p01.wav`.
The format must be **16 kHz, mono, 16-bit WAV**. Convert phone recordings with [ffmpeg](https://ffmpeg.org/):

```bash
# one file
ffmpeg -i p01.m4a -ar 16000 -ac 1 -sample_fmt s16 recordings/salma/p01.wav
# a whole folder of .m4a files (bash)
for f in raw/*.m4a; do ffmpeg -i "$f" -ar 16000 -ac 1 -sample_fmt s16 "recordings/salma/$(basename "${f%.*}").wav"; done
```

Recordings are personal data: they are git-ignored. Share them in the team drive, not in the repo.

## 2. Set up keys

You need Node 23.6+ (runs TypeScript directly).

```bash
cd spikes/darija-voice
npm install
cp .env.example .env    # then fill in the keys for the providers you want to compare
```

- Claude: run `ant auth login` (Claude Console account), or set `ANTHROPIC_API_KEY`.
- Google: create an API key restricted to the Speech-to-Text API.
- Azure: create a Speech resource; copy a key and its region.
- OpenAI: an API key.

Providers without keys are skipped.

## 3. Run

```bash
# LLM alone, on the written phrases (no recordings needed). Start here.
node src/run.ts extract --source reference

# Speech-to-text on every recording with every configured provider
node src/run.ts stt

# Extract from each provider's transcripts
node src/run.ts extract --source all

# Compare: writes results/report.md (accuracy, latency, cost per entry, every miss)
node src/run.ts report
```

Options: `--providers google,openai` limits `stt`; `--source google` limits `extract`; `--model claude-sonnet-5-5` tries another Claude model (runs are kept apart in the report); `--dry-run` checks the pipeline without calling Claude.

Runs append to `results/*.jsonl` and skip work that's already done, so you can stop and resume. Delete `results/` to start over.

## 4. Write it up

Copy the table from `results/report.md` into [RESULTS.md](RESULTS.md), fill in the open sections, and post the pick on issue #11.
