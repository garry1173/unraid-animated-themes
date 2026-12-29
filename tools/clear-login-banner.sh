#!/bin/bash
#description=Removes login page and header themes, then lists anything that could put them back.
#
# Add it in User Scripts, press Run Script, and read the output. Then hard refresh the browser.
# Leave its schedule disabled: it's for running by hand.
# It edits only Unraid's two web pages in memory. It never deletes files, schedules or plugins.

################ SETTINGS ################
# "true" only reports what it finds and changes nothing.
CHECK_ONLY="false"

# "true" also sets your custom banner image aside (renamed, not deleted).
CUSTOM_BANNER="false"
##########################################

LOGIN="/usr/local/emhttp/plugins/dynamix/include/.login.php"
LAYOUT="/usr/local/emhttp/plugins/dynamix/include/DefaultPageLayout.php"
BANNER="/boot/config/plugins/dynamix/banner.png"
SCRIPTS="/boot/config/plugins/user.scripts/scripts"
SCHEDULE="/boot/config/plugins/user.scripts/schedule.json"
GO="/boot/config/go"
PLUGINS="/boot/config/plugins"
PAGES="\.login\.php|DefaultPageLayout|theme\.park|theme-park"

WORK=$(mktemp -d) || exit 1
trap 'rm -rf "$WORK"' EXIT

echo "== The two pages =="
for page in "$LOGIN" "$LAYOUT"; do
  [ -f "$page" ] || { echo "Not found: $page"; continue; }
  name=$(basename "$page")
  cp "$page" "$WORK/$name"

  # Themes wrap what they add in "<!-- name start -->" and "<!-- name end -->". Stock pages have none.
  for t in $(grep -oE '<!-- [A-Za-z0-9_.-]+ start -->' "$page" | awk '{print $2}' | sort -u); do
    if grep -qF "<!-- $t end -->" "$page"; then
      echo "$name: found theme \"$t\""
      sed -i "/<!-- ${t//./\\.} start -->/,/<!-- ${t//./\\.} end -->/d" "$WORK/$name"
    else
      echo "$name: \"$t\" has no end marker, so it was left alone. A reboot will clear it."
    fi
  done

  # theme.park adds single lines of its own.
  n=$(grep -cE "^[[:space:]]*<(link|script)[^>]*(data-tp=|theme-park|theme\.park|/addons/unraid/)" "$WORK/$name")
  if [ "$n" -gt 0 ]; then
    echo "$name: found $n theme.park line(s)"
    sed -i -E "/^[[:space:]]*<(link|script)[^>]*(data-tp=|theme-park|theme\.park|\/addons\/unraid\/)/d" "$WORK/$name"
  fi

  if cmp -s "$page" "$WORK/$name"; then echo "$name: nothing to remove"; continue; fi
  [ "$CHECK_ONLY" = "true" ] && continue
  php -l "$WORK/$name" > /dev/null 2>&1 || { echo "$name: the result failed the PHP check, so it was not changed. Reboot instead."; continue; }
  cp -p "$page" "$page.clear" && cat "$WORK/$name" > "$page.clear" && mv -f "$page.clear" "$page" && echo "$name: cleared"
done

echo
echo "== Custom banner image =="
if [ -f "$BANNER" ]; then
  if [ "$CUSTOM_BANNER" = "true" ] && [ "$CHECK_ONLY" != "true" ]; then
    mv "$BANNER" "$BANNER.off-$(date +%Y%m%d-%H%M%S)" && echo "Set aside. Rename it back to banner.png to restore it."
  else
    echo "You have one: $BANNER (left in place)"
  fi
else
  echo "None"
fi

echo
echo "== Things that could put a theme back =="
found=0
for f in "$SCRIPTS"/*/script; do
  [ -f "$f" ] || continue
  grep -qE "$PAGES" "$f" || continue
  grep -q '^PAGES="' "$f" && continue   # this script
  when=$(php -r '$s=json_decode(@file_get_contents($argv[1]),true); echo $s[$argv[2]]["frequency"] ?? "disabled";' "$SCHEDULE" "$f" 2>/dev/null)
  if [ -n "$when" ] && [ "$when" != "disabled" ]; then
    echo "SCHEDULED user script: $(basename "$(dirname "$f")")  (runs: $when)"; found=1
  else
    echo "Not scheduled, fine to leave: $(basename "$(dirname "$f")")"
  fi
done
if [ -f "$GO" ] && grep -vE '^[[:space:]]*#' "$GO" | grep -qE "$PAGES"; then
  echo "Your $GO file mentions these pages"; found=1
fi
for f in "$PLUGINS"/*.plg; do
  [ -f "$f" ] || continue
  grep -qE "\.login\.php|theme\.park|theme-park" "$f" && { echo "Plugin that may restyle them: $(basename "$f" .plg)"; found=1; }
done
[ "$found" = 0 ] && echo "Nothing found."

echo
echo "To get completely stock pages: set any SCHEDULED script above to \"Schedule Disabled\","
echo "remove any plugin listed, then reboot. Unraid reloads its pages fresh on every boot."
