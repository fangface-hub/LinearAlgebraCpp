#!/bin/sh
# Generate man(3) pages from Include/ with Doxygen into the directory given as $1.
set -eu

cd "$(dirname "$0")/.."

if [ "$#" -ne 1 ]; then
  echo "Usage: sh packaging/build_man.sh OUTPUT_DIR" >&2
  exit 1
fi
if ! command -v doxygen >/dev/null 2>&1; then
  echo "Error: doxygen is required to generate man pages" >&2
  exit 1
fi

out=$1
tmp=$(mktemp -d "${TMPDIR:-/tmp}/linearalgebracpp-man.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM

doxygen - >/dev/null 2>&1 <<DOXY
PROJECT_NAME     = LinearAlgebraCpp
INPUT            = Include
OUTPUT_DIRECTORY = $tmp
EXTRACT_ALL      = YES
QUIET            = YES
WARNINGS         = NO
WARN_IF_DOC_ERROR = NO
WARN_IF_UNDOCUMENTED = NO
WARN_NO_PARAMDOC = NO
GENERATE_HTML    = NO
GENERATE_LATEX   = NO
GENERATE_MAN     = YES
MAN_LINKS        = NO
DOXY

mkdir -p "$out"
for page in "$tmp"/man/man3/*.3; do
  case $(basename "$page") in
    _*) continue ;; # directory pages named after absolute paths
  esac
  install -m 644 "$page" "$out/"
done
