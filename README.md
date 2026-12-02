# sinfallas/base-python-poetry

[![Docker Pulls](https://img.shields.io/docker/pulls/sinfallas/base-python-poetry?style=flat&logo=docker&color=blue)](https://hub.docker.com/r/sinfallas/base-python-poetry)
[![Image Size](https://img.shields.io/docker/image-size/sinfallas/base-python-poetry/latest?style=flat&logo=docker)](https://hub.docker.com/r/sinfallas/base-python-poetry)
[![Multi-Arch](https://img.shields.io/badge/Arch-linux%2Famd64%20%7C%20linux%2Farm64-informational)](https://hub.docker.com/r/sinfallas/base-python-poetry)
[![License: GPL-2.0-only](https://img.shields.io/badge/License-GPL--2.0--only-blue.svg)](https://github.com/tecno-consultores/base-python-poetry/blob/main/LICENSE)
[![QA-11X Rule Zero](https://img.shields.io/badge/QA--11X-Non--Root%20%7C%20Offline--Ready-0db7ed)](https://github.com/tecno-consultores/qa-11x)

## 1. Purpose and Technical Summary

`sinfallas/base-python-poetry` is a multi-architecture (`linux/amd64`, `linux/arm64`), non-root (`10001:10001`) Python (Debian `slim-trixie`) Docker image preinstalled with **Poetry** (`/opt/poetry`, world-readable `a+rX`) and native C development headers for Pillow, WebP, OpenSSL, FreeTDS, and UnixODBC. It runs cleanly under `--network none --read-only --tmpfs /tmp:rw,exec,nosuid,nodev -u "$(id -u):$(id -g)"`.

## 2. Supported Tags and Architectures

| Tag | Python / Base OS | Architectures | Notes / Channel |
| :--- | :--- | :--- | :--- |
| `latest`, `3.15` | Python `3.15` (`slim-trixie`) | `linux/amd64`, `linux/arm64` | Current default release |
| `3.14` | Python `3.14` (`slim-trixie`) | `linux/amd64`, `linux/arm64` | Active supported branch |
| `3.13` | Python `3.13` (`slim-trixie`) | `linux/amd64`, `linux/arm64` | Active supported branch |
| `3.12` | Python `3.12` (`slim-trixie`) | `linux/amd64`, `linux/arm64` | Active supported branch |
| `3.11` | Python `3.11` (`slim-trixie`) | `linux/amd64`, `linux/arm64` | Security maintenance branch |

## 3. Preinstalled Toolchain and Native Libraries

* **Python & Packaging:** `python3`, upgraded `pip>=26.3`, `setuptools>=82`, `wheel`, and `poetry` (`/opt/poetry/bin/poetry`).
* **Build & System Tools:** `build-essential`, `ca-certificates`, `gnupg`, `curl`, `git`, `zip`, `unzip`, `wget`, `nano`.
* **Imaging, Font & TLS Headers:** `libffi-dev`, `libfreetype6-dev`, `libfribidi-dev`, `libharfbuzz-dev`, `libjpeg-turbo-progs`, `libjpeg62-turbo-dev`, `liblcms2-dev`, `libopenjp2-7-dev`, `libtiff5-dev`, `libwebp-dev`, `libssl-dev`.
* **ODBC & SQL Server / Sybase Drivers:** `freetds-dev`, `freetds-bin`, `unixodbc-dev`, `tdsodbc`.

## 4. Environment Variables, Permissions, and HEALTHCHECK

| Setting | Default Value | Description |
| :--- | :--- | :--- |
| `USER` | `10001:10001` (`appuser`) | Non-root runtime; compatible with `-u "$(id -u):$(id -g)"` |
| `HOME` | `/tmp` | Read-only root filesystem safe temporary home |
| `POETRY_HOME` | `/opt/poetry` | Shared read-only Poetry installation (`chmod -R a+rX`) |
| `POETRY_CACHE_DIR` | `/tmp/poetry-cache` | Ephemeral non-root cache directory |
| `POETRY_VIRTUALENVS_PATH` | `/tmp/venvs` | Ephemeral non-root virtualenvs directory |
| `PYTHONDONTWRITEBYTECODE` / `PYTHONUNBUFFERED` | `1` / `1` | Clean workspaces and unbuffered logs |
| `HEALTHCHECK` | `python3 --version` and `poetry --version` | Interval `30s`, timeout `10s`, retries `3` |

## 5. Quickstart (`docker run` and `docker-compose.yml`)

### Non-Root Read-Only Poetry Check and Test Execution

```bash
docker run --rm --restart=no --network none --read-only \
  --tmpfs /tmp:rw,exec,nosuid,nodev \
  -u "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -e POETRY_CACHE_DIR=/tmp/poetry-cache \
  -e POETRY_VIRTUALENVS_PATH=/tmp/venvs \
  -v "$(pwd):/src:ro" \
  sinfallas/base-python-poetry:3.15 \
  bash -euo pipefail -c '
    cp -a /src/. /tmp/app && cd /tmp/app
    poetry check --strict
    poetry install --no-interaction --no-ansi
    poetry run python -m unittest discover -s tests -v
  '
```

### Minimal `docker-compose.yml` Service

```yaml
services:
  python-poetry:
    image: sinfallas/base-python-poetry:3.15
    restart: "no"
    read_only: true
    cap_drop:
      - ALL
    security_opt:
      - no-new-privileges:true
    tmpfs:
      - /tmp:rw,exec,nosuid,nodev
    environment:
      HOME: /tmp
      POETRY_CACHE_DIR: /tmp/poetry-cache
      POETRY_VIRTUALENVS_PATH: /tmp/venvs
      TZ: ${TZ:-UTC}
    volumes:
      - .:/app:ro
    working_dir: /app
```

## 6. Local Build, Validation (`example/`), and Trivy Audit

All supported Python versions (`3.11`–`3.15` + `latest`) are built in parallel via `docker-bake.hcl` and `buildkitd.toml`:

```bash
# Preview resolved Bake plan and audit Dockerfile IaC
./build.sh --print
./build.sh --check

# Build locally, run example/ (Poetry + ODBC/FreeTDS/C-headers + negative TOML) + Trivy
./build.sh --local
./build.sh --local 3.15

# Validate without overwriting local tags
./build.sh --validate-only 3.15

# Verify linux/arm64 build and example/ runtime
./build.sh --arm64-check

# Run pinned Trivy vulnerability scan directly
docker run --rm --restart=no \
  -v /var/run/docker.sock:/var/run/docker.sock:ro \
  -v qa11x_trivy_cache:/root/.cache/trivy \
  aquasec/trivy:0.76.2@sha256:8f6bb947dbc528902e11f2f5be52f7b519f6a39d5d148f41166f2040499768fb \
  image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 sinfallas/base-python-poetry:3.15
```

## 7. Source Code, Support, Author, and License

* **GitHub Repository:** [https://github.com/tecno-consultores/base-python-poetry](https://github.com/tecno-consultores/base-python-poetry)
* **Docker Hub:** [https://hub.docker.com/r/sinfallas/base-python-poetry](https://hub.docker.com/r/sinfallas/base-python-poetry)
* **QA-11X Blueprints:** [https://github.com/tecno-consultores/qa-11x](https://github.com/tecno-consultores/qa-11x)
* **Author:** Copyright (C) 2026 Jesus Palencia `<sinfallas@gmail.com>` (Creado en Tecno Consultores)
* **License:** [GNU General Public License v2.0 only (GPL-2.0-only)](https://github.com/tecno-consultores/base-python-poetry/blob/main/LICENSE)
