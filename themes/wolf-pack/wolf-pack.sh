#!/bin/bash
#description=Wolf pack login page and dashboard header. Loads nothing from the internet.
#
# HOW TO USE (needs the User Scripts plugin)
#   1. Settings > User Scripts > Add New Script, then paste in this whole file and save.
#   2. Check the settings below.
#   3. Settings > Display Settings > set "Show banner" to Yes, for the matching header.
#   4. Press Run Script, then log out to see it.
#   5. Happy with it? Set the schedule to "At First Array Start Only".
# TO UNDO: set DISABLE to "true" and run it once, or remove the schedule and reboot.
#
# Changes two of Unraid's web pages in memory only; nothing on your drives or flash is touched.
# Unofficial, made with AI help, no warranty. Read it before you run it.
# Built-in font: Chakra Petch (c) 2018 The Chakra Petch Project Authors, cut down to Latin
# characters, under the SIL Open Font License 1.1 (https://openfontlicense.org).

################ SETTINGS ################
# Set to "true" and run once to put the stock pages back.
DISABLE="false"

# Name to show in the big lettering. Leave empty to use your server's own name.
# Letters, numbers, spaces and - . _ only.
SHOW_NAME=""

# Matching animated dashboard header. "false" keeps your own banner (the send-off still works).
HEADER="true"

# Sleeping pack scene after you press Logout. "false" uses the normal login page for that too.
SLEEP="true"

# Unraid versions this has been checked on, separated by spaces. On any other version it
# leaves the stock pages alone and sends a notification.
OK_VERSIONS="7.3.3 7.4.1"

# Set to "true" if you change the styling further down, so the copy check lets it through.
CSS_EDITED="false"
##########################################

LOGIN="/usr/local/emhttp/plugins/dynamix/include/.login.php"
LAYOUT="/usr/local/emhttp/plugins/dynamix/include/DefaultPageLayout.php"
IDENT="/boot/config/ident.cfg"
VERSION_FILE="/etc/unraid-version"
NOTIFY="/usr/local/emhttp/webGui/scripts/notify"
START="<!-- wolf-pack start -->"
END="<!-- wolf-pack end -->"

for p in "$LOGIN" "$LAYOUT"; do [ -f "$p" ] || { echo "Page not found: $p. Nothing changed."; exit 1; }; done

# Safeguard: do nothing on an Unraid version that hasn't been checked yet.
CURRENT=$(sed -n 's/^version="\([^"]*\)".*/\1/p' "$VERSION_FILE" 2>/dev/null)
if [ "$DISABLE" != "true" ]; then
  case " $OK_VERSIONS " in
    *" ${CURRENT:-unknown} "*) ;;
    *)
      MSG="Unraid is on ${CURRENT:-an unknown version}, so the wolf pack theme was not applied. Add this version to OK_VERSIONS in the script to turn it on."
      echo "$MSG"
      [ -x "$NOTIFY" ] && "$NOTIFY" -e "Wolf pack theme" -s "Wolf pack theme paused" -d "$MSG" -i "warning"
      exit 0 ;;
  esac
fi

WORK=$(mktemp -d) || exit 1
trap 'rm -rf "$WORK" "$LOGIN.wolfpack" "$LAYOUT.wolfpack"' EXIT

