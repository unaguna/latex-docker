#!/bin/bash

################################################################################
# Error handling
################################################################################

set -eu


readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly TOOL_DIR="$SCRIPT_DIR"
readonly WORKSPACE_DIR=$(dirname "$TOOL_DIR")

readonly SRC_DIR="${WORKSPACE_DIR}/src"
readonly DIST_ROOT_DIR="${WORKSPACE_DIR}/dist"
readonly DIST_TMP_DIR="${DIST_ROOT_DIR}/render"

readonly render_template="$TOOL_DIR/render_template.sh"
readonly mkpdf="$TOOL_DIR/mkpdf.sh"

rm -Rf "$DIST_TMP_DIR"
mkdir "$DIST_TMP_DIR"
"$render_template" --outdir=$DIST_TMP_DIR "$@"

"$mkpdf" "$DIST_TMP_DIR"
