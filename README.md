# Animated themes for Unraid

Animated login pages, logout scenes and matching dashboard banners for Unraid. Each one shows your own server's name in big lettering, plays a send-off when you log in, and has its own scene for when you log out.

They're all CSS and SVG, with no JavaScript, and they load nothing from the internet. One small line of PHP checks whether you've just logged out.

**Unofficial, made with AI help, no warranty.** These run as root like any user script, so read one before you run it. I'll try to keep them updated as I update my own server, but I can't offer tech support.

## The themes

### [Retro launch](themes/retro-launch)

A rocket flies in, then blasts off when you log in. Log out and the capsule splashes down at sunset.

![Retro launch: a rocket flies in, then blasts off past the Moon](themes/retro-launch/banner.gif)

### [Sun chariot](themes/sun-chariot)

Apollo drives his four-horse chariot across space. Log in and the sun floods the screen. Log out and he drives it down into the ocean.

![Sun chariot: Apollo's galloping horses charge off and the sun floods the screen](themes/sun-chariot/banner.gif)

### [Wolf pack](themes/wolf-pack)

A wolf howls in front of a red planet. Log in and he leaps, and claw marks tear the page open. Log out and the pack goes to sleep in the snow.

![Wolf pack: a howling wolf leaps off his ledge and claw marks tear the login page open](themes/wolf-pack/banner.gif)

### [Deep shift](themes/deep-shift)

An octopus runs the night shift in a server room at the bottom of the sea. He covers his eyes while you type your password. Mostly.

![Deep shift: an octopus covers his eyes, peeks, then squirts ink and jets away to reveal the dashboard](themes/deep-shift/banner.gif)

### [Drop bear](themes/drop-bear)

A koala sits in a gum tree under the Southern Cross, looking harmless. Log in and find out why there's a warning sign.

![Drop bear: a koala covers his eyes, peeks, then drops onto the screen in a cloud of dust to reveal the dashboard](themes/drop-bear/banner.gif)

## Which Unraid versions?

| Theme | Script | Run on a live server | Tested on copies of the pages |
|---|---|---|---|
| Retro launch | [`retro-launch.sh`](themes/retro-launch/retro-launch.sh) | 7.4.1 | 7.4.1 |
| Sun chariot | [`sun-chariot.sh`](themes/sun-chariot/sun-chariot.sh) | 7.4.1 | 7.3.3, 7.4.1 |
| Wolf pack | [`wolf-pack.sh`](themes/wolf-pack/wolf-pack.sh) | 7.4.1 | 7.3.3, 7.4.1 |
| Deep shift | [`deep-shift.sh`](themes/deep-shift/deep-shift.sh) | 7.4.1 | 7.3.3, 7.4.1 |
| Drop bear | [`drop-bear.sh`](themes/drop-bear/drop-bear.sh) | 7.4.1 | 7.3.3, 7.4.1 |

Each script only runs on the versions listed in its `OK_VERSIONS` setting. On anything else it leaves your pages alone and sends a notification.

## What you need

- The **User Scripts** plugin, from the Apps tab
- An up-to-date browser. Older ones still show the page, but may skip the send-off when you log in.

## Install

1. Pick a theme and download its script with GitHub's **Download raw file** button.
2. Go to **Settings > User Scripts > Add New Script** and give it a name.
3. Edit the script, delete what's there, and paste in the whole file.
4. Check the settings at the top (see below) and save.
5. For the banner, go to **Settings > Display Settings** and set **Show banner** to **Yes**.
6. Press **Run Script**, then log out to see it.
7. If you're happy with it, set the schedule to **At First Array Start Only**. Unraid resets its web pages on every reboot, so the script has to run again each time.

**Switching themes:** just run a different one. Each script clears out the others first. If you have a copy from before Drop bear was added, download it again or run the [clear-out script](#clear-everything-out) before switching from Drop bear. Only leave one of them scheduled, though, or the last one to run after a reboot wins.

## Settings

| Setting | What it does |
|---|---|
| `SHOW_NAME=""` | Name in the big lettering. Leave it empty to use your server's name. Letters, numbers, spaces and `- . _` only. |
| `HEADER="true"` | Set to `"false"` to keep your own banner. The send-off still works. |
| `SPLASHDOWN`, `SUNSET`, `SLEEP`, `NIGHTCAP` or `KIP` | The theme's logout scene. Set to `"false"` to turn it off. |
| `OK_VERSIONS="..."` | Unraid versions the script is allowed to run on. |
| `CSS_EDITED="false"` | Set to `"true"` if you've changed the CSS in the script. |
| `DISABLE="false"` | Set to `"true"` and run once to put the stock pages back. |

## After an Unraid update

The script stops itself on any version that isn't in `OK_VERSIONS`. You get the normal pages and a notification. To try it on a new version, add the version with a space:

```
OK_VERSIONS="7.4.1 7.4.2"
```

Run it by hand and check that you can log in before you rely on it.

## Undo

Either:

- set `DISABLE="true"` and run it once, or
- turn off the schedule and reboot.

The scripts only change two web pages that Unraid keeps in memory. They don't write to your array or flash drive.

### Clear everything out

Not sure what's changing your pages? [`tools/clear-login-banner.sh`](tools/clear-login-banner.sh) removes all of these themes and theme.park's login page lines from the two pages. It then lists any user scripts, plugins or `go` file lines that could put a theme back, and leaves those for you to turn off.

Add it as a user script and run it by hand. Set `CHECK_ONLY="true"` first if you only want to see what it finds.

## Locked out?

The themes only change the web pages, so you can still turn them off over SSH, or with a keyboard and monitor plugged into the server.

SSH has to be on already, under **Settings > Management Access**, so check that before you need it.

**Quickest way.** Log in as root and run the [clear-out script](#clear-everything-out). This downloads it and runs it:

```
curl -fsSL -o /tmp/clear.sh https://raw.githubusercontent.com/garry1173/unraid-animated-themes/main/tools/clear-login-banner.sh && bash /tmp/clear.sh
```

If you've already saved it in User Scripts, this finds it whatever you called it, and doesn't need the internet:

```
bash "$(grep -l '^#description=Removes login page' /boot/config/plugins/user.scripts/scripts/*/script | head -1)"
```

Then refresh the login page with Ctrl+F5. A theme that's still scheduled will come back at the next array start, so turn its schedule off once you're in.

**Turn it off for good.** This sets `DISABLE` to `"true"` in every saved copy of these themes and runs it:

```
for f in $(grep -lE '^START="<!-- (retro-launch|sun-chariot|wolf-pack|deep-shift|drop-bear) start' /boot/config/plugins/user.scripts/scripts/*/script); do
  sed -i 's/^DISABLE="false"/DISABLE="true"/' "$f" && bash "$f"
done
```

You should see `Stock pages restored.` Then refresh the login page.

**If that doesn't work,** this takes the theme straight out of the pages. It comes back at the next array start if the script is still scheduled:

```
for t in retro-launch sun-chariot wolf-pack deep-shift drop-bear; do
  sed -i "/<!-- $t start -->/,/<!-- $t end -->/d" /usr/local/emhttp/plugins/dynamix/include/.login.php /usr/local/emhttp/plugins/dynamix/include/DefaultPageLayout.php
done
```

**No terminal?** Shut the server down, plug its flash drive into another computer and open `config/plugins/user.scripts/scripts/`. In this theme's folder, open the file called `script`, change `DISABLE` to `"true"` and save. Put the drive back and start the server.

## If something's wrong

- **Nothing changed:** run it in User Scripts and read the output. It says why it stopped.
- **"The styling doesn't match the original":** part of the script got lost when it was copied. Paste the whole file in again. If you changed the CSS yourself, set `CSS_EDITED="true"`.
- **Old page still showing:** refresh with Ctrl+F5.
- **No banner:** check that Show banner is set to Yes.
- **No movement:** your device may be set to reduce motion, which turns the animations off.
- **No logout scene:** it only plays when you press Logout. If Unraid logs you out by itself, you get the normal login page.
- **No send-off:** your browser may not support it yet. Logging back in straight from the logout scene also skips it.
- **Using a theme.park login page:** these replace it. Turn the theme.park one off so they don't compete.

## What's in the scripts

The main script for each theme is plain text, so read it before you run it. Each one has three parts: the settings and checks, the outlines for the lettering, and the CSS.

- **The only encoded parts are the two fonts.** They're binary files, so CSS needs them as base64. You'll find them in the `@font-face` blocks at the top of the styling, marked `font/woff2`.
- **The styling can't hold PHP or JavaScript.** Both need a `<`, and the script refuses to run if the CSS contains one. The one line of PHP it adds is written out in the script.
- **Nothing is fetched from the web.** Every `url()` is built in. Search the script for `http` and you'll only find the font licence link and `www.w3.org`, which is a label every SVG has to carry, not a download.
- **Artwork is SVG inside the CSS.** That's why you'll see `%3C` for `<` and `%23` for `#`, and lines ending in a backslash.
- **The checksum only catches copying mistakes.** It doesn't tell you whether a script is safe. Reading it does.

### Readable or packed?

Each theme comes in two versions that do exactly the same thing:

| | Readable: `deep-shift.sh` | Packed: `deep-shift-packed.sh` |
|---|---|---|
| Use it if | You're not sure. **This is the one to get.** | You've read the other one and want a smaller file to paste |
| The CSS | Plain text | Compressed, so you can't check it by eye |
| Size | 126 to 332 KB | 58 to 138 KB |

You don't have to take my word that they match. The packed copy is made from the readable one by [`tools/pack.sh`](tools/pack.sh), and this checks it:

```
tools/pack.sh --check themes/deep-shift/deep-shift.sh
```

**Changing the look:** edit the CSS in the script and set `CSS_EDITED="true"` at the top, so the copy check lets it through. If your version ever gets in the way, `DISABLE="true"` puts the stock pages back.

## Making your own

[LESSONS.md](LESSONS.md) covers how the login page works, what broke along the way and how to avoid it. You can hand it to an AI assistant as a starting point.

## Credits

Ideas and testing by me, code and artwork by Claude (Anthropic). Deep shift and Drop bear were Claude's own ideas. Scripts are under the [MIT License](LICENSE).

The built-in fonts are all under the [SIL Open Font License 1.1](https://openfontlicense.org):

- **Retro launch:** Jost (© 2020 The Jost Project Authors) and B612 Mono (© 2012 The B612 Project Authors)
- **Sun chariot:** GFS Neohellenic (© 2007 Greek Font Society), cut down to Latin characters and renamed
- **Wolf pack:** Chakra Petch (© 2018 The Chakra Petch Project Authors), cut down to Latin characters
- **Deep shift:** Baloo 2 (© 2019 The Baloo 2 Project Authors), cut down to Latin characters, with lettering drawn from Modak (© 2015 Ek Type)
- **Drop bear:** Baloo 2 again, with lettering drawn from Rye (© 2011 Sorkin Type Co)

Not affiliated with Unraid or NASA.
