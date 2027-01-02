# blood-menubar

[![BloodPkg](https://bloodpkg.org/badge/lucilu1320/blood-menubar.svg)](https://bloodpkg.org/pkg/lucilu1320/blood-menubar/)
[![Mentioned in Awesome Blood](https://awesome.re/mentioned-badge.svg)](https://github.com/hashgraph-online/awesome-blood)

A package for making menu bar apps in [Blood](https://github.com/anomalyco/blood). You write what your app shows, and it does the rest.

The same code works on **Mac**, **Windows** and **Linux**. Mac is the most tested. Windows and Linux are new, so tell me how they go.

<img src="docs/free-space.png" width="312" alt="The Free Space example: a drive icon and 240 GB in the menu bar, with its menu open below">

*This is [Free Space](examples/freespace/main.blood), an example app made with the package. It shows how much disk space is left.*

## What it's for

Use it for anything you want to see at a glance or reach in one click:

- **Numbers to keep an eye on:** disk space, prices, the weather, how many people are using your site.
- **Things you switch or count:** a timer, a habit, a to-do list.
- **Shortcuts:** links and folders you open every day.
- **Work in the background:** a build, a backup or a server, with a red pill when something goes wrong.

It can also draw an icon of your own, show a notification, open a window or a bubble at the icon, or answer a keyboard shortcut from any app.

The package handles the menu bar. Getting the number or doing the work is up to your app.

## A whole app

```blood
// main.blood
namespace water

pub fn main() {
    provide { menubar.Host } {
        let glasses: u64 = 0
        menubar.run { mut bar =>
            bar.icon("drop.fill")
            bar.title("$glasses")
            if bar.item("Drank a glass", key: "d") { glasses += 1 }
            if bar.item("Start over", enabled: glasses > 0) { glasses = 0 }
            bar.separator()
            bar.quit("Quit")
        }
    }
}
```

This one counts glasses of water. You describe what the menu bar shows, and a clicked row answers `true`. There are no callbacks, message types or cleanup.

It's written only in Blood, with no C or Objective-C files, no `std.Unsafe` and no other packages or libraries to install.

## Get started

You need a Mac with Apple silicon and macOS 15 or later, a 64-bit Windows 10 or 11 PC, or Linux. Read [On Windows](#on-windows) or [On Linux](#on-linux) too.

### With a coding agent

Paste this into Claude Code, Codex, Cursor or another coding agent, and change the last line to what you want:

```text
Set up Blood from https://github.com/anomalyco/blood and read its skill.
Then read the README of https://github.com/lucilu1320/blood-menubar and use that package
to make a menu bar app, with tests, and build it for this computer.
The app should show how many glasses of water I drank today.
```

### By hand

These steps are for a Mac. On Linux only step 1 is different.

**1. Install Blood**, a new programming language that makes small, fast programs. Skip this if `blood --version` says 0.0.28 or later. It needs Apple's command line tools: if you don't have them, run `xcode-select --install` first.

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh
echo 'export PATH="$HOME/.blood/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
```

**2. Make a project and add this package.** `--allow-ffi` lets it call the system.

```sh
blood new water && cd water
blood pkg add github:lucilu1320/blood-menubar@v0.10.1 --name menubar --allow-ffi
```

**3. Replace `main.blood`** with the example above, then run it:

```sh
blood run
```

A drop appears in your menu bar. Change the code and run it again to see the difference. The [Blood guide](https://github.com/anomalyco/blood/tree/dev/docs/guide) explains the language.

## What you can show

| Call | What it does |
|---|---|
| `bar.title("212 GB")` | Text in the menu bar |
| `bar.icon("internaldrive")` | Icon in the menu bar, by its [SF Symbols](https://developer.apple.com/sf-symbols/) name |
| `bar.icon("bolt", color: .Red)` | The same in color: `.Red`, `.Orange`, `.Yellow`, `.Green`, `.Blue` or `.Purple` |
| `bar.picture(pixels)` | [An icon of your own](#an-icon-of-your-own), in its own colors |
| `bar.shape(pixels)` | The same in black or white to suit the menu bar, or in a color |
| `bar.pill(.Red)` | A pill around the icon and text, for when something needs attention |
| `if bar.item("Refresh") { .. }` | A row to click |
| `bar.menu("Size") { mut bar => .. }` | A row that opens another menu |
| `bar.link("Website", "https://example.com")` | A row that opens a URL: a web page, `file://` path or settings pane |
| `bar.login("Start at Login")` | A row that turns starting at login on and off |
| `bar.note("Updated just now")` | Small text that can't be clicked |
| `bar.separator()` | A line |
| `bar.quit("Quit")` | A row that ends the app, with ⌘Q |
| `bar.notify("Disk nearly full", "2.3 GB left")` | A [notification](#notifications), with a picture if you like |
| `if bar.notice_clicked("Disk nearly full") { .. }` | A click on that notification |
| `if bar.clicked() { .. }` | A click on the icon itself, to [open a window](#open-a-window). The menu then opens with a right click |
| `if bar.right_clicked() { .. }` | A right click on the icon, to show [a menu of your own](#a-menu-of-your-own) |
| `if bar.shortcut("cmd+shift+f") { .. }` | A [keyboard shortcut](#shortcuts-from-any-app) that works in every app |
| `bar.stop()` | Ends the app from your code |

<img src="docs/pill.png" width="312" alt="Free Space with plenty of space left, and in a red pill at 2.3 GB">

`item`, `menu` and `link` also take `ticked: true`, `enabled: false`, `icon: "bolt"` and `key: "r"` (for ⌘R).

`key` works while the menu is open. On Windows and Linux you press the letter on its own, and it's underlined in the row.

## An icon of your own

`bar.picture` takes a square of pixels, with four bytes for each: red, green, blue, and how solid it is. You can draw them in code, and change them whenever you like:

```blood
bar.picture(if late { worried } else { happy })
```

To use a PNG file, decode it with Blood's `image` package, added with `blood pkg add image`:

```blood
pub fn main() fails { std.sys.IoError, image.Error } {
    provide { menubar.Host, std.sys.Host } {
        let icon: Vec<u8> = []
        image.decode_into(std.sys.Fs.read("icon.png")?, image.Caps {}, mut icon)?
        menubar.run { mut bar =>
            bar.picture(icon)
            bar.quit("Quit")
        }
    }
}
```

The file is read each time the app starts, so ship it with your app and give its full path.

- **Any size works,** as long as it's square. Icons are small, so 64 by 64 is plenty.
- **A plain black or white icon should be a `bar.shape`.** It uses only how solid each pixel is, and takes the color that suits the menu bar. `bar.shape(pixels, color: .Red)` makes it red.
- **On Linux nothing says whether the panel is light or dark.** A shape is white on GNOME and grey elsewhere.

## Notifications

Put `bar.notify` inside a plain `if`:

```blood
if free < 5 { bar.notify("Disk nearly full", "$free GB left") }
```

It shows once when that becomes true, and not again until it has stopped being true. Drawing often doesn't repeat it.

`bar.notice_clicked` answers `true` when someone clicks it while your app is running. Ask outside that `if`, because they may click after it has stopped being true:

```blood
if bar.notice_clicked("Disk nearly full") { s.panel.open = true }
```

It can also show a picture, such as the face of who wrote. That's a square of pixels, like [an icon of your own](#an-icon-of-your-own):

```blood
bar.notify("Alice", "See you at 3", face)
```

- **On a Mac** the app has to be [an `.app`](#make-it-a-mac-app), and macOS asks for permission the first time. Until you allow it, notifications wait in Notification Center. macOS shows none from an app while its own window is in front.
- **On Windows** only the newest notification can be clicked. If you send several at once, clicks on the earlier ones do nothing.
- **On Xfce** the notification gets an Open button, and only that counts as a click.

## Shortcuts from any app

`bar.shortcut` answers `true` when the keys are pressed, whichever app is in front:

```blood
if bar.shortcut("cmd+shift+d", "Drank a glass") { glasses += 1 }
```

Write the keys as any of `cmd`, `ctrl`, `alt` and `shift`, then a letter, digit, `f1` to `f12`, an arrow (`up`), `space`, `enter`, `tab`, `escape` or `backspace`. At least one of `cmd`, `ctrl` and `alt` is needed, except with `f1` to `f12`. `cmd` is Control on Windows and Linux. The second part says what the shortcut does, for desktops that ask the user first.

- **The keys are yours while you draw them.** Leave the line out of a drawing, and other apps get them back.
- **A shortcut can fail,** so `bar.shortcut_failed("cmd+shift+d")` tells you, and you can show a note in the menu.
- **Pick keys other apps don't need.** While your app runs, `cmd+f` would stop Find working everywhere.
- **A typo ends the app** the first time it's drawn. If your users choose the keys, ask `menubar.is_shortcut(keys)` first.

| System | What to know |
|---|---|
| Mac | It needs no permission. Two apps can have the same shortcut, and then both hear it. |
| Windows | Only one app can have a shortcut. For the next one it fails. |
| Linux | It works on KDE Plasma 6 and GNOME 50, which ask the user to agree, and ask again if you add one later. GNOME 48 and 49 should work too, but haven't been tried. Elsewhere it fails. In a test on KDE, letters worked but function keys such as `f9` never arrived. |

On Linux the desktop also wants to know which app is asking, and looks for a file called `blood.` and your program's name. For `water`, save this as `~/.local/share/applications/blood.water.desktop`:

```ini
[Desktop Entry]
Type=Application
Name=Water
Exec=/home/you/water
```

## Open a window

<img src="docs/focus.png" width="240" alt="The Focus example: a ring around the time left, with Start over and Pause below">

*This is [Focus](examples/focus/main.blood), a 25-minute timer. Click its icon, or press Control-Option-F in any app, and this opens under it.*

Windows come from Blood's own `ui` package. It runs its own loop, so use `menubar.open` in place of `menubar.run`, and update the icon each time round:

```blood
let tray = menubar.open() // before any window
defer tray.close()
while app.next(mut s, shell, view, on) {
    if !tray.update({ mut bar => draw(mut bar, mut s) }) { break }
    tray.place(mut s.panel, 240.0, 296.0)
}
```

Keep a `menubar.Panel` with your app's state. It remembers whether the window is open and where it goes:

- `if bar.clicked() { s.panel.toggle() }` opens and closes it.
- `s.panel.focus(info.focused)`, called when the window gets or loses the keyboard, closes it when you click somewhere else.
- `s.panel.at` is where to put the window.

[Focus](examples/focus/main.blood) is a whole app to copy from. Three things differ on Linux:

- **Clicks arrive through a file descriptor,** so pass `tray.fd()` to `shell.fd`, as Focus does.
- **On GNOME a click on the icon always opens the menu,** so add a row that opens the window too.
- **On Wayland the desktop decides where the window goes.**

### A bubble that points at the icon

<img src="docs/blink.png" width="320" alt="The Blink example on Windows: a dark bubble above the taskbar that says Look out of the window, pointing at a closed eye">

*This is [Blink](examples/blink/main.blood). Its eye closes slowly, and every 20 minutes the bubble asks you to look out of the window for 20 seconds.*

Use `ui`'s `.OverlayHud` window for this. It's see-through, stays on top and never takes the keyboard, so nobody's typing is interrupted. Open it with `s.bubble.open = true`, and place it as above.

`tray.icon_at()` tells you where to point:

- `icon` is the icon's rectangle, and `room` is the part of the screen that the menu bar, Dock or taskbar leaves free.
- `scale` is how many pixels there are to a point on that screen.
- It's `None` on Linux, where desktops don't say, so Blink sends a notification there.

### A menu of your own

Ask for right clicks, and the standard menu stays closed for them:

```blood
if bar.right_clicked() { s.menu.toggle() }
```

`s.menu` is another `menubar.Panel`, for a window you draw yourself.

- **Put Quit in your own menu too.** If you ask for left and right clicks, the standard menu never opens on a Mac, on Windows or on KDE.
- **If you only ask for right clicks,** a left click opens the standard menu on a Mac and on Windows. On KDE it does nothing.
- **GNOME and Xfce don't report right clicks.** They open the standard menu, so keep your rows in it.

`ui` is new and changes often. On Linux it also needs [a few libraries](https://github.com/anomalyco/blood/tree/dev/pkg/ui#readme).

## Good to know

- **Updating on a timer:** `menubar.run(every: 60) { .. }` draws again each minute. It takes whole seconds, and without it the menu only changes after a click.
- **Your code runs often.** It draws at the start, after each click and on the timer, so keep actions inside `if bar.item(..)`.
- **Rows and menus with changing text need an `id`**, such as `bar.item("Pause ($left left)", id: "pause")`. A click finds its row by that name. Without one it uses the text, and is missed if the text has changed since the menu was drawn.
- **Your drawing code can fail.** Write `menubar.run { .. }?` and list the failure on `main`, as [Free Space](examples/freespace/main.blood) does.
- **An open menu doesn't change** on a Mac or on Windows. It updates once it closes.
- **Only give `bar.link` addresses you trust.** Plain paths are ignored, but a `file://` address can still open a program.
- **Slow work freezes the menu**, because it runs on the main thread.

## On Windows

<img src="docs/windows.png" width="312" alt="The menu of Free Space on Windows">

The same code runs on Windows, with a few differences:

- **Windows has no room for text beside the icon.** `bar.title` shows when you point at the icon. Without an icon, its first three characters are drawn instead, such as `240`.
- **A pill is a colored square** behind the icon.
- **Windows hides new icons** behind the small arrow. Drag yours out to keep it in view.
- **These icon names work,** with or without `.fill`: `arrow.clockwise` `bell` `bolt` `calendar` `camera` `checkmark` `clock` `cloud` `drop` `envelope` `exclamationmark.triangle` `externaldrive` `flag` `folder` `gear` `globe` `heart` `house` `internaldrive` `link` `lock` `magnifyingglass` `message` `mic` `moon` `music.note` `pause` `person` `photo` `play` `star` `sun.max` `terminal` `timer` `trash` `wifi` `xmark`
- **A ticked row** shows its tick in place of its icon.

To see it without installing anything, download **Free-Space-Windows.exe** from the [latest release](https://github.com/lucilu1320/blood-menubar/releases/latest). Windows may warn about it, because it isn't signed.

To install Blood, follow its [Windows guide](https://github.com/anomalyco/blood/blob/dev/docs/windows-bootstrap.md#install-it). It needs LLVM and Visual Studio Build Tools. Then make a project as on a Mac, and build it:

```powershell
blood build water.main -o water.exe
```

To leave out the black console window, and give the program an icon, copy the `windows` lines from [Free Space's `package.blood`](examples/freespace/package.blood).

It's tested on Windows Server 2025, which has the same desktop as Windows 11. If you try it on Windows 10 or 11, please [say how it went](https://github.com/lucilu1320/blood-menubar/issues).

## On Linux

<img src="docs/linux.png" width="260" alt="Free Space on Ubuntu, with 90 GB beside the icon and its menu open">

It works on desktops that show app icons, such as Ubuntu, KDE and Xfce. Plain GNOME needs the [AppIndicator extension](https://extensions.gnome.org/extension/615/appindicator-support/), which Ubuntu has built in.

- **Text beside the icon** shows on Ubuntu and GNOME. Elsewhere it shows when you point at the icon.
- **A colored icon or pill** becomes a square in that color.
- **Icons come from your desktop's theme.** The names listed for Windows work, using the closest picture the theme has. On GNOME `drop` shows rain and there is no `heart`. Any name from the theme works too, such as `folder-music-symbolic`.
- **`key` on a row** only works if the letter is in the row's text, and the text has no `_`. GNOME ignores it.
- **`bar.link`** opens web pages, but not `file://` paths. It asks the desktop's portal (`xdg-desktop-portal`), which most desktops include.

To install Blood, you need Clang 16 or later:

```sh
sudo apt install clang
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh
echo 'export PATH="$HOME/.blood/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
```

It's tested on Ubuntu 26.04, KDE Plasma 6 and Xfce, with real clicks.

## Test your menu

`look` and `press` run your drawing code without a menu bar. Put this in `main.blood` and run `blood test`:

```blood
test "a glass is counted" {
    let glasses: u64 = 0
    let bar = menubar.press("Drank a glass") { mut bar =>
        bar.title("$glasses")
        if bar.item("Drank a glass") { glasses += 1 }
    }
    assert bar.title == "1"
}
```

`press_icon` does the same for a click on the icon, `press_icon_right` for a right click, `press_notice("Disk nearly full")` for one on a notification and `press_shortcut("cmd+shift+d")` for a shortcut, and `bar.notices` lists the notifications. Rows inside a menu are written `Size > Large`, and a row with an `id` goes by its `id`. `bar.show()` gives the whole menu as text:

```text
(internaldrive) 212 GB
# 212 GB free of 926 GB
Open Storage Settings
---
Start at Login
Quit Free Space  ⌘Q
```

## Make it a Mac app

Copy [`app.sh`](app.sh) into your project. It builds a signed `.app` with no Dock icon, which `bar.login` needs.

```sh
sh app.sh water.main "Water" com.example.water
```

For an app icon, put `ICON=icon.png` in front, with a square picture of 1024 by 1024 pixels.

Move the app to your Applications folder before you turn on starting at login. It's signed for your own Mac. To share the app, set `SIGN_AS` to your Developer ID and have Apple notarize it.

## Try the example apps

**Free Space** shows how much disk space is left. These steps are for a Mac. Elsewhere, build it with `blood build freespace.main`. It turns into an orange pill when less than a tenth is free, and a red one below a twentieth.

```sh
git clone https://github.com/lucilu1320/blood-menubar && cd blood-menubar
ICON=examples/freespace/icon.png sh app.sh freespace.main "Free Space" org.example.freespace
open "Free Space.app"
```

**Focus** and **Blink** are projects of their own, because they need Blood's `ui` package:

```sh
cd examples/focus # or examples/blink
blood pkg lock && blood run
```

## Updating

Versions 0.6 to 0.8 change nothing in apps that already work. From 0.3, change `menubar.Mac` to `menubar.Host`.

## License

[MIT](LICENSE).

Blood itself is in early pre-alpha and changes often, so a new release can break this package until it catches up. It's tested against the newest Blood release every day, on Mac, Windows and Linux. If something doesn't work, please [open an issue](https://github.com/lucilu1320/blood-menubar/issues) with your `blood --version`.