# The lettering: width|outline for each character.
declare -A GLYPH=(
  [' ']='34|'
  ['-']='44|M44 53L0 53L0 79L44 79Z'
  ['.']='26|M26 130L26 104L0 104L0 130Z'
  ['0']='98|M22.6 0L0 22.6L0 107.4L22.6 130L75.4 130L98 107.4L98 22.6L75.4 0L40 0L28 0ZM64.6 26L72 33.4L72
96.6L64.6 104L33.4 104L26 96.6L26 33.4L33.4 26L40 26Z'
  ['1']='44|M18 37.1L18 130L44 130L44 0L25.1 0L21.4 0L18 0L18 2.9L0 18.3L0 27.3L12.5 41.9Z'
  ['2']='92|M72 33.4L72 41.7L3.9 95.8L10.4 104L8 104L8 130L92 130L92 104L35.4 104L92 59L92 16.6L75.4 0L16.4 0L0
17.4L0 24.4L15.5 38.9L27.6 26L64.6 26Z'
  ['3']='99|M71 44.6L64.6 51L28 51L28 77L64.6 77L73 85.4L73 96.4L64.9 104L4 104L4 130L75.1 130L99 107.6L99
74.6L88.4 64L97 55.4L97 21.6L75.4 0L6 0L6 26L64.6 26L71 32.4Z'
  ['4']='100|M8 101L59 101L59 130L85 130L85 101L100 101L100 75L85 75L85 0L59 0L59 3.4L55.1 0.9L3.1 80.9L8
84.1ZM59 75L38 75L59 42.6Z'
  ['5']='98|M3 71L64.6 71L72 78.4L72 96.6L64.6 104L6 104L6 130L75.4 130L98 107.4L98 67.6L75.4 45L29 45L29 26L86
26L86 0L3 0Z'
  ['6']='98|M0 24.6L0 107.4L22.6 130L75.4 130L98 107.4L98 70.6L75.4 48L26 48L26 35.4L35.4 26L82 26L82 0L24.6
0ZM64.6 74L72 81.4L72 96.6L64.6 104L33.4 104L26 96.6L26 74Z'
  ['7']='94|M2 0L2 26L61.9 26L20 130L48 130L94 16L94 15.8L84 11.8L84 0Z'
  ['8']='100|M1 21.6L1 55.4L9.9 64.3L0 74.9L0 107.4L22.6 130L77.4 130L100 107.4L100 74.9L89.8 64L98 55.1L98
21.9L77.7 0L40 0L28 0L22.6 0ZM74 85.1L74 96.6L66.6 104L33.4 104L26 96.6L26 85.1L33.6 77L66.4 77ZM72
32.1L72 44.9L66.3 51L33.4 51L27 44.6L27 32.4L33.4 26L40 26L66.3 26Z'
  ['9']='98|M72 94.6L62.6 104L16 104L16 130L73.4 130L98 105.4L98 22.6L75.4 0L22.6 0L0 22.6L0 59.4L22.6 82L72
82ZM33.4 56L26 48.6L26 33.4L33.4 26L64.6 26L72 33.4L72 56Z'
  ['A']='116|M66.1 0L49.9 0L0 115.2L0 130L21.9 130L32.7 105L83.3 105L94.1 130L116 130L116 115.2ZM44 79L58 46.7L72
79Z'
  ['B']='103|M99 21.6L77.4 0L26 0L13 0L0 0L0 130L13 130L26 130L81.6 130L103 107.1L103 76.2L88.9 63.5L99 53.4ZM73
42.6L64.6 51L26 51L26 26L66.6 26L73 32.4ZM77 87.8L77 96.9L70.4 104L26 104L26 77L65 77Z'
  ['C']='92|M0 24.6L0 105.4L24.6 130L92 130L92 104L35.4 104L26 94.6L26 35.4L35.4 26L92 26L92 0L24.6 0Z'
  ['D']='107|M26 130L77.4 130L107 100.4L107 29.6L77.4 0L26 0L13 0L0 0L0 130L13 130ZM66.6 26L81 40.4L81 89.6L66.6
104L26 104L26 26Z'
  ['E']='92|M26 52L26 26L92 26L92 0L0 0L0 130L92 130L92 104L26 104L26 78L76 78L76 52Z'
  ['F']='92|M26 52L26 26L92 26L92 0L0 0L0 130L26 130L26 78L76 78L76 52Z'
  ['G']='106|M0 24.6L0 105.4L24.6 130L106 130L106 55L54 55L54 81L80 81L80 104L35.4 104L26 94.6L26 35.4L35.4 26L96
26L96 0L24.6 0Z'
  ['H']='106|M26 78L80 78L80 130L106 130L106 0L80 0L80 52L26 52L26 0L0 0L0 130L26 130Z'
  ['I']='26|M26 130L26 0L0 0L0 130Z'
  ['J']='83|M48.4 104L33.2 104L17 88.6L0 106.4L0 108.3L22.8 130L59.6 130L83 105.2L83 0L57 0L57 94.8Z'
  ['K']='102|M26 41.3L26 0L0 0L0 130L26 130L26 80.9L37.2 68L76.3 130L102 130L102 122L55.1 47.5L96.5 0L62 0Z'
  ['L']='86|M86 130L86 104L26 104L26 0L0 0L0 130Z'
  ['M']='120|M60 110L94 63.7L94 130L120 130L120 0L108.5 0L60 66L11.5 0L0 0L0 130L26 130L26 63.7Z'
  ['N']='106|M104.1 130L106 130L106 0L80 0L80 72.3L1.9 0L0 0L0 130L26 130L26 57.7Z'
  ['O']='114|M24.6 0L0 24.6L0 105.4L24.6 130L89.4 130L114 105.4L114 24.6L89.4 0L40 0L30 0ZM78.6 26L88 35.4L88
94.6L78.6 104L35.4 104L26 94.6L26 35.4L35.4 26L40 26Z'
  ['P']='105|M80.4 83L105 58.4L105 25.6L79.4 0L0 0L0 130L26 130L26 83ZM68.6 26L79 36.4L79 47.6L69.6 57L26 57L26
26Z'
  ['Q']='118|M0 24.6L0 105.4L24.6 130L89.4 130L91.9 127.4L94.1 130L118 130L118 118.1L110.4 109L114 105.4L114
24.6L89.4 0L40 0L30 0L24.6 0ZM88 35.4L88 82.1L76 67.7L56 84.3L72.4 104L35.4 104L26 94.6L26 35.4L35.4
26L40 26L78.6 26Z'
  ['R']='106|M76.4 130L105 130L106 129.3L106 127.6L76.3 83L80.4 83L105 58.4L105 25.6L79.4 0L0 0L0 130L26 130L26
83L45 83ZM79 36.4L79 47.6L69.6 57L59 57L58.8 56.8L58.5 57L26 57L26 26L68.6 26Z'
  ['S']='105|M0 24.6L0 55.4L22.6 78L71.6 78L79 85.4L79 94.6L69.6 104L10 104L10 130L80.4 130L105 105.4L105
74.6L82.4 52L33.4 52L26 44.6L26 35.4L35.4 26L92 26L92 0L24.6 0Z'
  ['T']='104|M0 0L0 26L39 26L39 130L65 130L65 26L104 26L104 0Z'
  ['U']='106|M24.6 130L81.4 130L106 105.4L106 0L80 0L80 94.6L70.6 104L35.4 104L26 94.6L26 0L0 0L0 105.4Z'
  ['V']='116|M116 14.8L116 0L94.1 0L58 83.3L21.9 0L0 0L0 14.8L49.9 130L66.1 130Z'
  ['W']='156|M78 63L106.7 130L122.6 130L156 22.9L156 0L135.9 0L112.1 76.5L79.3 0L76.7 0L43.9 76.5L20.1 0L0 0L0
22.9L33.4 130L49.3 130Z'
  ['X']='108|M69.4 65L108 4.7L108 0L80.2 0L54 40.9L27.8 0L0 0L0 4.7L38.6 65L0 125.3L0 130L27.8 130L54 89.1L80.2
130L108 130L108 125.3Z'
  ['Y']='108|M54 43.9L25.9 0L0 0L0 7.8L41 71.8L41 130L67 130L67 71.8L108 7.8L108 0L82.1 0Z'
  ['Z']='96|M4 0L4 26L58.4 26L6.4 104L4 104L4 107.6L1.2 111.8L4 113.7L4 130L94 130L94 104L37.6 104L94.8 18.2L84
11L84 0Z'
  ['_']='70|M70 104L0 104L0 130L70 130Z'
)
make_logo() {
  local name="$1" x=8 paths="" cuts="" ch w d i k a
  for ((i=0; i<${#name}; i++)); do
    ch="${name:i:1}"; w="${GLYPH[$ch]%%|*}"; d="${GLYPH[$ch]#*|}"; d="${d//[$'\r\n']/ }"
    [ -n "$d" ] && paths+="%3Cpath transform=%22translate($x 0)%22 d=%22$d%22/%3E"
    x=$((x + w + 26))
  done
  # three claw marks across the last letters
  for k in 0 1 2; do a=$((x - 60 + k*27)); cuts+="%3Cpath d=%22M$a -14L$((a-68)) 146L$((a-5)) -14Z%22/%3E"; done
  printf '%s' "%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 -2 $((x - 18)) 134%22 width=%22$((x - 18))%22 height=%22134%22%3E%3Cmask id=%22k%22 maskUnits=%22userSpaceOnUse%22 x=%220%22 y=%22-10%22 width=%22$x%22 height=%22160%22%3E%3Cpath fill=%22%23fff%22 d=%22M0 -10H${x}V150H0Z%22/%3E%3Cg stroke=%22%23000%22 stroke-width=%221.5%22%3E$cuts%3C/g%3E%3C/mask%3E%3Cg fill=%22%23eadfc8%22 fill-rule=%22evenodd%22 mask=%22url(%23k)%22%3E$paths%3C/g%3E%3C/svg%3E"
}

# Start clean: drop an earlier copy of this theme, any of its sister themes (so switching is just a
# matter of running another one), the first separate login and header scripts, and any theme.park one.
OLD=()
for t in retro-launch sun-chariot wolf-pack deep-shift drop-bear '[a-z]*-login' '[a-z]*-header'; do
  OLD+=(-e "/<!-- $t start -->/,/<!-- $t end -->/d")
done
sed "${OLD[@]}" -e "/<link data-tp='/d" \
    -e "/<script type='text\/javascript' src='[^']*\/addons\/unraid\/login-page\//d" "$LOGIN" > "$WORK/login.php"
sed "${OLD[@]}" "$LAYOUT" > "$WORK/layout.php"

if [ "$DISABLE" != "true" ]; then
  for f in login layout; do
    [ "$(grep -c '^ *</head>' "$WORK/$f.php")" = "1" ] || { echo "The $f page isn't what this script expects. Nothing changed."; exit 1; }
  done

  # The styling, in plain text so you can read it. Three things to know:
  #  - Artwork is SVG written inside the CSS, which needs %3C for "less than" and %23 for "#".
  #  - Long pieces of text run over several lines, each ending in a backslash. CSS joins them up.
  #  - The two @font-face blocks at the top are the built-in fonts. They're the only encoded part.
  tr -d '\r' <<'WOLF_CSS' > "$WORK/all.css"
/*== login ==*/
@font-face {
  font-family:WpFont;
  font-weight:500;
  src:url("data:font/woff2;base64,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")
      format("woff2")
}
@font-face {
  font-family:WpFont;
  font-weight:600;
  src:url("data:font/woff2;base64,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") format("woff2")
}
/* --u is one unit of the artwork, so every layer lines up at any screen size */
html {
  height:100%;
  background:#170a10;
  --u:max(100vw/600,100vh/1100);
  --ox:calc(50vw - 300*var(--u));
  --oy:calc(100vh - 1100*var(--u));
  --wx:300;
  --wy:964;
  --wk:.52;
  --px:300;
  --py:900;
  --pr:230;
  --pm:56%
}
@media (min-width:1240px) and (min-aspect-ratio:3/2),(min-width:740px) and (max-height:520px) and
    (min-aspect-ratio:3/2) {
  html {
    --u:max(100vw/2440,100vh/900);
    --ox:0px;
    --oy:calc(50vh - 450*var(--u));
    --wx:478;
    --wy:550;
    --wk:1;
    --px:500;
    --py:372;
    --pr:300;
    --pm:65%
  }
}
html body {
  min-height:100%;
  box-sizing:border-box;
  background:none;
  color:#eadfc8;
  font:500 16px/1.4 WpFont,sans-serif;
  overflow-x:hidden
}
/* scene, two sets of eyes, the wolf, embers */
body::before,body::after,html::before,html::after {
  content:"";
  position:fixed;
  pointer-events:none;
  background:center bottom/cover no-repeat
}
body::before,html::before,html::after {
  left:0;
  top:0;
  width:100vw;
  height:100vh
}
body::before {
  z-index:-5;
  background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 600 11\
00%22 preserveAspectRatio=%22xMidYMax slice%22%3E%3Cpath fill=%22%23170a10%22 d=%22M0 0H600V1100H0Z%22/%3E%3Cl\
inearGradient id=%22g%22 x1=%220%22 y1=%220%22 x2=%220%22 y2=%221%22%3E%3Cstop offset=%220%22 stop-color=%22%2\
35a1a18%22 stop-opacity=%220%22/%3E%3Cstop offset=%221%22 stop-color=%22%235a1a18%22 stop-opacity=%22.75%22/%3\
E%3C/linearGradient%3E%3Cpath fill=%22url(%23g)%22 d=%22M0 600H600V1000H0Z%22/%3E%3Cg fill=%22%23eadfc8%22%3E%\
3Ccircle cx=%22474%22 cy=%22627%22 r=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%22141%22 cy=%22190%22 r=%22\
1%22 opacity=%220.55%22/%3E%3Ccircle cx=%22514%22 cy=%22474%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%2\
2567%22 cy=%22631%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%22388%22 cy=%22173%22 r=%222%22 opacity=%22\
0.85%22/%3E%3Ccircle cx=%22432%22 cy=%22160%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%2252%22 cy=%22113\
%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%2264%22 cy=%22792%22 r=%222%22 opacity=%220.85%22/%3E%3Ccirc\
le cx=%22104%22 cy=%22298%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%22229%22 cy=%22743%22 r=%222%22 opa\
city=%220.35%22/%3E%3Ccircle cx=%22273%22 cy=%22214%22 r=%222%22 opacity=%220.55%22/%3E%3Ccircle cx=%22349%22 \
cy=%22828%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%225%22 cy=%22421%22 r=%221%22 opacity=%220.55%22/%3\
E%3Ccircle cx=%22503%22 cy=%22142%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22434%22 cy=%22753%22 r=%22\
1%22 opacity=%220.85%22/%3E%3Ccircle cx=%223%22 cy=%22124%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%223\
38%22 cy=%228%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22552%22 cy=%2217%22 r=%221%22 opacity=%220.85%\
22/%3E%3Ccircle cx=%22508%22 cy=%22550%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%2270%22 cy=%22407%22 r\
=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%2295%22 cy=%22717%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx\
=%2242%22 cy=%2255%22 r=%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%22152%22 cy=%22763%22 r=%221.4%22 opacit\
y=%220.85%22/%3E%3Ccircle cx=%22589%22 cy=%2235%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%22412%22 cy=%\
22242%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%22517%22 cy=%2244%22 r=%221.4%22 opacity=%220.85%22/%3E\
%3Ccircle cx=%22534%22 cy=%22604%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22112%22 cy=%22884%22 r=%221\
.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%22215%22 cy=%22411%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%\
2218%22 cy=%22388%22 r=%221.4%22 opacity=%220.35%22/%3E%3Ccircle cx=%22443%22 cy=%22114%22 r=%221%22 opacity=%\
220.35%22/%3E%3Ccircle cx=%22454%22 cy=%22276%22 r=%221.4%22 opacity=%220.35%22/%3E%3Ccircle cx=%22314%22 cy=%\
22644%22 r=%221.4%22 opacity=%220.35%22/%3E%3Ccircle cx=%22529%22 cy=%22802%22 r=%221%22 opacity=%220.35%22/%3\
E%3Ccircle cx=%22390%22 cy=%22799%22 r=%222%22 opacity=%220.55%22/%3E%3Ccircle cx=%22354%22 cy=%22726%22 r=%22\
1%22 opacity=%220.85%22/%3E%3Ccircle cx=%2267%22 cy=%22435%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22\
410%22 cy=%22522%22 r=%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%22378%22 cy=%22142%22 r=%221.4%22 opacity=\
%220.35%22/%3E%3Ccircle cx=%22265%22 cy=%2230%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22269%22 cy=%22\
168%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%22151%22 cy=%2212%22 r=%221%22 opacity=%220.35%22/%3E%3Cc\
ircle cx=%22461%22 cy=%22213%22 r=%222%22 opacity=%220.55%22/%3E%3Ccircle cx=%2215%22 cy=%22817%22 r=%221.4%22\
 opacity=%220.55%22/%3E%3Ccircle cx=%22144%22 cy=%22492%22 r=%221.4%22 opacity=%220.35%22/%3E%3Ccircle cx=%228\
8%22 cy=%22765%22 r=%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%22120%22 cy=%2267%22 r=%222%22 opacity=%220.\
55%22/%3E%3Ccircle cx=%22145%22 cy=%22720%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%22173%22 cy=%22679%\
22 r=%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%22506%22 cy=%22357%22 r=%221%22 opacity=%220.35%22/%3E%3Cci\
rcle cx=%22283%22 cy=%22541%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%2286%22 cy=%22166%22 r=%221%22 op\
acity=%220.35%22/%3E%3Ccircle cx=%22207%22 cy=%22180%22 r=%222%22 opacity=%220.55%22/%3E%3Ccircle cx=%22572%22\
 cy=%22558%22 r=%222%22 opacity=%220.35%22/%3E%3Ccircle cx=%22177%22 cy=%22561%22 r=%222%22 opacity=%220.85%22\
/%3E%3Ccircle cx=%22268%22 cy=%22548%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%2229%22 cy=%22594%22 r=%\
222%22 opacity=%220.85%22/%3E%3Ccircle cx=%22316%22 cy=%22536%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=\
%22587%22 cy=%22555%22 r=%221.4%22 opacity=%220.35%22/%3E%3Ccircle cx=%22229%22 cy=%22737%22 r=%221%22 opacity\
=%220.35%22/%3E%3Ccircle cx=%22102%22 cy=%22716%22 r=%222%22 opacity=%220.55%22/%3E%3Ccircle cx=%2261%22 cy=%2\
2501%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%2229%22 cy=%22382%22 r=%221%22 opacity=%220.55%22/%3E%3C\
circle cx=%22236%22 cy=%22380%22 r=%222%22 opacity=%220.35%22/%3E%3Ccircle cx=%2236%22 cy=%22637%22 r=%221%22 \
opacity=%220.85%22/%3E%3Ccircle cx=%2248%22 cy=%22694%22 r=%222%22 opacity=%220.55%22/%3E%3Ccircle cx=%2270%22\
 cy=%2282%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22185%22 cy=%2286%22 r=%221%22 opacity=%220.35%22/%\
3E%3Ccircle cx=%22363%22 cy=%22639%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%22548%22 cy=%22486%22 r=%2\
21%22 opacity=%220.85%22/%3E%3Ccircle cx=%2277%22 cy=%22341%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%2\
28%22 cy=%22474%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%22152%22 cy=%22395%22 r=%222%22 opacity=%220.\
35%22/%3E%3Ccircle cx=%22108%22 cy=%22357%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22132%22 cy=%22196%\
22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22113%22 cy=%2253%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircl\
e cx=%2284%22 cy=%22381%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%2224%22 cy=%22478%22 r=%221%22 opacit\
y=%220.55%22/%3E%3Ccircle cx=%2283%22 cy=%22241%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22530%22 cy=%\
22699%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22449%22 cy=%22259%22 r=%221%22 opacity=%220.35%22/%3E%\
3Ccircle cx=%22531%22 cy=%22819%22 r=%222%22 opacity=%220.35%22/%3E%3Ccircle cx=%22257%22 cy=%22486%22 r=%221.\
4%22 opacity=%220.85%22/%3E%3Ccircle cx=%22225%22 cy=%22654%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%2\
2281%22 cy=%22135%22 r=%221.4%22 opacity=%220.35%22/%3E%3Ccircle cx=%22191%22 cy=%22361%22 r=%222%22 opacity=%\
220.35%22/%3E%3Ccircle cx=%22309%22 cy=%22879%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22325%22 cy=%22\
449%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22329%22 cy=%22503%22 r=%221.4%22 opacity=%220.55%22/%3E%\
3Ccircle cx=%22440%22 cy=%22213%22 r=%221%22 opacity=%220.55%22/%3E%3C/g%3E%3CradialGradient id=%22th%22%3E%3C\
stop offset=%22.72%22 stop-color=%22%23d2472a%22 stop-opacity=%22.55%22/%3E%3Cstop offset=%221%22 stop-color=%\
22%23d2472a%22 stop-opacity=%220%22/%3E%3C/radialGradient%3E%3Ccircle cx=%22300%22 cy=%22900%22 r=%22317%22 fi\
ll=%22url(%23th)%22/%3E%3CclipPath id=%22tc%22%3E%3Ccircle cx=%22300%22 cy=%22900%22 r=%22230%22/%3E%3C/clipPa\
th%3E%3Cg clip-path=%22url(%23tc)%22%3E%3Ccircle cx=%22300%22 cy=%22900%22 r=%22230%22 fill=%22%238f2118%22/%3\
E%3Ccircle cx=%22337%22 cy=%22872%22 r=%22225%22 fill=%22%23b8321f%22/%3E%3Ccircle cx=%22378%22 cy=%22840%22 r\
=%22207%22 fill=%22%23d14a28%22/%3E%3Cpath fill=%22%23b8321f%22 d=%22M185 757L277 785L369 767L466 799L553 785V\
822L438 831L346 808L254 817Z%22/%3E%3Cpath fill=%22%238f2118%22 d=%22M128 905L208 886L277 909L358 891L443 914L\
518 900L438 930L355 912L282 932L203 907Z%22/%3E%3Cpath fill=%22%23eadfc8%22 d=%22M208 658L231 693L272 684L309 \
700L346 686L378 698L415 658Z%22/%3E%3C/g%3E%3Cpath fill=%22%233a1217%22 d=%22M0 1100L0 943L47 946L97 952L122 9\
34L182 940L215 960L259 955L303 949L332 948L394 944L450 947L475 949L524 936L548 951L592 946L600 940V1100Z%22/%3\
E%3Cpath fill=%22%230d0609%22 d=%22M0 1100V985L90 972L150 978L215 962H390L450 975L520 968L600 984V1100Z%22/%3E\
%3Cg transform=%22translate(508 972) scale(-0.24 0.24)%22%3E%3Cg fill=%22%230d0609%22%3E%3Cpath class=%22tl%22\
 d=%22M-92 -160L-108 -146L-128 -108L-142 -70L-139 -38L-126 -20L-122 -48L-110 -76L-96 -96L-84 -130Z%22/%3E%3Cpa\
th d=%22M-60 -100L-44 -66L-54 -44L-44 -12L-48 0H-20L-22 -8L-32 -13L-34 -44L-14 -72L0 -100Z%22/%3E%3Cpath d=%22\
M20 -174L58 -181L96 -194L130 -186L152 -162L157 -141L160 -128L138 -102L126 -52L123 -14L134 -9L136 0L104 0L107 -\
14L108 -50L106 -88L98 -84L85 -50L80 -14L90 -9L92 0L60 0L63 -14L66 -48L62 -84L48 -88L0 -100L-40 -96L-66 -74L-90\
 -48L-86 -15L-74 -9L-72 0L-104 0L-100 -14L-112 -52L-101 -72L-100 -92L-108 -146L-84 -166L-40 -174Z%22/%3E%3C/g%\
3E%3Cg class=%22hd%22%3E%3Cpath fill=%22%230d0609%22 d=%22M58 -181L74 -192L88 -194L100 -211L116 -212L124 -234L\
140 -236L160 -258L134 -270L175 -285L182 -291L196 -301L211 -304L238 -329L245 -329L248 -320L223 -287L248 -301L25\
5 -300L253 -291L234 -271L224 -250L214 -222L196 -205L198 -192L177 -174L180 -162L157 -141L160 -128L122 -112L84 -\
130Z%22/%3E%3C/g%3E%3Cg fill=%22none%22 stroke=%22%23e0a33e%22 stroke-width=%225%22 stroke-linecap=%22round%22\
 opacity=%22.8%22%3E%3C/g%3E%3C/g%3E%3C/svg%3E")
}
html::before {
  z-index:-3;
  background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 600 11\
00%22 preserveAspectRatio=%22xMidYMax slice%22%3E%3Cg transform=%22translate(110 1010) scale(0.9)%22 fill=%22%\
23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g\
%3E%3C/g%3E%3Cg transform=%22translate(500 1012) scale(0.8)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15\
 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate\
(330 1072) scale(0.7)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%\
22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E")
}
html::after {
  z-index:-3;
  background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 600 11\
00%22 preserveAspectRatio=%22xMidYMax slice%22%3E%3Cg transform=%22translate(180 1046) scale(1)%22 fill=%22%23\
ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3\
E%3C/g%3E%3Cg transform=%22translate(420 1060) scale(0.8)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -\
5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E")
}
body::after {
  z-index:-2;
  left:calc(var(--ox) + (var(--wx) - 160*var(--wk))*var(--u));
  top:calc(var(--oy) + (var(--wy) - 440*var(--wk))*var(--u));
  width:calc(520*var(--wk)*var(--u));
  height:calc(460*var(--wk)*var(--u));
  background:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%22-160 -440 520 46\
0%22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cstyle%3E.ey,.r0,.r1,.r2%7Bopacity:0%7D%3C/style%3E%3Cg fill=\
%22%230d0609%22%3E%3Cpath class=%22tl%22 d=%22M-92 -160L-108 -146L-128 -108L-142 -70L-139 -38L-126 -20L-122 -4\
8L-110 -76L-96 -96L-84 -130Z%22/%3E%3Cpath d=%22M-60 -100L-44 -66L-54 -44L-44 -12L-48 0H-20L-22 -8L-32 -13L-34\
 -44L-14 -72L0 -100Z%22/%3E%3Cpath d=%22M20 -174L58 -181L96 -194L130 -186L152 -162L157 -141L160 -128L138 -102L\
126 -52L123 -14L134 -9L136 0L104 0L107 -14L108 -50L106 -88L98 -84L85 -50L80 -14L90 -9L92 0L60 0L63 -14L66 -48L\
62 -84L48 -88L0 -100L-40 -96L-66 -74L-90 -48L-86 -15L-74 -9L-72 0L-104 0L-100 -14L-112 -52L-101 -72L-100 -92L-\
108 -146L-84 -166L-40 -174Z%22/%3E%3C/g%3E%3Cpath fill=%22%235a1a18%22 d=%22M66 -183L58 -181L20 -174L-40 -174L\
-84 -166L-108 -146L-86 -154L-40 -162L22 -162L66 -168Z%22/%3E%3Cg class=%22hd%22%3E%3Cpath fill=%22%230d0609%22\
 d=%22M58 -181L74 -192L88 -194L100 -211L116 -212L124 -234L140 -236L160 -258L134 -270L175 -285L182 -291L196 -30\
1L211 -304L238 -329L245 -329L248 -320L223 -287L248 -301L255 -300L253 -291L234 -271L224 -250L214 -222L196 -205L\
198 -192L177 -174L180 -162L157 -141L160 -128L122 -112L84 -130Z%22/%3E%3Cpath fill=%22%235a1a18%22 d=%22M175 -2\
85L134 -270L160 -258L140 -236L124 -234L116 -212L100 -211L88 -194L74 -192L58 -181L100 -192L130 -215L152 -238L17\
6 -262L194 -290Z%22/%3E%3Cpath class=%22ey%22 fill=%22%23ffc24d%22 d=%22M196 -287L208 -291L204 -284Z%22/%3E%3C\
/g%3E%3Cg fill=%22none%22 stroke=%22%23e0a33e%22 stroke-width=%225%22 stroke-linecap=%22round%22 opacity=%22.8\
%22%3E%3Cpath class=%22r0%22 d=%22M262 -372A44 44 0 0 1 300 -318%22/%3E%3Cpath class=%22r1%22 d=%22M284 -386A7\
4 74 0 0 1 324 -314%22/%3E%3Cpath class=%22r2%22 d=%22M306 -400A104 104 0 0 1 348 -310%22/%3E%3C/g%3E%3C/svg%3\
E") 0 0/100% 100% no-repeat
}
#login::after {
  content:"";
  display:block;
  position:fixed;
  z-index:-1;
  pointer-events:none;
  inset:0 0 -900px 0;
  background:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 700 900%22 p\
reserveAspectRatio=%22xMidYMid meet%22%3E%3Ccircle cx=%22495%22 cy=%22285%22 r=%222.2%22 fill=%22%23e2502a%22 \
opacity=%220.9%22/%3E%3Ccircle cx=%22368%22 cy=%22156%22 r=%221.6%22 fill=%22%23ff8a3c%22 opacity=%220.7%22/%3\
E%3Ccircle cx=%22504%22 cy=%22290%22 r=%222.2%22 fill=%22%23ffc24d%22 opacity=%220.9%22/%3E%3Ccircle cx=%22625\
%22 cy=%22243%22 r=%222.2%22 fill=%22%23ff8a3c%22 opacity=%220.9%22/%3E%3Ccircle cx=%22649%22 cy=%22158%22 r=%\
221.6%22 fill=%22%23ffc24d%22 opacity=%220.5%22/%3E%3Ccircle cx=%22357%22 cy=%22225%22 r=%221.2%22 fill=%22%23\
e2502a%22 opacity=%220.5%22/%3E%3Ccircle cx=%2286%22 cy=%22535%22 r=%222.2%22 fill=%22%23ffc24d%22 opacity=%22\
0.9%22/%3E%3Ccircle cx=%22424%22 cy=%22827%22 r=%221.2%22 fill=%22%23ff8a3c%22 opacity=%220.5%22/%3E%3Ccircle \
cx=%22687%22 cy=%22531%22 r=%221.2%22 fill=%22%23ff8a3c%22 opacity=%220.7%22/%3E%3Ccircle cx=%22464%22 cy=%221\
25%22 r=%222.2%22 fill=%22%23ffc24d%22 opacity=%220.5%22/%3E%3Ccircle cx=%22562%22 cy=%22330%22 r=%222.2%22 fi\
ll=%22%23e2502a%22 opacity=%220.5%22/%3E%3Ccircle cx=%2262%22 cy=%22578%22 r=%221.2%22 fill=%22%23e2502a%22 op\
acity=%220.5%22/%3E%3Ccircle cx=%22420%22 cy=%22632%22 r=%221.6%22 fill=%22%23e2502a%22 opacity=%220.9%22/%3E%\
3Ccircle cx=%22490%22 cy=%22498%22 r=%222.2%22 fill=%22%23ffc24d%22 opacity=%220.9%22/%3E%3Ccircle cx=%2241%22\
 cy=%22666%22 r=%222.2%22 fill=%22%23ff8a3c%22 opacity=%220.5%22/%3E%3Ccircle cx=%22689%22 cy=%22277%22 r=%221\
.6%22 fill=%22%23ffc24d%22 opacity=%220.9%22/%3E%3C/svg%3E") 0 0/700px 900px;
  opacity:.75
}
html:has(#error)::before,html:has(#error)::after {
  filter:hue-rotate(-38deg) saturate(4)
}
/* the planet burns brighter once both fields are filled */
#login .logo::before {
  content:"";
  position:fixed;
  z-index:-4;
  pointer-events:none;
  left:calc(var(--ox) + (var(--px) - 1.7*var(--pr))*var(--u));
  top:calc(var(--oy) + (var(--py) - 1.7*var(--pr))*var(--u));
  width:calc(3.4*var(--pr)*var(--u));
  height:calc(3.4*var(--pr)*var(--u));
  background:radial-gradient(circle closest-side,#ff8a3c66 0 56%,#ff5a2a77 60%,transparent);
  -webkit-mask-image:linear-gradient(#000 calc(var(--pm) - 5%),transparent var(--pm));
  mask-image:linear-gradient(#000 calc(var(--pm) - 5%),transparent var(--pm));
  opacity:0;
  transition:opacity .6s
}
html:has(#login [type=text]:not(:placeholder-shown)):has(#login [type=password]:not(:placeholder-shown))
    #login .logo::before {
  opacity:1
}
html::before,html::after {
  transition:filter .5s
}
html:has(#login [type=text]:not(:placeholder-shown)):has(#login
    [type=password]:not(:placeholder-shown))::before,html:has(#login
    [type=text]:not(:placeholder-shown)):has(#login [type=password]:not(:placeholder-shown))::after {
  filter:drop-shadow(0 0 6px #ffb03a) brightness(1.3)
}
/* wordmark */
#login .logo {
  position:static;
  height:auto;
  overflow:visible;
  border-radius:0;
  margin:0 auto 1.75rem;
  width:88%
}
.angle:after {
  display:none
}
#login .wordmark {
  padding:0;
  position:static
}
#login .wordmark svg {
  display:none
}
#login .wordmark::before {
  content:"";
  display:block;
  aspect-ratio:5;
  background:var(--logo) center/contain no-repeat
}
/* iron panel */
#login {
  width:min(420px,calc(100% - 2rem));
  margin:0 auto;
  padding:9vh 0 2rem;
  background:none;
  border-radius:0;
  box-shadow:none
}
#login .content {
  position:relative;
  padding:2.6rem 2.25rem 2.25rem;
  border:1px solid #a87a34;
  border-top:4px solid #b8321f;
  background:radial-gradient(circle at 16px 16px,#0d0609 0 3px,#a87a34 3.5px 4.5px,transparent 5px),
      radial-gradient(circle at 16px calc(100% - 16px),#0d0609 0 3px,#a87a34 3.5px 4.5px,transparent 5px),
      radial-gradient(circle at calc(100% - 16px) 16px,#0d0609 0 3px,#a87a34 3.5px 4.5px,transparent 5px),
      radial-gradient(circle at calc(100% - 16px) calc(100% - 16px),#0d0609 0 3px,#a87a34 3.5px 4.5px,
      transparent 5px),#201015;
  box-shadow:0 18px 44px rgba(0,0,0,.6)
}
#login .content::after {
  content:"";
  display:table;
  clear:both
}
#login h1 {
  position:absolute;
  width:1px;
  height:1px;
  overflow:hidden;
  clip-path:inset(50%);
  white-space:nowrap
}
#login h2 {
  font-size:1.375rem;
  line-height:1.25;
  font-weight:600;
  color:#eadfc8;
  margin:0 4.5rem 1.5rem 0;
  min-height:1.75rem
}
#login .form {
  width:100%
}
#login .form p {
  margin:0
}
#login .case {
  position:absolute;
  top:2rem;
  right:2.25rem;
  float:none;
  width:auto;
  font-size:3.25rem;
  line-height:1;
  color:#e0a33e
}
#login .case img {
  max-width:56px;
  max-height:56px
}
#login {
  --ih:3.3rem;
  --im:.9rem
}
#login [type=text],#login [type=password] {
  display:block;
  box-sizing:border-box;
  height:var(--ih);
  font:500 1rem/1.4 WpFont,sans-serif;
  color:#ffe2ad;
  background:#0d0609;
  caret-color:#e0a33e;
  border:2px solid #7d5a2b;
  border-radius:0;
  padding:.8rem .9rem .8rem 3.6rem;
  margin:0 0 var(--im)
}
#login [type=text]::placeholder,#login [type=password]::placeholder {
  color:#b39a78;
  opacity:1
}
#login [type=text]:focus,#login [type=password]:focus {
  border-color:#e0a33e;
  outline:2px solid #e0a33e;
  outline-offset:1px
}
#login input:-webkit-autofill {
  -webkit-text-fill-color:#ffe2ad;
  -webkit-box-shadow:inset 0 0 0 99px #0d0609
}
/* closed eyes beside each field: they open when it's filled */
#login form p:has(input) {
  position:relative
}
#login form p:has(input)::before,#login form p:has(input)::after {
  content:"";
  position:absolute;
  z-index:1;
  pointer-events:none;
  left:.85rem;
  top:calc(var(--ih)/2 - .55rem);
  width:2.02rem;
  height:1.1rem;
  background:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 44 24%22 pre\
