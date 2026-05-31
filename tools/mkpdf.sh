#!/bin/bash

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly TOOL_DIR="$SCRIPT_DIR"
readonly WORKSPACE_DIR=$(dirname "$TOOL_DIR")

readonly SRC_DIR=${1:-"${WORKSPACE_DIR}/src"}
readonly DIST_ROOT_DIR="${WORKSPACE_DIR}/dist"
readonly DIST_DIR="${DIST_ROOT_DIR}/pdf"

readonly tmp_dir=$(mktemp --directory -t texlive.XXXXXXXXX)
if [ ! -d "$tmp_dir" ]; then
    echo failed to create a temporary directory 1>&2
    exit 1
fi

# delete previous files
rm -Rf "${DIST_DIR}"

latexmk "-outdir=${tmp_dir}" "${SRC_DIR}/"*.tex
exit_code_latexmk=$?
readonly exit_code_latexmk

mkdir "${DIST_DIR}"
cp -v -t "$DIST_DIR" "${tmp_dir}"/*.pdf

# delete tempdir if latexmk succeeded
if [ $exit_code_latexmk -eq 0 ]; then
    rm -Rf "$tmp_dir"
fi
