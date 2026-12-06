# Plano de ação: editor livre para BOSS GT-1 (multiplataforma, Qt)

> **Atualização 2026-12-06:** a stack mudou de Electron para **Qt Quick + C++** (ver Registro de decisões).
> As seções 4 e 6 ainda descrevem a arquitetura Electron; vale a estrutura descrita no `AGENTS.md` e no README.

> Documento vivo. Quem continuar o projeto (pessoa ou agente de IA) deve ler isto,
> depois `AGENTS.md`, depois `docs/PROGRESSO.md`, e só então começar a trabalhar.

## 1. Objetivo

Criar um editor/librarian desktop para a pedaleira **BOSS GT-1** que rode no **Linux**,
substituindo a BOSS Tone Studio (só Windows/macOS) nas tarefas principais:

- conectar e identificar a pedaleira via USB-MIDI;
- listar, selecionar, ler, editar, salvar e renomear patches;
- editar parâmetros dos efeitos em tempo real;
- fazer backup/restauração e importar/exportar patches.

Stack: **Electron + TypeScript**, com a **organização de código inspirada no VS Code**
(camadas, serviços com injeção de dependência, contribuições, IPC tipado).
Não é um fork do VS Code: copiamos os padrões, não o código.

## 2. Estado atual (2026-12-06)

- Nada implementado ainda. Esta pasta contém só documentação.
- Ambiente do desenvolvedor: Omarchy (Arch Linux), Node v26.14.0, npm 11.21.3.
- Pedaleira **não estava conectada** quando o plano foi escrito: `amidi -l` vazio.
  A Fase 0 precisa ser feita com ela ligada.

## 3. Fatos e hipóteses sobre o protocolo

### 3.1 Confirmado (padrão Roland, vale para toda a linha GT/Katana)

Comunicação por **MIDI System Exclusive** no formato Roland:

```
F0 41 <dev> <model ID (N bytes)> <cmd> <endereço 4 bytes> <dados | tamanho 4 bytes> <checksum> F7
```

- `41` = fabricante Roland.
- `<dev>` = Device ID, normalmente `10` (canal 1). `7F` = broadcast.
- `<cmd>`: `11` = **RQ1** (pedido de dados, leva tamanho de 4 bytes); `12` = **DT1** (envio de dados).
- Endereços e tamanhos são de 7 bits por byte (cada byte ≤ `7F`).
- **Checksum** = `(128 - (soma(bytes de endereço + dados/tamanho) % 128)) % 128`.
- Respostas grandes podem vir divididas em **várias mensagens DT1** consecutivas. É preciso remontá-las
  pelo endereço.
- **Identity Request** universal: `F0 7E 7F 06 01 F7`. A resposta (`F0 7E <dev> 06 02 41 ...`) traz
  família e modelo. Use-a para descobrir/confirmar o Device ID.

### 3.2 A descobrir (NÃO inventar, confirmar e documentar a fonte)

- **Model ID da GT-1.** Outros modelos usam `00 00 00 4F` (GT-1000) e `00 00 60` (GT-100), então o
  da GT-1 é diferente. Hipótese de trabalho, **não verificada**: `00 00 00 30`. Confirme por captura ou
  pelo código do FxFloorBoard antes de usar.
- **Mapa de endereços**: área temporária (patch em edição), patches de usuário, sistema, nome do patch,
  blocos de efeito (COMP, OD/DS, PREAMP, NS, FX1, FX2, DELAY, REVERB, EQ, PEDAL FX, FV,
  ordem da cadeia, controles/assign).
- Comando de **gravar o patch temporário num slot de usuário** (na linha GT costuma ser uma escrita DT1
  num endereço de "comando").
- Formato de arquivo **`.tsl`** da Tone Studio. Em geral é JSON com os dados do patch em hexa;
  confirme com um arquivo real.
- Se a troca de patch funciona por **Program Change** (provável) e qual numeração/bank usa.

Toda descoberta vai para `docs/protocol/gt1-address-map.md`, com a **fonte** de cada linha
(captura própria, FxFloorBoard arquivo X, manual Y).

### 3.3 Fontes de referência

