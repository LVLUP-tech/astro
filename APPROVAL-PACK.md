# Clean-Context Model-Tiering & Local Inference Approval Pack

Prepared for Mark (read-only draft; cloud-api scripts and `home-grok/config.toml` are staged only and not executed or applied).

## Key Findings
- **Per-mode or per-phase model routing:** Not supported natively in Cursor IDE. Rules and custom modes cannot set models. Phase routing requires separate CLI/API runs or subagent definitions in `.cursor/agents/*.md`.
- **Step cap:** Native in the CLI via `--max-turns 15`. No native step cap in IDE, Cloud Agents, or API; enforced via `.cursor/hooks.json` + `.cursor/hooks/step-cap.sh` (`preToolUse` hook).
- **Local provider support:** Native in Grok Build CLI (`~/.grok/config.toml` `[model.<id>]` with `base_url`). Not supported for localhost in IDE/Agents Window (requests route through Grok Build servers) or Cloud Agents.
- **Cheapest included cloud model:** Composer 2.5 standard (`$0.5` / `$2.5` per 1M input/output tokens). `grok-bot-default` is not selectable in Cursor. Credit balance is `$0.00`, so prepaid third-party models are unavailable.

## Cloud Tiering Plan (Items 1-12)
1. **IDE default model (manual click):** Settings > Models -> Composer 2.5 with Fast off. (Native)
2. **Cloud Agents default model (manual click):** Web Cloud Agents > Preferences -> Default model from "Grok 4.7 500K High Fast" to Composer 2.5 (standard). (Native)
3. **CLI default model:** Staged in `home-grok/config.toml` (updated to `default = "local-mech"` per Mark's selection; cloud alternative is `composer-2.5`). (Native)
4. **Mechanical subagent:** `.cursor/agents/mech-worker.md` pinned to `composer-2.5[]`. (Workaround)
5. **Final verification subagent:** `.cursor/agents/final-verifier.md` pinned to `grok-4.7[effort=high,fast=true]`, `readonly: true`. (Workaround)
6. **Workflow rule:** `.cursor/rules/clean-context-tiering.mdc` (guidance only). (Workaround)
7. **CLI step cap:** `--max-turns 15`. (Native)
8. **IDE/Cloud step cap:** `.cursor/hooks.json` + `.cursor/hooks/step-cap.sh` (`STEP_CAP=15`). (Workaround)
9. **Cloud wrapper script:** `scripts/clean-run.sh` (fresh sessions via `grok -p`, `--max-turns 15 --no-memory`, mechanical on `composer-2.5`, final on `grok-4.7 --effort high`). (Workaround)
10. **Cloud Agents API mechanical run (staged, not run):** `scripts/cloud-api/10-mechanical-run.sh`.
11. **Cloud Agents API final verification run (staged, not run):** `scripts/cloud-api/11-final-verify-run.sh`.
12. **Automations (skipped for now):** Set each automation's Model to Composer 2.5 standard unless it is a verification pass.

## Local Inference Plan (Items L1-L7)
- **L1 (Ollama):** `ollama pull qwen3.8:27b-q4_K_M` (or `qwen2.5-coder:14b`) and `OLLAMA_CONTEXT_LENGTH=32768 OLLAMA_KEEP_ALIVE=30m ollama serve` (use `65536` on 48 GiB+).
- **L2 (vLLM alternative):** `vllm serve Qwen/Qwen3.8-27B --max-model-len 32768 --enable-auto-tool-choice --tool-call-parser qwen3_coder --reasoning-parser qwen3 --port 8000` (or FP8 build on 80 GB GPU).
- **L3 (`~/.grok/config.toml`):** Staged in `home-grok/config.toml` with `default = "local-mech"`, `[model.local-mech]` (`http://localhost:11434/v1`), and `[model.local-mech-vllm]` (`http://localhost:8000/v1`).
- **L4 (`scripts/local-clean-run.sh`):** Fresh `grok -p` passes with `--max-turns 15 --no-memory`, mechanical pass on `local-mech`, final pass on `grok-4.7 --effort high` (or `FINAL_MODEL=local-mech-vllm`).
- **L5 (Final model):** Cloud `grok-4.7 --effort high` by default, or local via `FINAL_MODEL`.
- **L6 (IDE):** Localhost is not supported in IDE; run loops through `scripts/local-clean-run.sh`.
- **L7 (IDE step cap):** `.cursor/hooks.json` + `.cursor/hooks/step-cap.sh`.

## Hardware Reference (32K Context, FP16 KV Cache + 1-2 GB Overhead)
| Model | Q4_K_M | Q8 | FP16/BF16 | Local Fit | Single 80 GB GPU |
|---|---|---|---|---|---|
| `qwen2.5-coder:14b` | ~15-17 GB | ~22-24 GB | ~36-38 GB | Q4: 24 GB GPU / 32 GB Mac; Q8: 32 GB GPU / 36 GB Mac; FP16: 48 GB | All |
| `qwen3.8:27b` | ~20-22 GB | ~32-34 GB | ~58-60 GB | Q4: 24 GB GPU / 32 GB Mac; Q8: 48 GB; BF16: 64-80 GB GPU / 96 GB+ Mac | All |
| `qwen3-coder:30b` (MoE) | ~22-24 GB | ~35-37 GB | ~64-66 GB | Q4: 32 GB GPU / 36 GB Mac; Q8: 48 GB; FP16: 80 GB | All |
| `qwen2.5-coder:32b` | ~28-30 GB | ~43-45 GB | ~74-76 GB | Q4: 32 GB GPU / 48 GB Mac; Q8: 48 GB; FP16: 80 GB | All (FP16 tight) |

On-demand single 80 GB GPU pricing (as of Dec 10, 2026):
- Runpod: A100 PCIe $2.09/hr, A100 SXM $2.19/hr, H100 PCIe $2.89/hr, H100 SXM $4.39/hr (https://www.runpod.io/pricing)
- Lambda (1x): H100 PCIe $3.79/hr, H100 SXM $4.89/hr (https://lambda.ai/pricing)
- Voltage Park: H100 starting at $1.99/hr (https://www.voltagepark.com/pricing)
