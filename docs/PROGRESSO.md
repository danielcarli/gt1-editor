# Progresso

Fase atual: **v0.3: editor de presets, presets sugeridos, ajuda, 6 idiomas, lista de patches da GT-1 e gravação em slot de usuário.** Falta testar a primeira gravação na pedaleira real.

## Log

### 2026-12-06
- Plano criado (`docs/PLANO.md`), junto com `AGENTS.md` e o esqueleto de `docs/protocol/`.
- Ambiente: Omarchy (Arch), Node v26.14.0, npm 11.21.3.
- A GT-1 não estava conectada; `amidi -l` vazio. A Fase 0 precisa da pedaleira ligada por USB.

- GT-1 conectada: `hw:1,0,0`, USB `0582:01d6`.
- Identity Reply recebido. **Device ID `00`** (não `10`) e **model ID `00 00 00 30`** confirmados.
- RQ1 de 16 bytes respondido em `10 00 00 00`, `20 00 00 00` e `60 00 00 00` (nomes de patch). Capturas em `docs/protocol/captures/2026-12-06-fase0.md`; script `scripts/rq1.sh` (só leitura).

- `60 00 00 00` respondeu "TWEED CLEAN" enquanto o visor mostrava TWEED CLEAN: forte candidato a patch temporário.
- **App v0.1 (primeira versão da interface):**
  - Scaffold: electron-vite 6, **Electron 41.10.7** (pedido do dono), TypeScript strict, ESLint com regras de camadas, Vitest (17 testes).
  - MIDI: transporte ALSA rawmidi direto em `/dev/snd/midiC*D*`, sem módulo nativo (ver Registro de decisões).
    Pegadinha resolvida: o ALSA só liga a entrada USB-MIDI na primeira leitura; sem ler antes de escrever, a primeira resposta se perdia.
  - Protocolo: `platform/roland` (RQ1/DT1, checksum, endereços 7 bits), parser de stream MIDI, testes com as capturas reais.
  - `Gt1DeviceService`: hotplug (varredura a cada 2 s), Identity Request, leitura do nome do patch, polling de 1 s, monitor MIDI. **Só leitura:** nunca envia DT1.
  - UI baseada nas imagens de `referencias/`: cadeia de sinal em cartões, cada bloco desenhado como hardware (cabeçote, pedal, eco de fita, matriz de reverb, curva de EQ, curva de gate, fader de volume), leitura grande do valor, monitor MIDI.
  - Os knobs editam **apenas localmente**: nenhum parâmetro tem endereço confirmado. A aparência do cabeçote (tweed/black/stack) sai do nome do patch até o tipo de preamp ser mapeado.
- Ambiente: o `install.js` do pacote `electron` cai com SIGILL (Node 26 + CPU Ivy Bridge). Use `npm install --ignore-scripts && npm run setup:electron`.

### 2026-12-06 (tarde): troca para Qt
- Confirmado com a pedaleira: `60 00 00 00` acompanha o patch atual (TWEED CLEAN → "Like a Stone 1" ao trocar na GT-1).
- **Nova stack: Qt Quick + C++20 + RtMidi** (ver PLANO, Registro de decisões). Protótipo Electron em `prototypes/electron/`.
- Portado: protocolo Roland, serviço do dispositivo (hotplug, identificação, leitura do nome, polling, fila de pedidos), monitor MIDI, todos os visuais (cabeçote, pedais, fita, reverb, EQ, gate, volume), knobs e faders, painel de valor, layout que se adapta à meia tela.
- Testes Qt: 21 passando (`bin/test`), incluindo pedaleira simulada com as capturas reais e remontagem de respostas divididas.
- Verificado com a GT-1 real pelo modo `--screenshot` (offscreen): conecta, identifica e mostra o patch.
- Integração Omarchy: acento do tema ao vivo, idioma (pt-BR), atalhos de teclado (`?` mostra todos).
- **Pesquisa do mapa de endereços concluída (rascunho, nada confirmado no hardware ainda):** `docs/protocol/research/gt1-map-draft.md`.
  Fontes: GT-1 FxFloorBoard (GPL; cabeçalho do `midi.xml` diz "All rights reserved": usar só como fatos, com fonte), Open GT-1 Web Editor (AGPL), manuais oficiais da BOSS.
  Cobre: layout da memória (temp `60 00…`, 99 usuários em `10 nn…`, 99 presets em `20 nn…`), gravação (`7F 00 00 01` modo editor + `7F 00 01 04`), seleção de patch (`00 01 00 00`), cadeia (`60 00 07 20`, 20 bytes), todos os parâmetros e tipos, formato `.tsl`.
  Contradições a testar (§8 e §10 do rascunho): IDs da cadeia (fontes divergem em 9 de 20), numeração na troca de patch, bloco `60 00 11 xx`, foot volume.
  Scripts de extração em `docs/protocol/research/tools/`.

### 2026-12-06 (noite)
- Cadeia de sinal: botão `?` em cada bloco. Passar o mouse mostra o que o bloco é e para que serve; clicar deixa o balão aberto (Esc ou clique fora fecha). Textos em `ChainTile.qml`, traduzidos em `pt-BR.json`.

