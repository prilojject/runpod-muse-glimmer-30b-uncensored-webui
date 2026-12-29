# Zero-config vision + chat pod: llama.cpp (CUDA) + Open WebUI + Muse-Glimmer-1.5-30B Uncensored GGUF + vision projector
# server-cuda-b13728 (2026-12-27) is after llama.cpp #35153 (b4db4eb, 2026-12-18, Muse Glimmer 1.5 vision/video)
# and the mtmd fixes #35170 / #35195 (2026-12-19). It contains LLM_ARCH "muse-glimmer" and projector "muse-glimmer-1.5".
ARG LLAMA_TAG=server-cuda-b13728
FROM ghcr.io/astral-sh/uv:latest AS uv
FROM ghcr.io/ggml-org/llama.cpp:${LLAMA_TAG}

ARG OPEN_WEBUI_VERSION=0.14.0
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    UV_PYTHON_INSTALL_DIR=/opt/python \
    UV_LINK_MODE=copy \
    PATH=/opt/venv/bin:/app:$PATH

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl openssh-server procps tini jq \
    && rm -rf /var/lib/apt/lists/* && mkdir -p /run/sshd

COPY --from=uv /uv /usr/local/bin/uv
RUN uv venv /opt/venv --python 3.11 \
 && uv pip install --python /opt/venv/bin/python --no-cache \
      --extra-index-url https://download.pytorch.org/whl/cpu --index-strategy unsafe-best-match \
      "open-webui==${OPEN_WEBUI_VERSION}" "huggingface_hub[hf_xet]>=0.34" \
 && rm -rf /root/.cache

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 8080 8000 22
ENTRYPOINT ["/usr/bin/tini", "-s", "-g", "--"]
CMD ["/start.sh"]
