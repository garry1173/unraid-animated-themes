# Retro space launch theme for Unraid

![Retro space launch login page: a rocket flies in, then blasts off past the Moon](banner.gif)

A retro space-themed login page with your server's name in big lettering. The rocket flies in when the page loads and blasts off when you log in. When you log out, the capsule splashes down at sunset. It also adds a matching animated dashboard header.

![The matching Unraid dashboard header: a rocket trailing retro stripes towards the Moon](header.gif)

![The logout page: a capsule drifts down under three striped parachutes and splashes into the ocean](splashdown.gif)

It's all CSS and SVG, with no JavaScript, and it loads nothing from the internet. One small line of PHP checks whether you've just logged out.

**Checked on Unraid 7.4.1 only.** Unofficial, made with AI help, no warranty. It runs as root like any user script, so read it before you run it.

## What you need

- The **User Scripts** plugin, from the Apps tab
- An up-to-date browser. Older ones still show the page, but may skip the liftoff.

## Install

1. Go to **Settings > User Scripts > Add New Script** and give it a name.
2. Edit the script, delete what's there, and paste in all of `retro-launch.sh`. Some lines are very long, so copy from the downloaded file rather than from a chat or web page.
3. Check the settings at the top (see below) and save.
4. For the header, go to **Settings > Display Settings** and set **Show banner** to **Yes**.
5. Press **Run Script**, then log out to see it.
6. If you're happy with it, set the schedule to **At First Array Start Only**. Unraid resets its web pages on every reboot, so the script has to run again each time.

## Settings

| Setting | What it does |
|---|---|
| `SHOW_NAME=""` | Name in the big lettering. Leave it empty to use your server's name. Letters, numbers, spaces and `- . _` only. |
| `HEADER="true"` | Set to `"false"` to keep your own banner. The liftoff still works. |
| `SPLASHDOWN="true"` | The splashdown scene after you press Logout. Set to `"false"` to turn it off. |
| `OK_VERSIONS="7.4.1"` | Unraid versions the script is allowed to run on. |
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

The script only changes two web pages that Unraid keeps in memory. It doesn't write to your array or flash drive.

## Locked out?

The theme only changes the web pages, so you can still turn it off over SSH, or with a keyboard and monitor plugged into the server.

**Turn it off for good.** This sets `DISABLE` to `"true"` in your saved script and runs it:

```
f=$(grep -l 'retro-launch start' /boot/config/plugins/user.scripts/scripts/*/script)
sed -i 's/^DISABLE="false"/DISABLE="true"/' "$f" && bash "$f"
```

You should see `Stock pages restored.` Then refresh the login page.

**If that doesn't work,** this takes the theme straight out of the pages. It comes back at the next array start if the script is still scheduled:

```
sed -i '/<!-- retro-launch start -->/,/<!-- retro-launch end -->/d' /usr/local/emhttp/plugins/dynamix/include/.login.php /usr/local/emhttp/plugins/dynamix/include/DefaultPageLayout.php
```

**No terminal?** Shut the server down, plug its flash drive into another computer and open `config/plugins/user.scripts/scripts/`. In this theme's folder, open the file called `script`, change `DISABLE` to `"true"` and save. Put the drive back and start the server.

## If something's wrong

- **Nothing changed:** run it in User Scripts and read the output. It says why it stopped.
- **Old page still showing:** refresh with Ctrl+F5.
- **No header:** check that Show banner is set to Yes.
- **No movement:** your device may be set to reduce motion, which turns the animations off.
- **No splashdown:** it only plays when you press Logout. If Unraid logs you out by itself, you get the normal login page.
- **No liftoff:** logging back in straight from the splashdown page goes directly to the dashboard. Open the login page normally to see the launch.
- **Using a theme.park login page:** this script replaces it. Turn the theme.park one off so they don't compete.

## Making your own

[LESSONS.md](LESSONS.md) covers how the login page works, what broke along the way and how to avoid it. You can hand it to an AI assistant as a starting point.

## Credits

Built-in fonts are Jost (© 2020 The Jost Project Authors) and B612 Mono (© 2012 The B612 Project Authors), both under the [SIL Open Font License 1.1](https://openfontlicense.org).

Idea and testing by me. Code and artwork by Claude (Anthropic).

Not affiliated with Unraid or NASA.