serveAspectRatio=%22xMidYMid meet%22%3E%3Cg fill=%22none%22 stroke=%22%238a6a45%22 stroke-width=%222.4%22 stro\
ke-linecap=%22round%22%3E%3Cpath d=%22M5 9L16 15%22/%3E%3Cpath d=%22M39 9L28 15%22/%3E%3C/g%3E%3C/svg%3E")
      center/contain no-repeat
}
#login form p:has(input)::after {
  top:calc(var(--ih)*1.5 + var(--im) - .55rem)
}
#login form p:has([type=text]:not(:placeholder-shown))::before,#login form
    p:has([type=password]:not(:placeholder-shown))::after {
  background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 44 24%\
22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cg fill=%22%23ffc24d%22 opacity=%221%22%3E%3Cpath d=%22M4 5L18 \
13L14 18L6 14Z%22/%3E%3Cpath d=%22M40 5L26 13L30 18L38 14Z%22/%3E%3C/g%3E%3C/svg%3E");
  filter:drop-shadow(0 0 5px #ff8a3c)
}
#login .form form .button,#login .form form .button:hover {
  display:block;
  width:100%;
  margin:.35rem 0 1.4rem;
  padding:1rem;
  border:0;
  border-radius:0;
  clip-path:polygon(14px 0,100% 0,100% calc(100% - 14px),calc(100% - 14px) 100%,0 100%,0 14px);
  font:600 1.125rem/1 WpFont,sans-serif;
  letter-spacing:.12em;
  text-transform:uppercase;
  color:#fff4de;
  background:#b8321f;
  cursor:pointer;
  transition:background .3s
}
#login .form form .button:hover {
  background:#cf3d26
}
#login .form form .button:active {
  background:#8f2118
}
#login .form form:not(:has([type=text]:not(:placeholder-shown)):has([type=password]:not(:placeholder-shown)))
    .button {
  background:#6a2219
}
#login .form form .button:focus-visible {
  outline:3px solid #e0a33e;
  outline-offset:-6px
}
#login .form p.error {
  margin:0 0 1.4rem;
  padding:.8rem .9rem;
  color:#ffd9cc;
  background:#4a0f10;
  border-left:4px solid #ff5a36
}
#login .form p.error:empty {
  display:none
}
#login .content>a {
  color:#e0a33e;
  font-size:.9375rem;
  font-weight:500;
  letter-spacing:0;
  text-transform:none;
  text-decoration:underline;
  text-underline-offset:3px
}
#login .content>a:hover {
  color:#ffd58a
}
@media (max-width:500px) {
  #login {
    padding-top:6vh
  }
  #login .logo {
    margin-bottom:1.25rem
  }
  #login .content {
    padding:2.2rem 1.5rem 1.6rem
  }
  #login .case {
    right:1.5rem
  }
}
@media (max-height:520px) and (max-width:739.98px) {
  #login {
    padding-top:1rem
  }
  #login .logo {
    display:none
  }
}
@media (min-width:1240px) and (min-aspect-ratio:3/2),(min-width:740px) and (max-height:520px) and
    (min-aspect-ratio:3/2) {
  body::before,html::before,html::after {
    background-position:left center
  }
  body::before {
    background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 2440\
 900%22 preserveAspectRatio=%22xMinYMid slice%22%3E%3Cpath fill=%22%23170a10%22 d=%22M0 0H2440V900H0Z%22/%3E%3\
ClinearGradient id=%22g%22 x1=%220%22 y1=%220%22 x2=%220%22 y2=%221%22%3E%3Cstop offset=%220%22 stop-color=%22\
%237a2318%22 stop-opacity=%220%22/%3E%3Cstop offset=%221%22 stop-color=%22%237a2318%22 stop-opacity=%22.75%22/\
%3E%3C/linearGradient%3E%3Cpath fill=%22url(%23g)%22 d=%22M0 250H2440V640H0Z%22/%3E%3Cg fill=%22%23eadfc8%22%3\
E%3Ccircle cx=%22966%22 cy=%22310%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%221622%22 cy=%22490%22 r=%2\
21%22 opacity=%220.35%22/%3E%3Ccircle cx=%22272%22 cy=%2220%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%2\
21185%22 cy=%2260%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%222198%22 cy=%22368%22 r=%221.4%22 opacity=\
%220.35%22/%3E%3Ccircle cx=%22434%22 cy=%22268%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%221066%22 cy=%\
22278%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%221269%22 cy=%22296%22 r=%221.4%22 opacity=%220.35%22/%\
3E%3Ccircle cx=%221382%22 cy=%22397%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%221013%22 cy=%22484%22 r=\
%221.4%22 opacity=%220.35%22/%3E%3Ccircle cx=%222243%22 cy=%22307%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle\
 cx=%222344%22 cy=%22319%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%221735%22 cy=%22295%22 r=%222%22 opa\
city=%220.55%22/%3E%3Ccircle cx=%22660%22 cy=%22238%22 r=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%22177%2\
2 cy=%2283%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%221148%22 cy=%22531%22 r=%222%22 opacity=%220.85%2\
2/%3E%3Ccircle cx=%221404%22 cy=%22148%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%221690%22 cy=%22207%22\
 r=%222%22 opacity=%220.55%22/%3E%3Ccircle cx=%22752%22 cy=%22364%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle\
 cx=%222411%22 cy=%22328%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22413%22 cy=%2263%22 r=%221%22 opaci\
ty=%220.55%22/%3E%3Ccircle cx=%222384%22 cy=%22243%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22727%22 c\
y=%22297%22 r=%222%22 opacity=%220.35%22/%3E%3Ccircle cx=%22175%22 cy=%22365%22 r=%221%22 opacity=%220.55%22/%\
3E%3Ccircle cx=%221339%22 cy=%2218%22 r=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%221317%22 cy=%22156%22 r\
=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%22318%22 cy=%22300%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle c\
x=%221196%22 cy=%22139%22 r=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%22650%22 cy=%22339%22 r=%221%22 opac\
ity=%220.55%22/%3E%3Ccircle cx=%22183%22 cy=%22465%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%221485%22 \
cy=%22297%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22848%22 cy=%22434%22 r=%221%22 opacity=%220.35%22/\
%3E%3Ccircle cx=%22243%22 cy=%2263%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%22690%22 cy=%22153%22 r=%2\
21%22 opacity=%220.85%22/%3E%3Ccircle cx=%222009%22 cy=%22255%22 r=%221.4%22 opacity=%220.35%22/%3E%3Ccircle c\
x=%22500%22 cy=%22541%22 r=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%22820%22 cy=%22489%22 r=%221%22 opaci\
ty=%220.35%22/%3E%3Ccircle cx=%221797%22 cy=%22420%22 r=%222%22 opacity=%220.35%22/%3E%3Ccircle cx=%22897%22 c\
y=%22431%22 r=%222%22 opacity=%220.35%22/%3E%3Ccircle cx=%221752%22 cy=%22220%22 r=%222%22 opacity=%220.35%22/\
%3E%3Ccircle cx=%22129%22 cy=%2237%22 r=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%22992%22 cy=%22538%22 r=\
%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%221708%22 cy=%22267%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle c\
x=%22210%22 cy=%22322%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%221650%22 cy=%2241%22 r=%222%22 opacity\
=%220.55%22/%3E%3Ccircle cx=%22380%22 cy=%22440%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%22677%22 cy=%\
22344%22 r=%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%221930%22 cy=%22322%22 r=%222%22 opacity=%220.85%22/%\
3E%3Ccircle cx=%22881%22 cy=%22274%22 r=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%222033%22 cy=%2276%22 r=\
%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%22783%22 cy=%2245%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle c\
x=%22522%22 cy=%22275%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%221902%22 cy=%22483%22 r=%222%22 opacit\
y=%220.55%22/%3E%3Ccircle cx=%22895%22 cy=%223%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%2253%22 cy=%22\
263%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%221560%22 cy=%22227%22 r=%221%22 opacity=%220.35%22/%3E%3\
Ccircle cx=%22663%22 cy=%22338%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%221800%22 cy=%2227%22 r=%221%2\
2 opacity=%220.35%22/%3E%3Ccircle cx=%222435%22 cy=%22115%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%221\
052%22 cy=%22142%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22326%22 cy=%22535%22 r=%221%22 opacity=%220\
.55%22/%3E%3Ccircle cx=%221420%22 cy=%2276%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%221858%22 cy=%2239\
0%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%221591%22 cy=%22239%22 r=%222%22 opacity=%220.55%22/%3E%3Cc\
ircle cx=%22389%22 cy=%2279%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%221498%22 cy=%22524%22 r=%222%22 \
opacity=%220.55%22/%3E%3Ccircle cx=%221819%22 cy=%2268%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%221238\
%22 cy=%22490%22 r=%222%22 opacity=%220.35%22/%3E%3Ccircle cx=%222286%22 cy=%22171%22 r=%221.4%22 opacity=%220\
.35%22/%3E%3Ccircle cx=%22722%22 cy=%22152%22 r=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%221386%22 cy=%22\
264%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%22691%22 cy=%225%22 r=%221.4%22 opacity=%220.35%22/%3E%3C\
circle cx=%222232%22 cy=%22113%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%221983%22 cy=%22538%22 r=%221%\
22 opacity=%220.85%22/%3E%3Ccircle cx=%221005%22 cy=%22421%22 r=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%\
22938%22 cy=%22184%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%22216%22 cy=%22320%22 r=%222%22 opacity=%2\
20.85%22/%3E%3Ccircle cx=%221251%22 cy=%22518%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%221810%22 cy=%2\
2401%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%221483%22 cy=%22348%22 r=%221%22 opacity=%220.55%22/%3E%\
3Ccircle cx=%22338%22 cy=%22147%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%221523%22 cy=%22202%22 r=%221\
.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%22382%22 cy=%2278%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%2\
2735%22 cy=%22337%22 r=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%22715%22 cy=%22307%22 r=%221%22 opacity=%\
220.85%22/%3E%3Ccircle cx=%2282%22 cy=%22536%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22403%22 cy=%221\
62%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%222028%22 cy=%2278%22 r=%221%22 opacity=%220.35%22/%3E%3Cc\
ircle cx=%221962%22 cy=%22227%22 r=%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%221663%22 cy=%22243%22 r=%222\
%22 opacity=%220.85%22/%3E%3Ccircle cx=%22905%22 cy=%22317%22 r=%221.4%22 opacity=%220.35%22/%3E%3Ccircle cx=%\
221337%22 cy=%22550%22 r=%222%22 opacity=%220.55%22/%3E%3Ccircle cx=%222073%22 cy=%22410%22 r=%221.4%22 opacit\
y=%220.55%22/%3E%3Ccircle cx=%221795%22 cy=%22421%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22753%22 cy\
=%22553%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%222298%22 cy=%22373%22 r=%222%22 opacity=%220.55%22/%\
3E%3Ccircle cx=%22114%22 cy=%22159%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%221422%22 cy=%22319%22 r=%\
221%22 opacity=%220.55%22/%3E%3Ccircle cx=%221980%22 cy=%22227%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx\
=%22271%22 cy=%22152%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%221225%22 cy=%22135%22 r=%221%22 opacity\
=%220.35%22/%3E%3Ccircle cx=%221629%22 cy=%22551%22 r=%221.4%22 opacity=%220.35%22/%3E%3Ccircle cx=%222147%22 \
cy=%22251%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22841%22 cy=%2232%22 r=%221.4%22 opacity=%220.35%22\
/%3E%3Ccircle cx=%22498%22 cy=%22277%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%221183%22 cy=%22176%22 r\
=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%221699%22 cy=%22133%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle \
cx=%221492%22 cy=%222%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%221687%22 cy=%22157%22 r=%221%22 opacit\
y=%220.55%22/%3E%3Ccircle cx=%221983%22 cy=%22519%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22688%22 cy\
=%22167%22 r=%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%221602%22 cy=%22550%22 r=%221.4%22 opacity=%220.55%\
22/%3E%3Ccircle cx=%221345%22 cy=%22174%22 r=%222%22 opacity=%220.35%22/%3E%3Ccircle cx=%221732%22 cy=%2228%22\
 r=%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%2277%22 cy=%22311%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircl\
e cx=%22641%22 cy=%22118%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22947%22 cy=%228%22 r=%222%22 opacit\
y=%220.85%22/%3E%3Ccircle cx=%222180%22 cy=%22189%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%221554%22 c\
y=%22344%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%222405%22 cy=%22192%22 r=%221%22 opacity=%220.55%22/\
%3E%3Ccircle cx=%221461%22 cy=%22312%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%22152%22 cy=%22217%22 r=\
%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%222420%22 cy=%22314%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle\
 cx=%221389%22 cy=%2285%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22424%22 cy=%2239%22 r=%221.4%22 opac\
ity=%220.85%22/%3E%3Ccircle cx=%221950%22 cy=%22361%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22176%22 \
cy=%22510%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22822%22 cy=%2273%22 r=%221.4%22 opacity=%220.85%22\
/%3E%3Ccircle cx=%22564%22 cy=%22315%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%222086%22 cy=%220%22 r=%\
221%22 opacity=%220.35%22/%3E%3Ccircle cx=%221123%22 cy=%2218%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=\
%221958%22 cy=%22148%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%221020%22 cy=%22353%22 r=%221.4%22 opaci\
ty=%220.55%22/%3E%3Ccircle cx=%221649%22 cy=%2234%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%222022%22 c\
y=%2265%22 r=%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%221158%22 cy=%22212%22 r=%222%22 opacity=%220.55%22\
/%3E%3Ccircle cx=%22716%22 cy=%22219%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%221790%22 cy=%22282%22 r\
=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%221677%22 cy=%22328%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircl\
e cx=%221145%22 cy=%22523%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%221650%22 cy=%22269%22 r=%221.4%22 \
opacity=%220.85%22/%3E%3Ccircle cx=%22542%22 cy=%22320%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22377%\
22 cy=%22216%22 r=%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%22885%22 cy=%22511%22 r=%221%22 opacity=%220.8\
5%22/%3E%3Ccircle cx=%221394%22 cy=%228%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%22834%22 cy=%22170%22\
 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%222126%22 cy=%2297%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle\
 cx=%221214%22 cy=%22154%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%22734%22 cy=%2227%22 r=%221%22 opaci\
ty=%220.85%22/%3E%3Ccircle cx=%22844%22 cy=%22269%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%221328%22 c\
y=%22336%22 r=%221.4%22 opacity=%220.35%22/%3E%3Ccircle cx=%22703%22 cy=%22220%22 r=%221%22 opacity=%220.35%22\
/%3E%3Ccircle cx=%22657%22 cy=%2258%22 r=%221.4%22 opacity=%220.85%22/%3E%3Ccircle cx=%222022%22 cy=%22106%22 \
r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%221606%22 cy=%22490%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle\
 cx=%221325%22 cy=%22370%22 r=%222%22 opacity=%220.85%22/%3E%3Ccircle cx=%221662%22 cy=%2237%22 r=%221%22 opac\
ity=%220.35%22/%3E%3Ccircle cx=%22626%22 cy=%22366%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22975%22 c\
y=%22372%22 r=%221%22 opacity=%220.85%22/%3E%3Ccircle cx=%221409%22 cy=%22392%22 r=%221.4%22 opacity=%220.85%2\
2/%3E%3Ccircle cx=%22458%22 cy=%22229%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22757%22 cy=%22547%22 r\
=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%22110%22 cy=%22120%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle c\
x=%221317%22 cy=%22554%22 r=%222%22 opacity=%220.35%22/%3E%3Ccircle cx=%221254%22 cy=%22402%22 r=%221%22 opaci\
ty=%220.35%22/%3E%3Ccircle cx=%221538%22 cy=%22474%22 r=%221.4%22 opacity=%220.55%22/%3E%3Ccircle cx=%2223%22 \
cy=%22457%22 r=%221%22 opacity=%220.55%22/%3E%3Ccircle cx=%22121%22 cy=%22428%22 r=%221%22 opacity=%220.35%22/\
%3E%3Ccircle cx=%221353%22 cy=%22302%22 r=%221%22 opacity=%220.35%22/%3E%3Ccircle cx=%221972%22 cy=%22165%22 r\
=%221%22 opacity=%220.35%22/%3E%3C/g%3E%3CradialGradient id=%22ph%22%3E%3Cstop offset=%22.72%22 stop-color=%22\
%23d2472a%22 stop-opacity=%22.55%22/%3E%3Cstop offset=%221%22 stop-color=%22%23d2472a%22 stop-opacity=%220%22/\
%3E%3C/radialGradient%3E%3Ccircle cx=%22500%22 cy=%22372%22 r=%22414%22 fill=%22url(%23ph)%22/%3E%3CclipPath i\
d=%22pc%22%3E%3Ccircle cx=%22500%22 cy=%22372%22 r=%22300%22/%3E%3C/clipPath%3E%3Cg clip-path=%22url(%23pc)%22\
%3E%3Ccircle cx=%22500%22 cy=%22372%22 r=%22300%22 fill=%22%238f2118%22/%3E%3Ccircle cx=%22548%22 cy=%22336%22\
 r=%22294%22 fill=%22%23b8321f%22/%3E%3Ccircle cx=%22602%22 cy=%22294%22 r=%22270%22 fill=%22%23d14a28%22/%3E%\
3Cpath fill=%22%23b8321f%22 d=%22M350 186L470 222L590 198L716 240L830 222V270L680 282L560 252L440 264Z%22/%3E%\
3Cpath fill=%22%238f2118%22 d=%22M275 378L380 354L470 384L575 360L686 390L785 372L680 411L572 387L476 414L374 \
381Z%22/%3E%3Cpath fill=%22%23eadfc8%22 d=%22M380 57L410 102L464 90L512 111L560 93L602 108L650 57Z%22/%3E%3C/g\
%3E%3Ccircle cx=%221010%22 cy=%22150%22 r=%2230%22 fill=%22%23c9b79b%22/%3E%3Ccircle cx=%221001.0%22 cy=%22156\
.0%22 r=%2223.4%22 fill=%22%238d7a68%22/%3E%3Ccircle cx=%221020.5%22 cy=%22141.0%22 r=%226.0%22 fill=%22%238d7\
a68%22/%3E%3Ccircle cx=%221180%22 cy=%22262%22 r=%2213%22 fill=%22%23c9b79b%22/%3E%3Ccircle cx=%221176.1%22 cy\
=%22264.6%22 r=%2210.1%22 fill=%22%238d7a68%22/%3E%3Ccircle cx=%221184.5%22 cy=%22258.1%22 r=%222.6%22 fill=%2\
2%238d7a68%22/%3E%3Cpath fill=%22%233a1217%22 d=%22M0 900L0 588L63 586L129 588L163 557L243 557L287 584L345 578\
L404 574L443 577L525 578L600 590L633 596L699 581L731 604L789 594L872 589L957 570L1035 567L1121 581L1157 547L12\
00 580L1256 571L1304 571L1357 569L1423 586L1507 599L1593 615L1682 616L1722 624L1810 620L1874 608L1917 610L1981\
 582L2015 604L2104 565L2182 573L2221 566L2297 586L2330 572L2363 575L2413 579L2440 560V900Z%22/%3E%3Cpath fill=\
%22%2323090f%22 d=%22M0 900L0 641L66 636L120 634L154 662L186 650L229 643L274 633L333 629L366 625L401 637L464 6\
36L492 632L559 626L609 636L661 635L715 640L767 653L815 629L841 654L885 630L950 643L1006 654L1041 638L1103 632L\
1160 631L1214 652L1279 657L1324 637L1353 648L1399 635L1462 650L1516 638L1549 626L1587 628L1629 625L1689 631L17\
19 610L1749 614L1816 593L1873 603L1896 621L1934 607L1976 615L2017 627L2058 637L2093 626L2120 627L2166 634L2225\
 636L2279 650L2304 619L2333 630L2381 640L2420 645L2440 630V900Z%22/%3E%3Cg transform=%22translate(1157 558) sc\
ale(-0.2 0.2)%22%3E%3Cg fill=%22%233a1217%22%3E%3Cpath class=%22tl%22 d=%22M-92 -160L-108 -146L-128 -108L-142 \
-70L-139 -38L-126 -20L-122 -48L-110 -76L-96 -96L-84 -130Z%22/%3E%3Cpath d=%22M-60 -100L-44 -66L-54 -44L-44 -12\
L-48 0H-20L-22 -8L-32 -13L-34 -44L-14 -72L0 -100Z%22/%3E%3Cpath d=%22M20 -174L58 -181L96 -194L130 -186L152 -16\
2L157 -141L160 -128L138 -102L126 -52L123 -14L134 -9L136 0L104 0L107 -14L108 -50L106 -88L98 -84L85 -50L80 -14L9\
0 -9L92 0L60 0L63 -14L66 -48L62 -84L48 -88L0 -100L-40 -96L-66 -74L-90 -48L-86 -15L-74 -9L-72 0L-104 0L-100 -14\
L-112 -52L-101 -72L-100 -92L-108 -146L-84 -166L-40 -174Z%22/%3E%3C/g%3E%3Cg class=%22hd%22%3E%3Cpath fill=%22%\
233a1217%22 d=%22M58 -181L74 -192L88 -194L100 -211L116 -212L124 -234L140 -236L160 -258L134 -270L175 -285L182 -\
291L196 -301L211 -304L238 -329L245 -329L248 -320L223 -287L248 -301L255 -300L253 -291L234 -271L224 -250L214 -22\
2L196 -205L198 -192L177 -174L180 -162L157 -141L160 -128L122 -112L84 -130Z%22/%3E%3C/g%3E%3Cg fill=%22none%22 s\
troke=%22%23e0a33e%22 stroke-width=%225%22 stroke-linecap=%22round%22 opacity=%22.8%22%3E%3C/g%3E%3C/g%3E%3Cg \
transform=%22translate(1820 612) scale(-0.3 0.3)%22%3E%3Cg fill=%22%2323090f%22%3E%3Cpath class=%22tl%22 d=%22\
M-92 -160L-108 -146L-128 -108L-142 -70L-139 -38L-126 -20L-122 -48L-110 -76L-96 -96L-84 -130Z%22/%3E%3Cpath d=%\
22M-60 -100L-44 -66L-54 -44L-44 -12L-48 0H-20L-22 -8L-32 -13L-34 -44L-14 -72L0 -100Z%22/%3E%3Cpath d=%22M20 -1\
74L58 -181L96 -194L130 -186L152 -162L157 -141L160 -128L138 -102L126 -52L123 -14L134 -9L136 0L104 0L107 -14L108\
 -50L106 -88L98 -84L85 -50L80 -14L90 -9L92 0L60 0L63 -14L66 -48L62 -84L48 -88L0 -100L-40 -96L-66 -74L-90 -48L-\
86 -15L-74 -9L-72 0L-104 0L-100 -14L-112 -52L-101 -72L-100 -92L-108 -146L-84 -166L-40 -174Z%22/%3E%3C/g%3E%3Cg\
 class=%22hd%22%3E%3Cpath fill=%22%2323090f%22 d=%22M58 -181L74 -192L88 -194L100 -211L116 -212L124 -234L140 -2\
36L160 -258L134 -270L175 -285L182 -291L196 -301L211 -304L238 -329L245 -329L248 -320L223 -287L248 -301L255 -300\
L253 -291L234 -271L224 -250L214 -222L196 -205L198 -192L177 -174L180 -162L157 -141L160 -128L122 -112L84 -130Z%2\
2/%3E%3C/g%3E%3Cg fill=%22none%22 stroke=%22%23e0a33e%22 stroke-width=%225%22 stroke-linecap=%22round%22 opaci\
ty=%22.8%22%3E%3C/g%3E%3C/g%3E%3Cpath fill=%22%230d0609%22 d=%22M0 900V640L70 628L130 636L190 606L262 596L300 \
566L352 560L392 548H640L668 566L700 600L770 612L810 632L900 640L960 668L1060 690L1180 672L1300 668L1420 700L15\
60 712L1720 690L1880 700L2040 712L2200 684L2330 690L2440 670V900Z%22/%3E%3Cpath fill=%22%232a0d13%22 d=%22M392\
 548H640L668 566L590 562L560 580L520 560L450 566L400 562L352 560Z%22/%3E%3C/svg%3E")
  }
  html::before {
    background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 2440\
 900%22 preserveAspectRatio=%22xMinYMid slice%22%3E%3Cg transform=%22translate(90 668) scale(1.1)%22 fill=%22%\
23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g\
%3E%3C/g%3E%3Cg transform=%22translate(828 650) scale(0.9)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 \
-5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(\
1120 742) scale(1)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M\
15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(1500 752) scale(1.1)%22 fill=%22%23ffc24\
d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/\
g%3E%3Cg transform=%22translate(2050 750) scale(1)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L\
-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E")
  }
  html::after {
    background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 2440\
 900%22 preserveAspectRatio=%22xMinYMid slice%22%3E%3Cg transform=%22translate(212 640) scale(0.8)%22 fill=%22\
%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/\
g%3E%3C/g%3E%3Cg transform=%22translate(930 690) scale(1.15)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-1\
5 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translat\
e(1290 700) scale(0.75)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d\
=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(1760 722) scale(0.8)%22 fill=%22%23\
ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3\
E%3C/g%3E%3Cg transform=%22translate(2290 716) scale(0.8)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -\
5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E")
  }
  #login .logo {
    width:auto;
    margin:0
  }
  #login .wordmark::before {
    position:fixed;
    z-index:0;
    left:calc(var(--ox) + 100*var(--u));
    top:calc(var(--oy) + 694*var(--u));
    width:calc(800*var(--u));
    height:calc(158*var(--u));
    aspect-ratio:auto;
    background-position:left center
  }
  #login {
    width:380px;
    margin:0 7vw 0 auto;
    padding:2rem 0;
    min-height:100vh;
    box-sizing:border-box;
    display:flex;
    flex-direction:column;
    justify-content:center
  }
}
@media (max-width:1599px) and (min-width:1240px) and (min-aspect-ratio:3/2) {
  #login {
    width:360px;
    margin-right:5vw
  }
}
@media (min-width:1600px) and (min-aspect-ratio:47/20) {
  #login {
    width:430px;
    margin-right:9vw
  }
}
@media (min-width:2200px) and (min-height:1100px) and (min-aspect-ratio:3/2) {
  #login {
    width:560px;
    margin-right:8vw
  }
  #login .content {
    zoom:1.3
  }
}
@media (max-width:1239.98px) and (min-width:740px) and (max-height:520px) and (min-aspect-ratio:3/2) {
  #login {
    width:300px;
    margin-right:3.5vw;
    padding:.75rem 0;
    --ih:2.9rem;
    --im:.6rem
  }
  #login .content {
    padding:1.6rem 1.25rem 1rem
  }
  #login h2 {
    margin-bottom:.9rem
  }
  #login .case {
    top:1.2rem;
    right:1.4rem;
    font-size:2.4rem
  }
}
/* movement: off for anyone who asks their device to reduce motion */
@media (prefers-reduced-motion:no-preference) {
  body::after {
    background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%22-160 -44\
0 520 460%22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cstyle%3E.hd,.tl%7Btransform-origin:0 0%7D%40keyframe\
s hd%7B0%25,14%25,72%25,100%25%7Btransform:translate(112px,-158px) rotate(40deg) translate(-112px,158px)%7D25%\
25%7Btransform:translate(112px,-158px) rotate(-3deg) translate(-112px,158px)%7D31%25,58%25%7Btransform:transla\
te(112px,-158px) rotate(1deg) translate(-112px,158px)%7D45%25%7Btransform:translate(112px,-158px) rotate(-3deg\
) translate(-112px,158px)%7D%7D%40keyframes tl%7Bfrom%7Btransform:translate(-96px,-150px) rotate(-5deg) transl\
ate(96px,150px)%7Dto%7Btransform:translate(-96px,-150px) rotate(9deg) translate(96px,150px)%7D%7D.hd%7Banimati\
on:hd 9s ease-in-out infinite%7D.tl%7Banimation:tl 2.6s ease-in-out infinite alternate%7D%40keyframes ey%7B0%2\
5,16%25,70%25,100%25%7Bopacity:1%7D22%25,64%25%7Bopacity:0%7D%7D.ey%7Banimation:ey 9s linear infinite%7D%40key\
frames rg%7B0%25,26%25%7Bopacity:0;transform:translate(-26px,24px)%7D32%25%7Bopacity:1%7D40%25,100%25%7Bopacit\
y:0;transform:translate(16px,-14px)%7D%7D.r0%7Bopacity:0;animation:rg 9.0s linear 0.00s infinite%7D.r1%7Bopaci\
ty:0;animation:rg 9.0s linear 0.35s infinite%7D.r2%7Bopacity:0;animation:rg 9.0s linear 0.70s infinite%7D%3C/s\
tyle%3E%3Cg fill=%22%230d0609%22%3E%3Cpath class=%22tl%22 d=%22M-92 -160L-108 -146L-128 -108L-142 -70L-139 -38\
L-126 -20L-122 -48L-110 -76L-96 -96L-84 -130Z%22/%3E%3Cpath d=%22M-60 -100L-44 -66L-54 -44L-44 -12L-48 0H-20L-\
22 -8L-32 -13L-34 -44L-14 -72L0 -100Z%22/%3E%3Cpath d=%22M20 -174L58 -181L96 -194L130 -186L152 -162L157 -141L1\
60 -128L138 -102L126 -52L123 -14L134 -9L136 0L104 0L107 -14L108 -50L106 -88L98 -84L85 -50L80 -14L90 -9L92 0L60\
 0L63 -14L66 -48L62 -84L48 -88L0 -100L-40 -96L-66 -74L-90 -48L-86 -15L-74 -9L-72 0L-104 0L-100 -14L-112 -52L-1\
01 -72L-100 -92L-108 -146L-84 -166L-40 -174Z%22/%3E%3C/g%3E%3Cpath fill=%22%235a1a18%22 d=%22M66 -183L58 -181L\
20 -174L-40 -174L-84 -166L-108 -146L-86 -154L-40 -162L22 -162L66 -168Z%22/%3E%3Cg class=%22hd%22%3E%3Cpath fil\
l=%22%230d0609%22 d=%22M58 -181L74 -192L88 -194L100 -211L116 -212L124 -234L140 -236L160 -258L134 -270L175 -285\
L182 -291L196 -301L211 -304L238 -329L245 -329L248 -320L223 -287L248 -301L255 -300L253 -291L234 -271L224 -250L2\
14 -222L196 -205L198 -192L177 -174L180 -162L157 -141L160 -128L122 -112L84 -130Z%22/%3E%3Cpath fill=%22%235a1a1\
8%22 d=%22M175 -285L134 -270L160 -258L140 -236L124 -234L116 -212L100 -211L88 -194L74 -192L58 -181L100 -192L130\
 -215L152 -238L176 -262L194 -290Z%22/%3E%3Cpath class=%22ey%22 fill=%22%23ffc24d%22 d=%22M196 -287L208 -291L20\
4 -284Z%22/%3E%3C/g%3E%3Cg fill=%22none%22 stroke=%22%23e0a33e%22 stroke-width=%225%22 stroke-linecap=%22round\
%22 opacity=%22.8%22%3E%3Cpath class=%22r0%22 d=%22M262 -372A44 44 0 0 1 300 -318%22/%3E%3Cpath class=%22r1%22\
 d=%22M284 -386A74 74 0 0 1 324 -314%22/%3E%3Cpath class=%22r2%22 d=%22M306 -400A104 104 0 0 1 348 -310%22/%3E\
%3C/g%3E%3C/svg%3E")
  }
  html::before {
    animation:wp-wake 1.2s ease-out 1s backwards,wp-blink 7s linear 3s infinite
  }
  html::after {
    animation:wp-wake 1.2s ease-out 2.2s backwards,wp-blink 9.5s linear 5s infinite
  }
  #login::after {
    animation:wp-rise 45s linear infinite
  }
  #login .wordmark::before {
    animation:wp-carve .9s cubic-bezier(.3,.7,.3,1) .4s backwards
  }
  html:has(#error) #login .wordmark::before {
    animation:none
  }
  html:has(#error)::before,html:has(#error)::after {
    animation:wp-flare .28s steps(2,jump-none) 4
  }
  /* hand the scene to the dashboard, which plays the send-off */
  @view-transition {
    navigation:auto
  }
  html {
    view-transition-name:wp-login
  }
  body::after {
    view-transition-name:wp-wolf
  }
  ::view-transition-group(*),::view-transition-image-pair(*),::view-transition-old(*),
      ::view-transition-new(*) {
    animation:none!important
  }
}
@media (prefers-reduced-motion:no-preference) and (min-width:1240px) and (min-aspect-ratio:3/2) {
  #login::before {
    content:"";
    position:fixed;
    z-index:-4;
    pointer-events:none;
    left:50%;
    top:6%;
    width:150px;
    height:2px;
    opacity:0;
    background:linear-gradient(90deg,transparent,#ff8a3c 80%,#fff0d0);
    animation:wp-fall 14s linear 5s infinite
  }
}
@keyframes wp-wake {
  from {
    opacity:0
  }
}
@keyframes wp-blink {
  0%,47%,49.5%,60%,62%,100% {
    opacity:1
  }
  48.2%,61% {
    opacity:0
  }
}
@keyframes wp-rise {
  to {
    transform:translateY(-900px)
  }
}
@keyframes wp-carve {
  from {
    clip-path:polygon(0 0,0 0,-20% 100%,0 100%)
  }
  to {
    clip-path:polygon(0 0,125% 0,105% 100%,0 100%)
  }
}
@keyframes wp-flare {
  from {
    opacity:1
  }
  to {
    opacity:.1
  }
}
@keyframes wp-fall {
  0% {
    opacity:0;
    transform:rotate(32deg)
  }
  1% {
    opacity:1
  }
  5% {
    opacity:.9
  }
  7%,100% {
    opacity:0;
    transform:rotate(32deg) translateX(620px)
  }
}
/*== sleep ==*/
/* logged out: the fire dies, snow falls and the pack goes to sleep, with one wolf keeping watch */
html {
  view-transition-name:none!important
}
html:has(#error)::before {
  filter:none;
  animation:none;
  opacity:1
}
body::before {
  filter:brightness(.62) saturate(.7) hue-rotate(-14deg)
}
html::after,html:has(#error)::after {
  filter:none;
  opacity:1;
  animation:none;
  z-index:-1;
  height:calc(100vh + 600px);
  top:-600px;
  background:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 500 600%22 p\
reserveAspectRatio=%22xMidYMid meet%22%3E%3Ccircle cx=%22203%22 cy=%22323%22 r=%221.2%22 fill=%22%23f3e9dc%22 \
opacity=%220.7%22/%3E%3Ccircle cx=%22126%22 cy=%22349%22 r=%221.6%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3\
E%3Ccircle cx=%22267%22 cy=%22592%22 r=%222%22 fill=%22%23f3e9dc%22 opacity=%220.5%22/%3E%3Ccircle cx=%2220%22\
 cy=%22396%22 r=%221.6%22 fill=%22%23f3e9dc%22 opacity=%220.5%22/%3E%3Ccircle cx=%22271%22 cy=%2232%22 r=%221.\
2%22 fill=%22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%22224%22 cy=%2250%22 r=%221.6%22 fill=%22%23f3e9d\
c%22 opacity=%220.5%22/%3E%3Ccircle cx=%22401%22 cy=%22111%22 r=%222%22 fill=%22%23f3e9dc%22 opacity=%220.5%22\
/%3E%3Ccircle cx=%2297%22 cy=%2285%22 r=%222%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3E%3Ccircle cx=%2224%2\
2 cy=%22449%22 r=%221.6%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3E%3Ccircle cx=%22182%22 cy=%2259%22 r=%222\
%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3E%3Ccircle cx=%22194%22 cy=%22219%22 r=%221.6%22 fill=%22%23f3e9d\
c%22 opacity=%220.7%22/%3E%3Ccircle cx=%22239%22 cy=%22493%22 r=%222%22 fill=%22%23f3e9dc%22 opacity=%220.7%22\
/%3E%3Ccircle cx=%22128%22 cy=%22177%22 r=%221.6%22 fill=%22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%22\
192%22 cy=%22192%22 r=%221.2%22 fill=%22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%22118%22 cy=%2212%22 r\
=%221.6%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3E%3Ccircle cx=%2297%22 cy=%22253%22 r=%221.2%22 fill=%22%2\
3f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%2226%22 cy=%22259%22 r=%222%22 fill=%22%23f3e9dc%22 opacity=%220\
.5%22/%3E%3Ccircle cx=%22190%22 cy=%22565%22 r=%222%22 fill=%22%23f3e9dc%22 opacity=%220.5%22/%3E%3Ccircle cx=\
%2218%22 cy=%22336%22 r=%222%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3E%3Ccircle cx=%22333%22 cy=%22126%22 \
r=%221.2%22 fill=%22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%22263%22 cy=%22494%22 r=%221.6%22 fill=%22\
%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%22187%22 cy=%22274%22 r=%222%22 fill=%22%23f3e9dc%22 opacity=%\
220.7%22/%3E%3Ccircle cx=%22463%22 cy=%22172%22 r=%221.6%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3E%3Ccircl\
e cx=%22321%22 cy=%2253%22 r=%221.6%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3E%3Ccircle cx=%22489%22 cy=%22\
533%22 r=%222%22 fill=%22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%22233%22 cy=%22225%22 r=%222%22 fill=\
%22%23f3e9dc%22 opacity=%220.7%22/%3E%3Ccircle cx=%22272%22 cy=%22267%22 r=%221.2%22 fill=%22%23f3e9dc%22 opac\
ity=%220.9%22/%3E%3Ccircle cx=%227%22 cy=%2233%22 r=%221.2%22 fill=%22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccir\
cle cx=%22459%22 cy=%22278%22 r=%221.6%22 fill=%22%23f3e9dc%22 opacity=%220.5%22/%3E%3Ccircle cx=%22129%22 cy=\
%22211%22 r=%221.6%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3E%3Ccircle cx=%2236%22 cy=%22579%22 r=%222%22 f\
ill=%22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%22374%22 cy=%22270%22 r=%221.2%22 fill=%22%23f3e9dc%22 \
opacity=%220.7%22/%3E%3Ccircle cx=%22226%22 cy=%22101%22 r=%221.6%22 fill=%22%23f3e9dc%22 opacity=%220.5%22/%3\
E%3Ccircle cx=%22303%22 cy=%22576%22 r=%221.6%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3E%3C/svg%3E") 0
      0/500px 600px repeat
}
#login::after {
  inset:-600px 0 0 0;
  opacity:.85;
  background:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 500 600%22 p\
