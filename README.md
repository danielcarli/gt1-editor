# GT-1 Editor

[Português](README.pt-BR.md) · **English** · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md)

### The editor your BOSS GT-1 deserved: clear, fast, and on any computer.

Build tones by dragging blocks, see every effect drawn like the real pedal, and send the tones of **224 famous songs** to the pedal, ready to play. Runs on **Windows, macOS and Linux**. Free and open source.

![Editor: signal chain and amp](docs/screenshots/en/01-editor.png)

> An independent, **unofficial** project, not affiliated with BOSS or Roland. Version 0.3, in testing: back up your patches before writing to the pedal (the editor does too).

## Why this project exists

GT-1 Editor started as a personal need. I am a designer, a guitarist and a computer scientist, and the GT-1 is a great pedal: small, with real sound and plenty of features. The software that comes with it falls behind. In my experience it only ran on Windows, it was slow, and the interface was confusing, so editing a tone became a chore.

So I put my three trades together: **design** for a clear interface, **guitar** to know what matters when you play, and **computer science** to make it all work well on any system.

Something else was missing too: knowing **how to build the tone of a song**. That is why the editor comes with a song library that shows, block by block, how to set up the signal chain to get close to the original sound.

## Highlights

- 🖥️ **Runs on any computer.** Windows, macOS and Linux, with a ready installer and packages.
- 🎛️ **Clear, fast interface.** The signal chain is always in view: drag to reorder, click to switch a block on or off. Every amp and pedal is drawn like the real gear, with knobs you turn with the mouse.
- 🎸 **224 tones from famous songs.** The world top 100, the Brazil top 40, the top 10 from France, Germany, Spain and Italy, and 44 classics. Each one comes with the original gear, the chain built on the GT-1 and playing tips.
- 🎤 **Set list for your show.** Pick up to 99 songs, put them in show order and write them all to the pedal at once.
- 🛟 **Safe.** Every slot is backed up before it is written and read back afterwards. Any slot can be restored.
- 📖 **Illustrated help.** Every one of the 108 amps and effects explained, with the real gear it is modelled on.
- 🌍 **6 languages.** Portuguese, English, French, German, Spanish and Italian.
- 🔄 **One-click updates.** Click the version in the bottom-right corner to find and install the new one.
- 💚 **Free and open source.** GPL-3.0.

## The goal

**To give guitarists a modern, good-looking and easy editor for BOSS pedals, on any system.**

