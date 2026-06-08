#!/usr/bin/env sh
set -eu

if [ -z "${FIRECLAW_PLATFORM:-}" ]; then
  case "$(uname -m)" in
    arm64|aarch64)
      FIRECLAW_PLATFORM=linux/arm64
      ;;
    x86_64|amd64)
      FIRECLAW_PLATFORM=linux/amd64
      ;;
    *)
      echo "Unsupported architecture: $(uname -m)" >&2
      echo "Set FIRECLAW_PLATFORM manually, for example: linux/arm64 or linux/amd64" >&2
      exit 2
      ;;
  esac
  export FIRECLAW_PLATFORM
fi

export DOCKER_DEFAULT_PLATFORM="$FIRECLAW_PLATFORM"
echo "Using FIRECLAW_PLATFORM=$FIRECLAW_PLATFORM"

exec docker compose "$@"