reserveAspectRatio=%22xMidYMid meet%22%3E%3Ccircle cx=%22332%22 cy=%22400%22 r=%223.6%22 fill=%22%23f3e9dc%22 \
opacity=%220.5%22/%3E%3Ccircle cx=%2214%22 cy=%22165%22 r=%222.2%22 fill=%22%23f3e9dc%22 opacity=%220.5%22/%3E\
%3Ccircle cx=%22465%22 cy=%2280%22 r=%222.8%22 fill=%22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%22108%2\
2 cy=%22394%22 r=%222.2%22 fill=%22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%22186%22 cy=%22199%22 r=%22\
2.8%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3E%3Ccircle cx=%22484%22 cy=%22560%22 r=%222.8%22 fill=%22%23f3\
e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%22318%22 cy=%22133%22 r=%222.2%22 fill=%22%23f3e9dc%22 opacity=%220\
.9%22/%3E%3Ccircle cx=%22312%22 cy=%22409%22 r=%223.6%22 fill=%22%23f3e9dc%22 opacity=%220.5%22/%3E%3Ccircle c\
x=%2242%22 cy=%22422%22 r=%222.8%22 fill=%22%23f3e9dc%22 opacity=%220.7%22/%3E%3Ccircle cx=%2248%22 cy=%22346%\
22 r=%222.2%22 fill=%22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%2252%22 cy=%22325%22 r=%222.8%22 fill=%\
22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccircle cx=%2298%22 cy=%22452%22 r=%222.8%22 fill=%22%23f3e9dc%22 opacit\
y=%220.5%22/%3E%3Ccircle cx=%2221%22 cy=%22220%22 r=%222.8%22 fill=%22%23f3e9dc%22 opacity=%220.9%22/%3E%3Ccir\
cle cx=%22233%22 cy=%22503%22 r=%222.2%22 fill=%22%23f3e9dc%22 opacity=%220.5%22/%3E%3Ccircle cx=%22347%22 cy=\
%22355%22 r=%222.8%22 fill=%22%23f3e9dc%22 opacity=%220.5%22/%3E%3Ccircle cx=%22458%22 cy=%22341%22 r=%222.2%2\
2 fill=%22%23f3e9dc%22 opacity=%220.5%22/%3E%3C/svg%3E") 0 0/500px 600px
}
#login::before {
  display:none!important
}
body::after {
  background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%22-160 -440 \
520 460%22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cg class=%22br%22%3E%3Cpath fill=%22%230d0609%22 d=%22M\
-140 0L-152 -28L-146 -62L-124 -92L-88 -110L-44 -114L0 -104L40 -88L66 -78L74 -58L100 -30L128 -14L120 0Z%22/%3E%\
3Cpath fill=%22%235a1a18%22 d=%22M-146 -62L-124 -92L-88 -110L-44 -114L0 -104L40 -88L66 -78L34 -78L26 -84L-4 -9\
2L-12 -98L-48 -102L-60 -98L-90 -97L-104 -86L-122 -76Z%22/%3E%3Cpath fill=%22%231d0b11%22 d=%22M-150 -30L-128 -\
48L-90 -52L-44 -44L0 -30L48 -24L90 -20L126 -10L150 2L96 4L40 4L-40 4L-120 2L-146 -10Z%22/%3E%3Cpath fill=%22no\
ne%22 stroke=%22%235a1a18%22 stroke-width=%224%22 stroke-linecap=%22round%22 d=%22M-120 -34L-84 -36M-70 -28L-3\
0 -26M-14 -16L30 -12M52 -10L88 -6M-150 -30L-128 -48L-90 -52L-44 -44L0 -30%22/%3E%3Cpath fill=%22%23170a10%22 s\
troke=%22%235a1a18%22 stroke-width=%222%22 d=%22M34 -60L48 -82L56 -114L76 -88L88 -90L98 -112L108 -84L124 -66L1\
50 -44L176 -32L182 -22L174 -12L140 -8L100 -14L70 -26L44 -34Z%22/%3E%3Cpath fill=%22%235a1a18%22 d=%22M34 -60L4\
8 -82L56 -114L76 -88L88 -90L98 -112L108 -84L124 -66L150 -44L120 -58L100 -74L84 -78L66 -74L50 -62Z%22/%3E%3Cpat\
h fill=%22none%22 stroke=%22%23e0a33e%22 stroke-width=%224%22 stroke-linecap=%22round%22 stroke-linejoin=%22ro\
und%22 d=%22M112 -50L122 -44L133 -44%22/%3E%3Cpath fill=%22%235a1a18%22 d=%22M170 -34L182 -22L170 -24Z%22/%3E%\
3C/g%3E%3C/svg%3E")
}
/* a farewell, not an alarm */
#login .form p.error {
  color:#eadfc8;
  background:#33191f;
  border-left-color:#e0a33e
}
#login .form p.error::before {
  content:"The pack sleeps";
  display:block;
  font-weight:600;
  font-size:1.15em;
  color:#ffd58a
}
@media (max-width:500px) {
  #login {
    padding-top:3vh
  }
  #login .content {
    padding:1.8rem 1.5rem 1.2rem
  }
  #login .form p.error,#login .form form .button,#login .form form .button:hover {
    margin-bottom:.9rem
  }
  #login .form p.error {
    padding:.55rem .8rem
  }
}
@media (prefers-reduced-motion:no-preference) {
  body::before {
    animation:wp-dusk 5s ease-in-out .5s backwards
  }
  html:has(#error)::before {
    background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 600 \
1100%22 preserveAspectRatio=%22xMidYMax slice%22%3E%3Cstyle%3E.x%7Btransform-box:fill-box;transform-origin:50%\
25 50%25%7D.e0%7Btransform-box:fill-box;transform-origin:50%25 50%25;animation:shut .7s ease-in 1.60s forwards\
%7D.e1%7Btransform-box:fill-box;transform-origin:50%25 50%25;animation:shut .7s ease-in 2.70s forwards%7D.e3%7\
Btransform-box:fill-box;transform-origin:50%25 50%25;animation:shut .7s ease-in 2.15s forwards%7D.e4%7Btransfo\
rm-box:fill-box;transform-origin:50%25 50%25;animation:shut .7s ease-in 3.25s forwards%7D%40keyframes shut%7B5\
0%25%7Btransform:scaleY(1)%7Dto%7Btransform:scaleY(0)%7D%7D.e2%7Btransform-box:fill-box;transform-origin:50%25\
 50%25;animation:look 6s linear 7.6s infinite%7D%40keyframes look%7B0%25,88%25,94%25,100%25%7Btransform:none%7\
D91%25%7Btransform:scaleY(0)%7D%7D%3C/style%3E%3Cg transform=%22translate(110 1010) scale(0.9)%22 fill=%22%23f\
fc24d%22%3E%3Cg class=%22e0%22%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z\
%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(180 1046) scale(1)%22 fill=%22%23ffc24d%22%3E%3Cg class=%22\
e1%22%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3\
Cg transform=%22translate(500 1012) scale(0.8)%22 fill=%22%23ffc24d%22%3E%3Cg class=%22e2%22%3E%3Cpath d=%22M-\
15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22transla\
te(420 1060) scale(0.8)%22 fill=%22%23ffc24d%22%3E%3Cg class=%22e3%22%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%\
22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(330 1072) scale(0.7)\
%22 fill=%22%23ffc24d%22%3E%3Cg class=%22e4%22%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 \
-5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E")
  }
  html:has(#error)::after {
    animation:wp-snow 26s linear infinite,wp-wake 3s ease-in 1s backwards
  }
  #login::after {
    animation:wp-snow 15s linear infinite,wp-wake 3s ease-in 1.6s backwards
  }
  body::after {
    background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%22-160 -44\
0 520 460%22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cstyle%3E.st%7Banimation:lie 1.5s ease-in 1.3s forwar\
ds;transform-origin:0 0%7D%40keyframes lie%7B60%25%7Bopacity:1%7Dto%7Bopacity:0;transform:translateY(-4px) sca\
leY(.42)%7D%7D.hd%7Btransform-origin:0 0%7D%40keyframes hd%7Bfrom%7Btransform:translate(112px,-158px) rotate(0\
deg) translate(-112px,158px)%7Dto%7Btransform:translate(112px,-158px) rotate(52deg) translate(-112px,158px)%7D\
%7D.hd%7Banimation:hd 1.3s ease-in-out .3s both%7D.sl%7Bopacity:0;animation:curl .7s ease-out 2.3s forwards%7D\
%40keyframes curl%7Bfrom%7Bopacity:0;transform:translateY(-2px) scaleY(1.18)%7Dto%7Bopacity:1;transform:none%7\
D%7D.br%7Btransform-origin:0 0;animation:br 3.8s ease-in-out 3s infinite alternate%7D%40keyframes br%7Bto%7Btr\
ansform:scaleY(1.045)%7D%7D%3C/style%3E%3Cg class=%22st%22%3E%3Cg fill=%22%230d0609%22%3E%3Cpath class=%22tl%2\
2 d=%22M-92 -160L-108 -146L-128 -108L-142 -70L-139 -38L-126 -20L-122 -48L-110 -76L-96 -96L-84 -130Z%22/%3E%3Cp\
ath d=%22M-60 -100L-44 -66L-54 -44L-44 -12L-48 0H-20L-22 -8L-32 -13L-34 -44L-14 -72L0 -100Z%22/%3E%3Cpath d=%2\
2M20 -174L58 -181L96 -194L130 -186L152 -162L157 -141L160 -128L138 -102L126 -52L123 -14L134 -9L136 0L104 0L107 \
-14L108 -50L106 -88L98 -84L85 -50L80 -14L90 -9L92 0L60 0L63 -14L66 -48L62 -84L48 -88L0 -100L-40 -96L-66 -74L-9\
0 -48L-86 -15L-74 -9L-72 0L-104 0L-100 -14L-112 -52L-101 -72L-100 -92L-108 -146L-84 -166L-40 -174Z%22/%3E%3C/g\
%3E%3Cpath fill=%22%235a1a18%22 d=%22M66 -183L58 -181L20 -174L-40 -174L-84 -166L-108 -146L-86 -154L-40 -162L22\
 -162L66 -168Z%22/%3E%3Cg class=%22hd%22%3E%3Cpath fill=%22%230d0609%22 d=%22M58 -181L74 -192L88 -194L100 -211\
L116 -212L124 -234L140 -236L160 -258L134 -270L175 -285L182 -291L196 -301L211 -304L238 -329L245 -329L248 -320L2\
23 -287L248 -301L255 -300L253 -291L234 -271L224 -250L214 -222L196 -205L198 -192L177 -174L180 -162L157 -141L160\
 -128L122 -112L84 -130Z%22/%3E%3Cpath fill=%22%235a1a18%22 d=%22M175 -285L134 -270L160 -258L140 -236L124 -234L\
116 -212L100 -211L88 -194L74 -192L58 -181L100 -192L130 -215L152 -238L176 -262L194 -290Z%22/%3E%3C/g%3E%3Cg fil\
l=%22none%22 stroke=%22%23e0a33e%22 stroke-width=%225%22 stroke-linecap=%22round%22 opacity=%22.8%22%3E%3C/g%3\
E%3C/g%3E%3Cg class=%22sl%22%3E%3Cg class=%22br%22%3E%3Cpath fill=%22%230d0609%22 d=%22M-140 0L-152 -28L-146 -\
62L-124 -92L-88 -110L-44 -114L0 -104L40 -88L66 -78L74 -58L100 -30L128 -14L120 0Z%22/%3E%3Cpath fill=%22%235a1a\
18%22 d=%22M-146 -62L-124 -92L-88 -110L-44 -114L0 -104L40 -88L66 -78L34 -78L26 -84L-4 -92L-12 -98L-48 -102L-60\
 -98L-90 -97L-104 -86L-122 -76Z%22/%3E%3Cpath fill=%22%231d0b11%22 d=%22M-150 -30L-128 -48L-90 -52L-44 -44L0 -\
30L48 -24L90 -20L126 -10L150 2L96 4L40 4L-40 4L-120 2L-146 -10Z%22/%3E%3Cpath fill=%22none%22 stroke=%22%235a1\
a18%22 stroke-width=%224%22 stroke-linecap=%22round%22 d=%22M-120 -34L-84 -36M-70 -28L-30 -26M-14 -16L30 -12M5\
2 -10L88 -6M-150 -30L-128 -48L-90 -52L-44 -44L0 -30%22/%3E%3Cpath fill=%22%23170a10%22 stroke=%22%235a1a18%22 \
stroke-width=%222%22 d=%22M34 -60L48 -82L56 -114L76 -88L88 -90L98 -112L108 -84L124 -66L150 -44L176 -32L182 -22\
L174 -12L140 -8L100 -14L70 -26L44 -34Z%22/%3E%3Cpath fill=%22%235a1a18%22 d=%22M34 -60L48 -82L56 -114L76 -88L8\
8 -90L98 -112L108 -84L124 -66L150 -44L120 -58L100 -74L84 -78L66 -74L50 -62Z%22/%3E%3Cpath fill=%22none%22 stro\
ke=%22%23e0a33e%22 stroke-width=%224%22 stroke-linecap=%22round%22 stroke-linejoin=%22round%22 d=%22M112 -50L1\
22 -44L133 -44%22/%3E%3Cpath fill=%22%235a1a18%22 d=%22M170 -34L182 -22L170 -24Z%22/%3E%3C/g%3E%3C/g%3E%3C/svg\
%3E")
  }
}
@media (prefers-reduced-motion:no-preference) and (min-width:1240px) and (min-aspect-ratio:3/2),
    (prefers-reduced-motion:no-preference) and (min-width:740px) and (max-height:520px) and
    (min-aspect-ratio:3/2) {
  html:has(#error)::before {
    background-image:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 2440\
 900%22 preserveAspectRatio=%22xMinYMid slice%22%3E%3Cstyle%3E.x%7Btransform-box:fill-box;transform-origin:50%\
25 50%25%7D.e0%7Btransform-box:fill-box;transform-origin:50%25 50%25;animation:shut .7s ease-in 1.60s forwards\
%7D.e1%7Btransform-box:fill-box;transform-origin:50%25 50%25;animation:shut .7s ease-in 5.45s forwards%7D.e2%7\
Btransform-box:fill-box;transform-origin:50%25 50%25;animation:shut .7s ease-in 3.80s forwards%7D.e3%7Btransfo\
rm-box:fill-box;transform-origin:50%25 50%25;animation:shut .7s ease-in 2.15s forwards%7D.e5%7Btransform-box:f\
ill-box;transform-origin:50%25 50%25;animation:shut .7s ease-in 4.35s forwards%7D.e6%7Btransform-box:fill-box;\
transform-origin:50%25 50%25;animation:shut .7s ease-in 2.70s forwards%7D.e7%7Btransform-box:fill-box;transfor\
m-origin:50%25 50%25;animation:shut .7s ease-in 6.55s forwards%7D.e8%7Btransform-box:fill-box;transform-origin\
:50%25 50%25;animation:shut .7s ease-in 4.90s forwards%7D.e9%7Btransform-box:fill-box;transform-origin:50%25 5\
0%25;animation:shut .7s ease-in 3.25s forwards%7D%40keyframes shut%7B50%25%7Btransform:scaleY(1)%7Dto%7Btransf\
orm:scaleY(0)%7D%7D.e4%7Btransform-box:fill-box;transform-origin:50%25 50%25;animation:look 6s linear 7.6s inf\
inite%7D%40keyframes look%7B0%25,88%25,94%25,100%25%7Btransform:none%7D91%25%7Btransform:scaleY(0)%7D%7D%3C/st\
yle%3E%3Cg transform=%22translate(90 668) scale(1.1)%22 fill=%22%23ffc24d%22%3E%3Cg class=%22e0%22%3E%3Cpath d\
=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22t\
ranslate(212 640) scale(0.8)%22 fill=%22%23ffc24d%22%3E%3Cg class=%22e1%22%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-1\
3 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(828 650) scale(\
0.9)%22 fill=%22%23ffc24d%22%3E%3Cg class=%22e2%22%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22\
M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(930 690) scale(1.15)%22 fill=%22%23ffc2\
4d%22%3E%3Cg class=%22e3%22%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22\
/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(1120 742) scale(1)%22 fill=%22%23ffc24d%22%3E%3Cg class=%22e4%\
22%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg \
transform=%22translate(1290 700) scale(0.75)%22 fill=%22%23ffc24d%22%3E%3Cg class=%22e5%22%3E%3Cpath d=%22M-15\
 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate\
(1500 752) scale(1.1)%22 fill=%22%23ffc24d%22%3E%3Cg class=%22e6%22%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22\
/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(1760 722) scale(0.8)%2\
2 fill=%22%23ffc24d%22%3E%3Cg class=%22e7%22%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5\
L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(2050 750) scale(1)%22 fill=%22%23ffc24d%22%3E\
%3Cg class=%22e8%22%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/\
g%3E%3C/g%3E%3Cg transform=%22translate(2290 716) scale(0.8)%22 fill=%22%23ffc24d%22%3E%3Cg class=%22e9%22%3E%\
3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E")
  }
}
@keyframes wp-dusk {
  from {
    filter:none
  }
}
@keyframes wp-snow {
  to {
    transform:translateY(600px)
  }
}
/*== calm ==*/
html:has(#error)::before,html:has(#error)::after {
  filter:none
}
#login .form p.error {
  color:#eadfc8;
  background:#33191f;
  border-left-color:#e0a33e
}
/*== cars ==*/
html {
  --wp-howl:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%22-160 -440 520 460\
%22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cstyle%3E.ey,.r0,.r1,.r2%7Bopacity:0%7D%3C/style%3E%3Cg fill=%\
22%230d0609%22%3E%3Cpath class=%22tl%22 d=%22M-92 -160L-108 -146L-128 -108L-142 -70L-139 -38L-126 -20L-122 -48\
L-110 -76L-96 -96L-84 -130Z%22/%3E%3Cpath d=%22M-60 -100L-44 -66L-54 -44L-44 -12L-48 0H-20L-22 -8L-32 -13L-34 \
-44L-14 -72L0 -100Z%22/%3E%3Cpath d=%22M20 -174L58 -181L96 -194L130 -186L152 -162L157 -141L160 -128L138 -102L1\
26 -52L123 -14L134 -9L136 0L104 0L107 -14L108 -50L106 -88L98 -84L85 -50L80 -14L90 -9L92 0L60 0L63 -14L66 -48L6\
2 -84L48 -88L0 -100L-40 -96L-66 -74L-90 -48L-86 -15L-74 -9L-72 0L-104 0L-100 -14L-112 -52L-101 -72L-100 -92L-1\
08 -146L-84 -166L-40 -174Z%22/%3E%3C/g%3E%3Cpath fill=%22%235a1a18%22 d=%22M66 -183L58 -181L20 -174L-40 -174L-\
84 -166L-108 -146L-86 -154L-40 -162L22 -162L66 -168Z%22/%3E%3Cg class=%22hd%22%3E%3Cpath fill=%22%230d0609%22 \
d=%22M58 -181L74 -192L88 -194L100 -211L116 -212L124 -234L140 -236L160 -258L134 -270L175 -285L182 -291L196 -301\
L211 -304L238 -329L245 -329L248 -320L223 -287L248 -301L255 -300L253 -291L234 -271L224 -250L214 -222L196 -205L1\
98 -192L177 -174L180 -162L157 -141L160 -128L122 -112L84 -130Z%22/%3E%3Cpath fill=%22%235a1a18%22 d=%22M175 -28\
5L134 -270L160 -258L140 -236L124 -234L116 -212L100 -211L88 -194L74 -192L58 -181L100 -192L130 -215L152 -238L176\
 -262L194 -290Z%22/%3E%3Cpath class=%22ey%22 fill=%22%23ffc24d%22 d=%22M196 -287L208 -291L204 -284Z%22/%3E%3C/\
g%3E%3Cg fill=%22none%22 stroke=%22%23e0a33e%22 stroke-width=%225%22 stroke-linecap=%22round%22 opacity=%22.8%\
22%3E%3Cpath class=%22r0%22 d=%22M262 -372A44 44 0 0 1 300 -318%22/%3E%3Cpath class=%22r1%22 d=%22M284 -386A74\
 74 0 0 1 324 -314%22/%3E%3Cpath class=%22r2%22 d=%22M306 -400A104 104 0 0 1 348 -310%22/%3E%3C/g%3E%3C/svg%3E\
");
  --wp-run:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%22-250 -250 500 300%\
22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cg class=%22bd%22%3E%3Cg stroke=%22%23a83a20%22 stroke-width=%2\
28%22 stroke-linejoin=%22round%22 fill=%22%23a83a20%22%3E%3Cpath class=%22rt%22 d=%22M-112 -130L-140 -140L-168\
 -146L-204 -138L-234 -120L-206 -118L-186 -110L-150 -110L-112 -108Z%22/%3E%3Cpath class=%22hf%22 d=%22M-100 -12\
0L-95 -87L-127 -55L-145 -24L-162 -20L-158 -8L-139 -16L-117 -45L-73 -73L-56 -112Z%22/%3E%3Cpath class=%22ff%22 \
d=%22M77 -95L118 -80L158 -70L189 -61L206 -60L206 -72L191 -71L162 -82L126 -96L95 -125Z%22/%3E%3Cpath d=%22M-122\
 -112L-108 -134L-80 -144L-40 -138L-4 -136L14 -148L30 -146L40 -162L56 -160L66 -176L82 -176L92 -190L88 -216L110 \
-200L122 -197L138 -190L162 -174L190 -166L196 -158L188 -150L166 -150L178 -142L170 -138L144 -142L128 -134L122 -1\
20L112 -116L108 -100L92 -94L76 -82L50 -88L20 -94L-20 -104L-56 -108L-80 -98L-108 -92Z%22/%3E%3Cpath class=%22hn\
%22 d=%22M-112 -125L-114 -90L-150 -61L-175 -30L-192 -26L-188 -14L-169 -22L-142 -51L-94 -70L-68 -107Z%22/%3E%3C\
path class=%22fn%22 d=%22M65 -95L102 -70L141 -52L170 -39L187 -36L189 -48L174 -49L147 -64L114 -86L91 -121Z%22/%\
3E%3C/g%3E%3Cg fill=%22%230d0609%22%3E%3Cpath class=%22rt%22 d=%22M-112 -130L-140 -140L-168 -146L-204 -138L-23\
4 -120L-206 -118L-186 -110L-150 -110L-112 -108Z%22/%3E%3Cpath class=%22hf%22 d=%22M-100 -120L-95 -87L-127 -55L\
-145 -24L-162 -20L-158 -8L-139 -16L-117 -45L-73 -73L-56 -112Z%22/%3E%3Cpath class=%22ff%22 d=%22M77 -95L118 -8\
0L158 -70L189 -61L206 -60L206 -72L191 -71L162 -82L126 -96L95 -125Z%22/%3E%3Cpath d=%22M-122 -112L-108 -134L-80\
 -144L-40 -138L-4 -136L14 -148L30 -146L40 -162L56 -160L66 -176L82 -176L92 -190L88 -216L110 -200L122 -197L138 -\
190L162 -174L190 -166L196 -158L188 -150L166 -150L178 -142L170 -138L144 -142L128 -134L122 -120L112 -116L108 -10\
0L92 -94L76 -82L50 -88L20 -94L-20 -104L-56 -108L-80 -98L-108 -92Z%22/%3E%3Cpath class=%22hn%22 d=%22M-112 -125\
L-114 -90L-150 -61L-175 -30L-192 -26L-188 -14L-169 -22L-142 -51L-94 -70L-68 -107Z%22/%3E%3Cpath class=%22fn%22\
 d=%22M65 -95L102 -70L141 -52L170 -39L187 -36L189 -48L174 -49L147 -64L114 -86L91 -121Z%22/%3E%3C/g%3E%3Cpath f\
ill=%22%23ffc24d%22 d=%22M134 -182L148 -178L142 -174L133 -176Z%22/%3E%3C/g%3E%3C/svg%3E")
}
@media (prefers-reduced-motion:no-preference) {
  html {
    --wp-howl:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%22-160 -440 520 4\
60%22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cstyle%3E.hd,.tl%7Btransform-origin:0 0%7D%40keyframes hd%7B\
0%25,14%25,72%25,100%25%7Btransform:translate(112px,-158px) rotate(40deg) translate(-112px,158px)%7D25%25%7Btr\
ansform:translate(112px,-158px) rotate(-3deg) translate(-112px,158px)%7D31%25,58%25%7Btransform:translate(112p\
x,-158px) rotate(1deg) translate(-112px,158px)%7D45%25%7Btransform:translate(112px,-158px) rotate(-3deg) trans\
late(-112px,158px)%7D%7D%40keyframes tl%7Bfrom%7Btransform:translate(-96px,-150px) rotate(-5deg) translate(96p\
x,150px)%7Dto%7Btransform:translate(-96px,-150px) rotate(9deg) translate(96px,150px)%7D%7D.hd%7Banimation:hd 1\
2s steps(24,jump-none) infinite%7D.tl%7Banimation:tl 2.6s steps(24,jump-none) infinite alternate%7D%40keyframe\
s ey%7B0%25,16%25,70%25,100%25%7Bopacity:1%7D22%25,64%25%7Bopacity:0%7D%7D.ey%7Banimation:ey 12s linear infini\
te%7D%40keyframes rg%7B0%25,26%25%7Bopacity:0;transform:translate(-26px,24px)%7D32%25%7Bopacity:1%7D40%25,100%\
25%7Bopacity:0;transform:translate(16px,-14px)%7D%7D.r0%7Bopacity:0;animation:rg 12.0s linear 0.00s infinite%7\
D.r1%7Bopacity:0;animation:rg 12.0s linear 0.35s infinite%7D.r2%7Bopacity:0;animation:rg 12.0s linear 0.70s in\
finite%7D%3C/style%3E%3Cg fill=%22%230d0609%22%3E%3Cpath class=%22tl%22 d=%22M-92 -160L-108 -146L-128 -108L-14\
2 -70L-139 -38L-126 -20L-122 -48L-110 -76L-96 -96L-84 -130Z%22/%3E%3Cpath d=%22M-60 -100L-44 -66L-54 -44L-44 -\
12L-48 0H-20L-22 -8L-32 -13L-34 -44L-14 -72L0 -100Z%22/%3E%3Cpath d=%22M20 -174L58 -181L96 -194L130 -186L152 -\
162L157 -141L160 -128L138 -102L126 -52L123 -14L134 -9L136 0L104 0L107 -14L108 -50L106 -88L98 -84L85 -50L80 -14\
L90 -9L92 0L60 0L63 -14L66 -48L62 -84L48 -88L0 -100L-40 -96L-66 -74L-90 -48L-86 -15L-74 -9L-72 0L-104 0L-100 -\
14L-112 -52L-101 -72L-100 -92L-108 -146L-84 -166L-40 -174Z%22/%3E%3C/g%3E%3Cpath fill=%22%235a1a18%22 d=%22M66\
 -183L58 -181L20 -174L-40 -174L-84 -166L-108 -146L-86 -154L-40 -162L22 -162L66 -168Z%22/%3E%3Cg class=%22hd%22\
%3E%3Cpath fill=%22%230d0609%22 d=%22M58 -181L74 -192L88 -194L100 -211L116 -212L124 -234L140 -236L160 -258L134\
 -270L175 -285L182 -291L196 -301L211 -304L238 -329L245 -329L248 -320L223 -287L248 -301L255 -300L253 -291L234 -\
271L224 -250L214 -222L196 -205L198 -192L177 -174L180 -162L157 -141L160 -128L122 -112L84 -130Z%22/%3E%3Cpath fi\
ll=%22%235a1a18%22 d=%22M175 -285L134 -270L160 -258L140 -236L124 -234L116 -212L100 -211L88 -194L74 -192L58 -18\
1L100 -192L130 -215L152 -238L176 -262L194 -290Z%22/%3E%3Cpath class=%22ey%22 fill=%22%23ffc24d%22 d=%22M196 -2\
87L208 -291L204 -284Z%22/%3E%3C/g%3E%3Cg fill=%22none%22 stroke=%22%23e0a33e%22 stroke-width=%225%22 stroke-li\
necap=%22round%22 opacity=%22.8%22%3E%3Cpath class=%22r0%22 d=%22M262 -372A44 44 0 0 1 300 -318%22/%3E%3Cpath \
class=%22r1%22 d=%22M284 -386A74 74 0 0 1 324 -314%22/%3E%3Cpath class=%22r2%22 d=%22M306 -400A104 104 0 0 1 3\
48 -310%22/%3E%3C/g%3E%3C/svg%3E");
    --wp-run:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%22-250 -250 500 30\
0%22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cstyle%3E.hn,.hf,.fn,.ff,.rt,.bd%7Btransform-origin:0 0%7D%40\
keyframes whn%7Bfrom%7Btransform:translate(-86px,-114px) rotate(8deg) translate(86px,114px)%7Dto%7Btransform:t\
ranslate(-86px,-114px) rotate(-62deg) translate(86px,114px)%7D%7D.hn%7Banimation:whn 0.27s steps(4,jump-none) \
0s infinite alternate%7D%40keyframes whf%7Bfrom%7Btransform:translate(-76px,-114px) rotate(14deg) translate(76\
px,114px)%7Dto%7Btransform:translate(-76px,-114px) rotate(-54deg) translate(76px,114px)%7D%7D.hf%7Banimation:w\
hf 0.27s steps(4,jump-none) -0.05s infinite alternate%7D%40keyframes wfn%7Bfrom%7Btransform:translate(82px,-10\
8px) rotate(-8deg) translate(-82px,108px)%7Dto%7Btransform:translate(82px,-108px) rotate(66deg) translate(-82p\
x,108px)%7D%7D.fn%7Banimation:wfn 0.27s steps(4,jump-none) 0s infinite alternate%7D%40keyframes wff%7Bfrom%7Bt\
ransform:translate(88px,-110px) rotate(-4deg) translate(-88px,110px)%7Dto%7Btransform:translate(88px,-110px) r\
otate(56deg) translate(-88px,110px)%7D%7D.ff%7Banimation:wff 0.27s steps(4,jump-none) -0.05s infinite alternat\
e%7D%40keyframes wrt%7Bfrom%7Btransform:translate(-110px,-120px) rotate(-8deg) translate(110px,120px)%7Dto%7Bt\
ransform:translate(-110px,-120px) rotate(10deg) translate(110px,120px)%7D%7D.rt%7Banimation:wrt 0.27s steps(4,\
jump-none) 0s infinite alternate%7D%40keyframes wbd%7Bfrom%7Btransform:translate(0px,-120px) rotate(-5deg) tra\
nslate(0px,120px)%7Dto%7Btransform:translate(0px,-120px) rotate(5deg) translate(0px,120px)%7D%7D.bd%7Banimatio\
n:wbd 0.27s steps(4,jump-none) -0.06s infinite alternate%7D%3C/style%3E%3Cg class=%22bd%22%3E%3Cg stroke=%22%2\
3a83a20%22 stroke-width=%228%22 stroke-linejoin=%22round%22 fill=%22%23a83a20%22%3E%3Cpath class=%22rt%22 d=%2\
2M-112 -130L-140 -140L-168 -146L-204 -138L-234 -120L-206 -118L-186 -110L-150 -110L-112 -108Z%22/%3E%3Cpath cla\
ss=%22hf%22 d=%22M-100 -120L-95 -87L-127 -55L-145 -24L-162 -20L-158 -8L-139 -16L-117 -45L-73 -73L-56 -112Z%22/\
%3E%3Cpath class=%22ff%22 d=%22M77 -95L118 -80L158 -70L189 -61L206 -60L206 -72L191 -71L162 -82L126 -96L95 -125\
Z%22/%3E%3Cpath d=%22M-122 -112L-108 -134L-80 -144L-40 -138L-4 -136L14 -148L30 -146L40 -162L56 -160L66 -176L82\
 -176L92 -190L88 -216L110 -200L122 -197L138 -190L162 -174L190 -166L196 -158L188 -150L166 -150L178 -142L170 -13\
8L144 -142L128 -134L122 -120L112 -116L108 -100L92 -94L76 -82L50 -88L20 -94L-20 -104L-56 -108L-80 -98L-108 -92Z\
%22/%3E%3Cpath class=%22hn%22 d=%22M-112 -125L-114 -90L-150 -61L-175 -30L-192 -26L-188 -14L-169 -22L-142 -51L-\
94 -70L-68 -107Z%22/%3E%3Cpath class=%22fn%22 d=%22M65 -95L102 -70L141 -52L170 -39L187 -36L189 -48L174 -49L147\
 -64L114 -86L91 -121Z%22/%3E%3C/g%3E%3Cg fill=%22%230d0609%22%3E%3Cpath class=%22rt%22 d=%22M-112 -130L-140 -1\
40L-168 -146L-204 -138L-234 -120L-206 -118L-186 -110L-150 -110L-112 -108Z%22/%3E%3Cpath class=%22hf%22 d=%22M-\
100 -120L-95 -87L-127 -55L-145 -24L-162 -20L-158 -8L-139 -16L-117 -45L-73 -73L-56 -112Z%22/%3E%3Cpath class=%2\
2ff%22 d=%22M77 -95L118 -80L158 -70L189 -61L206 -60L206 -72L191 -71L162 -82L126 -96L95 -125Z%22/%3E%3Cpath d=%\
22M-122 -112L-108 -134L-80 -144L-40 -138L-4 -136L14 -148L30 -146L40 -162L56 -160L66 -176L82 -176L92 -190L88 -2\
16L110 -200L122 -197L138 -190L162 -174L190 -166L196 -158L188 -150L166 -150L178 -142L170 -138L144 -142L128 -134\
L122 -120L112 -116L108 -100L92 -94L76 -82L50 -88L20 -94L-20 -104L-56 -108L-80 -98L-108 -92Z%22/%3E%3Cpath clas\
s=%22hn%22 d=%22M-112 -125L-114 -90L-150 -61L-175 -30L-192 -26L-188 -14L-169 -22L-142 -51L-94 -70L-68 -107Z%22\
/%3E%3Cpath class=%22fn%22 d=%22M65 -95L102 -70L141 -52L170 -39L187 -36L189 -48L174 -49L147 -64L114 -86L91 -12\
1Z%22/%3E%3C/g%3E%3Cpath fill=%22%23ffc24d%22 d=%22M134 -182L148 -178L142 -174L133 -176Z%22/%3E%3C/g%3E%3C/svg\
%3E")
  }
}
/*== header ==*/
/* wide screens: the pack on a red horizon */
#header#header.image {
  --at:48%;
  background:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 760 95%22 pr\
