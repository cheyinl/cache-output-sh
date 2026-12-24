#!/usr/bin/env bash

set -e
set -u
set -o pipefail

usage() {
	echo "Usage: $(basename "$0") <cache_dir> -- <command> [args...]" >&2
}

if [[ $# -lt 3 || -z "$1" || "$2" != "--" ]]; then
	usage
	exit 1
fi

cache_dir="$1"
shift 2

if [[ ! -d "$cache_dir" ]]; then
	if [[ -e "$cache_dir" || -L "$cache_dir" ]]; then
		echo "Error: cache path exists and is not a directory: $cache_dir" >&2
		exit 1
	fi
	mkdir -- "$cache_dir"
fi

checksum_output="$(printf '%s\0' "$@" | sha256sum)"
digest_text="${checksum_output%% *}"	# remove checksum trailing space
cache_file_path="${cache_dir%/}/${digest_text}"
log_file_path="${cache_dir%/}/log.txt"

if [[ -f "$cache_file_path" ]]; then
	cat -- "$cache_file_path"
	exit 0
fi

tmp_file="$(mktemp -- "${cache_dir%/}/work.${digest_text}.XXXXXX")"

if "$@" > "$tmp_file"; then
	mv -f -- "$tmp_file" "$cache_file_path"
	tmp_file=""
	current_time="$(date -Iseconds)"
	printf -v ran_command '%q ' "$@"
	printf '%s\t%s\t%s\n' "$current_time" "$digest_text" "${ran_command% }" >> "$log_file_path"
else
	status=$?
	exit "$status"
fi

cat -- "$cache_file_path"
