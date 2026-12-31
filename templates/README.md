# Templates

A start for a SWIP or an SRC in each of the three formats that [SWIP-54](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/SWIPs/swip-54.md) proposes. Copy one and replace the guidance text.

| File | Format | Look |
| - | - | - |
| [swip-template.md](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/templates/swip-template.md) | Markdown | plain, as GitHub shows it |
| [swip-template.odt](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/templates/swip-template.odt) ([PDF](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/templates/swip-template-odt.pdf)) | OpenDocument Text, for LibreOffice Writer | sans-serif |
| [swip-template.tex](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/templates/swip-template.tex) ([PDF](file:///Users/b5/Downloads/swips-repo-changes%20(1)/swips-repo/templates/swip-template-tex.pdf)) | LaTeX | serif |


Try to match the look. It does not have to be 100%. What counts is explained in SWIP-54: header, \`abstract\`, \`conclusion\` and \`AI disclaimer\`; for SWIPs also \`status quo\` and \`intended outcome\`.

## Fonts

The looks use free fonts. Without them the templates still work, in a substitute font.

- OpenDocument: Inter, and DejaVu Sans Mono for the header block and code.

- LaTeX: Crimson Text. Code is set in Latin Modern Mono, which comes with TeX.

## Making the PDF

- **OpenDocument.** In LibreOffice: File, Export as PDF. Or `soffice --headless --convert-to pdf swip-N.odt`.

- **LaTeX.** Run `xelatex swip-N.tex` twice. pdfLaTeX works too and falls back to Latin Modern.

- **Markdown.** `templates/pandoc/md2pdf.sh SWIPs/swip-N.md` sets the paper in the serif look. It needs pandoc 3 or newer and XeLaTeX. The PDF of SWIP-54 is made this way.

Two things to know about the Markdown route. The title line at the top (`# SWIP-N: Title`) is taken out of the text, because the title comes from the header. If it says something else than the header, it becomes the title of the first page. And the number of dashes under each column head of a table gives that column its relative width.

## In the OpenDocument template

Use paragraph styles and not manual formatting: Title, Subtitle, SWIP Label, SWIP Header, SWIP Paper Title, Heading 1 to 3, Body Text, SWIP List, SWIP Numbered, Table Heading, Table Contents, SWIP Caption, SWIP Note, Quotations, Preformatted Text. Type headings as ordinary text. The styles show them as spaced capitals. The second colour in the banner is the character style SWIP Accent.

## Changing the look

The serif look lives in one place: between `LOOK BEGIN` and `LOOK END` in `swip-template.tex`. The Markdown route reads it from there.

## Tested with

XeLaTeX and pdfLaTeX from TeX Live 2023, pandoc 3.1.3 and LibreOffice 24.2. LuaLaTeX is expected to work but has not been tested.