- **FxFloorBoard** (editor open source em Qt, de Colin Willcocks / "Gumtown", tem versão para a GT-1).
  É a melhor fonte para o mapa de endereços: os arquivos XML/tabelas de parâmetros do projeto GT-1.
  Respeite a licença (GPL) se copiar dados ou código: prefira reimplementar a partir dos dados
  e cite a fonte.
- Documentos oficiais "MIDI Implementation" da Roland/BOSS para modelos parecidos (GT-100, GT-1000),
  úteis para entender a estrutura, não os endereços da GT-1:
  - https://static.roland.com/assets/media/pdf/GT-100_MI.pdf
  - https://static.roland.com/assets/media/pdf/GT-1000-MIDI-Implementation.pdf
- Captura de tráfego da Tone Studio no Windows (VM com USB passthrough + USBPcap/Wireshark,
  ou MIDI-OX) para tirar dúvidas pontuais.

## 4. Decisões de arquitetura

| Tema | Decisão | Motivo |
|---|---|---|
| Linguagem | TypeScript estrito (`strict: true`) | Igual ao VS Code; protocolo binário pede tipos. |
| Build | `electron-vite` (main/preload/renderer) | Simples, rápido, HMR no renderer. |
| MIDI | `@julusian/midi` no **processo main** | SysEx confiável, sem permissões do Chromium; renderer fica sandboxed. Alternativa/fallback: Web MIDI API com permissão `sysex`. |
| UI | TypeScript + DOM puro com componentes próprios **ou** uma lib leve (Lit/Preact). Escolha uma na Fase 1 e registre em PROGRESSO.md. | O VS Code usa DOM puro; evitar framework pesado. |
| Estado | Serviços com `Emitter`/`Event` (padrão VS Code) | Sem Redux; os eventos vêm dos serviços. |
| DI | Container simples com decorators `createDecorator<IService>('id')` no estilo `instantiationService` | Mesmo padrão do VS Code, implementado de forma mínima. |
| Testes | `vitest` para base/platform; um `FakeMidiTransport` para testar o protocolo sem hardware | O protocolo tem que ser testável sem a pedaleira. |
| Lint | ESLint + regra de imports por camada (`eslint-plugin-import` / `no-restricted-imports`) | Garante as camadas. |
| Empacotamento | `electron-builder`: AppImage + pacote Arch (`pacman`) | Desenvolvedor usa Arch/Omarchy. |
| Nome | "gt1-editor". Não usar logos/marcas da BOSS/Roland na UI nem parecer produto oficial. | Questão legal/marca. |

### 4.1 Camadas (estilo VS Code)

```
src/
  base/                      # sem dependência de Electron/Node/DOM específicos
    common/                  # Event, Emitter, Disposable, CancellationToken, bytes/hex utils
  platform/                  # serviços; cada um com common/ (interface) + electron-main/ ou browser/
    instantiation/           # DI: createDecorator, ServiceCollection, InstantiationService
    ipc/                     # canais tipados main <-> renderer (ProxyChannel)
    midi/                    # IMidiTransport (listar portas, abrir, enviar, receber, hotplug)
    roland/                  # protocolo genérico Roland: encode/decode RQ1/DT1, checksum, remontagem
    device/                  # IGt1DeviceService: conectar, identificar, ler/escrever parâmetros
    patch/                   # IPatchService: modelo de patch, cache, dirty state, salvar
    library/                 # ILibraryService: backup, import/export .tsl/.json em disco
    configuration/           # preferências do usuário (porta MIDI preferida, tema)
    log/                     # ILogService + painel de log MIDI (essencial para engenharia reversa)
  gt1/
    model/                   # mapa de endereços e definição declarativa dos parâmetros da GT-1
  workbench/
    browser/                 # layout: activity bar, sidebar, editor, painel, status bar
    contrib/                 # cada funcionalidade se registra aqui (padrão "contribution")
      patchList/             # lista de patches na sidebar
      patchEditor/           # cadeia de efeitos + editor de bloco
      midiMonitor/           # painel com SysEx enviados/recebidos em hexa
      commands/              # paleta de comandos e keybindings
  code/
    electron-main/           # bootstrap do app, janela, registro dos serviços do main
    electron-preload/        # contextBridge expondo só o canal IPC
```