The GT-1 is the first. The idea is to support other BOSS models as well, but each pedal has to be tested on the real hardware first, because the editor writes to its memory. **If you own another BOSS pedal and want to help** (by lending it, testing, or sending MIDI captures), open an [issue](https://github.com/danielcarli/gt1-editor/issues).

## Install

Download the [latest release](https://github.com/danielcarli/gt1-editor/releases/latest) or use the commands below. The links work once the first release is published. Until then, the packages of every commit are in the [CI](https://github.com/danielcarli/gt1-editor/actions) artifacts.

| System | How to install |
|---|---|
| **Windows** 10/11 | Download and run the [installer](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64-setup.exe). Without installing: [.zip](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64.zip). |
| **Ubuntu, Debian, Mint, Pop!_OS** | `wget https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-amd64.deb && sudo apt install ./gt1-editor-linux-amd64.deb` |
| **Fedora** | `sudo dnf install https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **openSUSE** | `sudo zypper install --allow-unsigned-rpm https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **Arch, Manjaro, Omarchy** | `yay -S gt1-editor` (AUR, once published; until then: `git clone` this repository and run `bin/install`) |
| **macOS** | Download the [.dmg](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-macos.dmg) and drag it to Applications. |

Once installed, **GT-1 Editor** shows up in your applications menu. Plug the GT-1 in over USB and open the editor: it finds the pedal by itself.

- **Windows:** the installer is not signed, so SmartScreen may warn you. Click "More info", then "Run anyway". If Windows does not recognise the GT-1, install BOSS's GT-1 USB driver (BOSS website, support section).
- **macOS:** the app is not signed. The first time, right-click the app, choose "Open" and confirm.
- **Linux:** the `.deb` and `.rpm` packages bring their own Qt in `/opt/gt1-editor` and do not depend on the distribution's Qt. CI tests the install on Ubuntu 22.04 and 24.04, Debian 12, Fedora 41 and openSUSE Tumbleweed (64-bit).
- **Updating:** click the version in the bottom-right corner of the app. On Windows and with the `.deb`/`.rpm` packages it downloads and installs by itself. On macOS it opens the `.dmg`. On the AUR, update with `yay`.

## How to use it

### 1. Edit a tone

Click a block in the chain to see its controls. Drag it to reorder, and use the round button to switch it on or off.
The right-hand panel shows the value of the knob you are turning in large type, along with every parameter of the block.

![Editor with the delay selected](docs/screenshots/en/02-editor-delay.png)

### 2. Pick the tone of a song

In the **Presets** tab, filter by country and genre, or search by song, artist or guitarist.
Each preset shows the original gear, the chain built on the GT-1, a playing tip and its sources. "Load into the editor" loads the tone so you can tweak it.

![Suggested presets](docs/screenshots/en/03-presets.png)

The filters sit on two rows: **country** (International, Brazil, France, Germany, Spain, Italy) and **genre** (Rock, Metal, Alternative & punk…). Each genre family opens into its own genres, and every filter shows how many presets it has.
When the pedal lacks what the original used (acoustic guitar, keys, two guitars, Leslie, talk box, alternate tuning), the preset simplifies and the tip explains what changed.

![Filter: International and Rock](docs/screenshots/en/04-presets-filter.png)

### 3. Build a set list and write it to the pedal

In the **Set list** tab, tick songs on the right (or use "Add to set list" on a preset). Drag by the ⋮⋮ handle or use ↑ ↓ to change the order.
Each song goes to one slot, starting from the one you pick in "Start at". With the GT-1 connected, the list shows the patch each slot holds today.

![Set list](docs/screenshots/en/05-setlist.png)

"Write to the GT-1" shows, slot by slot, what goes out and what comes in, and asks you to confirm.
Every slot is backed up (`.tsl` and `.bin`) before it is written and read back afterwards. You can stop halfway, and any slot comes back with "Restore a backup…".

![Confirmation before writing the set list](docs/screenshots/en/06-setlist-write.png)

### 4. Keep your own presets

"Save to My presets…" (Ctrl+B) keeps the patch you are editing, with every block and value, under a name and notes of your own. The **My presets** tab lists them, ready to load into the editor or to go into the set list.
"Import…" and "Export…" read and write BOSS TONE STUDIO files (`.tsl`), one patch or a whole live set per file.

![My presets](docs/screenshots/en/08-my-presets.png)

### 5. Understand every amp and effect

The **Help** tab (F1) explains every GT-1 amp and effect and shows the real gear each one is modelled on, drawn the same way as in the editor. The **?** button on each block shows the same explanation without leaving the screen.

![Help](docs/screenshots/en/07-help.png)

## Shortcuts

| Key | Action |
|---|---|
| `1` … `0` | Select a block |
| `[` `]` | Previous / next block |
| `{` `}` | Move the selected block in the chain |
| `T` | Switch the selected block on/off |
| `↑` `↓` | Change the focused knob (Shift: ×10) |
| `R` | Read the patch name again |
| `M` | Show/hide the MIDI monitor |
| `Ctrl+N` `Ctrl+O` `Ctrl+S` | New, open, save preset |
| `Ctrl+B` | Save to My presets |
| `Ctrl+Tab` `Ctrl+Shift+Tab` | Next / previous tab (also `Ctrl+PgDn` `Ctrl+PgUp`) |
| `Ctrl+1` … `Ctrl+9` | Go to a tab (9: the last one) |
| `Tab` `Enter` | Next control / press it; arrows move in lists |
| `Alt+↑` `Alt+↓` `Delete` | Set list: move or remove the song in focus |
| `F1` | Help tab (amps and effects) |
| `?` | Shortcut list |
| `Q` | Quit |

Every function works from the keyboard, and the controls carry names, states and values for screen readers.

## For developers

Built with Qt 6 Quick (QML) + C++20, MIDI through RtMidi. To build it you need Qt 6 (base, declarative), a C++20 compiler and, on Linux, `alsa-lib`.

```bash
bin/build            # qmake6 + make → build/gt1-editor
build/gt1-editor
bin/test             # tests, offscreen
bin/install          # Arch/Omarchy: package with makepkg from this tree
bin/screenshots      # renders this README's images in the 6 languages (Windows: bin\screenshots.ps1)
bin/measure          # measures CPU and memory, to compare before and after a change (Windows: bin\measure.ps1)
```

`build/gt1-editor --screenshot out.png [--size 1342x714] [--select delay] [--on delay] [--tab editor|presets|setlist|help] [--setlist id1,id2…] [--dialog …] [--language en] [--offline]` renders without opening a window.

Packages are built in CI (`.github/workflows/build.yml`): `packaging/linux` (`.deb`/`.rpm` with nfpm), `packaging/windows` (Inno Setup) and `packaging/aur`. A `v*` tag publishes them all as a GitHub release. The project's internal docs (`docs/`) are in Portuguese.

## License

GPL-3.0-or-later. See `LICENSE` and, for third-party components, `NOTICE.md`. BOSS and GT-1 are trademarks of Roland Corporation, named only to identify the compatible hardware.
