variable "REGISTRY_IMAGE" {
  default = "sinfallas/base-python-poetry"
}

variable "BASE_RUNTIME_DISTRO" {
  default = "slim-trixie"
}

variable "LATEST_VERSION" {
  default = "3.15"
}

variable "BUILD_DATE" {
  default = ""
}

variable "PLATFORMS" {
  default = ["linux/amd64", "linux/arm64"]
}

group "default" {
  targets = ["python"]
}

target "python" {
  name       = "python-${replace(py, ".", "-")}"
  matrix = {
    py = ["3.11", "3.12", "3.13", "3.14", "3.15"]
  }
  context    = "."
  dockerfile = "Dockerfile"
  platforms  = PLATFORMS
  args = {
    PYTHON_VERSION      = py
    BASE_RUNTIME_DISTRO = BASE_RUNTIME_DISTRO
    BUILD_DATE          = BUILD_DATE
  }
  tags = equal(py, LATEST_VERSION) ? [
    "${REGISTRY_IMAGE}:${py}",
    "${REGISTRY_IMAGE}:latest",
  ] : [
    "${REGISTRY_IMAGE}:${py}",
  ]
}