eserveAspectRatio=%22xMidYMid meet%22%3E%3CradialGradient id=%22qh%22%3E%3Cstop offset=%22.72%22 stop-color=%2\
2%23d2472a%22 stop-opacity=%22.55%22/%3E%3Cstop offset=%221%22 stop-color=%22%23d2472a%22 stop-opacity=%220%22\
/%3E%3C/radialGradient%3E%3Ccircle cx=%22380%22 cy=%2280%22 r=%22105%22 fill=%22url(%23qh)%22/%3E%3CclipPath i\
d=%22qc%22%3E%3Ccircle cx=%22380%22 cy=%2280%22 r=%2276%22/%3E%3C/clipPath%3E%3Cg clip-path=%22url(%23qc)%22%3\
E%3Ccircle cx=%22380%22 cy=%2280%22 r=%2276%22 fill=%22%238f2118%22/%3E%3Ccircle cx=%22392%22 cy=%2271%22 r=%2\
274%22 fill=%22%23b8321f%22/%3E%3Ccircle cx=%22406%22 cy=%2260%22 r=%2268%22 fill=%22%23d14a28%22/%3E%3Cpath f\
ill=%22%23b8321f%22 d=%22M342 33L372 42L403 36L435 47L464 42V54L426 57L395 50L365 53Z%22/%3E%3Cpath fill=%22%2\
38f2118%22 d=%22M323 82L350 75L372 83L399 77L427 85L452 80L426 90L398 84L374 91L348 82Z%22/%3E%3Cpath fill=%22\
%23eadfc8%22 d=%22M350 0L357 12L371 9L383 14L395 9L406 13L418 0Z%22/%3E%3C/g%3E%3Ccircle cx=%22512%22 cy=%2224\
%22 r=%226%22 fill=%22%23c9b79b%22/%3E%3Ccircle cx=%22510.2%22 cy=%2225.2%22 r=%224.7%22 fill=%22%238d7a68%22/\
%3E%3Ccircle cx=%22514.1%22 cy=%2222.2%22 r=%221.2%22 fill=%22%238d7a68%22/%3E%3Ccircle cx=%22556%22 cy=%2242%\
22 r=%223%22 fill=%22%23c9b79b%22/%3E%3Ccircle cx=%22555.1%22 cy=%2242.6%22 r=%222.3%22 fill=%22%238d7a68%22/%\
3E%3Ccircle cx=%22557.0%22 cy=%2241.1%22 r=%220.6%22 fill=%22%238d7a68%22/%3E%3Cg transform=%22translate(232 8\
1) scale(0.085 0.085)%22%3E%3Cg fill=%22%230d0609%22%3E%3Cpath class=%22tl%22 d=%22M-92 -160L-108 -146L-128 -1\
08L-142 -70L-139 -38L-126 -20L-122 -48L-110 -76L-96 -96L-84 -130Z%22/%3E%3Cpath d=%22M-60 -100L-44 -66L-54 -44\
L-44 -12L-48 0H-20L-22 -8L-32 -13L-34 -44L-14 -72L0 -100Z%22/%3E%3Cpath d=%22M20 -174L58 -181L96 -194L130 -186\
L152 -162L157 -141L160 -128L138 -102L126 -52L123 -14L134 -9L136 0L104 0L107 -14L108 -50L106 -88L98 -84L85 -50L\
80 -14L90 -9L92 0L60 0L63 -14L66 -48L62 -84L48 -88L0 -100L-40 -96L-66 -74L-90 -48L-86 -15L-74 -9L-72 0L-104 0L\
-100 -14L-112 -52L-101 -72L-100 -92L-108 -146L-84 -166L-40 -174Z%22/%3E%3C/g%3E%3Cg class=%22hd%22%3E%3Cpath f\
ill=%22%230d0609%22 d=%22M58 -181L74 -192L88 -194L100 -211L116 -212L124 -234L140 -236L160 -258L134 -270L175 -2\
85L182 -291L196 -301L211 -304L238 -329L245 -329L248 -320L223 -287L248 -301L255 -300L253 -291L234 -271L224 -250\
L214 -222L196 -205L198 -192L177 -174L180 -162L157 -141L160 -128L122 -112L84 -130Z%22/%3E%3C/g%3E%3Cg fill=%22n\
one%22 stroke=%22%23e0a33e%22 stroke-width=%225%22 stroke-linecap=%22round%22 opacity=%22.8%22%3E%3C/g%3E%3C/g\
%3E%3Cg transform=%22translate(545 80) scale(-0.1 0.1)%22%3E%3Cg fill=%22%230d0609%22%3E%3Cpath class=%22tl%22\
 d=%22M-92 -160L-108 -146L-128 -108L-142 -70L-139 -38L-126 -20L-122 -48L-110 -76L-96 -96L-84 -130Z%22/%3E%3Cpa\