### 2026-12-06 (v0.3)
- **Cadeia lida da GT-1 (só leitura):** RQ1 em `60 00 07 20` (20 bytes) com o patch "ROUND & ROUND" devolveu `[0,1,4,8,10,14,17,11,15,2,13,5,7,6,12,9,18,3,19,16]`. Bate com os IDs da fonte S2 do rascunho (0 COMP, 2 PREAMP A, 15 OD/DS…). Falta conferir a ordem na tela MEMORY EDIT.
- **Tabelas de dados** geradas do rascunho por `scripts/gen-params.py` e `scripts/gen-blocks.py`: `src/data/params.json` (925 parâmetros, faixas e nomes de valores) e `src/data/blocks.json` (13 blocos, 108 tipos).
- **Editor de presets** (`gt1::Patch`, `PatchModel`): novo, abrir e salvar `.tsl` (formato do BOSS Tone Studio, ida e volta testada), nome de 16 caracteres, escolher o tipo de cada bloco, parâmetros com valores reais, arrastar blocos na cadeia (`{` `}` no teclado). **Nada é enviado à pedaleira.**
- **Ajuda** (aba e `F1`): os 125 tipos da GT-1 (amps, caixas, drives, efeitos…) com ilustração própria, o equipamento real que inspirou cada um e textos curtos: o que é, quando usar, como soa (`src/data/gear.json`). O `?` aparece também no seletor de tipo.
- **Presets sugeridos** (aba): 44 clássicos de rock e pop com guitarrista, equipamento original, cadeia sugerida na GT-1, dica e fontes; "Abrir no editor" monta o patch (`src/data/presets.json`).
- **Idiomas:** inglês, português, francês, alemão, espanhol e italiano (`src/i18n/*.json`, também no `.desktop`). Segue o idioma do Omarchy.
- **Licença:** GPL-3.0-or-later (`LICENSE`, PKGBUILD, README, NOTICE).
- Testes: 30 passando.
- Ressalvas: algumas URLs de fonte foram montadas por padrão e não abertas; atribuições de equipamento marcadas "reportedly" não são confirmadas; as receitas brasileiras foram feitas de ouvido; as traduções não foram revisadas por nativos; os campos de equipamento dos presets (guitarra, amp, efeitos) estão só em inglês.

### 2026-12-06 (gravação na GT-1)
- **Leituras na pedaleira (só leitura)**, em `docs/protocol/captures/2026-12-06-patch-memory.md`:
  - Os 99 nomes de usuário foram lidos.
  - O patch completo tem 2202 posições, de `60 00 00 00` a `11 19`, em respostas de até 241 bytes.
  - O temporário é igual ao slot selecionado.
  - Os 925 parâmetros estão dentro da faixa.
- **Barra lateral:** os patches U01–U99 aparecem com o nome, e o que está tocando fica destacado. Clicar abre o patch no editor.
- **Gravar na GT-1…:**
  - Escolher o slot e confirmar ("Substituir U12 · NOME").
  - Antes de gravar, backup do slot em `~/.local/share/gt1-editor/backups/` (`.tsl` e `.bin`).
  - Depois: modo editor, patch no temporário, `patch_write`, releitura do slot e comparação byte a byte, modo editor desligado.
  - Os bytes que o editor não conhece são mantidos como estavam no slot.
  - Os patches P não são oferecidos.
- Fila MIDI: 50 ms entre mensagens (fonte S2). Os nomes são lidos um por vez e a leitura para na primeira falha.
- Testes: 37 passando. Incluem uma GT-1 simulada com memória e o U01 real: ler e reescrever não muda nenhum byte; gravar com backup; falha detectada quando a pedaleira não grava.

### 2026-12-06 (correções da gravação e presets)
- **Diagnóstico da primeira gravação real (U01):** a gravação chegou, mas 153 valores do "patch novo" não foram aceitos pela GT-1, e a conferência acusou diferença. Detalhes em `docs/protocol/captures/2026-12-06-patch-memory.md`. O U01 tem backup.
- **Restaurar backup:**
  - "Restaurar backup…" na barra lateral, ou "Desfazer" logo depois de gravar.
  - Grava o `.bin` de volta byte a byte, com confirmação e novo backup antes.
- **Patch novo a partir de um patch real da GT-1** (`src/data/base-patch.bin`, o U01 de fábrica lido hoje). Os presets sugeridos usam a mesma base.
- **Gravação em 3 passos:**
  1. Enviar para o temporário e reler o que a GT-1 aceitou.
  2. `patch_write` no slot.
  3. Conferir o slot contra o que foi aceito, ignorando o FV level (hipótese: segue o pedal).
  - Os parâmetros que a GT-1 ajustou aparecem na tela.
- **Presets revisados para a GT-1:** a checagem das receitas confere tipos, nomes (16 caracteres ASCII), blocos repetidos e se cada valor cabe na faixa da GT-1. Os 44 presets passam (692 valores). Agora é teste.
- Correção: cor do texto dos pedais (`Stompbox.qml`, erro de `slice` no log).
- Testes: 41 passando.

### 2026-12-06 (nomes e restauração)
- **Restauração confirmada na GT-1:** o U01 voltou a ser "70s US HARD ROCK", idêntico byte a byte ao backup (lido depois pelo sequenciador ALSA).
- Nomes de patch: o editor não converte mais para maiúsculas, porque a GT-1 aceita minúsculas (ASCII `20`–`7D`, ex.: U03 "Like a Stone 1"). Acentos continuam virando `?`.
- Corrigido o binding loop do diálogo "Descartar alterações?".
- Testes: 42 passando.

