# syntax=docker/dockerfile:1

ARG PYTHON_VERSION=3.15
ARG BASE_RUNTIME_DISTRO=slim-trixie

FROM python:${PYTHON_VERSION}-${BASE_RUNTIME_DISTRO}

ARG PYTHON_VERSION
ARG TARGETARCH

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV HOME=/tmp \
    POETRY_HOME="/opt/poetry" \
    POETRY_CACHE_DIR="/tmp/poetry-cache" \
    POETRY_VIRTUALENVS_PATH="/tmp/venvs" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/poetry/bin:${PATH}"

WORKDIR /app

RUN --mount=type=cache,id=apt-cache-${PYTHON_VERSION}-${TARGETARCH},target=/var/cache/apt,sharing=locked \
    --mount=type=cache,id=apt-lists-${PYTHON_VERSION}-${TARGETARCH},target=/var/lib/apt/lists,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean \
    && echo 'Binary::apt::APT::Keep-Downloaded-Packages "true";' > /etc/apt/apt.conf.d/keep-cache \
    && apt-get update -qq \
    && DEBIAN_FRONTEND=noninteractive apt-get -y dist-upgrade \
    && DEBIAN_FRONTEND=noninteractive apt-get -y install --no-install-recommends --no-install-suggests \
        ca-certificates \
        gnupg \
        curl \
        git \
        build-essential \
        zip \
        unzip \
        wget \
        nano \
        libffi-dev \
        libfreetype6-dev \
        libfribidi-dev \
        libharfbuzz-dev \
        libjpeg-turbo-progs \
        libjpeg62-turbo-dev \
        liblcms2-dev \
        libopenjp2-7-dev \
        libtiff5-dev \
        libwebp-dev \
        libssl-dev \
        freetds-dev \
        freetds-bin \
        unixodbc-dev \
        tdsodbc \
    && apt-get -y autoremove --purge \
    && rm -rf /var/log/apt/* /var/log/dpkg.log /tmp/*

RUN --mount=type=cache,id=pip-cache-${PYTHON_VERSION}-${TARGETARCH},target=/root/.cache/pip,sharing=locked \
    groupadd -g 10001 appgroup \
    && useradd -u 10001 -g appgroup -m -d /home/appuser -s /usr/sbin/nologin appuser \
    && python -m pip install --upgrade "pip>=26.3" "setuptools>=82" wheel \
    && curl -fsSL --retry 3 --retry-delay 5 https://install.python-poetry.org | python3 - \
    && /opt/poetry/venv/bin/python -m pip install --upgrade "pip>=26.3" "setuptools>=82" wheel \
    && find /opt/poetry/venv -type f -name 'setuptools-*.whl' -delete \
    && find /opt/poetry/venv /usr/local/lib/python* -type f -name '*.cdx.json' -delete \
    && rm -rf /usr/local/lib/python*/ensurepip/_bundled \
    && poetry --version \
    && chmod -R a+rX /opt/poetry /usr/local/bin /usr/local/lib/python* \
    && chown -R 10001:10001 /app /home/appuser \
    && rm -rf /root/.local /tmp/*

ARG BUILD_DATE=""
LABEL org.opencontainers.image.title="sinfallas/base-python-poetry" \
      org.opencontainers.image.authors="Jesus Palencia <sinfallas@gmail.com> (Creado en Tecno Consultores)" \
      org.opencontainers.image.description="Non-root Python ${PYTHON_VERSION} image with Poetry, ODBC/FreeTDS, Pillow/WebP and TLS build libraries" \
      org.opencontainers.image.source="https://github.com/tecno-consultores/base-python-poetry" \
      org.opencontainers.image.url="https://hub.docker.com/r/sinfallas/base-python-poetry" \
      org.opencontainers.image.licenses="GPL-2.0-only" \
      org.opencontainers.image.version="${PYTHON_VERSION}" \
      org.opencontainers.image.created="${BUILD_DATE}"

USER 10001:10001
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD python3 --version >/dev/null && poetry --version >/dev/null || exit 1
CMD ["/bin/bash"]
