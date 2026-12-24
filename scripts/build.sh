#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Build the image in a pinned container, then check the SBOMs.
set -euo pipefail

cd "$(dirname "$0")/.."

# ghcr.io/siemens/kas/kas:5.5, pinned by digest because a tag can be moved
export KAS_CONTAINER_IMAGE="ghcr.io/siemens/kas/kas@sha256:4b210b0be3c887875973c4f4c35470b4ecf3edd2346c9de1bdd33feae5b86e94"

kas-container build kas/olimex-imx8mp-evb.yml
scripts/check-sbom.sh