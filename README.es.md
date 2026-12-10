# GT-1 Editor

[Português](README.pt-BR.md) · [English](README.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · **Español** · [Italiano](README.it.md)

### El editor que tu BOSS GT-1 merecía: claro, rápido y en cualquier ordenador.

Crea sonidos arrastrando bloques, mira cada efecto dibujado como el pedal de verdad y lleva a la pedalera los sonidos de **224 canciones famosas**, listos para tocar. Funciona en **Windows, macOS y Linux**. Libre y gratuito.

![Editor: cadena de señal y amplificador](docs/screenshots/es/01-editor.png)

> Proyecto independiente y **no oficial**, sin relación con BOSS ni Roland. Versión 0.3, en pruebas: haz una copia de tus patches antes de grabar en la pedalera (el editor también la hace).

## Por qué existe este proyecto

GT-1 Editor nació de una necesidad personal. Soy diseñador, guitarrista e informático, y la GT-1 es una gran pedalera: pequeña, con sonido de verdad y muchas funciones. El software que la acompaña no está a la altura. En mi experiencia solo funcionaba en Windows, era lento y tenía una interfaz confusa, y editar un sonido se volvía una tarea difícil.

Así que junté mis tres oficios: **diseño** para una interfaz clara, **guitarra** para saber qué importa al tocar e **informática** para que todo funcione bien en cualquier sistema.

Faltaba algo más: saber **cómo montar el sonido de una canción**. Por eso el editor trae una biblioteca de canciones que muestra, bloque a bloque, cómo configurar la cadena de señal para acercarse al sonido original.

## Lo mejor

- 🖥️ **Funciona en cualquier ordenador.** Windows, macOS y Linux, con instalador y paquetes listos.
- 🎛️ **Interfaz clara y rápida.** La cadena de señal siempre a la vista: arrastra para cambiar el orden y haz clic para encender o apagar cada bloque. Cada ampli y pedal está dibujado como el equipo real, con perillas que giras con el ratón.
- 🎸 **224 sonidos de canciones famosas.** El top 100 mundial, el top 40 de Brasil, el top 10 de Francia, Alemania, España e Italia y 44 clásicos. Cada uno con el equipo original, la cadena montada en la GT-1 y consejos para tocar.
- 🎤 **Repertorio para el concierto.** Elige hasta 99 canciones, ponlas en el orden del concierto y grábalas todas de una vez en la pedalera.
- 🛟 **Seguro.** Cada posición se copia antes de grabar y se comprueba después. Cualquier posición se puede restaurar.
- 📖 **Ayuda ilustrada.** Los 108 amplis y efectos explicados, con el equipo real en que se inspira cada uno.
- 🌍 **6 idiomas.** Portugués, inglés, francés, alemán, español e italiano.
- 🔄 **Se actualiza con un clic.** Haz clic en la versión, abajo a la derecha, para buscar e instalar la nueva.
- 💚 **Libre y gratuito.** Código abierto (GPL-3.0).

## El objetivo

**Dar a quien toca la guitarra un editor moderno, bonito y fácil para las pedaleras BOSS, en cualquier sistema.**

La GT-1 es la primera. La idea es dar soporte a otros modelos de BOSS, pero cada pedalera tiene que probarse antes en el equipo real, porque el editor graba en su memoria. **Si tienes otra pedalera BOSS y quieres ayudar** (prestándola, probando o enviando capturas MIDI), abre un [issue](https://github.com/danielcarli/gt1-editor/issues).

## Instalar

Descarga la [última versión](https://github.com/danielcarli/gt1-editor/releases/latest) o usa los comandos de abajo. Los enlaces funcionarán cuando se publique la primera versión. Hasta entonces, los paquetes de cada commit están en los artefactos de la [CI](https://github.com/danielcarli/gt1-editor/actions).

| Sistema | Cómo instalar |
|---|---|
| **Windows** 10/11 | Descarga y ejecuta el [instalador](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64-setup.exe). Sin instalar: [.zip](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64.zip). |
| **Ubuntu, Debian, Mint, Pop!_OS** | `wget https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-amd64.deb && sudo apt install ./gt1-editor-linux-amd64.deb` |
| **Fedora** | `sudo dnf install https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **openSUSE** | `sudo zypper install --allow-unsigned-rpm https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **Arch, Manjaro, Omarchy** | `yay -S gt1-editor` (AUR, cuando se publique; hasta entonces: `git clone` de este repositorio y `bin/install`) |
| **macOS** | Descarga el [.dmg](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-macos.dmg) y arrástralo a Aplicaciones. |

Después de instalarlo, **GT-1 Editor** aparece en el menú de aplicaciones. Conecta la GT-1 por USB y abre el editor: encuentra la pedalera solo.

- **Windows:** el instalador no está firmado, así que SmartScreen puede avisar. Haz clic en «Más información» y luego en «Ejecutar de todas formas». Si Windows no reconoce la GT-1, instala el driver USB de BOSS para la GT-1 (web de BOSS, sección de soporte).
- **macOS:** la app no está firmada. La primera vez, haz clic derecho en la app, elige «Abrir» y confirma.
- **Linux:** los paquetes `.deb` y `.rpm` traen su propio Qt en `/opt/gt1-editor` y no dependen del Qt de la distribución. La CI prueba la instalación en Ubuntu 22.04 y 24.04, Debian 12, Fedora 41 y openSUSE Tumbleweed (64 bits).
- **Actualizar:** haz clic en la versión, abajo a la derecha de la app. En Windows y con los paquetes `.deb`/`.rpm`, descarga e instala sola. En macOS abre el `.dmg`. En AUR, actualiza con `yay`.

## Cómo se usa

### 1. Editar un sonido

Haz clic en un bloque de la cadena para ver sus controles. Arrástralo para cambiar el orden y usa el botón redondo para encenderlo o apagarlo.
El panel de la derecha muestra en grande el valor de la perilla que estás moviendo, junto con todos los parámetros del bloque.

![Editor con el delay seleccionado](docs/screenshots/es/02-editor-delay.png)

### 2. Elegir el sonido de una canción

En la pestaña **Presets**, filtra por país y género, o busca por canción, artista o guitarrista.
Cada preset muestra el equipo original, la cadena montada en la GT-1, un consejo para tocar y las fuentes. «Cargar en el editor» carga el sonido para que lo ajustes.

![Presets sugeridos](docs/screenshots/es/03-presets.png)

Los filtros están en dos filas: **país** (Internacional, Brasil, Francia, Alemania, España, Italia) y **género** (Rock, Metal, Alternativo y punk…). Cada familia de géneros se abre en sus propios géneros, y cada filtro muestra cuántos presets tiene.
Cuando la pedalera no tiene lo que usaba el original (guitarra acústica, teclados, dos guitarras, Leslie, talk box, afinación distinta), el preset se simplifica y el consejo explica qué cambió.

![Filtro: España y Rock](docs/screenshots/es/04-presets-filter.png)

### 3. Montar el repertorio y grabarlo en la pedalera

En la pestaña **Repertorio**, marca las canciones a la derecha (o usa «Añadir al repertorio» en un preset). Arrastra por el asa ⋮⋮ o usa ↑ ↓ para cambiar el orden.
Cada canción va a una posición, a partir de la que elijas en «Empezar en». Con la GT-1 conectada, la lista muestra el patch que tiene hoy cada posición.

![Repertorio](docs/screenshots/es/05-setlist.png)

«Grabar en la GT-1» muestra, posición por posición, qué sale y qué entra, y pide confirmación.
Cada posición se copia (`.tsl` y `.bin`) antes de grabarse y se vuelve a leer después para comprobarla. Puedes parar a mitad, y cualquier posición vuelve con «Restaurar una copia…».

![Confirmación antes de grabar el repertorio](docs/screenshots/es/06-setlist-write.png)

### 4. Guardar tus propios presets

"Guardar en Mis presets…" (Ctrl+B) conserva el patch que estás editando, con todos los bloques y valores, con un nombre y notas tuyos. La pestaña **Mis presets** los lista, listos para abrir en el editor o entrar en el repertorio.
"Importar…" y "Exportar…" leen y escriben archivos de BOSS TONE STUDIO (`.tsl`), con un patch o un live set entero por archivo.

![Mis presets](docs/screenshots/es/08-my-presets.png)

### 5. Entender cada ampli y efecto

La pestaña **Ayuda** (F1) explica cada ampli y efecto de la GT-1 y muestra el equipo real en que se inspira cada uno, con el mismo dibujo que en el editor. El botón **?** de cada bloque muestra la misma explicación sin salir de la pantalla.

![Ayuda](docs/screenshots/es/07-help.png)

## Atajos

| Tecla | Acción |
|---|---|
| `1` … `0` | Seleccionar un bloque |
| `[` `]` | Bloque anterior / siguiente |
| `{` `}` | Mover el bloque seleccionado en la cadena |
| `T` | Encender/apagar el bloque seleccionado |
| `↑` `↓` | Cambiar la perilla activa (Mayús: ×10) |
| `R` | Volver a leer el nombre del patch |
| `M` | Mostrar/ocultar el monitor MIDI |
| `Ctrl+N` `Ctrl+O` `Ctrl+S` | Nuevo, abrir, guardar preset |
| `Ctrl+B` | Guardar en Mis presets |
| `Ctrl+Tab` `Ctrl+Mayús+Tab` | Pestaña siguiente / anterior (también `Ctrl+AvPág` `Ctrl+RePág`) |
| `Ctrl+1` … `Ctrl+9` | Ir a una pestaña (9: la última) |
| `Tab` `Intro` | Control siguiente / accionarlo; las flechas recorren las listas |
| `Alt+↑` `Alt+↓` `Supr` | Repertorio: mover o quitar la canción activa |
| `F1` | Pestaña de ayuda (amplis y efectos) |
| `?` | Lista de atajos |
| `Q` | Salir |

Todas las funciones se usan con el teclado, y los controles tienen nombres, estados y valores para lectores de pantalla.

## Para desarrolladores

Hecho con Qt 6 Quick (QML) + C++20, MIDI con RtMidi. Para compilar necesitas Qt 6 (base, declarative), un compilador C++20 y, en Linux, `alsa-lib`.

```bash
bin/build            # qmake6 + make → build/gt1-editor
build/gt1-editor
bin/test             # pruebas, offscreen
bin/install          # Arch/Omarchy: paquete con makepkg desde este árbol
bin/screenshots      # genera las imágenes de este README en los 6 idiomas
bin/measure          # mide la CPU y la memoria, para comparar antes y después de un cambio
```

`build/gt1-editor --screenshot out.png [--size 1342x714] [--select delay] [--on delay] [--tab editor|presets|setlist|help] [--setlist id1,id2…] [--dialog …] [--language es] [--offline]` renderiza sin abrir ventana.

Los paquetes se generan en la CI (`.github/workflows/build.yml`): `packaging/linux` (`.deb`/`.rpm` con nfpm), `packaging/windows` (Inno Setup) y `packaging/aur`. Un tag `v*` publica todo en una Release de GitHub. La documentación interna (`docs/`) está en portugués.

## Licencia

GPL-3.0-or-later. Consulta `LICENSE` y, para componentes de terceros, `NOTICE.md`. BOSS y GT-1 son marcas de Roland Corporation, citadas solo para identificar el equipo compatible.