### 2026-12-06 (nomes sem acento)
- Nomes de patch: os acentos viram a letra simples ("á" → "a", "ç" → "c", "Ñ" → "N", "ß" → "ss"), aspas curvas e travessões viram ASCII, e o que sobra vira "?" (`Patch::toDisplayAscii`). O campo de nome converte enquanto você digita.
- O que a GT-1 também mostra (nomes de patch, tipos, parâmetros) nunca tem acento nem é traduzido, para as duas telas ficarem iguais. Verificado nos dados: 0 caracteres fora do ASCII.
- Presets sugeridos: o detalhe mostra "Na GT-1: NOME", exatamente como no visor.
- Ajuda: nova seção "Nomes na GT-1", com exemplos calculados pela mesma função do editor.
- Testes: 42 passando.

### 2026-12-06 (GitHub)
- Repositório público: https://github.com/danielcarli/gt1-editor (branch `main`). `referencias/` e `prototypes/` ficam fora (`.gitignore`).
- CI (`.github/workflows/build.yml`): compila e testa em Linux, Windows e macOS e gera pacotes (`.tar.gz`, `.zip`, `.dmg`) como artefatos. A primeira execução no macOS falhou porque a imagem `macos-14` saiu do GitHub; trocada por `macos-latest`.
- CI verde nas três plataformas (run 47687846015). Duas correções só para macOS, ambas causadas pelo Qt 6.8.3 com o Xcode 26 do `macos-latest`:
  - `qyieldcpu.h` chama `__yield()` sem incluir `<arm_acle.h>`: o `gt1-core.pri` força a inclusão de `src/platform/macos_arm_acle.h` (só no `macx`, e o cabeçalho só inclui `arm_acle.h` em ARM).
  - O SDK do macOS 26 não tem mais `AGL.framework`: o workflow tira `-framework AGL` dos mkspecs e `.prl` do Qt instalado no runner. Quem compilar localmente no macOS com Xcode 26 precisa fazer o mesmo, ou usar um Qt mais novo.

### 2026-12-06 (repertório, 140 presets novos, pacotes)
- **Presets:** 184 no total. Os 44 clássicos continuam; entraram o top 100 mundial (`collection: "world100"`) e o top 40 do Brasil (`"br40"`), escolhidos pelo projeto sem repetir os clássicos. Cada receita diz na dica o que foi simplificado (violão, teclados, duas guitarras, Leslie, talk box, afinações). Equipamento sem fonte está marcado "reportedly"/"unconfirmed"; as brasileiras foram montadas de ouvido. As fontes (Wikipedia) foram abertas e responderam.
- `tools/presetcheck`: valida receitas com o mesmo `Patch::recipeProblems` do editor (`check arquivo.json`) e lista tipos e parâmetros que as receitas podem usar (`vocab`). Os 184 passam.
- **Repertório** (aba nova, `SetList` + `SetListPage.qml`): até 99 presets em ordem, começando no slot escolhido, guardado em `setlist.json` na pasta de dados do app. `PedalSlots::writeRecipes` grava em sequência usando o mesmo `store()` da gravação simples: backup de cada slot (`.tsl` + `.bin`), gravação e conferência. Para no primeiro erro e pode ser interrompido depois do slot atual. A confirmação lista slot por slot o que sai e o que entra e exige marcar "Entendo…". **Ainda não foi testado na pedaleira real.**
- Presets sugeridos: filtro por coleção, botão "Pôr no repertório" e o slot de cada música do repertório no cartão.
- Diálogos mostram a pasta de backup com `~` no lugar da pasta pessoal.
- **Pacotes (CI):** instalador do Windows (Inno Setup, por usuário, 6 idiomas, runtime do MSVC junto), `.deb` e `.rpm` com o Qt dentro de `/opt/gt1-editor` (linuxdeploy + nfpm, compilados no Ubuntu 22.04), testados por instalação em Ubuntu 22.04/24.04, Debian 12, Fedora 41 e openSUSE Tumbleweed. Tag `v*` cria a Release com nomes fixos. `packaging/aur/PKGBUILD` compila a tag para o AUR (publicação depende da conta do dono, ver `packaging/aur/README.md`).
- README com tabela de instalação e o fluxo de uso em 7 capturas (`docs/screenshots/`, geradas com `--screenshot`, `--setlist` e `--dialog setlist|collection:…`).
- Testes: 46 passando (4 novos: repertório em ordem, parar no erro, interromper, guardar a lista).

### 2026-12-06 (top 10 por país)
- 40 presets novos: top 10 da França (`fr10`), Alemanha (`de10`), Espanha (`es10`) e Itália (`it10`), os países dos idiomas do editor além do inglês e do Brasil. Lista aprovada pelo dono antes. Total: 224, todos passando no `presetcheck`. Mesmas regras: simplificações na dica, equipamento sem fonte marcado, receitas de ouvido.
- Filtros por país nas abas de presets e de repertório; 9 gêneros novos traduzidos.
- Pacotes Linux corrigidos no CI: o nfpm não expande variáveis nos caminhos (o `package.sh` preenche antes) e o `.rpm` depende das bibliotecas que o linuxdeploy deixa ao sistema, por soname. CI verde com instalação testada nas 5 distros (run 47692636115).

### 2026-12-06 (filtros e cartão do patch)
- Filtros dos presets reorganizados em duas linhas com rótulo: **País** (Internacional, Brasil, França, Alemanha, Espanha, Itália) e **Gênero** em 6 famílias; a família escolhida abre uma linha com os gêneros dela. Cada chip mostra quantos presets tem, levando em conta os outros filtros, e há "Limpar filtros". Os clássicos ganharam `region` (os 4 brasileiros em `br`). O repertório filtra por país.
- Desempenho: `library.presets` converte todos os presets do C++ a cada leitura; as páginas guardam a lista uma vez (`all`). Sem isso, as contagens travavam a interface.
- Cartão "Na GT-1 agora": o nome grande continua igual e ganhou uma linha embaixo com o nome inteiro (até 16 caracteres).
- `--offline`: o modo de screenshot não procura a GT-1, para as imagens do README não mostrarem os patches do dono.

