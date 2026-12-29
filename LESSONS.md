# Lessons learned: theming the Unraid login page

Notes for anyone building their own theme, or for handing to an AI assistant. Most of this was worked out on **Unraid 7.4.1**, with some notes on 7.3. Check it against your own version, as page layouts can change between releases.

## Where things are

| What | Where |
|---|---|
| Login page | `/usr/local/emhttp/plugins/dynamix/include/.login.php` |
| Every other page (header, dashboard) | `/usr/local/emhttp/plugins/dynamix/include/DefaultPageLayout.php` |
| Unraid version | `/etc/unraid-version` |
| Server name | `NAME` in `/boot/config/ident.cfg` |
| Notifications | `/usr/local/emhttp/webGui/scripts/notify` |

- `/usr/local/emhttp` lives in memory and resets on every reboot. Reapply with User Scripts, set to **At First Array Start Only**.
- `/login` and `/logout` both use the login page.

## Ground rules

1. **Embed everything.** Before login, Unraid only serves a few whitelisted files. Put fonts in as base64 and artwork as inline SVG `data:` addresses.
2. **Don't touch the form.** Only add a `<style>` block just before `</head>`. Leave the form's action, field names and scripts alone.
3. **Work on pseudo-elements.** The page has little markup, so scenes are built from `::before` and `::after` on `html`, `body`, `#login`, `.logo`, `.content` and `h2`.
4. **Style the states too:** wrong password, the lockout countdown, logged out, browser autofill and keyboard focus.

## Make the script safe

- Wrap your block in start and end comments, and delete any earlier copy before adding a new one. Then it's safe to run twice and easy to undo.
- Build the new page in a temporary folder, run `php -l` on it, and only then replace the live one.
- Stop if `</head>` isn't found exactly once.
- Only run on Unraid versions you've checked. Otherwise leave the page alone and send a notification.
- Have an off switch, and know how to use it over SSH before you need it.

## Bugs that cost the most time

**Animating the moment you log in**
- The browser leaves the page too quickly for a normal animation on the button, and pressing Enter doesn't trigger `:active`.
- What works is a cross-document view transition: `@view-transition { navigation: auto }` on **both** the login page and the dashboard. The dashboard then plays the animation over a snapshot of the login page. It needs a recent browser. Older ones just skip it.
- Browsers can stack the moving parts differently. Set `z-index` on each `::view-transition-group()` yourself, or parts can end up behind the background.

**CSS that quietly does nothing**
- `:has()` can't go inside another `:has()`. The browser drops the whole rule with no error.
- `:placeholder-shown` is a handy way to tell whether a field is empty without JavaScript.

**Lining up artwork**
- Work out every position from one shared scale, such as `--u: max(100vh / 900, 100vw / 2440)`, instead of mixing units.
- Keep scene layers out of anything that uses `zoom`, or they shift.
- `position: fixed` stops being relative to the screen if a parent has a `transform` or `filter`.

**Screen sizes**
- Choose layouts by shape (`min-aspect-ratio`) as well as width. An ultrawide, a laptop and a phone need different scenes.
- A laptop with display scaling can report about 1280px wide, so don't treat that as a small screen.
- Use `svh` on phones, with `vh` as a fallback, so the browser's address bar doesn't cut things off.

**Logging out**
- Unraid shows "Successfully logged out" in the same element as its errors (`p.error`), so a red error style makes a normal logout look like a failure.
- `$_SERVER['REQUEST_URI'] == '/logout'` in a small PHP check tells the two apart. Being logged out automatically goes to `/login` instead.

**Header banner**
- The custom header only shows if **Settings > Display Settings > Show banner** is **Yes**. Style `#header.image`.

## Be kind to people using it

- Put movement inside `@media (prefers-reduced-motion: no-preference)`.
- Animate `transform` and `opacity` where you can, as they're the smoothest.
- Keep strong contrast on the fields and button. It's still a login page.