th d=%22M-60 -100L-44 -66L-54 -44L-44 -12L-48 0H-20L-22 -8L-32 -13L-34 -44L-14 -72L0 -100Z%22/%3E%3Cpath d=%22\
M20 -174L58 -181L96 -194L130 -186L152 -162L157 -141L160 -128L138 -102L126 -52L123 -14L134 -9L136 0L104 0L107 -\
14L108 -50L106 -88L98 -84L85 -50L80 -14L90 -9L92 0L60 0L63 -14L66 -48L62 -84L48 -88L0 -100L-40 -96L-66 -74L-90\
 -48L-86 -15L-74 -9L-72 0L-104 0L-100 -14L-112 -52L-101 -72L-100 -92L-108 -146L-84 -166L-40 -174Z%22/%3E%3C/g%\
3E%3Cg class=%22hd%22%3E%3Cpath fill=%22%230d0609%22 d=%22M58 -181L74 -192L88 -194L100 -211L116 -212L124 -234L\
140 -236L160 -258L134 -270L175 -285L182 -291L196 -301L211 -304L238 -329L245 -329L248 -320L223 -287L248 -301L25\
5 -300L253 -291L234 -271L224 -250L214 -222L196 -205L198 -192L177 -174L180 -162L157 -141L160 -128L122 -112L84 -\
130Z%22/%3E%3C/g%3E%3Cg fill=%22none%22 stroke=%22%23e0a33e%22 stroke-width=%225%22 stroke-linecap=%22round%22\
 opacity=%22.8%22%3E%3C/g%3E%3C/g%3E%3Cpath fill=%22%230d0609%22 d=%22M0 95V88L60 85L120 88L180 84L215 80H250L\