### 2026-12-06 (ajuda com os desenhos do editor)
- Botão "?": o cartão parava de piscar. Ele fica aberto enquanto o mouse está no "?" ou no cartão, fecha depois de 250 ms e abre embaixo, em cima ou ao lado do "?", nunca por cima dele.
- A ajuda usa os mesmos desenhos do editor (amp, pedal, tape echo, reverb, EQ, gate, volume): `visuals/BlockVisual.qml` escolhe o desenho e `GearPicture.qml` monta uma prévia num `PatchModel` próprio (registrado no QML como `Gt1Editor.PatchModel`). Knobs, faders e desenhos leem `source` em vez do `patch` global. As caixas e o send/return, que não têm desenho de bloco, continuam com `GearArt`.
- `--dialog help:<categoria>,<tipo>` para screenshots da ajuda.

### 2026-12-06 (atualização pelo próprio app)
- A versão no rodapé é um botão: abre um painel que consulta a última release no GitHub (`Updater`, em `src/app`, QtNetwork). Só consulta quando o usuário clica.
- "Atualizar" baixa o pacote do sistema e instala: Windows roda o instalador em modo silencioso e o editor reabre (entrada `Check: WizardSilent` no `.iss`); `.deb`/`.rpm` em `/opt/gt1-editor` instalam via `pkexec` (apt-get, dnf ou zypper) e oferecem "Reiniciar"; macOS abre o `.dmg`. AUR, `.zip` e compilado do código: abre a página da versão.
- Sem release publicada a API responde 404: o painel diz que nenhuma versão foi publicada.
- Os logs do QML vão para o journald; para ver no terminal use `QT_FORCE_STDERR_LOGGING=1`.

### 2026-12-06 (README em 6 idiomas)
- README reescrito com a origem do projeto, destaques e objetivo (outros modelos BOSS dependem de acesso ao equipamento), em `README.md` (inglês, o padrão no GitHub), `README.pt-BR.md` e `README.fr/de/es/it.md`, com links entre eles.
- Prints em cada idioma em `docs/screenshots/<idioma>/`, gerados por `bin/screenshots` (`--language` novo no modo de screenshot; repertório e filtro com músicas do país de cada idioma).

### 2026-12-06 (trocar de patch na pedaleira)
- Trocar o patch na GT-1 carrega esse patch no editor. Com alterações não salvas, o editor pergunta antes: Salvar (depois carrega), Não salvar ou Cancelar.
- `Gt1Device::patchSelected()` sai num Program Change, no número do patch em modo editor ou num nome novo visto pelo polling. Não sai enquanto o editor grava (`m_writing`), porque a gravação passa pelo buffer de edição. `PedalSlots::openCurrent()` lê o buffer de edição (TEMP).
- A janela de alterações não salvas (`SaveChangesDialog.qml`) ganhou "Salvar" e o estilo das outras janelas; vale também para abrir arquivo, preset sugerido ou slot.
- Testes: `loadsThePatchTheUnitSwitchedTo` e `writingIsNotASwitchOfPatch` (o `FakeMidiBackend` ganhou `push()` para mensagens que a pedaleira manda sozinha).

### 2026-12-06 (clicar num slot troca a pedaleira)
- Clicar num patch de usuário abre no editor e troca a GT-1 para o mesmo slot: modo editor, DT1 `00 01 00 00` = número do slot (fonte S2, "verified"), modo editor desligado. Depois relê o número e o nome tocando agora e só dá certo se baterem com o slot (S1 numera diferente; a checagem pega isso). Não grava nada.
- O eco da própria troca não conta como troca feita no pedal (`m_selecting`).
- Confirmado na GT-1 real (U22 → U02 → U22): `docs/protocol/captures/2026-12-06-select-patch.md`.

### 2026-12-06 (abertura mais rápida, splash e cópia única)
- As abas Presets, Repertório e Ajuda são criadas na primeira vez que abrem (`Loader`): o primeiro quadro caiu de ~3,1 s para ~2,1 s (medido offscreen; na tela, ~1,75 s). Pré-compilar o QML (`qtquickcompiler`) não mudou nada e ficou desligado.
- Splash (`src/app/splash.*`): janela pintada com QPainter, sem QML, com "GT-1 Editor carregando…" traduzido; aparece ~0,5 s depois do clique e fecha no primeiro quadro da janela principal. Tamanho fixo, então o Hyprland a deixa flutuando.
- Cópia única: `QLocalServer` "gt1-editor-<usuário>". Abrir de novo traz a janela aberta para a frente e sai (~0,5 s). O modo de screenshot ignora isso.

### 2026-12-06 (slot no cartão "Na GT-1 agora")
- O cartão mostra o slot tocando (U22, P05) em cima do nome, no tamanho do nome grande, e o nome completo embaixo.
- `Gt1Device::patchSlot`: lê `00 01 00 00` quando o patch muda (nome novo, Program Change ou número em modo editor). Na GT-1 real, sem modo editor a leitura não tem resposta; com ele, responde. Então o modo editor liga só durante a leitura e desliga em seguida, também quando não há resposta. Nada além do modo editor é enviado; os testes conferem.

