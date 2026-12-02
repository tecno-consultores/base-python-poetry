#!/usr/bin/env bash
# Made by Sinfallas <sinfallas@yahoo.com>
# Licence: GPL-2
set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
	echo -e "\e[00;31mERROR: NO debe ser root.\e[00m" >&2
	exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd -- "${SCRIPT_DIR}"

BUILDER_NAME="${BUILDER_NAME:-base-python-poetry-builder}"
BUILDKIT_CONFIG="${SCRIPT_DIR}/buildkitd.toml"
BAKE_FILE="${SCRIPT_DIR}/docker-bake.hcl"
PUSH="${PUSH:-true}"
NO_CACHE="${NO_CACHE:-false}"
RECREATE_BUILDER="${RECREATE_BUILDER:-false}"
CURRENT_DATE="$(date -u +'%Y-%m-%dT%H:%M:%SZ')"

HOST_ARCH="$(uname -m)"
if [[ "${HOST_ARCH}" != "aarch64" && "${HOST_ARCH}" != "arm64" && ! -f /proc/sys/fs/binfmt_misc/qemu-aarch64 ]]; then
	docker run --privileged --rm tonistiigi/binfmt --install arm64
elif [[ "${HOST_ARCH}" != "x86_64" && "${HOST_ARCH}" != "amd64" && ! -f /proc/sys/fs/binfmt_misc/qemu-x86_64 ]]; then
	docker run --privileged --rm tonistiigi/binfmt --install amd64
fi

if [[ "${RECREATE_BUILDER}" == "true" ]] && docker buildx inspect "${BUILDER_NAME}" >/dev/null 2>&1; then
	docker buildx rm "${BUILDER_NAME}"
fi

if ! docker buildx inspect "${BUILDER_NAME}" >/dev/null 2>&1; then
	docker buildx create \
		--name "${BUILDER_NAME}" \
		--driver docker-container \
		--buildkitd-config "${BUILDKIT_CONFIG}" \
		--bootstrap
else
	docker buildx inspect --bootstrap "${BUILDER_NAME}" >/dev/null
fi

BAKE_ARGS=(
	--builder="${BUILDER_NAME}"
	--file="${BAKE_FILE}"
	--pull
)

if [[ "${PUSH}" == "true" ]]; then
	BAKE_ARGS+=(--push)
fi

if [[ "${NO_CACHE}" == "true" ]]; then
	BAKE_ARGS+=(--no-cache)
fi

BUILD_DATE="${CURRENT_DATE}" docker buildx bake "${BAKE_ARGS[@]}" "$@"

echo "finalizado..."
