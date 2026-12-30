# blood-menubar

[![BloodPkg](https://bloodpkg.org/badge/lucilu1320/blood-menubar.svg)](https://bloodpkg.org/pkg/lucilu1320/blood-menubar/)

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
blood pkg add github:lucilu1320/blood-menubar@v0.5.1 --name menubar --allow-ffi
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
| `bar.pill(.Red)` | A pill around the icon and text, for when something needs attention |
| `if bar.item("Refresh") { .. }` | A row to click |
| `bar.menu("Size") { mut bar => .. }` | A row that opens another menu |
| `bar.link("Website", "https://example.com")` | A row that opens a URL: a web page, `file://` path or settings pane |
| `bar.login("Start at Login")` | A row that turns starting at login on and off |
| `bar.note("Updated just now")` | Small text that can't be clicked |
| `bar.separator()` | A line |
| `bar.quit("Quit")` | A row that ends the app, with ⌘Q |
| `bar.stop()` | Ends the app from your code |

<img src="docs/pill.png" width="312" alt="Free Space with plenty of space left, and in a red pill at 2.3 GB">

`item`, `menu` and `link` also take `ticked: true`, `enabled: false`, `icon: "bolt"` and `key: "r"` (for ⌘R).

## Good to know

- **Updating on a timer:** `menubar.run(every: 60) { .. }` draws again each minute. It takes whole seconds, and without it the menu only changes after a click.
- **Your code runs often.** It draws at the start, after each click and on the timer, so keep actions inside `if bar.item(..)`.
- **Rows and menus with changing text need an `id`**, such as `bar.item("Pause ($left left)", id: "pause")`. A click finds its row by that name. Without one it uses the text, and is missed if the text has changed since the menu was drawn.
- **Your drawing code can fail.** Write `menubar.run { .. }?` and list the failure on `main`, as [Free Space](examples/freespace/main.blood) does.
- **An open menu doesn't change.** It updates once it closes.
- **Only give `bar.link` addresses you trust.** Plain paths are ignored, but a `file://` address can still open a program.
- **Slow work freezes the menu**, because it runs on the main thread.
- **It can't share an app with Blood's `ui` windows yet.** Both need to run the main loop.

## On Windows

<img src="docs/windows.png" width="312" alt="The menu of Free Space on Windows">

The same code runs on Windows, with a few differences:

- **Windows has no room for text beside the icon.** `bar.title` shows when you point at the icon. Without an icon, its first three characters are drawn instead, such as `240`.
- **A pill is a colored square** behind the icon.
- **Windows hides new icons** behind the small arrow. Drag yours out to keep it in view.
- **These icon names work,** with or without `.fill`: `arrow.clockwise` `bell` `bolt` `calendar` `camera` `checkmark` `clock` `cloud` `drop` `envelope` `exclamationmark.triangle` `externaldrive` `flag` `folder` `gear` `globe` `heart` `house` `internaldrive` `link` `lock` `magnifyingglass` `message` `mic` `moon` `music.note` `pause` `person` `photo` `play` `star` `sun.max` `terminal` `timer` `trash` `wifi` `xmark`
- **`icon` and `key` on a row** do nothing yet.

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
- **`key` on a row** does nothing yet.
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

Rows inside a menu are written `Size > Large`, and a row with an `id` goes by its `id`. `bar.show()` gives the whole menu as text:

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

## Try the example app

Free Space shows how much disk space is left. These steps are for a Mac. Elsewhere, build it with `blood build freespace.main`. It turns into an orange pill when less than a tenth is free, and a red one below a twentieth.

```sh
git clone https://github.com/lucilu1320/blood-menubar && cd blood-menubar
ICON=examples/freespace/icon.png sh app.sh freespace.main "Free Space" org.example.freespace
open "Free Space.app"
```

## Updating from 0.3

Change `menubar.Mac` to `menubar.Host`. Nothing else is different.

## License

[MIT](LICENSE).

Blood itself is in early pre-alpha and changes often, so a new release can break this package until it catches up. It's tested against the newest Blood release every day, on Mac, Windows and Linux. If something doesn't work, please [open an issue](https://github.com/lucilu1320/blood-menubar/issues) with your `blood --version`.
