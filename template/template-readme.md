# Muse-Glimmer-1.5-30B Uncensored Vision + Chat — llama.cpp + Open WebUI (RunPod Pod template)

**[▶ Deploy on RunPod](https://console.runpod.io/deploy?template=pyqjis8tft)** · template `pyqjis8tft` · public Pod template
Zero-config private vision + chat: deploy the template, wait for the model to download, open the chat and attach images. Nothing to configure, no Hugging Face token needed.

## What you get

- **A private chat in the browser that understands images.** Open WebUI is pre-wired to the uncensored Muse-Glimmer-1.5-30B with its vision projector; sign up (the first account becomes admin), attach an image and ask about it.
- **An OpenAI-compatible API** on port 8000 (`/v1/chat/completions`, text and `image_url` parts, base64 data URLs supported).
- **64k context**, all layers on the GPU, KV cache quantized to `q8_0`, flash attention.
- **Measured on 1x RTX PRO 4000 Blackwell 24 GB (SECURE, 2026-12-29):** first boot (image pull + ~16.4 GB download + load) reached llama-server `/health` 200 about **2 min 8 s** after pod rental; Open WebUI answered HTTP 200 about 2 min 33 s after rental. Text generation **~39.1 tok/s** (616-token answer, `reasoning_effort: low`). Vision test: a 512×512 image with a red circle on white and the blue text "HELLO 42" was described correctly ("large, solid red circle", "White" background, "HELLO 42" in dark blue capital letters).
- Needs one **24 GB GPU** (RTX 3090, RTX 4090, RTX A5000, L4) or bigger.

- **Model:** [AtomicChat/Muse-Glimmer-1.5-30B-Uncensored-GGUF](https://huggingface.co/AtomicChat/Muse-Glimmer-1.5-30B-Uncensored-GGUF), `Muse-Glimmer-1.5-30B-Uncensored-IQ3_S.gguf` (12.52 GB, imatrix IQ3_S) + its own vision projector `mmproj-Muse-Glimmer-1.5-30B-Uncensored-BF16.gguf` (3.85 GB). Uncensored build of [meta-models/Muse-Glimmer-1.5-30B](https://huggingface.co/meta-models/Muse-Glimmer-1.5-30B) (refusal-direction ablation): 29.6B dense multimodal model (text + image/video input), Apache 2.0.
- **Inference:** [llama.cpp](https://github.com/ggml-org/llama.cpp) `llama-server` b13728 (CUDA; includes Muse Glimmer 1.5 text + vision support from #35153 and the mtmd fixes #35170/#35195), `--jinja` with the chat template embedded in the GGUF.
- **UI:** [Open WebUI](https://github.com/open-webui/open-webui) 0.14, pre-wired to the local model.
- **Image:** `ghcr.io/prilojject/runpod-muse-glimmer-30b-uncensored-webui:latest` (built by GitHub Actions from this repo).

## Quick start on RunPod

**Deploy:** https://console.runpod.io/deploy?template=pyqjis8tft

1. Deploy the template on a **24 GB GPU** (RTX 3090, RTX 4090, RTX A5000, L4) or bigger.
2. Open **Connect → HTTP 8080**. The chat UI loads within a few minutes; the model appears in the model list after the first-boot download (~16.4 GB) and load. Restarts reuse the files in `/workspace`.
3. The first account you create becomes the **admin**. Sign up right away — later sign-ups need admin approval.

OpenAI-compatible API: **HTTP 8000**, `https://<POD_ID>-8000.proxy.runpod.net/v1`, model name `muse-glimmer-1.5-30b-uncensored`. Set `LLAMA_API_KEY` to protect it.

```bash
curl https://<POD_ID>-8000.proxy.runpod.net/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"model":"muse-glimmer-1.5-30b-uncensored","messages":[{"role":"user","content":"Hello!"}],"reasoning_effort":"low"}'
```

Image input (OpenAI format):

```bash
B64=$(base64 -w0 photo.jpg)
curl https://<POD_ID>-8000.proxy.runpod.net/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d "{\"model\":\"muse-glimmer-1.5-30b-uncensored\",\"reasoning_effort\":\"low\",\"messages\":[{\"role\":\"user\",\"content\":[{\"type\":\"text\",\"text\":\"What is in this image?\"},{\"type\":\"image_url\",\"image_url\":{\"url\":\"data:image/jpeg;base64,$B64\"}}]}]}"
```

Progress and logs: `/workspace/logs/status.txt`, `download.log`, `llama-server.log`, `open-webui.log` (web terminal or SSH).

## Environment variables

| Variable | Default | Meaning |
|---|---|---|
| `MODEL_REPO` | `AtomicChat/Muse-Glimmer-1.5-30B-Uncensored-GGUF` | Any Hugging Face GGUF repo of this model |
| `MODEL_REVISION` | `main` | Branch / tag / commit |
| `MODEL_INCLUDE` | `Muse-Glimmer-1.5-30B-Uncensored-IQ3_S.gguf` | File name or glob of the GGUF. Other builds in the default repo: `Muse-Glimmer-1.5-30B-Uncensored-IQ4_XS.gguf` (15.22 GB, higher quality), `...-Q3_K_M.gguf` (13.68 GB), `...-IQ3_XXS.gguf` (11.14 GB), `...-IQ2_M.gguf` (9.85 GB) |
| `MODEL_FILE` | empty | Exact file path inside the repo (or glob); overrides `MODEL_INCLUDE` when set |
| `MMPROJ_FILE` | `mmproj-Muse-Glimmer-1.5-30B-Uncensored-BF16.gguf` | Vision projector from the same repo (recommended on CUDA); `mmproj-Muse-Glimmer-1.5-30B-Uncensored-F16.gguf` is the CPU variant; empty = text-only |
| `IMAGE_MAX_TOKENS` | `4096` | Max visual tokens per image (`--image-max-tokens`) |
| `CTX_SIZE` | `65536` | Context per chat slot |
| `PARALLEL` | `1` | Concurrent requests (slots) |
| `GPU_LAYERS` | `999` | Layers offloaded to the GPU (`-ngl`) |
| `CACHE_TYPE_K` / `CACHE_TYPE_V` | `q8_0` / `q8_0` | KV cache type (`f16` for full precision) |
| `REASONING_EFFORT` | `low` | `low`, `medium`, `high` or `xhigh` (model default is `xhigh`, slower). Override per request with `reasoning_effort` |
| `SAMPLING_ARGS` | `--temp 1.0 --top-p 0.95 --top-k 64` | Sampling recommended by Meta for this model |
| `CHAT_TEMPLATE_FILE` | empty | Optional external chat template; empty = template embedded in the GGUF |
| `LLAMA_API_KEY` | empty | Bearer key for port 8000 (Open WebUI is wired automatically) |
| `LLAMA_EXTRA_ARGS` | empty | Extra `llama-server` flags |
| `HF_TOKEN` | empty | Only needed for gated/private repos |
| `WEBUI_AUTH` | Open WebUI default (on) | `False` = single-user mode without login (only for private use!) |

## Notes

- Reasoning model: it thinks before answering; the reasoning is returned separately (`reasoning_content`). The default `low` keeps replies fast; use `high`/`xhigh` for hard coding or math problems and raise `max_tokens`.
- Video input is reported as supported by the projector (`modalities.video = true`) but was not tested in this template.
- Storage: put `/workspace` on the pod volume (template default 40 GB) so the model is downloaded only once.
- Build: `.github/workflows/build.yml` builds the image on GitHub Actions (no GPU needed).

License: MIT (this repo). Model and software keep their own licenses (model: Apache 2.0 + Meta usage policy).

Source and issues: https://github.com/prilojject/runpod-muse-glimmer-30b-uncensored-webui
