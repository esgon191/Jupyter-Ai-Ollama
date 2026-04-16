# ── Base image ────────────────────────────────────────────────────────────────
FROM python:3.14.3-slim

# ── Create non-root user ───────────────────────────────────────────────────────
RUN useradd --create-home --shell /bin/bash jupyter

# ── Switch to non-root user ────────────────────────────────────────────────────
USER jupyter
WORKDIR /home/jupyter

# ── System dependencies ────────────────────────────────────────────────────────
RUN apt-get update && apt-get install -y \
        build-essential curl git npm \
    && rm -rf /var/lib/apt/lists/*

# -- Установка cluade code
RUN npm install -g @zed-industries/claude-agent-acp

# ── Python dependencies ────────────────────────────────────────────────────────
COPY requirements.txt .

# Upgrade pip first, then install JupyterLab + jupyter-ai with common LLM backends
RUN pip install --no-cache-dir --upgrade pip && \
    pip install -r requirements.txt && \
    pip install --no-cache-dir \
        jupyterlab>=4.0 \
        jupyter-ai>=2.0 \
        anthropic \
        ipywidgets

# ── Jupyter configuration ──────────────────────────────────────────────────────
RUN mkdir -p /home/jupyter/.jupyter && \
    echo "c.ServerApp.ip = '0.0.0.0'" >> /home/jupyter/.jupyter/jupyter_server_config.py && \
    echo "c.ServerApp.open_browser = False" >> /home/jupyter/.jupyter/jupyter_server_config.py && \
    echo "c.ServerApp.allow_root = False" >> /home/jupyter/.jupyter/jupyter_server_config.py

# ── Expose JupyterLab port ─────────────────────────────────────────────────────
EXPOSE 8888

# ── Notebooks directory ────────────────────────────────────────────────────────
WORKDIR /home/jupyter/notebooks

# ── Entrypoint ─────────────────────────────────────────────────────────────────
# CMD ["jupyter", "lab", "--no-browser", "--ip=0.0.0.0", "--port=8888"]
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--port=8888"]
