# GT-1 Editor

[Português](README.pt-BR.md) · [English](README.md) · [Français](README.fr.md) · **Deutsch** · [Español](README.es.md) · [Italiano](README.it.md)

### Der Editor, den deine BOSS GT-1 verdient hat: übersichtlich, schnell und auf jedem Computer.

Baue Sounds, indem du Blöcke verschiebst, sieh jeden Effekt so gezeichnet wie das echte Pedal und übertrage die Sounds von **224 berühmten Songs** spielfertig ins Gerät. Läuft unter **Windows, macOS und Linux**. Frei und kostenlos.

![Editor: Signalkette und Amp](docs/screenshots/de/01-editor.png)

> Ein unabhängiges, **inoffizielles** Projekt ohne Verbindung zu BOSS oder Roland. Version 0.3, in der Testphase: Sichere deine Patches, bevor du ins Gerät schreibst (der Editor tut das auch).

## Warum es dieses Projekt gibt

Der GT-1 Editor ist aus einem persönlichen Bedarf entstanden. Ich bin Designer, Gitarrist und Informatiker, und die GT-1 ist ein großartiges Multieffektgerät: klein, mit echtem Sound und vielen Funktionen. Die mitgelieferte Software hält da nicht mit. Nach meiner Erfahrung lief sie nur unter Windows, war langsam und unübersichtlich, und das Bearbeiten eines Sounds wurde zur Qual.

Also habe ich meine drei Berufe zusammengebracht: **Design** für eine klare Oberfläche, **Gitarre**, um zu wissen, worauf es beim Spielen ankommt, und **Informatik**, damit alles auf jedem System gut läuft.

Noch etwas hat gefehlt: zu wissen, **wie man den Sound eines Songs nachbaut**. Deshalb bringt der Editor eine Songbibliothek mit, die Block für Block zeigt, wie man die Signalkette einstellt, um dem Original nahezukommen.

## Highlights

- 🖥️ **Läuft auf jedem Computer.** Windows, macOS und Linux, mit fertigem Installer und Paketen.
- 🎛️ **Klare, schnelle Oberfläche.** Die Signalkette ist immer im Blick: ziehen zum Umsortieren, klicken zum Ein- und Ausschalten. Jeder Amp und jedes Pedal ist wie das echte Gerät gezeichnet, mit Reglern, die du mit der Maus drehst.
- 🎸 **224 Sounds berühmter Songs.** Die Welt-Top-100, die Top 40 aus Brasilien, die Top 10 aus Frankreich, Deutschland, Spanien und Italien sowie 44 Klassiker. Jeder mit dem Original-Equipment, der Kette auf der GT-1 und Spieltipps.
- 🎤 **Setlist für deinen Auftritt.** Wähle bis zu 99 Songs, bring sie in die Reihenfolge des Konzerts und schreibe alle auf einmal ins Gerät.
- 🛟 **Sicher.** Jeder Speicherplatz wird vor dem Schreiben gesichert und danach geprüft. Jeder Platz lässt sich wiederherstellen.
- 📖 **Illustrierte Hilfe.** Alle 108 Amps und Effekte erklärt, mit dem echten Gerät, das jeweils als Vorbild dient.
- 🌍 **6 Sprachen.** Portugiesisch, Englisch, Französisch, Deutsch, Spanisch und Italienisch.
- 🔄 **Updates mit einem Klick.** Klicke unten rechts auf die Version, um die neue zu finden und zu installieren.
- 💚 **Frei und kostenlos.** Open Source (GPL-3.0).

## Das Ziel

**Gitarristen einen modernen, schönen und einfachen Editor für BOSS-Geräte geben, auf jedem System.**