### 2026-12-06 (troca na pedaleira aparece logo depois de abrir; v0.3.1)
- A primeira troca de patch depois de abrir demorava uns 4 s: a checagem do patch (a cada 1 s) esperava a leitura dos 99 nomes (~4,1 s medidos na GT-1 real). Agora ela entra na fila entre um nome e outro; só é pulada se a anterior ainda não voltou ou durante gravação/troca. Teste `pollsWhileReadingTheNames`.
- Modo editor com contagem de uso (`editorModeOn/Off`): gravação, troca de patch e leitura do número pedem e devolvem; liga com o primeiro e desliga com o último, sem um desligar no meio do outro.
- Versão 0.3.1 (splash, abertura mais rápida, cópia única, troca de patch nos dois sentidos, slot no cartão).

### 2026-12-06 (créditos)
- Seção "Créditos" na aba Ajuda (e link no rodapé): idealizador Daniel Michelon De Carli (guitarrista, designer, arquiteto e cientista da computação), o texto da motivação do README, componentes usados (Qt, RtMidi, fontes, classes do Omacut/Monologue, FxFloorBoard como fonte de protocolo), licença e link para o código. Traduzida nos 6 idiomas.

### 2026-12-07 (abas sem travar; Créditos em aba própria)
- Presets sugeridos, Repertório, Ajuda e Créditos travavam no primeiro clique porque a página era montada nesse momento. Agora (`PageLoader.qml`) elas são montadas em segundo plano, uma por vez, 0,6 s depois que a janela aparece, em pedaços entre quadros; se a aba for aberta antes, ela termina na hora. Em screenshots continua síncrono, para os ganchos de `--dialog`.
- A Ajuda lia `library.gear` (conversão da lista inteira) umas 25 vezes ao abrir; agora lê uma vez. Pior pausa medida durante a montagem: 368 → ~200 ms (offscreen, software).
- Créditos saíram da Ajuda e viraram a aba "Créditos" (`CreditsPage.qml`), ao lado de Ajuda; o link do rodapé abre essa aba.
- Versão 0.3.2.

### 2026-12-07 (GT-1 não era encontrada no Windows)
- No Windows o editor ficava em "Procurando a GT-1" mesmo com o driver instalado. O RtMidi (WinMM) acrescenta o índice ao nome da porta, e entrada e saída têm índices diferentes ("GT-1 0" e "GT-1 1", porque a saída 0 é o GS Wavetable Synth); o pareamento por nome falhava. `RtMidiBackend::pairKey` agora tira também esse número final. Teste `pairsTheInputAndOutputOfAPort`. Falta o dono confirmar na GT-1 real com Windows 11.
- Driver no Windows 11: o `RDWM1178.sys` antigo é bloqueado pela Integridade da memória; o driver GT-1 Ver.1.0.1 (Windows 10/11) do site da BOSS instalou sem aviso na máquina do dono.
- CI: a saída dos testes no Windows agora aparece no log (`-o results.txt,txt` + `type`).
- Resposta atrasada do número do patch (leitura que estourou o tempo) não conta mais como troca: só um número diferente do conhecido. Teste `aLateNumberIsNotASwitch`.
- Versão 0.3.3.

### 2026-12-07 (repertório lido da GT-1)
- Em um computador sem repertório (outro computador, instalação nova), o editor monta o repertório sozinho na primeira vez que lê os nomes da GT-1: U01 a U99. Nome igual ao `patchName` de um preset (comparado como a pedaleira mostra: ASCII, sem caixa) vira o preset, com o rótulo "gt1-editor preset"; os outros viram "Custom". Com repertório já montado, nada muda sozinho: o botão "Ler da GT-1" substitui depois de confirmar. Nada é gravado na pedaleira.
- Entrada Custom (`custom:<nome>` em `SetList`) = slot que fica como está: `PedalSlots::writeRecipes` aceita receita vazia e pula o slot (sem backup, sem gravar). Música nova entra no primeiro Custom depois do último preset, para a lista continuar com 99. "×" remove pela posição (`removeAt`).
- Cada preset mostra "já está na GT-1" quando o slot tem o mesmo nome. Testes `readsTheSetListFromTheUnit` e `skipsTheCustomSlotsOfASetList`. `--setlist` aceita `custom:NOME`.
- Falta: o dono confirmar na GT-1 real (abrir com repertório vazio).
- Versão 0.3.4.

### 2026-12-07 (janela travando logo depois de abrir, sobretudo no Windows)
- Medido (offscreen, contando pausas do laço de eventos acima de 80 ms): uns 4 s seguidos de pausas de ~170 ms logo depois de a janela aparecer, durante a montagem da Ajuda em segundo plano (`PageLoader` não fatia a pintura).
- Causa principal: todo `Canvas` (botões, grade do amp, desenhos dos tipos) rasterizava na thread da interface; os cartões da Ajuda desenham o bloco inteiro em tamanho natural. Agora todo `Canvas` usa `renderStrategy: Canvas.Threaded`. Resultado: 23 pausas / ~4 s → 1 pausa de ~115 ms. Screenshots idênticas.
- `HelpButton` montava o Popup com o GearCard inteiro para cada "?" (dezenas na janela, um por preset na lista) mesmo sem ser aberto; agora monta na primeira vez que o mouse passa ou clica.
- `Patch::initial()` era reconstruído a cada parâmetro (valor padrão em `PatchModel::paramInfo`); agora é montado uma vez.
- Falta o dono confirmar no Windows.
- Versão 0.3.5.

