# GT-1 Editor

[Português](README.pt-BR.md) · [English](README.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · **Italiano**

### L'editor che la tua BOSS GT-1 meritava: chiaro, veloce e su qualsiasi computer.

Crea i suoni trascinando i blocchi, guarda ogni effetto disegnato come il vero pedale e porta nella pedaliera i suoni di **224 brani famosi**, pronti da suonare. Funziona su **Windows, macOS e Linux**. Libero e gratuito.

![Editor: catena del segnale e ampli](docs/screenshots/it/01-editor.png)

> Progetto indipendente e **non ufficiale**, senza legami con BOSS o Roland. Versione 0.3, in prova: fai un backup delle tue patch prima di scrivere nella pedaliera (lo fa anche l'editor).

## Perché esiste questo progetto

GT-1 Editor è nato da un'esigenza personale. Sono designer, chitarrista e informatico, e la GT-1 è un'ottima pedaliera: piccola, con un suono vero e tante funzioni. Il software che l'accompagna non è all'altezza. Per mia esperienza funzionava solo su Windows, era lento e aveva un'interfaccia confusa, e modificare un suono diventava una fatica.

Così ho messo insieme i miei tre mestieri: il **design** per un'interfaccia chiara, la **chitarra** per sapere cosa conta quando si suona e l'**informatica** per far funzionare tutto bene su qualsiasi sistema.

Mancava anche un'altra cosa: sapere **come costruire il suono di un brano**. Per questo l'editor include una libreria di brani che mostra, blocco per blocco, come impostare la catena del segnale per avvicinarsi al suono originale.

## Punti di forza

- 🖥️ **Funziona su qualsiasi computer.** Windows, macOS e Linux, con installer e pacchetti pronti.
- 🎛️ **Interfaccia chiara e veloce.** La catena del segnale è sempre in vista: trascina per cambiare l'ordine, clicca per accendere o spegnere un blocco. Ogni ampli e pedale è disegnato come l'apparecchio vero, con manopole che giri con il mouse.
- 🎸 **224 suoni di brani famosi.** La top 100 mondiale, la top 40 del Brasile, la top 10 di Francia, Germania, Spagna e Italia e 44 classici. Ognuno con l'attrezzatura originale, la catena costruita sulla GT-1 e consigli su come suonarlo.
- 🎤 **Scaletta per il concerto.** Scegli fino a 99 brani, mettili nell'ordine del concerto e scrivili tutti insieme nella pedaliera.
- 🛟 **Sicuro.** Ogni slot viene salvato prima della scrittura e verificato dopo. Qualsiasi slot si può ripristinare.
- 📖 **Aiuto illustrato.** Tutti i 108 ampli ed effetti spiegati, con l'apparecchio reale a cui si ispira ciascuno.
- 🌍 **6 lingue.** Portoghese, inglese, francese, tedesco, spagnolo e italiano.
- 🔄 **Aggiornamenti con un clic.** Clicca sulla versione, in basso a destra, per trovare e installare quella nuova.
- 💚 **Libero e gratuito.** Open source (GPL-3.0).

## L'obiettivo

**Dare ai chitarristi un editor moderno, bello e semplice per le pedaliere BOSS, su qualsiasi sistema.**

La GT-1 è la prima. L'idea è supportare anche altri modelli BOSS, ma ogni pedaliera va prima provata sull'apparecchio vero, perché l'editor scrive nella sua memoria. **Se hai un'altra pedaliera BOSS e vuoi aiutare** (prestandola, provando o inviando catture MIDI), apri una [issue](https://github.com/danielcarli/gt1-editor/issues).

## Installare

Scarica l'[ultima versione](https://github.com/danielcarli/gt1-editor/releases/latest) o usa i comandi qui sotto. I link funzioneranno quando sarà pubblicata la prima versione. Fino ad allora, i pacchetti di ogni commit sono negli artefatti della [CI](https://github.com/danielcarli/gt1-editor/actions).

| Sistema | Come installare |
|---|---|
| **Windows** 10/11 | Scarica ed esegui l'[installer](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64-setup.exe). Senza installare: [.zip](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64.zip). |
| **Ubuntu, Debian, Mint, Pop!_OS** | `wget https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-amd64.deb && sudo apt install ./gt1-editor-linux-amd64.deb` |
| **Fedora** | `sudo dnf install https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **openSUSE** | `sudo zypper install --allow-unsigned-rpm https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **Arch, Manjaro, Omarchy** | `yay -S gt1-editor` (AUR, quando sarà pubblicato; fino ad allora: `git clone` di questo repository e `bin/install`) |
| **macOS** | Scarica il [.dmg](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-macos.dmg) e trascinalo in Applicazioni. |

Dopo l'installazione, **GT-1 Editor** compare nel menu delle applicazioni. Collega la GT-1 via USB e apri l'editor: trova la pedaliera da solo.

- **Windows:** l'installer non è firmato, quindi SmartScreen potrebbe avvisarti. Clicca su «Ulteriori informazioni» e poi su «Esegui comunque». Se Windows non riconosce la GT-1, installa il driver USB BOSS per la GT-1 (sito BOSS, sezione supporto).
- **macOS:** l'app non è firmata. La prima volta, fai clic destro sull'app, scegli «Apri» e conferma.
- **Linux:** i pacchetti `.deb` e `.rpm` includono il proprio Qt in `/opt/gt1-editor` e non dipendono dal Qt della distribuzione. La CI prova l'installazione su Ubuntu 22.04 e 24.04, Debian 12, Fedora 41 e openSUSE Tumbleweed (64 bit).
- **Aggiornare:** clicca sulla versione in basso a destra nell'app. Su Windows e con i pacchetti `.deb`/`.rpm` scarica e installa da solo. Su macOS apre il `.dmg`. Con l'AUR, aggiorna con `yay`.

## Come si usa

### 1. Modificare un suono

Clicca su un blocco della catena per vederne i controlli. Trascinalo per cambiare l'ordine e usa il pulsante rotondo per accenderlo o spegnerlo.
Il pannello a destra mostra in grande il valore della manopola che stai girando, insieme a tutti i parametri del blocco.

![Editor con il delay selezionato](docs/screenshots/it/02-editor-delay.png)

### 2. Scegliere il suono di un brano

Nella scheda **Preset**, filtra per paese e genere, oppure cerca per brano, artista o chitarrista.
Ogni preset mostra l'attrezzatura originale, la catena costruita sulla GT-1, un consiglio su come suonarlo e le fonti. «Carica nell'editor» carica il suono per regolarlo.

![Preset suggeriti](docs/screenshots/it/03-presets.png)

I filtri stanno su due righe: **paese** (Internazionale, Brasile, Francia, Germania, Spagna, Italia) e **genere** (Rock, Metal, Alternative e punk…). Ogni famiglia di generi si apre nei propri generi, e ogni filtro mostra quanti preset contiene.
Quando la pedaliera non ha ciò che usava l'originale (chitarra acustica, tastiere, due chitarre, Leslie, talk box, accordatura diversa), il preset semplifica e il consiglio spiega cosa è cambiato.

![Filtro: Italia e Rock](docs/screenshots/it/04-presets-filter.png)

### 3. Preparare la scaletta e scriverla nella pedaliera

Nella scheda **Scaletta**, spunta i brani a destra (oppure usa «Aggiungi alla scaletta» su un preset). Trascina dalla maniglia ⋮⋮ o usa ↑ ↓ per cambiare l'ordine.
Ogni brano va in uno slot, a partire da quello scelto in «Inizia da». Con la GT-1 collegata, la lista mostra la patch che ogni slot contiene oggi.

![Scaletta](docs/screenshots/it/05-setlist.png)

«Scrivi nella GT-1» mostra, slot per slot, cosa esce e cosa entra, e chiede conferma.
Ogni slot viene salvato (`.tsl` e `.bin`) prima della scrittura e riletto dopo per verifica. Puoi fermarti a metà, e qualsiasi slot torna con «Ripristina un backup…».

![Conferma prima di scrivere la scaletta](docs/screenshots/it/06-setlist-write.png)

### 4. Conservare i tuoi preset

"Salva nei Miei preset…" (Ctrl+B) conserva la patch che stai modificando, con ogni blocco e valore, con un nome e note tuoi. La scheda **I miei preset** li elenca, pronti da aprire nell'editor o da mettere in scaletta.
"Importa…" ed "Esporta…" leggono e scrivono file BOSS TONE STUDIO (`.tsl`), con una patch o un intero live set per file.

![I miei preset](docs/screenshots/it/08-my-presets.png)

### 5. Capire ogni ampli ed effetto

La scheda **Aiuto** (F1) spiega ogni ampli ed effetto della GT-1 e mostra l'apparecchio reale a cui si ispira, con lo stesso disegno dell'editor. Il pulsante **?** di ogni blocco mostra la stessa spiegazione senza lasciare la schermata.

![Aiuto](docs/screenshots/it/07-help.png)

## Scorciatoie

| Tasto | Azione |
|---|---|
| `1` … `0` | Selezionare un blocco |
| `[` `]` | Blocco precedente / successivo |
| `{` `}` | Spostare il blocco selezionato nella catena |
| `T` | Accendere/spegnere il blocco selezionato |
| `↑` `↓` | Cambiare la manopola attiva (Maiusc: ×10) |
| `R` | Rileggere il nome della patch |
| `M` | Mostrare/nascondere il monitor MIDI |
| `Ctrl+N` `Ctrl+O` `Ctrl+S` | Nuovo, apri, salva preset |
| `Ctrl+B` | Salva nei Miei preset |
| `Ctrl+Tab` `Ctrl+Maiusc+Tab` | Scheda successiva / precedente (anche `Ctrl+PagGiù` `Ctrl+PagSu`) |
| `Ctrl+1` … `Ctrl+9` | Vai a una scheda (9: l'ultima) |
| `Tab` `Invio` | Controllo successivo / azionarlo; le frecce scorrono gli elenchi |
| `Alt+↑` `Alt+↓` `Canc` | Scaletta: spostare o togliere il brano attivo |
| `F1` | Scheda di aiuto (ampli ed effetti) |
| `?` | Elenco delle scorciatoie |
| `Q` | Esci |

Tutte le funzioni si usano da tastiera, e i controlli hanno nomi, stati e valori per gli screen reader.

## Per sviluppatori

Realizzato con Qt 6 Quick (QML) + C++20, MIDI tramite RtMidi. Per compilare servono Qt 6 (base, declarative), un compilatore C++20 e, su Linux, `alsa-lib`.

```bash
bin/build            # qmake6 + make → build/gt1-editor
build/gt1-editor
bin/test             # test, offscreen
bin/install          # Arch/Omarchy: pacchetto con makepkg da questo albero
bin/screenshots      # genera le immagini di questo README nelle 6 lingue
bin/measure          # misura CPU e memoria, per confrontare prima e dopo una modifica
```

`build/gt1-editor --screenshot out.png [--size 1342x714] [--select delay] [--on delay] [--tab editor|presets|setlist|help] [--setlist id1,id2…] [--dialog …] [--language it] [--offline]` esegue il rendering senza aprire finestre.

I pacchetti vengono creati nella CI (`.github/workflows/build.yml`): `packaging/linux` (`.deb`/`.rpm` con nfpm), `packaging/windows` (Inno Setup) e `packaging/aur`. Un tag `v*` pubblica tutto in una Release di GitHub. La documentazione interna (`docs/`) è in portoghese.

## Licenza

GPL-3.0-or-later. Vedi `LICENSE` e, per i componenti di terze parti, `NOTICE.md`. BOSS e GT-1 sono marchi di Roland Corporation, citati solo per identificare l'hardware compatibile.
