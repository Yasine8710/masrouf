# Darija voice spike: write-up (#11)

**Status: tooling ready, results pending.** The test set, the speech-to-text comparison and the extraction prompt are built and checked (the dry run scores the pipeline end to end). The numbers below need the team's recordings and API keys: see [README.md](README.md). Nothing in the Results section is filled in yet, on purpose.

## Question

Can the app understand a spoken note like *"khlast 12 dinar 9ahwa"* well enough to propose the right transaction, at a cost that works for a free app?

## Method

- **Test set:** 40 phrases ([phrases.json](phrases.json)), each recorded by every team member: 32 Darija (31 written in Latin letters, 1 in Arabic script), 3 Darija/French mixed, 3 French, 2 Modern Standard Arabic. The script only matters for reading them out; it's the speech that's tested. They cover the hard parts on purpose:
  - Tunisian money words: `alf` (1 dinar), `khamsa alaf` (5 dinars), `mia` / `mitin` (100 / 200 millimes) vs `mitin dinar` (200 dinars), `melyoun w nos` (1500 dinars), `87 dinar w 400`, bare numbers (`9ahwa b 1800` = 1.800 TND).
  - Two items in one sentence, no amount at all, relative dates (`el bera7`, `awel el bera7`).
  - Income vs expense, local names (louage, STEG, SONEDE, Monoprix).
- **Speech-to-text candidates:** Google Cloud Speech-to-Text (`ar-TN`, French as alternative, money words as hints), Azure AI Speech (`ar-TN`), OpenAI `gpt-4o-transcribe` (with a text hint). Both Google and Azure have a dedicated Tunisian Arabic locale; OpenAI is a multilingual model.
- **Extraction:** Claude (`claude-opus-5-5`, low effort) with structured output (JSON schema), so the result always parses. The prompt spells out the Tunisian money conventions and the default categories. See [src/extract.ts](src/extract.ts).
- **Two measurements:**
  1. *LLM alone:* extraction from the written phrase (a perfect transcript). This tells us whether the prompt understands Darija money talk.
  2. *End to end:* extraction from each provider's transcript of the real recordings.
- **Metrics:** word error rate (rough: Darija has no fixed spelling), accuracy of amount / type / category / date, "all correct" per entry, latency, and cost per entry (speech minutes + LLM tokens).

## Results

_Paste the table from `results/report.md` here._

| Source + model | Entries | WER | Amount | Type | Category | Date | Multi-item | No amount | All correct | STT ms | LLM ms | Cost / entry |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| reference + claude-opus-5-5 | | | | | | | | | | | | |
| google + claude-opus-5-5 | | | | | | | | | | | | |
| azure + claude-opus-5-5 | | | | | | | | | | | | |
| openai + claude-opus-5-5 | | | | | | | | | | | | |

### What went wrong

_The typical misses from the "Misses" table, grouped (e.g. "Azure writes Darija in Arabic script and drops the millimes", "`alf` read as 1000 dinars")._

## Pick

_Fill in after the runs._ Decide with these, in order:

1. **Amount accuracy end to end.** A wrong amount is the worst error. The confirm card (#12) catches mistakes, but if users fix most amounts by hand, voice isn't worth it. Suggested bar: 90%+ amounts right.
2. **All correct per entry**: how often the user can just tap Save.
3. **Cost per entry** at our expected volume (e.g. 5 voice entries per user per day).
4. **Latency**: speech-to-text + LLM should stay under ~3 s for the confirm card to feel instant.

If the LLM-alone row is weak, fix the prompt first (it's the cheapest lever). If it's strong and the end-to-end rows are weak, the speech-to-text is the problem: try another provider or locale.

## What this means for #12 (voice entry)

- The edge function keeps keys on the server and does: audio → chosen STT → `extractTransactions` (same prompt and schema as this spike) → drafts for the confirm card.
- The app never saves without the user confirming; `amount_millimes: null` means "ask the user".
- Set the chosen provider with the `STT_PROVIDER` secret so we can switch without an app release.
