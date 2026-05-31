#!/bin/bash

################################################################################
# Error handling
################################################################################

set -eu


################################################################################
# Constant values
################################################################################

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly TOOL_DIR="$SCRIPT_DIR"
readonly WORKSPACE_DIR=$(dirname "$TOOL_DIR")

readonly SRC_DIR="${WORKSPACE_DIR}/src"
readonly DIST_ROOT_DIR="${WORKSPACE_DIR}/dist"
readonly DIST_DIR="${DIST_ROOT_DIR}/render"


################################################################################
# functions
################################################################################

function echo_error() {
    echo error: "$@" 1>&2
}

function dst_filename() {
    readonly src_filepath=$1
    readonly dst_suffix=$2
    readonly src_filename=$(basename "$src_filepath")
    readonly src_filename_without_ext=${src_filename%.*}
    src_fileext=${src_filename##*.}
    if [ "$src_fileext" = "$src_filename" ]; then
        src_fileext=''
    else
        src_fileext=".$src_fileext"
    fi
    readonly src_fileext

    echo "${src_filename_without_ext}_${dst_suffix}${src_fileext}"
}

################################################################################
# Analyze arguments
################################################################################

readonly OPT_VALUES_FILEPATH=values
readonly OPT_DST_DIR=outdir

# separator for sed command
SEP_SED='/'
# dist diretory path
DST_DIR='.'

args=$(getopt -o '' -l $OPT_VALUES_FILEPATH:,$OPT_DST_DIR:: -- "$@") || exit 2
eval "set -- $args" # Since each argument is enclosed in quotes, `eval` is required.

while [ $# -gt 0 ]; do
  case $1 in
    --$OPT_VALUES_FILEPATH) values_fiilepath=$2; shift 2 ;;
    --$OPT_DST_DIR) DST_DIR=$2; shift 2 ;;
    --) shift; break ;;
  esac
done

readonly template_paths=($@)
readonly SEP_SED
readonly DST_DIR

# validation
if [ -z ${values_fiilepath:-''} ]; then
    echo_error "values are required"
    exit 2
fi


################################################################################
# Temporally files
################################################################################

# All temporally files which should be deleted on exit
tmpfile_list=( )

function remove_tmpfile {
    set +e
    for tmpfile in "${tmpfile_list[@]}"
    do
        if [ -e "$tmpfile" ]; then
            rm -f "$tmpfile"
        fi
    done
    set -e
}
trap remove_tmpfile EXIT
trap 'trap - EXIT; remove_tmpfile; exit -1' INT PIPE TERM

# the command file for sed
tmp_sed_cmd_path=$(mktemp)
readonly tmp_sed_cmd_path
tmpfile_list+=( "$tmp_sed_cmd_path" )


################################################################################
# main
################################################################################

# You cannot use SEP_SED within a values file because it would corrupt the instructions for sed.
if grep -q "$SEP_SED" "$values_fiilepath"; then
    echo_error "You cannot use SEP_SED ('$SEP_SED') within a values file"
    exit 1
fi


{
    read -r -a headers

    while read -r -a values; do
        # clear sed command file
        echo -n > "$tmp_sed_cmd_path"

        for i in "${!headers[@]}"; do
            echo "s$SEP_SED{{${headers[$i]}}}$SEP_SED${values[$i]}${SEP_SED}g" >> "$tmp_sed_cmd_path"
        done

        for src_filepath in "${template_paths[@]}"; do
            dst_filename=$(dst_filename "$src_filepath" "${values[0]}")
            dst_filepath="$DST_DIR/$dst_filename"
            
            sed -f "$tmp_sed_cmd_path" "$src_filepath" > "$dst_filepath"
        done
    done
} < "$values_fiilepath"