## Testing without breaking your server

1. Copy the page file and run your script on the copy first.
2. Check that running it twice gives the same result, and that undo gives back the original exactly.
3. Look at it on every screen size you use, and in both Chrome and Firefox.
4. Try a wrong password, a normal login using Enter, and a logout.
5. Keep an SSH session open the first time you run it for real.

## Lessons from the newer themes

### Long lines break when people paste them

- The first version had lines up to 39,000 characters. On one server it came up with half the artwork and the stock login box. Splitting the long lines on purpose gave exactly the same picture, so that's the likely cause.
- One stray line break inside a quoted `url("...")` stops the browser reading everything after it.
- The first fix was to compress the CSS and pack it as base64. It worked, but nobody could read what they were about to run as root, and that's also how malware hides. If you want a packed copy as well, make the readable one the main version and give people a way to check they match.
- The better fix: keep it as plain text and split long strings with a backslash at the end of each line. CSS joins them back together, and the script stays readable.
- Refuse to run if the CSS contains a `<`. Then it can't carry PHP or JavaScript. If you need one, such as in `@property`, write it as `\3c `.
- A checksum is still handy for catching damaged copies. It says nothing about safety, so don't suggest it does.

### The header changed between 7.3 and 7.4

| | 7.3 | 7.4 |
|---|---|---|
| Header element | `unraid-header-os-version` and `unraid-user-profile` | one `unraid-header` |
| Class to look for | none | `.unraid-consolidated-header` |
| Logo width | 224 to 256px | 140 to 160px |

- 7.3 can draw its own fade using `#header.image::before`, which clashes with yours. Writing `#header#header.image` makes your rules win.
- The login page barely changed over the same versions. Compare the actual files instead of guessing.

### Animating a detailed picture

- CSS animations inside an SVG still run when the SVG is a background image. That's how the horses gallop, the cloak waves and the wheel turns with no extra page elements.
- Give each joint its own keyframes: move to the joint, rotate, move back. It avoids arguments about `transform-origin`.
- For something that's always on screen, like the header, use `steps()` so the browser redraws less often.
- Put a picture you use more than once in a CSS variable, so it's only sent once.

### One scale for every layer

- With `--u` as one unit of artwork, each layer can be its own element and still line up. That lets the sun, its rays and the chariot move separately.
- Give each layout its own positions for the sun and chariot, and reuse the same rules everywhere else.

### Small things

- For closed shapes such as an O, build the ring from two outlines. Stroking a full circle can leave a nick where the ends meet.
- If something can scale up, check what shows in the gap behind it.
- `clip-path: polygon()` can only animate between shapes with the same number of points. Give every step the same point order, and use `evenodd` to cut holes.
- Two overlapping holes cancel out with `evenodd`, so stop them growing when they touch.

### Page transitions and big layers

- Naming a layer much taller than the screen made the login page vanish at the start of the transition at full-screen size. It looked fine in a small window, so test at full size.
- If you only need a layer for the send-off, name a tiny element and give it its size and artwork on the dashboard side.
- Anything that moves separately, such as a character's pupils, has to be part of the send-off artwork too, or it gets left behind.

### Bendy shapes

- CSS can animate the outline of an SVG path with `d: path(...)`, as long as every step has the same commands in the same order. That's how the octopus's arms sway.

### Several themes on one page

- Have each theme remove its sisters' blocks as well as its own. Then switching is just running another script.
- Test the whole circle: apply each theme in turn, go back to the first, and check the page matches a clean install.

## Prompt to get started

> Here is my Unraid login page file and my Unraid version. Build a user script that adds a self-contained CSS theme to it, following the rules in LESSONS.md. No JavaScript, nothing loaded from the internet, and don't change the login form. My theme idea is: ...

Paste in your own copy of `.login.php`, not someone else's. Any script in the [themes](themes) folder is a full working example.
