<img src="resources/icon.png" width="128" alt="Abovo icon">

# Abovo

<img src="linux/data/screenshots/light.png" width="435" alt="Abovo in the light appearance"> <img src="linux/data/screenshots/dark.png" width="435" alt="Abovo in the dark appearance">

Abovo is a small scratchpad for quick notes and to-dos. It saves as you type and keeps your
note in a plain-text file. Use indentation to organise longer notes, fold sections and turn lines
into checkboxes.

Abovo is a native rewrite of FromScratch. It uses AppKit on macOS and GTK with libadwaita and GtkSourceView on Linux. The editor
follows the system appearance and offers English and German interfaces.

## Install

Choose the package for your platform. [GitHub releases](https://github.com/cod3cow/abovo/releases)

| Platform | Package |
| --- | --- |
| macOS 13 or newer, Apple Silicon | `Abovo-<version>-arm64.dmg` or `Abovo-<version>-arm64-mac.zip` |
| Linux x86_64, Wayland or X11 | `Abovo-<version>-x86_64.flatpak` |

On macOS, open the notarized DMG and drag Abovo into Applications. You can also extract the
ZIP and move the app into Applications. Abovo checks for published updates on macOS.

On Linux, install the bundle with Flatpak. Flathub supplies the GNOME runtime.

```sh
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user ./Abovo-2.1.1-x86_64.flatpak
flatpak run eco.schmidt.Abovo
```

### Coming from FromScratch

Abovo keeps its note and settings in `~/.abovo`. On its first start it copies `content.txt`,
appearance, font size, folds and window settings from `~/.fromscratch` when that directory holds
a note. Quit FromScratch first. Abovo never changes `~/.fromscratch`, so both apps can stay
installed, and each keeps its own note from then on.

## Shortcuts

Press <kbd>F1</kbd> to open the shortcut overview. On macOS you can also use **Help → Keyboard
Shortcuts**, and on Linux you can use <kbd>Ctrl</kbd>+<kbd>?</kbd>.

| Action | macOS | Linux |
| --- | --- | --- |
| Find | Cmd+F | Ctrl+F |
| Find and replace | Option+Cmd+F | Ctrl+Shift+F |
| Go to Line | Ctrl+G | Ctrl+G |
| Toggle a fold | Cmd+K | Ctrl+K |
| Toggle checkboxes | Cmd+L or Cmd+/ | Ctrl+L or Ctrl+/ |
| Move lines | Cmd+↑ or Cmd+↓ | Ctrl+↑ or Ctrl+↓ |
| Show autosave confirmation | Cmd+S | Ctrl+S |
| Toggle fullscreen | F11 or Ctrl+Cmd+F | F11 |

Go to Line accepts a line number, a `line:column` pair, a relative offset such as `+5`, or a
percentage. The Linux find bar also accepts regular expressions such as `/todo/i`.

## Portable mode

Use `--portable [DIRECTORY]` for a separate note and settings. Without a directory argument the app
uses `./userdata`. A portable profile can run alongside the installed app.

```sh
/Applications/Abovo.app/Contents/MacOS/Abovo --portable "$HOME/abovo-portable"
flatpak run eco.schmidt.Abovo --portable "$HOME/.abovo/portable"
```

Use `--help` for CLI options and `--version` for the version number.

## Development

The macOS app uses Xcode. The Linux app uses Meson and Vala with GTK 4.14+, libadwaita 1.6+ and
GtkSourceView 5.

```sh
xcodebuild -project macos/Abovo.xcodeproj -scheme Abovo -derivedDataPath macos/build test

meson setup linux/build linux
meson compile -C linux/build
meson test -C linux/build --print-errorlogs
```

Build instructions, data compatibility and the release process are in the developer notes.
[Developer notes](AGENTS.md)

The shared specification describes the behaviour of both apps. [Specification](shared/SPEC.md)

## Credits and license

Abovo continues FromScratch, which Kilian Valkhof created. Alexander Schmidt wrote the native
rewrite and maintains Abovo. The name is Latin: *ab ovo* means from the very beginning.
[FromScratch](https://github.com/Kilian/fromscratch) · [Kilian Valkhof](https://kilianvalkhof.com)

The app is licensed under MIT and bundles Fira Code under the SIL Open Font License.
[MIT license](LICENSE) · [Fira Code](https://github.com/tonsky/FiraCode) · [Font license](shared/fonts/OFL.txt)

From the FromScratch README

> Thanks to @bittersweet for helping me set up IPC to work around a particularly nasty bug,
> @chentsulin for the electron-react-boilerplate, and @ctrauma for the portable bits.
