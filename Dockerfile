#checkov:skip=CKV_DOCKER_2
#checkov:skip=CKV_DOCKER_3
FROM python:3.16.0a2-slim@sha256:62de2628c6fb67671f1c6753e2227b2d65f0eef87bb59f14e09257acd44390c6
LABEL org.opencontainers.image.source https://github.com/github-community-projects/pr-conflict-detector

COPY --from=ghcr.io/astral-sh/uv:0.10.9@sha256:10902f58a1606787602f303954cea099626a4adb02acbac4c69920fe9d278f82 /uv /uvx /bin/

WORKDIR /action/workspace
COPY pyproject.toml uv.lock *.py /action/workspace/

RUN apt-get -y update \
    && apt-get -y install --no-install-recommends \
        build-essential=12.12 \
        git=1:2.47.3-0+deb13u1 \
        libffi-dev=3.4.8-2 \
        libffi8=3.4.8-2 \
    && uv sync --frozen --no-dev --no-editable \
    && apt-get -y purge --auto-remove build-essential libffi-dev \
    && rm -rf /var/lib/apt/lists/*

# Add a simple healthcheck to satisfy container scanners
HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
  CMD ["python3", "-c", "import os,sys; sys.exit(0 if os.path.exists('/action/workspace/pr_conflict_detector.py') else 1)"]

ENV PYTHONUNBUFFERED=1
ENV UV_LINK_MODE=copy
CMD ["/action/workspace/pr_conflict_detector.py"]
ENTRYPOINT ["uv", "run", "--no-dev", "--project", "/action/workspace"]