Regras de dependência (validar no lint):
- `base` não importa nada do projeto.
- `platform` importa só `base` (e `gt1/model`).
- `gt1/model` importa só `base`; é **dados declarativos**, sem I/O.
- `workbench` importa `base`, `platform/*/common` e `gt1/model`; nunca `electron-main`.
- Nada do renderer acessa Node. Tudo passa pelo preload/IPC
  (`contextIsolation: true`, `sandbox: true`, `nodeIntegration: false`).

### 4.2 Modelo declarativo de parâmetros

O mapa da GT-1 deve ser **dados**, não código espalhado. Exemplo de forma (os valores são ilustrativos,
**não reais**):

```ts
// src/gt1/model/blocks/odds.ts
export const OD_DS: BlockDef = {
  id: 'odds',
  label: 'OD/DS',
  baseOffset: [0x00, 0x00, 0x00, 0x00], // TODO: endereço real
  params: [
    { id: 'on',    label: 'On/Off', offset: 0x00, type: 'bool' },
    { id: 'type',  label: 'Type',   offset: 0x01, type: 'enum', values: ['...'] },
    { id: 'drive', label: 'Drive',  offset: 0x02, type: 'range', min: 0, max: 120 },
  ],
};
```

A UI do editor é **gerada** a partir dessas definições: knobs para `range`, select para `enum`,
toggle para `bool`. Parâmetros com mais de 7 bits (ex.: valores divididos em nibbles) precisam
de um campo `encoding` no ParamDef.

## 5. Escopo da versão inicial (v0.1): comandos principais

Cada item vira um **comando registrado** (id + título + keybinding opcional), acessível pela paleta
(`Ctrl+Shift+P`), como no VS Code.

| Comando (id) | O que faz | Prioridade |
|---|---|---|
| `gt1.device.connect` / `disconnect` | Escolhe a porta MIDI (auto-detecta "GT-1"), envia Identity Request | P0 |
| `gt1.device.identify` | Mostra modelo/versão de firmware | P0 |
| `gt1.patch.readCurrent` | Lê o patch temporário (o que está tocando) | P0 |
| `gt1.patch.select` | Troca de patch (Program Change ou DT1) | P0 |
| `gt1.param.set` | Envia um parâmetro em tempo real (área temporária) | P0 |
| `gt1.patch.rename` | Edita o nome do patch | P0 |
| `gt1.patch.writeToUser` | Grava o patch temporário num slot de usuário (com confirmação) | P0 |
| `gt1.patch.readAllUser` | Lê todos os patches de usuário (nomes primeiro, conteúdo sob demanda) | P1 |
| `gt1.library.backupAll` | Salva todos os patches de usuário + sistema num arquivo local | P1 |
| `gt1.library.restore` | Restaura de backup (confirmação dupla) | P1 |
| `gt1.library.exportPatch` / `importPatch` | `.json` próprio; `.tsl` se o formato for confirmado | P1 |
| `gt1.midi.showMonitor` | Abre painel com tráfego SysEx em hexa | P0 (ajuda a depurar) |
| `gt1.patch.undo` / `redo` | Desfazer/refazer edições de parâmetro | P2 |

Fora do escopo da v0.1: interface de áudio/USB audio, tuner, looper, edição de assigns/controles avançados,
editor de sistema completo (só leitura).

## 6. Fases

Cada fase termina com **critérios de aceite** verificáveis. Atualize `docs/PROGRESSO.md` ao final de cada fase.

### Fase 0: descoberta de hardware (precisa da pedaleira conectada)

1. Conectar a GT-1 por USB e rodar `lsusb | grep -i roland`, `amidi -l` e `aplay -l`.
2. Identity Request:
   `amidi -p hw:X,0,0 -S 'F0 7E 7F 06 01 F7' -d -t 2`
3. Testar RQ1 com a hipótese de model ID (ler o nome do patch temporário, quando o endereço for conhecido
   pelo FxFloorBoard), por exemplo com um script Node mínimo em `scripts/probe.ts`.
4. Registrar as respostas brutas em `docs/protocol/captures/`.

**Aceite:** model ID e device ID confirmados; pelo menos um RQ1 respondido corretamente (ex.: nome do patch).
Se `amidi -l` não listar a GT-1, investigar `dmesg` / `snd-usb-audio` antes de seguir.

### Fase 1: scaffold

