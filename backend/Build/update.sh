#!/bin/sh
set -eu
umask 077

REPO="Kamiloso/LangScanApp"
BRANCH="production"
API_URL="https://api.github.com/repos/${REPO}/contents"

SELF_PATH="backend/Build/update.sh"

FILES="
backend/Build/docker-compose.yml
backend/Build/nginx.conf
backend/PostgreSQL/init.sql
"

KEEP_FILES="
backend/Build/.env
"

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SCRIPT_PATH="${SCRIPT_DIR}/$(basename -- "$0")"
cd "$SCRIPT_DIR"

fetch() {
    src_path="$1"
    dest_tmp="$2"

    curl -fsSL --connect-timeout 10 --max-time 60 \
        -H "Accept: application/vnd.github.raw+json" \
        -H "X-GitHub-Api-Version: 2022-11-28" \
        "${API_URL}/${src_path}?ref=${BRANCH}" -o "${dest_tmp}"
}

self_update() {
    [ -n "$SELF_PATH" ] || return 0
    [ "${UPDATED_SELF:-0}" != "1" ] || return 0

    tmp_file=$(mktemp "${SCRIPT_PATH}.XXXXXX")

    if ! fetch "${SELF_PATH}" "${tmp_file}"; then
        rm -f "${tmp_file}"
        echo "Failed to download ${SELF_PATH}" >&2
        exit 1
    fi

    if ! cmp -s "${tmp_file}" "${SCRIPT_PATH}"; then
        chmod 700 "${tmp_file}"
        mv -f "${tmp_file}" "${SCRIPT_PATH}"
        UPDATED_SELF=1 exec "${SCRIPT_PATH}" "$@"
    fi

    rm -f "${tmp_file}"
}

download_file() {
    src_path="$1"
    file_mode="$2"
    dest_path=$(basename -- "$src_path")
    tmp_file=$(mktemp "${dest_path}.XXXXXX")

    if ! fetch "${src_path}" "${tmp_file}"; then
        rm -f "${tmp_file}"
        echo "Failed to download ${src_path}" >&2
        exit 1
    fi

    chmod "${file_mode}" "${tmp_file}"
    mv -f "${tmp_file}" "${dest_path}"
}

process_list() {
    list="$1"
    overwrite="$2"
    file_mode="$3"

    printf '%s\n' "$list" | while IFS= read -r src_path; do
        case "$src_path" in
            (""|\#*) continue ;;
        esac

        dest_path=$(basename -- "$src_path")

        if [ "$overwrite" = "1" ] || [ ! -f "$dest_path" ]; then
            download_file "$src_path" "$file_mode"
        fi
    done
}

self_update "$@"
process_list "$FILES" 1 644
process_list "$KEEP_FILES" 0 600