### 2026-12-07 (todas as abas montadas atrás da splash)
- A pedido do dono, as abas não são mais montadas em segundo plano depois que a janela aparece (era quando a janela travava). `PageLoader` agora monta todas na carga, de forma síncrona, antes da janela aparecer.
- A splash fica na frente (sempre no topo) até a interface assentar: 300 ms seguidos sem o laço de eventos parar mais de 60 ms, ou 6 s no máximo. Os primeiros quadros ainda pintam todas as páginas (~0,6 s de pausas), agora escondidos pela splash.
- Medido (offscreen): carga de ~1,5 s + ~1,8 s de splash até assentar; depois disso nenhuma pausa acima de 80 ms. Antes: splash de ~1,5 s e ~4 s de travadas com a janela já aberta.
- Versão 0.3.6.

### 2026-12-07 (Meus presets, splash animada, sliders arrastáveis)
- **Meus presets:** no editor, "Salvar em Meus presets…" (Ctrl+B) guarda o patch inteiro (todos os parâmetros, via `toTslParams`) com nome e notas em `user-presets.json`, na pasta de dados do app (`UserPresets`, em `src/app`). Se o patch veio de um preset do usuário, a janela oferece substituí-lo ou salvar como novo; depois disso Ctrl+S também atualiza esse preset.
- A aba "Presets sugeridos" virou "Presets", com duas áreas: Sugeridos e Meus presets. Em Meus presets: busca por nome e notas, cadeia com os valores na ordem do bloco, abrir no editor, pôr no repertório, editar nome e notas, excluir (com confirmação; sai também do repertório).
- Receita com `tsl` (`Patch::fromRecipe`) é o patch salvo inteiro; os ids `user:<hex>` entram no repertório e na gravação em lote como os sugeridos, e a leitura do repertório da GT-1 reconhece os nomes deles. Teste `keepsTheOwnersPresets`.
- **Splash animada:** as três barrinhas acendem uma a uma, ficam acesas, apagam uma a uma, em ciclo de 2,4 s (`Splash::barLevel`), até a interface assentar.
- Para a animação não congelar, `main.cpp` não usa mais `engine.load()`: o QML compila fora da thread principal, a janela é criada escondida e as páginas (`PageLoader`, agora assíncrono) são montadas em fatias de ~12 ms; a janela só aparece com tudo pronto. Criar a raiz de forma assíncrona deixava a janela vazia, por isso só as páginas são fatiadas.
- Causa da maior parte da demora ao abrir: `Library::presets()`/`gear()` convertiam a lista inteira a cada acesso por índice do QML (O(n²) ao filtrar). Agora as listas são convertidas uma vez por idioma. Medido (offscreen, container Debian/Qt 6.8.2): compilação ~30 ms, janela ~50 ms, páginas ~90 ms em fatias de no máximo 15 ms (antes ~1,5 s de bloqueio).
- **Sliders arrastáveis:** cada parâmetro da lista à direita do editor tem uma bolinha; clicar na barra leva ao valor, arrastar ajusta, duplo clique volta ao padrão. O slider clicado recebe o teclado e as setas funcionam como nos knobs (Shift ×10, Home/End). A lista não é mais recriada a cada valor (o arraste quebrava).
- `--dialog mypresets` e `--dialog saveuserpreset` para screenshots.
- Falta: o dono testar no Windows (abertura, splash, Meus presets) e refazer os prints do README (`bin/screenshots`; a aba agora se chama "Presets").

### 2026-12-07 (build nativo no Windows; preset do usuário salvo várias vezes)
- Scripts de Windows: `binuild.ps1`, `bin	est.ps1` e `binun.ps1` (configuração em `bin\env.ps1`), com Qt 6.8.3 MinGW e MinGW 13.1 instalados por `aqtinstall` em `D:\Qt` (ou `GT1_QT_DIR` / `GT1_MINGW_DIR`). Na máquina do dono: build sem avisos, 58 testes passando, editor abrindo e conectando na GT-1 real (confirma o pareamento de portas no Windows 11). O CI continua com MSVC.
- "Salvar em Meus presets" criava vários presets iguais: a janela continuava aceitando Enter e cliques enquanto fechava (animação), e cada um salvava de novo como preset novo. Agora ela aceita uma vez por abertura (`accepted`); Ctrl+B não repete com a tecla segurada nem reabre a janela aberta. Reproduzido com 3 Enters seguidos: antes 3 presets, depois 1.
- Versão 0.4.0.

### 2026-12-08 (troca de patch avisada duas vezes)
- O CI do Windows falhou na v0.4.0 em `loadsThePatchTheUnitSwitchedTo` (2 avisos de troca em vez de 1). Causa, antiga: o polling do nome podia notar o patch novo antes de o Program Change ser tratado, e o Program Change contava como outra troca; no app, o patch carregaria duas vezes. Agora um anúncio (Program Change ou número) que chega logo depois de o polling já ter avisado, com o mesmo nome, é a mesma troca (`m_pollReported`, janela de 2 pollings, mínimo 500 ms). Teste `aSwitchThePollSawFirstIsReportedOnce`.
- `--screenshot` travava no Windows (e a etapa do CI que abre o app empacotado falhava): sem splash, nada acordava a espera pela compilação do QML em `main.cpp`. Um timer de 10 ms acorda essa espera.
- Versão 0.4.1 (a tag v0.4.0 ficou sem release: o CI do Windows falhou nela).

### 2026-12-08 (confirmado pelo dono no Windows 11)
- Abertura: na v0.4.1 a splash aparece logo e a janela não trava mais ao iniciar (na 0.3.6 a splash demorava e a interface travava logo depois de abrir). Fecha a pendência das versões 0.3.5 e 0.3.6.
- A GT-1 real é encontrada e conecta no Windows 11 ("Conectada · Porta GT-1 0", repertório lido da pedaleira): confirma a correção do pareamento de portas de 7 dez.