1. `npm create @quick-start/electron` (template TS) ou montar `electron-vite` na mão; ajustar para a árvore da seção 4.1.
2. TypeScript strict, ESLint com regras de camadas, Prettier, Vitest.
3. Janela com `contextIsolation`, `sandbox`, CSP restritiva.
4. `base/common`: `Emitter/Event`, `Disposable/DisposableStore`, utilitários de hexa.
5. `platform/instantiation` mínimo + `platform/ipc` (canal tipado genérico).
6. Scripts npm: `dev`, `build`, `test`, `lint`, `package`.

**Aceite:** `npm run dev` abre a janela com o layout vazio (activity bar, sidebar, editor, status bar);
`npm test` e `npm run lint` passam.

### Fase 2: transporte MIDI + protocolo Roland

1. `IMidiTransport` (main): listar portas, abrir in/out, enviar bytes, receber SysEx
   (lembrar `input.ignoreTypes(false, true, true)` no `@julusian/midi` para **não** ignorar SysEx).
2. Hotplug: polling da lista de portas (ex.: a cada 2 s), emitindo `onDidChangePorts`.
3. `platform/roland`: `encodeRQ1`, `encodeDT1`, `checksum`, `parseSysEx`, remontagem de respostas
   multipart, fila de requisições com **timeout e um pedido por vez** (a pedaleira não gosta de rajadas;
   colocar um intervalo de ~20–50 ms entre DT1s, a calibrar).
4. `FakeMidiTransport` + testes unitários com capturas reais da Fase 0.

**Aceite:** testes cobrem checksum, encode/decode e remontagem; script de probe lê o nome do patch pelo serviço.

### Fase 3: serviço do dispositivo e modelo de patch

1. `gt1/model`: mapa de endereços (começar por nome do patch + 3 ou 4 blocos principais: PREAMP, OD/DS,
   DELAY, REVERB; depois completar).
2. `IGt1DeviceService`: estado `disconnected | connecting | connected`, `identify()`, `readCurrentPatch()`,
   `setParam()`, `selectPatch()`, `writeToUser(slot)`.
3. `IPatchService`: patch em memória, eventos de mudança, estado *dirty*, debounce no envio de parâmetros
   contínuos (arrastar um knob gera muitos eventos; enviar no máximo ~1 a cada 30 ms por parâmetro).
4. Sincronização inversa: se o usuário mexer **na pedaleira**, ela pode enviar DT1 espontâneos
   (verificar). Se não enviar, oferecer "Recarregar" e/ou um polling leve.

**Aceite:** mudar Drive no app altera o som em tempo real; trocar de patch no app troca na pedaleira;
gravar num slot de usuário funciona e sobrevive a desligar/ligar.

### Fase 4: workbench (UI)

1. Layout: activity bar (Patches, Biblioteca, MIDI), sidebar, área de editor, painel inferior (monitor MIDI), status bar
   (status de conexão + patch atual).
2. `contrib/patchList`: lista de patches de usuário/preset; clique seleciona e duplo clique renomeia.
3. `contrib/patchEditor`: cadeia de efeitos em blocos (on/off visível); ao clicar num bloco, abre o
   formulário gerado a partir de `gt1/model`.
4. `contrib/commands`: paleta de comandos + keybindings.
5. `contrib/midiMonitor`: hexa com direção, timestamp e decodificação (endereço/comando).
6. Tema escuro por padrão; usar variáveis CSS (`--gt1-*`) para permitir temas depois.

**Aceite:** todos os comandos P0 da seção 5 funcionam pela UI e pela paleta.

### Fase 5: biblioteca, backup e arquivos

1. Formato próprio `.gt1patch.json` (versão do schema + bytes brutos + valores decodificados).
2. Backup completo antes de **qualquer** escrita em lote (automático, em `~/.local/share/gt1-editor/backups/`).
3. Import/export `.tsl` se o formato for confirmado com arquivo real.

**Aceite:** backup → alterar patches → restaurar devolve o estado original, conferido byte a byte.

### Fase 6: empacotamento

1. `electron-builder`: AppImage e `pacman`.
2. Arquivo `.desktop`, ícone próprio (sem marca BOSS).
3. README com instalação e troubleshooting (permissões de áudio, `snd-usb-audio`).

**Aceite:** instalar o pacote no Omarchy, abrir pelo launcher e conectar na GT-1.