Die GT-1 ist der Anfang. Die Idee ist, weitere BOSS-Modelle zu unterstützen, aber jedes Gerät muss vorher an echter Hardware getestet werden, weil der Editor in seinen Speicher schreibt. **Wenn du ein anderes BOSS-Gerät hast und helfen möchtest** (durch Ausleihen, Testen oder MIDI-Mitschnitte), eröffne ein [Issue](https://github.com/danielcarli/gt1-editor/issues).

## Installieren

Lade die [neueste Version](https://github.com/danielcarli/gt1-editor/releases/latest) herunter oder nutze die Befehle unten. Die Links funktionieren, sobald die erste Version veröffentlicht ist. Bis dahin liegen die Pakete jedes Commits in den Artefakten der [CI](https://github.com/danielcarli/gt1-editor/actions).

| System | Installation |
|---|---|
| **Windows** 10/11 | [Installer](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64-setup.exe) herunterladen und starten. Ohne Installation: [.zip](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64.zip). |
| **Ubuntu, Debian, Mint, Pop!_OS** | `wget https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-amd64.deb && sudo apt install ./gt1-editor-linux-amd64.deb` |
| **Fedora** | `sudo dnf install https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **openSUSE** | `sudo zypper install --allow-unsigned-rpm https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **Arch, Manjaro, Omarchy** | `yay -S gt1-editor` (AUR, sobald veröffentlicht; bis dahin: dieses Repository mit `git clone` holen und `bin/install` ausführen) |
| **macOS** | [.dmg](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-macos.dmg) herunterladen und in „Programme“ ziehen. |

Nach der Installation erscheint **GT-1 Editor** im Anwendungsmenü. Schließe die GT-1 per USB an und öffne den Editor: Er findet das Gerät von selbst.

- **Windows:** Der Installer ist nicht signiert, daher kann SmartScreen warnen. Klicke auf „Weitere Informationen“ und dann auf „Trotzdem ausführen“. Erkennt Windows die GT-1 nicht, installiere den USB-Treiber von BOSS für die GT-1 (BOSS-Website, Support-Bereich).
- **macOS:** Die App ist nicht signiert. Klicke beim ersten Mal mit der rechten Maustaste auf die App, wähle „Öffnen“ und bestätige.
- **Linux:** Die Pakete `.deb` und `.rpm` bringen ihr eigenes Qt in `/opt/gt1-editor` mit und hängen nicht vom Qt der Distribution ab. Die CI testet die Installation unter Ubuntu 22.04 und 24.04, Debian 12, Fedora 41 und openSUSE Tumbleweed (64 Bit).
- **Aktualisieren:** Klicke unten rechts in der App auf die Version. Unter Windows und mit den Paketen `.deb`/`.rpm` wird alles automatisch heruntergeladen und installiert. Unter macOS öffnet sich das `.dmg`. Im AUR aktualisierst du mit `yay`.

## So funktioniert's

### 1. Einen Sound bearbeiten

Klicke auf einen Block der Kette, um seine Regler zu sehen. Ziehe ihn, um die Reihenfolge zu ändern, und schalte ihn mit dem runden Knopf ein oder aus.
Das rechte Feld zeigt den Wert des Reglers, den du gerade drehst, in großer Schrift, zusammen mit allen Parametern des Blocks.

![Editor mit ausgewähltem Delay](docs/screenshots/de/02-editor-delay.png)

### 2. Den Sound eines Songs wählen

Im Tab **Presets** filterst du nach Land und Genre oder suchst nach Song, Band oder Gitarrist.
Jedes Preset zeigt das Original-Equipment, die Kette auf der GT-1, einen Spieltipp und die Quellen. „In den Editor laden“ lädt den Sound, damit du ihn anpassen kannst.

![Preset-Vorschläge](docs/screenshots/de/03-presets.png)

Die Filter stehen in zwei Zeilen: **Land** (International, Brasilien, Frankreich, Deutschland, Spanien, Italien) und **Genre** (Rock, Metal, Alternative & Punk…). Jede Genre-Familie öffnet ihre eigenen Genres, und jeder Filter zeigt, wie viele Presets er enthält.
Fehlt dem Gerät etwas, das im Original verwendet wurde (Akustikgitarre, Keyboard, zwei Gitarren, Leslie, Talkbox, andere Stimmung), wird das Preset vereinfacht und der Tipp erklärt, was sich geändert hat.

![Filter: Deutschland und Rock](docs/screenshots/de/04-presets-filter.png)

### 3. Setlist zusammenstellen und ins Gerät schreiben

Im Tab **Setlist** hakst du rechts die Songs an (oder nutzt „Zur Setlist“ bei einem Preset). Zum Umsortieren ziehst du am Griff ⋮⋮ oder nutzt ↑ ↓.
Jeder Song kommt auf einen Speicherplatz, beginnend bei dem, den du unter „Start bei“ wählst. Mit angeschlossener GT-1 zeigt die Liste, welcher Patch heute auf jedem Platz liegt.

![Setlist](docs/screenshots/de/05-setlist.png)

„In die GT-1 schreiben“ zeigt Platz für Platz, was rausgeht und was reinkommt, und bittet um Bestätigung.
Jeder Platz wird vor dem Schreiben gesichert (`.tsl` und `.bin`) und danach zur Kontrolle neu gelesen. Du kannst mittendrin aufhören, und jeder Platz lässt sich mit „Sicherung wiederherstellen…“ zurückholen.

![Bestätigung vor dem Schreiben der Setlist](docs/screenshots/de/06-setlist-write.png)

### 4. Eigene Presets aufbewahren

„In Meine Presets…“ (Strg+B) bewahrt den Patch, den du gerade bearbeitest, mit jedem Block und Wert auf, unter eigenem Namen und mit Notizen. Der Tab **Meine Presets** listet sie auf, bereit zum Laden in den Editor oder für die Setlist.
„Importieren…“ und „Exportieren…“ lesen und schreiben BOSS TONE STUDIO-Dateien (`.tsl`), mit einem Patch oder einem ganzen Live-Set pro Datei.

![Meine Presets](docs/screenshots/de/08-my-presets.png)

### 5. Jeden Amp und Effekt verstehen

Der Tab **Hilfe** (F1) erklärt jeden Amp und Effekt der GT-1 und zeigt das echte Gerät, das jeweils als Vorbild dient, mit derselben Zeichnung wie im Editor. Der **?**-Knopf an jedem Block zeigt dieselbe Erklärung, ohne den Bildschirm zu verlassen.

![Hilfe](docs/screenshots/de/07-help.png)

## Tastenkürzel

| Taste | Aktion |
|---|---|
| `1` … `0` | Block auswählen |
| `[` `]` | Vorheriger / nächster Block |
| `{` `}` | Ausgewählten Block in der Kette verschieben |
| `T` | Ausgewählten Block ein-/ausschalten |
| `↑` `↓` | Aktiven Regler ändern (Umschalt: ×10) |
| `R` | Patch-Namen neu lesen |
| `M` | MIDI-Monitor ein-/ausblenden |
| `Strg+N` `Strg+O` `Strg+S` | Neues Preset, öffnen, speichern |
| `Strg+B` | In Meine Presets speichern |
| `Strg+Tab` `Strg+Umschalt+Tab` | Nächster / vorheriger Tab (auch `Strg+Bild↓` `Strg+Bild↑`) |
| `Strg+1` … `Strg+9` | Zu einem Tab wechseln (9: der letzte) |
| `Tab` `Eingabe` | Nächstes Element / auslösen; Pfeiltasten bewegen in Listen |
| `Alt+↑` `Alt+↓` `Entf` | Setlist: Song im Fokus verschieben oder entfernen |
| `F1` | Hilfe-Tab (Amps und Effekte) |
| `?` | Liste der Tastenkürzel |
| `Q` | Beenden |

Alle Funktionen lassen sich mit der Tastatur bedienen, und die Elemente haben Namen, Zustände und Werte für Screenreader.

## Für Entwickler

Gebaut mit Qt 6 Quick (QML) + C++20, MIDI über RtMidi. Zum Kompilieren brauchst du Qt 6 (base, declarative), einen C++20-Compiler und unter Linux `alsa-lib`.

```bash
bin/build            # qmake6 + make → build/gt1-editor
build/gt1-editor
bin/test             # Tests, offscreen
bin/install          # Arch/Omarchy: Paket mit makepkg aus diesem Verzeichnis
bin/screenshots      # erzeugt die Bilder dieses README in den 6 Sprachen
bin/measure          # misst CPU und Speicher, zum Vergleich vor und nach einer Änderung
```

`build/gt1-editor --screenshot out.png [--size 1342x714] [--select delay] [--on delay] [--tab editor|presets|setlist|help] [--setlist id1,id2…] [--dialog …] [--language de] [--offline]` rendert, ohne ein Fenster zu öffnen.

Die Pakete entstehen in der CI (`.github/workflows/build.yml`): `packaging/linux` (`.deb`/`.rpm` mit nfpm), `packaging/windows` (Inno Setup) und `packaging/aur`. Ein Tag `v*` veröffentlicht alles als GitHub-Release. Die interne Dokumentation (`docs/`) ist auf Portugiesisch.

## Lizenz

GPL-3.0-or-later. Siehe `LICENSE` und, für Komponenten Dritter, `NOTICE.md`. BOSS und GT-1 sind Marken der Roland Corporation und werden nur genannt, um die kompatible Hardware zu bezeichnen.
