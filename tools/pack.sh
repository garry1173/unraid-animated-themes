#!/bin/bash
# Makes the smaller "-packed" copy of a theme from its readable script, or checks an existing one.
# It only squeezes the CSS block (gzip, then base64). Every other line is copied as it is, apart
# from the notes around that block and a "show" option that prints the CSS.
#
#   tools/pack.sh themes/deep-shift/deep-shift.sh           make deep-shift-packed.sh beside it
#   tools/pack.sh --check themes/deep-shift/deep-shift.sh   check the packed copy matches
CHECK=""; [ "$1" = "--check" ] && { CHECK=1; shift; }
SRC="$1"; OUT="${SRC%.sh}-packed.sh"
[ -f "$SRC" ] || { echo "Usage: tools/pack.sh [--check] themes/NAME/NAME.sh"; exit 1; }
WORK=$(mktemp -d) || exit 1
trap 'rm -rf "$WORK"' EXIT

# The CSS block starts at:  tr -d '\r' <<'NAME_CSS' > "$WORK/all.css"   and ends at NAME_CSS.
TAG=$(sed -n "s/^  tr -d .* <<'\([A-Z]*_CSS\)' > .*/\1/p" "$SRC")
FIRST=$(grep -n "<<'$TAG' > " "$SRC" | cut -d: -f1); LAST=$(grep -n "^$TAG\$" "$SRC" | cut -d: -f1)
NOTE=$(grep -n '^  # The styling, in plain text' "$SRC" | cut -d: -f1)
[ -n "$TAG" ] && [ -n "$FIRST" ] && [ -n "$LAST" ] && [ -n "$NOTE" ] || { echo "Can't find the CSS in $SRC"; exit 1; }
sed -n "$((FIRST+1)),$((LAST-1))p" "$SRC" > "$WORK/css"

build() { # $1 = file holding the base64 text
  head -n "$((NOTE-1))" "$SRC"
  cat <<NOTES
  # PACKED COPY. The styling is compressed here to keep the file small, so you can't read it by eye.
  # $(basename "$SRC") is the same script in plain text. tools/pack.sh made this copy from it, and
  # tools/pack.sh --check confirms they match. To print the CSS, run this script with the word "show".
  tr -cd 'A-Za-z0-9+/=' <<'$TAG' | base64 -d 2>/dev/null | gunzip > "\$WORK/all.css" 2>/dev/null
NOTES
  cat "$1"
  echo "$TAG"
  echo "  [ \"\$1\" = \"show\" ] && { cat \"\$WORK/all.css\"; exit 0; }"
  tail -n "+$((LAST+1))" "$SRC"
}

if [ -n "$CHECK" ]; then
  [ -f "$OUT" ] || { echo "No packed copy: $OUT"; exit 1; }
  # Unpack the copy, compare the CSS, then compare every other line.
  a=$(grep -n "<<'$TAG' | base64 -d" "$OUT" | cut -d: -f1); b=$(grep -n "^$TAG\$" "$OUT" | cut -d: -f1)
  sed -n "$((a+1)),$((b-1))p" "$OUT" > "$WORK/b64"
  base64 -d "$WORK/b64" 2>/dev/null | gunzip 2>/dev/null | cmp -s - "$WORK/css" && build "$WORK/b64" | cmp -s - "$OUT" \
    && echo "OK: $(basename "$OUT") matches $(basename "$SRC")" || { echo "DIFFERENT: $(basename "$OUT")"; exit 1; }
else
  gzip -9n < "$WORK/css" | base64 -w 76 > "$WORK/b64"
  build "$WORK/b64" > "$OUT" && echo "Made $OUT ($(($(wc -c < "$OUT")/1024)) KB, from $(($(wc -c < "$SRC")/1024)) KB)"
fi
