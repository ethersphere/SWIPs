#!/bin/sh
# Make a PDF in the serif look from a SWIP or SRC written in Markdown.
#
#   templates/pandoc/md2pdf.sh SWIPs/swip-54.md      writes SWIPs/swip-54.pdf
#
# Needs pandoc 3 or newer and XeLaTeX. Pictures must be PDF, PNG or JPEG.
# The look is read from ../swip-template.tex, between LOOK BEGIN and LOOK END.
set -e

src=$1
if [ ! -f "$src" ]; then
  echo "usage: $0 paper.md" >&2
  exit 1
fi

here=$(cd "$(dirname "$0")" && pwd)
dir=$(cd "$(dirname "$src")" && pwd)
name=$(basename "$src")
out="$dir/${name%.md}.pdf"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# 1. The pandoc template: swip.latex with the look put in. A dollar sign is doubled for pandoc.
sed -n '/^%%% LOOK BEGIN/,/^%%% LOOK END/p' "$here/../swip-template.tex" | sed 's/\$/$$/g' > "$tmp/look.tex"
if [ ! -s "$tmp/look.tex" ]; then
  echo "no LOOK block found in $here/../swip-template.tex" >&2
  exit 1
fi
sed -e '/^%%LOOK%%$/{' -e "r $tmp/look.tex" -e 'd' -e '}' "$here/swip.latex" > "$tmp/template.latex"

# 2. Markdown to LaTeX.
pandoc "$dir/$name" --from markdown+autolink_bare_uris --to latex --standalone \
  --template "$tmp/template.latex" --lua-filter "$here/swip.lua" --no-highlight \
  --columns 10 --wrap none --output "$tmp/paper.tex"

# 3. LaTeX to PDF. Two runs, for the page count in the footer.
cd "$dir"
for run in 1 2; do
  if ! xelatex -interaction=nonstopmode -halt-on-error -output-directory "$tmp" "$tmp/paper.tex" > "$tmp/run.log" 2>&1; then
    tail -n 30 "$tmp/run.log" >&2
    exit 1
  fi
done

mv "$tmp/paper.pdf" "$out"
echo "wrote $out"
