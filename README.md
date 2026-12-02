# base-python-poetry

[![Descargas de Docker](https://img.shields.io/docker/pulls/sinfallas/base-python-poetry?style=flat&logo=docker&color=blue)](https://hub.docker.com/r/sinfallas/base-python-poetry)
 
A Python (Debian) Docker image with poetry. The tag corresponds to the python version

List of installed packages:

* curl
* git
* build-essential
* zip unzip
* wget
* nano
* libffi-dev
* libfreetype6-dev
* libfribidi-dev
* libharfbuzz-dev
* libjpeg-turbo-progs
* libjpeg62-turbo-dev
* liblcms2-dev
* libopenjp2-7-dev
* libtiff5-dev
* libwebp-dev
* libssl-dev
* freetds-dev
* freetds-bin
* unixodbc-dev
* tdsodbc

Get this image on:

* https://hub.docker.com/repository/docker/sinfallas/base-python-poetry/general

## Build (Docker Buildx Bake)

All supported Python versions (`3.11`–`3.15` + `latest`) are built in parallel for `linux/amd64` and `linux/arm64` from a single `Dockerfile` using `docker-bake.hcl` and `buildkitd.toml`:

```bash
# Build and push all Python versions in parallel
./build.sh

# Build and push a single version (python-3-15 also pushes :latest)
./build.sh python-3-15

# Preview the resolved Bake plan without building
./build.sh --print

# Build without pushing or force a cache-free rebuild
PUSH=false ./build.sh python-3-15
NO_CACHE=true ./build.sh

# Recreate the builder after editing buildkitd.toml
RECREATE_BUILDER=true ./build.sh --print
```

Copyright (C) 2026 Jesus Palencia <sinfallas@gmail.com> (Creado en Tecno Consultores)
