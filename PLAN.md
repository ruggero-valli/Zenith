# Zenith — roadmap

What Zenith does for its user is in the [README](README.md) and the [user guide](docs/); what changed and when,
in the [CHANGELOG](CHANGELOG.md). This file holds what is left to do and the questions still open.

## Goal and constraints

A personal arXiv sorter: fetch each astro-ph announcement, rank it by predicted interest, collect one-key
ratings, learn from them. For a few astronomers on Mac, Windows and Linux, not necessarily Python users.

- Fully local. Network only for arXiv, the update check and the model download.
- Respect arXiv's terms: ≤ 1 API request / 3 s, descriptive User-Agent.
- All data in one SQLite file. Ratings are never lost; the model can always be rebuilt from them.
- A day's list is ready in under 30 seconds on a laptop CPU. Retraining in a few seconds.

## Roadmap

| # | Phase | Left to do |
|---|---|---|
| R7 ◐ | First release | 2–3 friends as beta testers, feedback through GitHub issues |
| M8 | Daily use | 2–3 weeks of tier votes; compare with the reference numbers below; then decide the open questions |
| U1 ◐ | Mac: key beeps | check the fix (0.3.0) on a Mac |
| G1 | Mac: embeddings on the GPU (on hold: branch `mac-gpu`) | the branch runs the float16 models through Core ML, one session per input shape with the shape fixed (with dynamic shapes Core ML fails). Measured on a Mac (macOS 26): about 25 papers/s per model, but each session takes 46–58 s to start the first time and 12 s at every start after that (Core ML loading its model), so a daily list of ~150 papers is slower than on the CPU. Left: the int8 speed on a Mac's CPU (`zenith-papers embed`, papers/s); go on only if the CPU is much slower, with fewer shapes and queries on the CPU. Reference: 15 papers/s per model on the CPU (i9-13900H) |
| T1 | tokenizers 1.0 | `tokenizers` is pinned below 1.0 (`pyproject.toml`): 1.0 removed `Tokenizer.enable_truncation` (used by `embed.py`) and the `special_tokens` argument of `TemplateProcessing` (used by the stand-in tokenizer of `tests/test_embed.py`). Port both, check that the embeddings are unchanged, then lift the pin |
| V1 ◐ | Version numbers | the scheme is in [For developers](docs/developers.md#version-numbers) (test versions 0.4.0b1, b2…, then 0.4.0). Left: with the first pre-release (0.4.0b1), check that 0.4.0 installs over it with the .deb (`apt install ./…deb`), the .msi and the Flatpak. Before 1.0, write down in the user guide what each number promises (see the open questions) |
| S2 | Stats: judging the model | try other plots and metrics (pair accuracy, stars in the first N, NDCG over the viewed part, learning curve: train on earlier lists, test on the next) and keep the ones that say most about the ranking |

## Reference numbers

`zenith-papers evaluate` on 775 rated papers, with the int8 models of release `models-2`:

| | stars in top 10 % | star AUC | tier ρ | pair acc |
|---|---|---|---|---|
| library only | 0.83 | 0.764 | 0.405 | — |
| model (C = 0.1) | 0.96 | 0.923 | 0.696 | 0.892 |

The float models score 1–2 points higher on each metric, within the spread between folds.

bge only (`--models bge`, float models, 733 rated papers): the learned model is level with both models (top 10 %
0.97, AUC 0.909, ρ 0.676), but the cold start is clearly worse (library only: top 10 % 0.75, AUC 0.721, ρ 0.336
instead of 0.88, 0.773, 0.414).

## Open questions
- What each part of the version number promises from 1.0 (proposal): major = an older Zenith can no longer read
  your data or backups, or a command of the command line changes in a way that breaks scripts; minor = new
  features, and database changes that newer versions convert by themselves; patch = fixes only. To decide: is
  a new database format that the previous minor version refuses (as now) a major change?
- SPECTER2 vs bge only: decide with ≥ 1 month of tier votes (`zenith-papers evaluate --models bge`), then keep
  only the better model. So far: level once trained, SPECTER2 clearly better at cold start; so perhaps SPECTER2
  for new users and an offer to switch it off after a few weeks.
- If star metrics plateau: cross-list pairs (a star vs non-stars of other lists of the same weeks) and weak pairs
  "star > unseen papers far below it".
- Weight library papers by date added.
- Extra weight for the user's own papers, if they can be detected in the library.
- Merging the data of two computers used in parallel (backup/restore replaces).
- GPU embeddings on Windows and Linux (after G1): NVIDIA via the CUDA execution provider, used only when CUDA 12 +
  cuDNN 9 are found on the host (but onnxruntime-gpu would replace onnxruntime in the installers, much bigger); any
  GPU on Windows via Windows ML (Windows 11 24H2+; its Python support is immature: EPs must be registered with
  onnxruntime by hand); DirectML is in maintenance mode. Drawbacks: untestable in CI, driver-dependent failures,
  slightly different embeddings per device.