280 84L318 82L346 76H414L440 82L480 85L520 79H570L600 85L660 87L710 85L760 88V95Z%22/%3E%3Cg transform=%22tran\
slate(262 88) scale(0.34)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath\
 d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(318 90) scale(0.28)%22 fill=%22%2\
3ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%\
3E%3C/g%3E%3Cg transform=%22translate(452 89) scale(0.32)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -\
5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(5\
20 90) scale(0.26)%22 fill=%22%23ffc24d%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M\
15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g%3E%3Cg transform=%22translate(196 90) scale(0.26)%22 fill=%22%23ffc24d\
%22%3E%3Cg%3E%3Cpath d=%22M-15 -5L-4 1L-7 4L-13 1Z%22/%3E%3Cpath d=%22M15 -5L4 1L7 4L13 1Z%22/%3E%3C/g%3E%3C/g\
%3E%3C/svg%3E") var(--at) 0/auto 100% no-repeat,url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000\
/svg%22 viewBox=%220 0 760 95%22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cpath fill=%22%230d0609%22 d=%22M\
0 95V88L60 85L120 88L200 84L280 88L360 85L450 88L540 84L620 87L700 85L760 88V95Z%22/%3E%3C/svg%3E") 0 0/auto
      100% repeat-x,url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 700 9\
5%22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cg fill=%22%23eadfc8%22%3E%3Ccircle cx=%22637%22 cy=%2232%22 \
r=%221.1%22 opacity=%220.55%22/%3E%3Ccircle cx=%22667%22 cy=%2267%22 r=%220.6%22 opacity=%220.55%22/%3E%3Ccirc\
le cx=%22255%22 cy=%226%22 r=%220.6%22 opacity=%220.35%22/%3E%3Ccircle cx=%22380%22 cy=%2260%22 r=%220.6%22 op\
acity=%220.55%22/%3E%3Ccircle cx=%22556%22 cy=%2213%22 r=%221.1%22 opacity=%220.35%22/%3E%3Ccircle cx=%2213%22\
 cy=%2227%22 r=%220.8%22 opacity=%220.55%22/%3E%3Ccircle cx=%22186%22 cy=%2249%22 r=%220.6%22 opacity=%220.35%\
