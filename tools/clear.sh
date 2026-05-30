#!/bin/bash

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly TOOL_DIR="$SCRIPT_DIR"
readonly WORKSPACE_DIR=$(dirname "$TOOL_DIR")

readonly SRC_DIR="${WORKSPACE_DIR}/src"
readonly DIST_DIR="${WORKSPACE_DIR}/dist"

rm -Rf "${DIST_DIR}/"*