### 2026-12-08 (aba Meus presets; importar e exportar .tsl)
- "Meus presets" virou uma aba própria, entre "Editor" e "Presets" (com a contagem no rótulo). A aba "Presets" ficou só com os sugeridos; a troca "Sugeridos / Meus" saiu. As duas abas usam o mesmo `PresetsPage.qml` (`source: "mine"` ou `"suggested"`).
- Importar e exportar no formato da BOSS (`.tsl` do BOSS TONE STUDIO, o mesmo de Abrir/Salvar do editor), em `UserPresets`:
  - "Importar…": um ou mais arquivos; cada patch do arquivo (um patch ou um live set inteiro) vira um preset com o nome do patch e a nota "Importado de <arquivo>", na ordem do arquivo.
  - "Exportar…" (no painel do preset): um `.tsl` com aquele patch.
  - "Exportar todos…": um `.tsl` (live set) com todos, na ordem da lista.
  - O `.tsl` guarda só o nome do patch (16 caracteres): o título e as notas do preset não vão no arquivo.
  - Arquivo que não é da GT-1 não acrescenta nada e o motivo aparece em vermelho acima da lista.
- Teste `importsAndExportsTslFiles` (60 testes passando no Windows). Gancho de screenshot `--dialog import:<arquivo.tsl>`; `--tab mine`.
- Conferido por screenshot (importação de um `.tsl` com 2 patches, erro de arquivo inexistente, janela estreita). As janelas de arquivo do sistema não foram clicadas: falta o dono testar, e abrir um `.tsl` exportado no BOSS TONE STUDIO.
- O dono informou que a gravação do repertório na GT-1 real (2 ou 3 músicas) já foi testada. O teste de gravação de um patch só, pelo "Gravar na GT-1", continua na lista.
- Não publicado: sem versão nova nem commit ainda.

### 2026-12-08 (teclado e leitor de telas)
- **Abas pelo teclado, como num navegador:** Ctrl+Tab / Ctrl+Shift+Tab e Ctrl+PgDn / Ctrl+PgUp (próxima / anterior), Ctrl+1 a Ctrl+8 (aba direta), Ctrl+9 (última).
- **Tudo pelo teclado:** `Press.qml`, um item que vai dentro de cada controle desenhado (botão, chip, aba, linha de lista). Dá parada no Tab com um anel de foco, Enter/Espaço = clique, e papel, nome e estado para o leitor de telas. O controle continua com o próprio mouse e aparência.
  - Listas e grades (patches da GT-1, cartões de presets e da Ajuda, repertório, músicas para incluir, slots da gravação, tipos e opções): uma parada no Tab; setas, Home e End andam entre as linhas. O container declara `focusIndex` (o `currentIndex` das views do Qt leva o foco para o delegate, por isso não é usado).
  - Repertório: Alt+↑ / Alt+↓ movem a música, Delete tira. Os botões ↑ ↓ × da linha em foco também param no Tab (só os dela, para não somar 3 paradas por música); depois de mover, o foco fica no mesmo botão.
  - Seletores (tipo do bloco, parâmetros com opções): Enter abre, setas escolhem, Enter confirma, Esc fecha; o foco volta ao seletor.
  - Janelas: o foco entra na janela e fica nela. Na confirmação de gravação ele cai em "Voltar", nunca no botão que substitui o slot.
  - `KeyScroll.qml`: rolagem pelo teclado dos painéis só de texto (Créditos, detalhes).
  - Campos de texto param no Tab; nas notas, Tab sai do campo.
- **Leitor de telas:** controles com papel e nome (botão, caixa de seleção, caixa de combinação, item de lista, link), estado (marcado, selecionado) e, nos knobs e sliders, valor e faixa. Textos (títulos, descrições, detalhes do preset, status, janelas) expostos como texto; `SectionLabel` como título. Mudanças de conexão, status da pedaleira e resultado de importar/exportar são anunciados (`Accessible.announce`).
  - As abas são lidas como botões de opção marcados: no Windows o Qt só informa uma aba como selecionada enquanto ela tem o foco.
- **Como foi conferido (Windows 11):** teclas enviadas ao app de verdade e registro do item em foco: ordem completa do Tab nas seis abas, setas nas listas, mover e tirar música, seletores, janelas de salvar e de gravação (com a GT-1 ligada, sem gravar nada). A árvore de acessibilidade do Windows (UI Automation) foi lida por script: nomes, tipos, estados e valores aparecem.
- **Não conferido:** nenhum leitor de telas foi usado de fato (NVDA, Narrador): falta o dono testar. As descrições longas (texto de ajuda de cada bloco) vão como descrição do controle e não apareceram na leitura por script; o mesmo texto está no cartão que o "?" abre. As janelas de arquivo são as do sistema.
- Num teste de teclado, o Enter incluiu "Satisfaction" no repertório do dono, no lugar do slot U29 (mantido como está). Desfeito: o U29 voltou a ser slot mantido, com o nome lido da pedaleira ("RIPPIN'"). Os testes seguintes guardam e devolvem `setlist.json` e `user-presets.json`.
- 60 testes passando; ainda sem versão nova nem commit.