22/%3E%3Ccircle cx=%22142%22 cy=%2256%22 r=%220.6%22 opacity=%220.35%22/%3E%3Ccircle cx=%221%22 cy=%220%22 r=%\
220.6%22 opacity=%220.35%22/%3E%3Ccircle cx=%22169%22 cy=%2221%22 r=%220.8%22 opacity=%220.55%22/%3E%3Ccircle \
cx=%22203%22 cy=%2269%22 r=%221.1%22 opacity=%220.85%22/%3E%3Ccircle cx=%22209%22 cy=%2223%22 r=%221.1%22 opac\
ity=%220.35%22/%3E%3Ccircle cx=%22392%22 cy=%2238%22 r=%220.6%22 opacity=%220.55%22/%3E%3Ccircle cx=%22424%22 \
cy=%2221%22 r=%220.6%22 opacity=%220.55%22/%3E%3Ccircle cx=%2266%22 cy=%2242%22 r=%220.8%22 opacity=%220.85%22\
/%3E%3Ccircle cx=%22600%22 cy=%220%22 r=%221.1%22 opacity=%220.85%22/%3E%3Ccircle cx=%22346%22 cy=%228%22 r=%2\
20.8%22 opacity=%220.55%22/%3E%3Ccircle cx=%22313%22 cy=%2261%22 r=%221.1%22 opacity=%220.55%22/%3E%3Ccircle c\
x=%22189%22 cy=%2261%22 r=%220.8%22 opacity=%220.85%22/%3E%3Ccircle cx=%22180%22 cy=%227%22 r=%220.8%22 opacit\
y=%220.35%22/%3E%3Ccircle cx=%22366%22 cy=%2251%22 r=%220.6%22 opacity=%220.85%22/%3E%3Ccircle cx=%22428%22 cy\
=%2246%22 r=%220.8%22 opacity=%220.85%22/%3E%3Ccircle cx=%229%22 cy=%2257%22 r=%220.6%22 opacity=%220.85%22/%3\
E%3Ccircle cx=%22185%22 cy=%2225%22 r=%220.6%22 opacity=%220.35%22/%3E%3Ccircle cx=%22473%22 cy=%2244%22 r=%22\
1.1%22 opacity=%220.55%22/%3E%3Ccircle cx=%22537%22 cy=%2232%22 r=%220.8%22 opacity=%220.35%22/%3E%3Ccircle cx\
=%22603%22 cy=%2247%22 r=%220.8%22 opacity=%220.35%22/%3E%3Ccircle cx=%22443%22 cy=%2211%22 r=%220.6%22 opacit\
y=%220.55%22/%3E%3Ccircle cx=%22525%22 cy=%2246%22 r=%220.6%22 opacity=%220.55%22/%3E%3Ccircle cx=%22282%22 cy\
=%2269%22 r=%220.6%22 opacity=%220.55%22/%3E%3Ccircle cx=%22324%22 cy=%2239%22 r=%220.6%22 opacity=%220.35%22/\
%3E%3Ccircle cx=%22641%22 cy=%2219%22 r=%221.1%22 opacity=%220.85%22/%3E%3Ccircle cx=%22316%22 cy=%2261%22 r=%\
220.6%22 opacity=%220.85%22/%3E%3Ccircle cx=%2249%22 cy=%2210%22 r=%221.1%22 opacity=%220.85%22/%3E%3Ccircle c\
x=%22415%22 cy=%224%22 r=%220.6%22 opacity=%220.85%22/%3E%3Ccircle cx=%22608%22 cy=%2244%22 r=%220.8%22 opacit\
y=%220.55%22/%3E%3Ccircle cx=%22666%22 cy=%2253%22 r=%220.6%22 opacity=%220.35%22/%3E%3Ccircle cx=%22653%22 cy\
=%224%22 r=%220.8%22 opacity=%220.55%22/%3E%3Ccircle cx=%22212%22 cy=%2216%22 r=%221.1%22 opacity=%220.85%22/%\
3E%3Ccircle cx=%22135%22 cy=%2252%22 r=%220.6%22 opacity=%220.35%22/%3E%3C/g%3E%3C/svg%3E") 0 0/auto 100%
      repeat-x,linear-gradient(180deg,#170a10 25%,#4a1614 100%)!important
}
#header#header.image,#header#header.image * {
  --header-text-primary:#eadfc8!important;
  --header-text-secondary:#cdb99c!important;
  --color-header-text-primary:#eadfc8!important;
  --color-header-text-secondary:#cdb99c!important
}
#header#header.image .unraid-header-boot-version {
  color:#cdb99c
}
#header#header.image .unraid-banner-gradient-layer {
  background-image:none!important
}
#header#header.image::before,#header#header.image::after {
  content:"";
  position:absolute;
  top:0;
  bottom:0;
  z-index:-1;
  pointer-events:none;
  inset-inline:auto
}
#header#header.image::after {
  left:var(--at);
  aspect-ratio:8;
  translate:-48% 0;
  background:var(--wp-howl) 51.97% -86.84%/13.00% auto no-repeat
}
/* three of the pack run past now and then */
#header#header.image::before {
  left:0;
  width:190px;
  opacity:0;
  background:var(--wp-run) 100% 86%/76px auto no-repeat,var(--wp-run) 45% 91%/62px auto no-repeat,
      var(--wp-run) 0 89%/54px auto no-repeat
}
/* small screens: one wolf between the logo and the icons */
@media (max-width:1023.98px) {
  #header#header.image {
    background:url("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 128 100%22\
 preserveAspectRatio=%22xMidYMid meet%22%3E%3CradialGradient id=%22mh%22%3E%3Cstop offset=%22.72%22 stop-color\
=%22%23d2472a%22 stop-opacity=%22.55%22/%3E%3Cstop offset=%221%22 stop-color=%22%23d2472a%22 stop-opacity=%220\
%22/%3E%3C/radialGradient%3E%3Ccircle cx=%2258%22 cy=%2256%22 r=%2252%22 fill=%22url(%23mh)%22/%3E%3CclipPath \
id=%22mc%22%3E%3Ccircle cx=%2258%22 cy=%2256%22 r=%2238%22/%3E%3C/clipPath%3E%3Cg clip-path=%22url(%23mc)%22%3\
E%3Ccircle cx=%2258%22 cy=%2256%22 r=%2238%22 fill=%22%238f2118%22/%3E%3Ccircle cx=%2264%22 cy=%2251%22 r=%223\
7%22 fill=%22%23b8321f%22/%3E%3Ccircle cx=%2271%22 cy=%2246%22 r=%2234%22 fill=%22%23d14a28%22/%3E%3Cpath fill\
=%22%23b8321f%22 d=%22M39 32L54 37L69 34L85 39L100 37V43L81 45L66 41L50 42Z%22/%3E%3Cpath fill=%22%238f2118%22\
 d=%22M30 57L43 54L54 58L68 54L82 58L94 56L81 61L67 58L55 61L42 57Z%22/%3E%3Cpath fill=%22%23eadfc8%22 d=%22M4\
3 16L47 22L53 20L60 23L66 21L71 23L77 16Z%22/%3E%3C/g%3E%3Cpath fill=%22%230d0609%22 d=%22M8 100L20 90L38 88L4\
2 84H76L84 89L100 92L107 100Z%22/%3E%3C/svg%3E") 215px 0/auto 100% no-repeat,url("data:image/svg+xml,%3Csvg xm\
lns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 700 95%22 preserveAspectRatio=%22xMidYMid meet%22%3E%3Cg f\
ill=%22%23eadfc8%22%3E%3Ccircle cx=%22637%22 cy=%2232%22 r=%221.1%22 opacity=%220.55%22/%3E%3Ccircle cx=%22667\
%22 cy=%2267%22 r=%220.6%22 opacity=%220.55%22/%3E%3Ccircle cx=%22255%22 cy=%226%22 r=%220.6%22 opacity=%220.3\
5%22/%3E%3Ccircle cx=%22380%22 cy=%2260%22 r=%220.6%22 opacity=%220.55%22/%3E%3Ccircle cx=%22556%22 cy=%2213%2\
2 r=%221.1%22 opacity=%220.35%22/%3E%3Ccircle cx=%2213%22 cy=%2227%22 r=%220.8%22 opacity=%220.55%22/%3E%3Ccir\
cle cx=%22186%22 cy=%2249%22 r=%220.6%22 opacity=%220.35%22/%3E%3Ccircle cx=%22142%22 cy=%2256%22 r=%220.6%22 \
opacity=%220.35%22/%3E%3Ccircle cx=%221%22 cy=%220%22 r=%220.6%22 opacity=%220.35%22/%3E%3Ccircle cx=%22169%22\
 cy=%2221%22 r=%220.8%22 opacity=%220.55%22/%3E%3Ccircle cx=%22203%22 cy=%2269%22 r=%221.1%22 opacity=%220.85%\
22/%3E%3Ccircle cx=%22209%22 cy=%2223%22 r=%221.1%22 opacity=%220.35%22/%3E%3Ccircle cx=%22392%22 cy=%2238%22 \
r=%220.6%22 opacity=%220.55%22/%3E%3Ccircle cx=%22424%22 cy=%2221%22 r=%220.6%22 opacity=%220.55%22/%3E%3Ccirc\
le cx=%2266%22 cy=%2242%22 r=%220.8%22 opacity=%220.85%22/%3E%3Ccircle cx=%22600%22 cy=%220%22 r=%221.1%22 opa\
city=%220.85%22/%3E%3Ccircle cx=%22346%22 cy=%228%22 r=%220.8%22 opacity=%220.55%22/%3E%3Ccircle cx=%22313%22 \
cy=%2261%22 r=%221.1%22 opacity=%220.55%22/%3E%3Ccircle cx=%22189%22 cy=%2261%22 r=%220.8%22 opacity=%220.85%2\
2/%3E%3Ccircle cx=%22180%22 cy=%227%22 r=%220.8%22 opacity=%220.35%22/%3E%3Ccircle cx=%22366%22 cy=%2251%22 r=\
%220.6%22 opacity=%220.85%22/%3E%3Ccircle cx=%22428%22 cy=%2246%22 r=%220.8%22 opacity=%220.85%22/%3E%3Ccircle\
 cx=%229%22 cy=%2257%22 r=%220.6%22 opacity=%220.85%22/%3E%3Ccircle cx=%22185%22 cy=%2225%22 r=%220.6%22 opaci\
ty=%220.35%22/%3E%3Ccircle cx=%22473%22 cy=%2244%22 r=%221.1%22 opacity=%220.55%22/%3E%3Ccircle cx=%22537%22 c\
y=%2232%22 r=%220.8%22 opacity=%220.35%22/%3E%3Ccircle cx=%22603%22 cy=%2247%22 r=%220.8%22 opacity=%220.35%22\
/%3E%3Ccircle cx=%22443%22 cy=%2211%22 r=%220.6%22 opacity=%220.55%22/%3E%3Ccircle cx=%22525%22 cy=%2246%22 r=\
%220.6%22 opacity=%220.55%22/%3E%3Ccircle cx=%22282%22 cy=%2269%22 r=%220.6%22 opacity=%220.55%22/%3E%3Ccircle\
 cx=%22324%22 cy=%2239%22 r=%220.6%22 opacity=%220.35%22/%3E%3Ccircle cx=%22641%22 cy=%2219%22 r=%221.1%22 opa\
city=%220.85%22/%3E%3Ccircle cx=%22316%22 cy=%2261%22 r=%220.6%22 opacity=%220.85%22/%3E%3Ccircle cx=%2249%22 \
cy=%2210%22 r=%221.1%22 opacity=%220.85%22/%3E%3Ccircle cx=%22415%22 cy=%224%22 r=%220.6%22 opacity=%220.85%22\
/%3E%3Ccircle cx=%22608%22 cy=%2244%22 r=%220.8%22 opacity=%220.55%22/%3E%3Ccircle cx=%22666%22 cy=%2253%22 r=\
%220.6%22 opacity=%220.35%22/%3E%3Ccircle cx=%22653%22 cy=%224%22 r=%220.8%22 opacity=%220.55%22/%3E%3Ccircle \
cx=%22212%22 cy=%2216%22 r=%221.1%22 opacity=%220.85%22/%3E%3Ccircle cx=%22135%22 cy=%2252%22 r=%220.6%22 opac\
ity=%220.35%22/%3E%3C/g%3E%3C/svg%3E") 0 0/auto 100% repeat-x,linear-gradient(180deg,#170a10 25%,#4a1614
        100%)!important
  }
  #header#header.image::before {
    display:none
  }
  #header#header.image::after {
    left:215px;
    aspect-ratio:1.28;
    translate:none;
    background-position:72.97% 41.03%;
    background-size:71.1% auto
  }
  #header#header.image:not(.unraid-consolidated-header) {
    background-position:300px 0,0 0,0 0!important
  }
  #header#header.image:not(.unraid-consolidated-header)::after {
    left:300px
  }
}
@media (max-width:639.98px) {
  #header#header.image {
    background-position:160px 0,0 0,0 0!important
  }
  #header#header.image::after {
    left:160px
  }
  /* Unraid 7.3 and older: bigger logo, so the art tucks in underneath */
  #header#header.image:not(.unraid-consolidated-header) {
    background-position:112px 56px,0 0,0 0!important;
    background-size:auto 35px,auto 100%,auto!important
  }
  #header#header.image:not(.unraid-consolidated-header)::after {
    left:112px;
    top:56px;
    bottom:auto;
    height:35px
  }
}
/* movement: off for anyone who asks their device to reduce motion */
@media (prefers-reduced-motion:no-preference) and (min-width:1024px) {
  #header#header.image::before {
    animation:wp-h-pack 40s linear 3s infinite
  }
  #header#header.image unraid-header::before,#header#header.image unraid-header-os-version::before {
    content:"";
    position:absolute;
    z-index:-1;
    pointer-events:none;
    left:22vw;
    top:6px;
    width:80px;
    height:2px;
    opacity:0;
    background:linear-gradient(90deg,transparent,#ff8a3c 80%,#fff0d0);
    animation:wp-h-fall 30s linear 14s infinite
  }
}
@keyframes wp-h-pack {
  0% {
    opacity:0;
    transform:translateX(170px)
  }
  1% {
    opacity:1
  }
  17% {
    opacity:1
  }
  19% {
    opacity:0;
    transform:translateX(calc(100vw - 480px))
  }
  100% {
    opacity:0;
    transform:translateX(calc(100vw - 480px))
  }
}
@keyframes wp-h-fall {
  0% {
    opacity:0;
    transform:rotate(9deg)
  }
  .5% {
    opacity:1
  }
  1.8% {
    opacity:.9
  }
  2.4%,100% {
    opacity:0;
    transform:rotate(9deg) translateX(230px)
  }
}
/*== sendoff ==*/
/* arriving from the login page: the wolf leaps, and three claw marks tear the page open */
@media (prefers-reduced-motion:no-preference) {
  @view-transition {
    navigation:auto
  }
  html {
    view-transition-name:none
  }
  ::view-transition {
    pointer-events:none
  }
  ::view-transition-group(wp-login),::view-transition-group(wp-wolf) {
    animation:none
  }
  /* browsers stack these differently, so set the order: page, wolf */
  ::view-transition-group(wp-login) {
    z-index:0;
    animation:wp-h-shake .42s linear .3s
  }
  ::view-transition-group(wp-wolf) {
    z-index:1
  }
  /* a red-hot sheet behind the page, torn a moment later, gives the marks glowing edges */
  ::view-transition-image-pair(wp-login) {
    background:linear-gradient(100deg,#ffc24d,#ff5a2a 45%,#b8321f);
    animation:wp-h-tear 1.05s cubic-bezier(.4,0,.6,1) .37s both,wp-h-gone .28s ease-in 1.02s both
  }
  ::view-transition-old(wp-login) {
    animation:wp-h-tear 1.05s cubic-bezier(.4,0,.6,1) .3s both
  }
  ::view-transition-old(wp-wolf) {
    width:115%;
    height:100%;
    object-position:-9999px 0;
    background:var(--wp-run) 0 60%/100% auto no-repeat;
    animation:wp-h-leap .85s cubic-bezier(.35,0,.75,.6) both
  }
}
@keyframes wp-h-gone {
  to {
    opacity:0
  }
}
@keyframes wp-h-shake {
  0%,100% {
    transform:none
  }
  20% {
    transform:translate(-9px,5px)
  }
  40% {
    transform:translate(8px,-6px)
  }
  60% {
    transform:translate(-6px,-3px)
  }
  80% {
    transform:translate(4px,3px)
  }
}
@keyframes wp-h-tear {
  0% {
    clip-path:polygon(evenodd,0% 0%,100% 0%,100% 100%,0% 100%,0% 0%,48.0% -6.0%,47.9% -5.0%,47.5% -3.8%,47.7%
        -5.0%,48.0% -6.0%,0% 0%,65.0% -6.0%,64.9% -5.0%,64.5% -3.8%,64.7% -5.0%,65.0% -6.0%,0% 0%,82.0% -6.0%,
        81.9% -5.0%,81.5% -3.8%,81.7% -5.0%,82.0% -6.0%,0% 0%)
  }
  32% {
    clip-path:polygon(evenodd,0% 0%,100% 0%,100% 100%,0% 100%,0% 0%,48.0% -6.0%,37.9% 44.4%,22.0% 106.0%,
        34.7% 44.4%,48.0% -6.0%,0% 0%,65.0% -6.0%,54.9% 44.4%,39.0% 106.0%,51.7% 44.4%,65.0% -6.0%,0% 0%,
        82.0% -6.0%,71.9% 44.4%,56.0% 106.0%,68.7% 44.4%,82.0% -6.0%,0% 0%)
  }
  48% {
    clip-path:polygon(evenodd,0% 0%,100% 0%,100% 100%,0% 100%,0% 0%,48.0% -6.0%,38.9% 44.4%,22.0% 106.0%,
        33.7% 44.4%,48.0% -6.0%,0% 0%,65.0% -6.0%,55.9% 44.4%,39.0% 106.0%,50.7% 44.4%,65.0% -6.0%,0% 0%,
        82.0% -6.0%,72.9% 44.4%,56.0% 106.0%,67.7% 44.4%,82.0% -6.0%,0% 0%)
  }
  100% {
    clip-path:polygon(evenodd,0% 0%,100% 0%,100% 100%,0% 100%,0% 0%,48.0% -6.0%,44.7% 44.4%,22.0% 106.0%,
        -82.1% 44.4%,48.0% -6.0%,0% 0%,65.0% -6.0%,61.7% 44.4%,39.0% 106.0%,44.9% 44.4%,65.0% -6.0%,0% 0%,
        82.0% -6.0%,188.7% 44.4%,56.0% 106.0%,61.9% 44.4%,82.0% -6.0%,0% 0%)
  }
}
@keyframes wp-h-leap {
  from {
    opacity:1;
    transform:none
  }
  35% {
    transform:translate(24vw,-22vh) rotate(-14deg) scale(1.35)
  }
  to {
    opacity:1;
    transform:translate(112vw,14vh) rotate(16deg) scale(2)
  }
}
WOLF_CSS

  # It can only ever be styling: PHP and JavaScript both need a "less than" sign, so refuse any.
  if grep -q '<' "$WORK/all.css"; then
    echo "The styling contains something that isn't CSS. Nothing changed."; exit 1
  fi
  # Catches lines lost or mangled when copying. It says nothing about whether the script is safe:
  # for that, read it.
  if [ "$CSS_EDITED" != "true" ] && [ "$(sha256sum < "$WORK/all.css" | cut -d' ' -f1)" != "0e6e1c0d61e676aba322de72b05bcb60b49c63c8666b632e6e8adb77bb05d705" ]; then
    echo "The styling doesn't match the original. If you changed it, set CSS_EDITED to \"true\"."
    echo "If you didn't, this copy is damaged, so copy the whole file again. Nothing changed."; exit 1
  fi
  part() { awk -v p="/*== $1 ==*/" '/^\/\*== .* ==\*\/$/ {on=($0==p); next} on' "$WORK/all.css"; }

  NAME="$SHOW_NAME"
  [ -n "$NAME" ] || NAME=$(sed -n 's/^NAME="\([^"]*\)".*/\1/p' "$IDENT" 2>/dev/null)
  [ -n "$NAME" ] || NAME=$(hostname)
  NAME=$(printf '%s' "$NAME" | tr 'a-z' 'A-Z' | tr -cd 'A-Z0-9 ._-')
  [ -n "$NAME" ] || NAME="UNRAID"

  # ---- login page ----
  {
    echo "$START"; echo "<style>"
    echo "html{--logo:url(\"data:image/svg+xml,$(make_logo "$NAME")\")}"
    part login
    echo "</style>"
    # Only on the page you get after pressing Logout: the pack asleep instead of a red alarm.
    # With that off, just show the logged-out message as a message.
    echo "<?php if ((\$_SERVER['REQUEST_URI'] ?? '') == '/logout'): ?>"; echo "<style>"
    if [ "$SLEEP" = "true" ]; then part sleep; else part calm; fi
    echo "</style>"; echo "<?php endif; ?>"
    echo "$END"
  } > "$WORK/login.block"

  # ---- dashboard ----
  {
    echo "$START"; echo "<style>"
    part cars
    [ "$HEADER" = "true" ] && part header
    part sendoff
    echo "</style>"; echo "$END"
  } > "$WORK/layout.block"

  # Insert just before </head>, so it wins over the stock styles.
  for f in login layout; do
    awk -v f="$WORK/$f.block" '/^ *<\/head>/ {while ((getline l < f) > 0) print l} {print}' "$WORK/$f.php" > "$WORK/$f.new"
    grep -q "$END" "$WORK/$f.new" || { echo "Could not add the style to the $f page. Nothing changed."; exit 1; }
    mv "$WORK/$f.new" "$WORK/$f.php"
  done
fi

# Only touch the live pages if both results are still valid PHP.
for f in login layout; do
  php -l "$WORK/$f.php" > /dev/null || { echo "The $f page failed the PHP check. Nothing changed."; exit 1; }
done
# Swap each page in as one step, keeping its owner and permissions.
swap() { cp -p "$2" "$2.wolfpack" && cat "$1" > "$2.wolfpack" && mv -f "$2.wolfpack" "$2"; }
swap "$WORK/login.php" "$LOGIN" && swap "$WORK/layout.php" "$LAYOUT" || { echo "Could not write the pages. Reboot to get the stock ones back."; exit 1; }
[ "$DISABLE" = "true" ] && echo "Stock pages restored." || echo "Wolf pack theme applied for $NAME. Log out to see it."
