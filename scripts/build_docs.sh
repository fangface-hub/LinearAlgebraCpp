#!/usr/bin/env bash
# Generate API documentation (HTML + PDF) into docs/html.
set -euo pipefail
cd "$(dirname "$0")/.."

for cmd in doxygen pdflatex make; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Error: $cmd is required" >&2; exit 127; }
done

rm -rf docs
doxygen Doxyfile
make -C docs/latex >/dev/null
cp docs/latex/refman.pdf docs/html/LinearAlgebraCpp-API.pdf

test -f docs/html/index.html
test -s docs/html/LinearAlgebraCpp-API.pdf
echo "Documentation generated: docs/html/index.html, docs/html/LinearAlgebraCpp-API.pdf"