### 2026-12-08 (versão 0.5.0)
- Versão 0.5.0: aba Meus presets, importar/exportar `.tsl`, abas pelo teclado, tudo pelo teclado e leitor de telas.
- Prints do README refeitos nos 6 idiomas (a aba agora se chama "Presets") e um novo, `08-my-presets.png`. No Windows: `bin\screenshots.ps1` (usa as fontes do sistema para os símbolos; o `bin/screenshots` do Linux ganhou o mesmo print).
- README nos 6 idiomas: seção "Guardar os seus presets", atalhos novos e a nota de teclado e leitor de telas.

### 2026-12-08 (novos desenhos do reverb e do delay)
- Reverb: sai a matriz de pontos (`ReverbMatrix`) e entra `ReverbRoom`: o som sai de um ponto e se espalha em ondas. Pre Delay é o vazio antes da primeira onda, Time é até onde elas chegam (tique com o valor em segundos), E. Level é a força do traço e High Cut é a espessura (aberto = fino).
- Delay: saem os dois carretéis (`TapeEcho`) e entra `TapeLoop`: um laço de fita com as cabeças REC e PLAY. Time é a distância entre as cabeças, Feedback é a linha que volta da PLAY para a REC, e as repetições embaixo ficam afastadas pela mesma distância, com E. Level na intensidade.
- Mesmo painel, knobs e interface (`source`, `block`) de antes; a ajuda usa os mesmos desenhos. Os ícones pequenos da cadeia (`ChainIcon`) não mudaram.
- Capturas do README regeneradas nos 6 idiomas. `bin/test`: 60 testes passando.

### 2026-12-08 (versão 0.5.1)
- Versão 0.5.1: novos desenhos do reverb e do delay. Tag `v0.5.1`.

### 2026-12-08 (delay e reverb como aparelhos, versão 0.5.2)
- Delay e reverb passam a ser desenhados como aparelhos, do jeito do cabeçote do amp (`EffectUnit`, com `kind: "delay"` ou `"reverb"`): alça, gabinete, painel com jacks, knobs, LED e chave ON. No lugar da tela do alto-falante fica uma janela com o que o efeito faz: o laço de fita com REC e PLAY no delay, as ondas se espalhando no reverb.
- `TapeLoop` e `ReverbRoom` saíram; os desenhos deles foram para dentro da janela do `EffectUnit`. A chave ON do aparelho liga e desliga o bloco e é alcançável pelo teclado, como a do amp.
- Capturas do README regeneradas nos 6 idiomas. Versão 0.5.2, tag `v0.5.2`.

### 2026-12-09 (análise de desempenho e animações mais baratas)
- Medido no Windows (16 núcleos, sem a GT-1 ligada). Antes: parado procurando a pedaleira gastava 8 a 10% de um núcleo; com o delay ligado e à mostra, 8,5%; 315 a 320 MB de memória. A causa da CPU: três animações contínuas (ponto de "procurando", ponto "AO VIVO" com a pedaleira conectada, ponto que viaja no delay). Qualquer coisa que se move faz a janela inteira ser redesenhada, 60 vezes por segundo numa animação suave; o custo cai na proporção da taxa (medido: 60/s 9,5%, 30/s 5,2%, 20/s 4,2%, 12/s 2,6%, 6/s 1,7%, 2/s perto de 0). Um GIF animado teria o mesmo custo na mesma taxa.
- Corrigido: os dois pontos de estado piscam 2 vezes por segundo (`SlowBlink.qml`), parados com a janela minimizada ou escondida e nas capturas. O ponto do delay anda a 12 passos por segundo, por 4 s (ou duas viagens) depois que o delay aparece, é ligado ou muda de Time, e então para; nunca nos cartões da Ajuda.
- Depois: parada, a janela é redesenhada 2 vezes por segundo (eram 60), contado pelo registro do Qt (`qt.scenegraph.time.renderloop`); com o delay à mostra, o ponto anda ~6 s e para. A CPU parada fica em geral entre 0 e 1,5% de um núcleo (0,2% numa série de 16 s sem interferência). Algumas leituras isoladas deram 3% e uma deu 9%, sem causa confirmada (suspeita: mouse sobre a janela ou uso do computador durante a medição); a contagem de quadros não mostrou redesenho a mais. A memória não mudou (~320 MB).
- `bin\measure.ps1` (Linux: `bin/measure`, escrito mas ainda não rodado) repete a medição: CPU da abertura, repouso (mediana de três janelas de 5 s) e memória, em quatro situações. Para isso, `--select` vale também fora das capturas e há `--on <blocos>`.
- Não medido: com a GT-1 conectada (o ponto "AO VIVO" foi corrigido pelo mesmo mecanismo, sem medição), uso de GPU, máquina mais lenta, Linux e macOS.
- Fica para depois (ver TODO): a aba Ajuda responde por ~114 MB e ~1,7 s dos ~3,3 s de CPU da abertura, porque cada cartão desenha o aparelho inteiro no tamanho natural (352 dos 369 Canvas, 11,6 de 12,5 megapixels). Presets e Meus presets: ~14 MB; Repertório: ~12 MB; só o editor: 183 MB. Abertura até o primeiro quadro: ~1,9 s; dados: ~30 ms; girar um knob: 1,3 ms por valor; trocar de bloco: 7,5 ms.
- Capturas do README regeneradas nos 6 idiomas. Versão 0.5.3, tag `v0.5.3`.

## Próximos passos
1. **Repetir a gravação** de um patch com a versão corrigida, num slot sem importância (o U01 já foi restaurado). A gravação do repertório já foi testada pelo dono.
2. Conferir a cadeia na tela MEMORY EDIT e os demais testes da §10 do rascunho.
3. "Ouvir na GT-1": enviar o patch só para o temporário, sem gravar.
4. Revisão das traduções por falantes nativos.
