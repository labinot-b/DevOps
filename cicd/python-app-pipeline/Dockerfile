# syntax=docker/dockerfile:1

# Installs the wheel the Build stage produced. Nothing is rebuilt from source
# here, so the image carries the same wheel that gets published next to it.
FROM python:3.12-slim

ARG VERSION=0.0.0
ARG REVISION=unknown
LABEL org.opencontainers.image.title="slowtests" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${REVISION}"

RUN useradd --create-home --uid 10001 app

# A bind mount keeps the .whl file itself out of the image layers.
RUN --mount=type=bind,source=dist,target=/tmp/dist \
    pip install --no-cache-dir /tmp/dist/*.whl

USER app
ENTRYPOINT ["slowtests"]