## 7. Riscos e mitigação

| Risco | Mitigação |
|---|---|
| Endereço errado corromper patches | Backup automático antes de escrever; escrever primeiro só na área temporária; `writeToUser` pede confirmação. |
| Model ID/mapa incompletos | Fase 0 antes de tudo; monitor MIDI; captura da Tone Studio em VM. |
| Rajadas de SysEx travarem a pedaleira | Fila serializada, intervalo entre mensagens, timeout + retry. |
| Módulo nativo `@julusian/midi` x versão do Electron | Usar `electron-rebuild`/prebuilds; fallback Web MIDI. |
| Licença GPL do FxFloorBoard | Usar como referência de dados, citar a fonte; se copiar código, o projeto precisa ser GPL. Decidir a licença na Fase 1. |

## 8. Regras para quem continuar (humano ou IA)

1. **Nunca invente endereços SysEx.** Todo endereço em `gt1/model` precisa ter fonte em
   `docs/protocol/gt1-address-map.md`. Se não houver fonte, marque `// UNVERIFIED` e não habilite a escrita.
2. **Não grave em slots de usuário sem backup** e sem confirmação explícita do dono da pedaleira.
3. Respeite as camadas da seção 4.1 e mantenha o lint passando.
4. Escreva testes para tudo em `base/` e `platform/roland`.
5. Ao terminar uma tarefa, atualize `docs/PROGRESSO.md` (o que foi feito, o que foi descoberto, próximos passos).
6. Decisões novas ou mudanças neste plano: registre no fim deste arquivo, em "Registro de decisões".

## 9. Registro de decisões

- 2026-12-06: plano inicial criado. Stack Electron + TS, arquitetura em camadas inspirada no VS Code,
  MIDI no main via `@julusian/midi`.
- 2026-12-06: **MIDI via ALSA rawmidi** (`/dev/snd/midiC*D*`) no processo main, em vez de `@julusian/midi`.
  Motivo: dispensa módulo nativo e rebuild para o Electron; o alvo é só Linux. Leitura não bloqueante com polling de 4 ms.
- 2026-12-06: **Electron 41.10.7** fixado (pedido do dono). Binário instalado por `scripts/install-electron.sh`, que confere o SHA256 oficial.
- 2026-12-06: **UI em TypeScript + DOM/SVG puro**, sem framework. Linguagem visual a partir de `referencias/`
  (painéis creme, knobs com escala, cartões estilo OP-1, tipografia Space Grotesk + Barlow Condensed, acento laranja).
- 2026-12-06: DI (`platform/instantiation`) e IPC genérico ficaram para depois: o v0.1 tem um único serviço e um contrato IPC tipado
  (`platform/device/common/device.ts`). Introduzir o container quando houver o segundo serviço.
- 2026-12-06: **Troca de stack: Qt Quick (QML) + C++20 com RtMidi**, multiplataforma (Linux, Windows, macOS), pedido do dono.
  Motivos: interface desenhada pelo próprio Qt (idêntica nos 3 sistemas), leve em máquina antiga, sem Node/Chromium.
  As falhas vistas eram do Node 26 (SIGILL nesta CPU) e de um encerramento forçado, não do app; mesmo assim o Electron era pesado.
  Build com qmake6 (convenção dos apps do Omarchy, funciona nos 3 sistemas). RtMidi 6.0.0 incluído em `third_party/`.
  Integrações do Omarchy (acento do tema, idioma, arredondamento) são opcionais, com padrão fora dele (laranja, idioma do sistema).
  Arquitetura: `src/core` → `src/platform` → `src/app` → `src/qml`. Protótipo Electron movido para `prototypes/electron/`.
- 2026-12-06: Com RtMidi (ALSA sequencer) várias instâncias podem usar a GT-1 ao mesmo tempo; o problema de "porta ocupada" do rawmidi deixou de existir.
- **2026-12-06: v0.3.** IDs da cadeia: vale a fonte S2 (lida da GT-1 em `60 00 07 20`). Presets são salvos em `.tsl`; o envio à pedaleira fica para depois, só na área temporária, com backup e confirmação. Ilustrações só próprias (sem fotos de produtos). Licença GPL-3.0-or-later. Idiomas: en, pt-BR, fr, de, es, it.
