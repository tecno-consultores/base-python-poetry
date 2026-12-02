# syntax=docker/dockerfile:1

ARG PYTHON_VERSION=3.15
ARG BASE_RUNTIME_DISTRO=slim-trixie

FROM python:${PYTHON_VERSION}-${BASE_RUNTIME_DISTRO}

ARG PYTHON_VERSION
ARG TARGETARCH

LABEL org.opencontainers.image.authors="Jesus Palencia <sinfallas@gmail.com> (Creado en Tecno Consultores)"

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV POETRY_HOME="/opt/poetry"
ENV PATH="${POETRY_HOME}/bin:${PATH}"

RUN --mount=type=cache,id=apt-cache-${PYTHON_VERSION}-${TARGETARCH},target=/var/cache/apt,sharing=locked \
    --mount=type=cache,id=apt-lists-${PYTHON_VERSION}-${TARGETARCH},target=/var/lib/apt/lists,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean \
    && echo 'Binary::apt::APT::Keep-Downloaded-Packages "true";' > /etc/apt/apt.conf.d/keep-cache \
    && apt-get update -qq \
    && DEBIAN_FRONTEND=noninteractive apt-get -y dist-upgrade \
    && DEBIAN_FRONTEND=noninteractive apt-get -y install --no-install-recommends --no-install-suggests \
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
    && apt-get -y autoremove \
    && rm -rf /var/log/apt/* /var/log/dpkg.log

RUN --mount=type=cache,id=pip-cache-${PYTHON_VERSION}-${TARGETARCH},target=/root/.cache/pip,sharing=locked \
    python -m pip install --upgrade pip \
    && curl -fsSL --retry 3 --retry-delay 5 https://install.python-poetry.org | python3 - \
    && poetry --version

CMD ["/bin/bash"]

ARG BUILD_DATE
LABEL org.opencontainers.image.created="${BUILD_DATE}"
