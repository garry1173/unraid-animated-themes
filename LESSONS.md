# Lessons learned: theming the Unraid login page

Notes for anyone building their own theme, or for handing to an AI assistant. Everything here was worked out on **Unraid 7.4.1**. Check it against your own version, as page layouts can change between releases.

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

## Prompt to get started

> Here is my Unraid login page file and my Unraid version. Build a user script that adds a self-contained CSS theme to it, following the rules in LESSONS.md. No JavaScript, nothing loaded from the internet, and don't change the login form. My theme idea is: ...

Paste in your own copy of `.login.php`, not someone else's. `retro-launch.sh` in this repository is a full working example.
