variable "REGISTRY_IMAGE" {
  default = "sinfallas/base-python-poetry"
}

variable "BASE_RUNTIME_DISTRO" {
  default = "slim-trixie"
}

variable "PY_VERSIONS" {
  default = "3.11,3.12,3.13,3.14,3.15"
}

variable "LATEST_VERSION" {
  default = "3.15"
}

variable "BUILD_DATE" {
  default = ""
}

variable "HOST_PLATFORM" {
  default = "linux/amd64"
}

variable "PLATFORMS" {
  default = "linux/amd64,linux/arm64"
}

group "default" {
  targets = ["validate"]
}

target "_common" {
  context    = "."
  dockerfile = "Dockerfile"
  pull       = true
  args = {
    BASE_RUNTIME_DISTRO = BASE_RUNTIME_DISTRO
    BUILD_DATE          = BUILD_DATE != "" ? BUILD_DATE : timestamp()
  }
}

target "validate" {
  inherits = ["_common"]
  name     = "validate-${replace(py, ".", "-")}"
  matrix = {
    py = split(",", PY_VERSIONS)
  }
  args = {
    PYTHON_VERSION = py
  }
  platforms = [HOST_PLATFORM]
  tags      = ["${REGISTRY_IMAGE}:validate-${py}"]
  output    = ["type=docker,compression=uncompressed"]
}

target "validate-arm64" {
  inherits  = ["_common"]
  platforms = ["linux/arm64"]
  args = {
    PYTHON_VERSION = LATEST_VERSION
  }
  tags   = ["${REGISTRY_IMAGE}:validate-arm64-${LATEST_VERSION}"]
  output = ["type=docker,compression=uncompressed"]
}

target "release" {
  inherits = ["_common"]
  name     = "python-${replace(py, ".", "-")}"
  matrix = {
    py = split(",", PY_VERSIONS)
  }
  args = {
    PYTHON_VERSION = py
  }
  platforms = split(",", PLATFORMS)
  tags = equal(py, LATEST_VERSION) ? [
    "${REGISTRY_IMAGE}:${py}",
    "${REGISTRY_IMAGE}:latest",
  ] : [
    "${REGISTRY_IMAGE}:${py}",
  ]
}
