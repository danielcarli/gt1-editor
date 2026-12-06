# GT-1: rascunho do mapa de endereços SysEx (pesquisa)

Rascunho de pesquisa, gerado em 2026-12-06. **Nada aqui foi testado na pedaleira**, exceto o que está marcado
como CONFIRMADO (fatos já medidos no hardware e listados em `../gt1-address-map.md`). Todo endereço cita a fonte.
Quando nenhuma fonte cobre um item, ele aparece como **NÃO ENCONTRADO**.

Convenções: endereços e valores em hexadecimal, 4 bytes de 7 bits (`AA BB CC DD`). "Off" = offset dentro do
bloco de 128 bytes. Um valor de 2 bytes é `hi lo` com valor = hi·128 + lo (ver §6.2).

---

## 0. Fontes encontradas e confiabilidade

| ID | Fonte | O que contém | Licença / uso | Confiabilidade |
|---|---|---|---|---|
| **S1** | **GT-1 FxFloorBoard** (Colin Willcocks / "Gumtown"). Espelho no GitHub: <https://github.com/Tx-Charlie/gt-1fxfloorboard>, branch `original`, commit `905908d` ("init commit"). O `readme.md` do espelho aponta a origem: <https://sourceforge.net/projects/fxfloorboard/files/GT-1FxFloorBoard/> | `midi.xml` (93 705 linhas, UTF-16, tabela completa da área de patch e de sistema, com faixas e listas de tipos); `globalVariables.h` (tamanhos, identity); `MidiTable.cpp`/`SysxIO.cpp`/`floorBoardDisplay.cpp` (montagem das mensagens); `sysxWriter.cpp` (conversão patch ↔ `.tsl`, ~1000 pares *byte offset ↔ chave TSL*); `default.syx`, `system.syx` | `license.txt` traz o texto da **GPL v3**; os cabeçalhos dos `.cpp/.h` dizem "GPL v2 ou posterior"; o cabeçalho do `midi.xml` diz "Copyright (C) 2007~2020 Colin Willcocks. All rights reserved." Usar só **fatos** (endereços, faixas), com atribuição; não copiar código nem o XML. | Alta para a estrutura (é um editor usado na prática), média para rótulos: muita coisa herdada do GT-100 (ver §8). |
| **S2** | **Open GT-1 Web Editor** (Torugo). <https://github.com/Torugo/open-gt1-web-editor>, commit `e5bb8f6` (2026-11-29). Arquivos: `docs/protocol.md`, `docs/effects.md`, `app/js/devices/gt1.js` | Protocolo obtido por engenharia reversa do BOSS TONE STUDIO (BTS) for GT-1 v1.0.2 e, segundo o autor, "verified on a real unit": comandos `7F ..`, troca de patch, gravação, chunks de escrita, IDs da cadeia, ordem das listas de tipos. **Não** contém a tabela de offsets (ela é extraída em tempo de execução da cópia do BTS do usuário). | **AGPL-3.0** (`LICENSE`, `NOTICE`). Usar só fatos, com atribuição. | Média-alta para o que o autor marca como *verified*; média para *known*. |
| **S3** | **BOSS GT-1 Owner's Manual** (oficial), <https://static.roland.com/assets/media/pdf/GT-1_eng03_W.pdf> (12 p., 2019) | Quantidade de patches (99 user + 99 preset) | © Roland; citar fatos | Alta (oficial), mas não traz SysEx |
| **S4** | **BOSS GT-1 Parameter Guide / Sound List** (oficial), <https://static.roland.com/assets/media/pdf/GT-1_parameter_eng02_W.pdf> (28 p., 2018) | Parâmetros e listas de tipos em nível de usuário, lista de presets (P01–P99) | © Roland; citar fatos | Alta para nomes/faixas exibidas; **não tem MIDI Implementation nem endereços** |
| **S5** | Arquivos `.tsl` reais da BOSS (livesets do Tone Central) incluídos em S1: `packager/patches/*.tsl` (ex.: `Rock Classics1.tsl`, `Blues Collection 1.tsl`) | Formato real do `.tsl` do GT-1: 1040 chaves por patch, valores brutos | Conteúdo © Roland/BOSS: usar só para entender o formato; **não redistribuir** | Alta para o formato |

**Não encontrado:** nenhum documento oficial "GT-1 MIDI Implementation" com mapa de endereços.
`static.roland.com/assets/media/pdf/GT-1_MI.pdf` responde 403 (testado em 2026-12-06); o Parameter Guide (S4) não
tem seção MIDI. Outros repositórios GitHub sobre GT-1 (geradores de `.tsl`, pontes ESP32) foram listados, mas não
analisados; fóruns da comunidade (vguitarforums etc.) **não** foram pesquisados a fundo. Se surgir uma fonte nova,
ela entra como confiança menor que S1/S2.

### 0.1 Fatos confirmados no hardware × fontes

| Fato confirmado | O que as fontes dizem | Resultado |
|---|---|---|
| Device ID `00` | S1 `midi.xml` linha 20 (Header): Device ID `00`, "Dev=00H - 1FH". S2 `protocol.md` (Transport): o BTS usa `10` por padrão, "the tested unit answered `00`". | Concorda |
| Model ID `00 00 00 30`, RQ1 `11`, DT1 `12` | S1 `globalVariables.h:39` (`idRequestString` = `F0 41 00 00 00 00 30 12 …`) e `midiIO.cpp:501` (troca o cabeçalho interno `F0 41 00 00 00 60` por `F0 41 00 00 00 00 30` antes de enviar). S2 `protocol.md` (Transport) e `gt1.js` (`modelId`). | Concorda. Atenção: o cabeçalho do `midi.xml` (linhas 22–30) e os arquivos `.syx` do S1 usam `F0 41 00 00 00 60 12`, um formato **interno** herdado do GT-100 (ver `SysxIO.cpp:960`); não é o que vai no fio. |
| Identity Reply `F0 7E 00 06 02 41 30 03 00 00 00 00 00 00 F7` | S1 `globalVariables.h:40`: `idReplyPatern = "F07E000602413003000000000000F7"` | Concorda exatamente |
| `60 00 00 00` = patch temporário, nome em +0, 16 bytes ASCII | S1 `MidiTable.cpp:654-699` (`nameRequest`: sem banco escolhido usa `60 00 00 00`, tamanho `00 00 00 10`); `globalVariables.h:48` (`nameLength = 16`); `midi.xml` linhas 4517–5957 (Name1…Name16, ASCII `20`–`7D`). S2 `protocol.md` ("Patch name: 16 bytes of ASCII at `60 00 00 00`"). | Concorda |
| `20 00 00 00` → "Hi GAIN STACK" | S1 `MidiTable.cpp:701-745` (presets em `20 nn …`, ver §1). S2 `gt1.js` (`preset: (n) => [0x20 + (n >> 7), n & 127]`). S4 PDF p. 27: **P01 = "HI GAIN STACK"**. | Concorda: `20 00` = P01 |
| `10 00 00 00` → "70s US HARD ROCK" | S1/S2: `10 00` = primeira memória de usuário (U01). S4 PDF p. 27: "70s US HARD ROCK" é o nome do preset **P50**. | Sem contradição: U01 deve conter uma cópia de P50. Não dá para confirmar só pelas fontes. |

---

## 1. Layout da memória

| Área | Endereço | Tamanho / passo | Fonte | Conf. |
|---|---|---|---|---|
| Patch temporário (edit buffer) | `60 00 00 00` | ver §1.1 | S1 `globalVariables.h:77` (`tempBulkWrite = "60"`), `MidiTable.cpp:586-618` (`dataChange` envia `60 00 <bloco> <offset>`); S2 `protocol.md` (Memory map, "verified") | Alta; endereço base CONFIRMADO |
| Patches de usuário | `10 nn 00 00`, com n = índice (0 = U01). Fórmula: `[0x10 + (n >> 7), n & 0x7F, 00, 00]` | passo de 1 no 2º byte por patch | S1 `MidiTable.cpp:654-745` (`addr1 = 16 + n/128`, `addr2 = offset % 128`); S1 `floorBoardDisplay.cpp:1294-1355` (escrita); S2 `gt1.js` (`user`), `protocol.md` ("verified") | Alta |
| Quantidade de patches de usuário | **99** (U01–U99) | — | S3 PDF p. 4 ("99 (starting from U01) user patches") e p. 12 ("Patches 99 (User) + 99 (Preset)"); S2 `gt1.js` (`userCount: 99`). **S1 discorda**: `globalVariables.h:51-53` (`bankTotalUser = 50`, `patchPerBank = 4` → 200), provável herança do GT-100. | Alta para 99 |
| Patches preset | `20 nn 00 00` (0 = P01), mesma fórmula com base `0x20`; somente leitura | — | S1 `MidiTable.cpp:701-736` (banco > 50 → `addr1 = 29 + n`, que resulta em `0x20` para o primeiro preset); S1 `floorBoardDisplay.cpp:1203-1221` ("You can't write to the preset banks"); S2 `gt1.js` (`preset`, "known"); S3 p. 4 (presets não podem ser sobrescritos) | Alta; `20 00` CONFIRMADO |
| Número do patch atual | `00 01 00 00`, 2 bytes `hi lo`, valor = hi·128+lo: 0–98 = U01–U99, 99–197 = P01–P99 | 2 bytes | S2 `protocol.md` (Memory map, "verified"); S2 `gt1.js` (`currentPatch`, `decodePatchNumber`). S1 escreve no mesmo endereço, mas numera de outro jeito (§3.2) | Média-alta |
| Sistema | `00 00 xx xx` (blocos `00 00 00 00`, `00 00 01 00`, `00 00 02 00`, `00 00 03 00`) e MIDI em `00 02 00 xx` | ver §7 | S1 `system.syx` (blocos de 128, 128, 128 e 66 bytes em `00 00 00..03 00`, mais 128 em `00 02 00 00`); S1 `globalVariables.h:64` (`systemRequest` = RQ1 `00 00 00 00`, tamanho `00 08 7F 00`); S1 `midi.xml` linhas 45–4513; S2 `protocol.md` (`00 00 xx xx` System, `00 02 xx xx` MIDI, "known") | Média (muitos rótulos de sistema são herança do GT-100) |
| Comandos do editor | `7F xx xx xx` | ver §3 | S2 `protocol.md` (Commands) | ver §3 |

### 1.1 Tamanho do patch e divisão em blocos

**Segundo S1:** um patch tem **17 blocos de 128 bytes**, `60 00 00 00` a `60 00 10 7F` (2176 bytes).
- RQ1 de patch inteiro: tamanho `00 00 11 00` (S1 `globalVariables.h:63`, `patchRequestDataSize`; usado em `MidiTable.cpp:738`).
- Arquivo `.syx` do S1 (`default.syx`, 2397 bytes = 17 × 141): uma DT1 por bloco, endereço `60 00 BB 00` e 128 bytes de dados (BB = `00`…`10`).
- Escrita de um parâmetro: DT1 em `60 00 BB OO` (S1 `MidiTable.cpp:586-618`).
- A resposta do aparelho ao RQ1 de 2176 bytes vem em várias DT1 (S1 `globalVariables.h:57`: `patchReplySize = 2316` = 2176 + 10 × 14 bytes de moldura). O S1 remonta isso com offsets fixos (`bankTreeList.cpp:286-335`). Pelos offsets, as mensagens teriam cerca de 241 bytes de dados, mas o S2 diz "several DT1 messages of up to 128 data bytes each". **Não resolvido.** O editor deve remontar pelo endereço de cada DT1, sem supor tamanho.

**Segundo S2:** o patch vai até `60 00 11 19` ("offsets up to `11 19`", `protocol.md`, Memory map).
- Leitura: 3 RQ1 em `60 00 00 00`, `60 00 08 00` e `60 00 10 00`, cada uma de `00 00 08 00` (1024 bytes) (`protocol.md`, Sequences > Connect; `gt1.js`, `readBlocks`).
- Escrita do patch inteiro no buffer: 24 chunks (`60 00 <b2> <b3>`, comprimento em decimal), copiados do BTS (`protocol.md`, "Load a whole patch"; `gt1.js`, `writeChunks`):

| b2 b3 (comp.) | b2 b3 (comp.) | b2 b3 (comp.) | b2 b3 (comp.) | b2 b3 (comp.) | b2 b3 (comp.) |
|---|---|---|---|---|---|
| 00 00 (64) | 00 50 (48) | 01 00 (64) | 01 40 (64) | 02 00 (65) | 02 41 (63) |
| 03 00 (64) | 03 40 (64) | 04 00 (64) | 04 41 (63) | 05 01 (63) | 05 40 (64) |
| 06 00 (64) | 06 40 (64) | 07 00 (64) | 07 40 (64) | 08 00 (64) | 08 50 (48) |
| 09 10 (48) | 09 50 (48) | 0A 10 (33) | 10 10 (64) | 10 50 (48) | 11 00 (64) |

**Comparação S1 × S2 (feita por mim, a partir dos dois arquivos):**
- Todos os parâmetros definidos no `midi.xml` do S1 caem dentro dos chunks de escrita do BTS (S2), com **uma exceção**: `60 00 05 00`, onde o `sysxWriter.cpp` do S1 põe `fx2_phaser_type` (ver §8, item 5). É uma boa validação cruzada da estrutura.
- **O bloco `60 00 11 xx` não aparece em S1.** O S2 escreve `60 00 11 00`…`11 3F` e diz que o patch vai até `11 19`. Conteúdo desses bytes: **NÃO ENCONTRADO**. Consequência: copiar um patch com o método do S1 (17 blocos) pode perder dados.
- Os blocos `60 00 0B`…`0F` ("Text_1…5" no `midi.xml`, linhas 24607–86066) e `60 00 10 00`…`0F` são usados pelo S1 para **texto do usuário** (notas do patch; `sysxWriter.cpp:1831-1838` lê as notas nos offsets de arquivo 1658 e 1703, ou seja `60 00 0B 60` e `60 00 0C 00`). O BTS **nunca escreve** nesses endereços (lista acima). Não está claro se o aparelho guarda esses bytes. **Não escrever lá** até testar.

---

## 2. Nome do patch

| Item | Endereço | Tamanho | Codificação | Fonte | Conf. |
|---|---|---|---|---|---|
| Nome (temp) | `60 00 00 00`–`60 00 00 0F` | 16 bytes | ASCII; a tabela do S1 lista `20`–`7D` | S1 `midi.xml` linhas 4517–5957; `globalVariables.h:48`; `MidiTable.cpp:654-699`; S2 `protocol.md` | **CONFIRMADO** (leitura) |
| Nome de U(n) / P(n) | `10 nn 00 00` / `20 nn 00 00`, RQ1 de tamanho `00 00 00 10` | 16 bytes | idem | S1 `MidiTable.cpp:654-699`; S2 `protocol.md` (Connect, passo 6) | Alta; `10 00` e `20 00` CONFIRMADOS |
| Chaves no `.tsl` | `patch_name1` … `patch_name16` (valor decimal do byte) + `patchname` (string) | — | — | S1 `sysxWriter.cpp:759-774, 1811-1812`; S5 | Alta |

---

## 3. Gravar, selecionar e outros comandos

### 3.1 Modo editor (pré-requisito)

| Ação | Mensagem | Fonte | Conf. |
|---|---|---|---|
| Ligar o modo editor | DT1 `7F 00 00 01` = `01` | S2 `protocol.md` (Commands, "verified"; Sequences > Connect). S1 envia a mesma DT1 junto com o identity request: `globalVariables.h:39` = `F0 41 00 00 00 00 30 12 7F 00 00 01 01 7F F7` + `F0 7E 00 06 01 F7` | Alta (duas fontes) |
| Desligar ao sair | DT1 `7F 00 00 01` = `00` | S2 `protocol.md` | Média-alta |
| Nível de comunicação | RQ1 `7F 00 00 00`, 1 byte (lido ao conectar) | S2 `protocol.md` ("verified") | Média-alta |
| Observação | "With editor mode off, the unit did not answer a read of the current patch number after power-up, and ignored patch_write." | S2 `protocol.md` (Timing) | Média |

### 3.2 Selecionar um patch

| Método | Mensagem | Fonte | Conf. |
|---|---|---|---|
| SysEx (recomendado) | DT1 `00 01 00 00` = `hi lo`, número 0–98 = U01–U99, 99–197 = P01–P99 (valor = hi·128+lo). O aparelho troca e **ecoa** DT1 `00 01 00 00` a cada troca, inclusive pelo knob. | S2 `protocol.md` (Memory map "verified"; Sequences; "Things the unit sends by itself") | Média-alta |
| SysEx (variante S1) | Mesmo endereço, mas `pnum = (banco-1)*4 + patch` **começando em 1**, e `hi = 01, lo = pnum-127` quando pnum > 127 | S1 `SysxIO.cpp:850-883` | **Contradiz S2** na numeração. Preferir S2 e testar. |
| Program Change / Bank Select | S1 tem `getPatchChangeMsg` (CC0 = MSB, CC32 = 00, PC), `SysxIO.cpp:755-772`, mas a chamada está **comentada** (`SysxIO.cpp:862-864`). Não há fonte dizendo se o GT-1 responde a PC pela USB. | — | **NÃO ENCONTRADO** |

### 3.3 Gravar o temporário num slot de usuário

| Método | Mensagem | Fonte | Conf. |
|---|---|---|---|
| Comando `patch_write` (recomendado) | DT1 `7F 00 01 04` = `hi lo` da memória de usuário de destino (0 = U01). Grava o edit buffer. Precisa do modo editor ligado. | S2 `protocol.md` (Commands, "verified"; Sequences > Store into user memory) | Média-alta |
| Escrita direta (S1) | Reenvia os 17 blocos do patch como DT1, trocando os 2 primeiros bytes de endereço `60 00` por `10+n/128, n%128` (destino `10 nn BB 00`) | S1 `floorBoardDisplay.cpp:1294-1355` (`writeToMemory`) | Média. Não cobre o bloco `11` (§1.1). |
| Copiar memória → memória | DT1 `7F 00 01 00` = `00 src 00 dst` (0–98; um preset serve de origem, por ex. 99 = P01). O edit buffer não serve como origem nem destino. Depois disso, o aparelho ignora pedidos por cerca de 1 s. | S2 `protocol.md` ("verified"; Timing) | Média-alta |
| Reordenar memórias | `7F 70 00 00` (patch_map, 99 × `hi lo`) + `7F 71 00 00` = `00` (aplicar) | S2 `protocol.md` ("verified") | Média |
| Outros comandos listados, não usados | `7F 00 00 02` running_mode; `7F 00 02 00`–`0A` afinação por corda; `7F 00 05 00` tuner pitch; `7F 00 06 00` usb_direct_mon; `7F 00 06 01` usb_in_out_mode; `7F 01 00 00` quick_setting_write; `7F 01 00 02` ab_utilty; `7F 01 00 03` patch_clear; `7F 01 00 04` patch_initialize; `7F 01 00 07` manual_sw | S2 `protocol.md` ("known") | Baixa-média |

Tempo: depois da resposta a um RQ1, espere pelo menos 50 ms antes de mandar outra mensagem (S2 usa 150 ms; `protocol.md`, Timing).

---

## 4. Cadeia de efeitos (ordem dos blocos)

| Item | Valor | Fonte | Conf. |
|---|---|---|---|
| Endereço | `60 00 07 20`–`60 00 07 33` (20 bytes; posição 1 a 20) | S1 `globalVariables.h:75` (`chainAddress = "07"`), `midi.xml` linhas 12555–12973, `floorBoard.cpp:684-708` (lê 20 bytes a partir do offset `0x20` do bloco 07), `sysxWriter.cpp:1818` (offset de arquivo 1030 = `60 00 07 20`); S2 `protocol.md` ("Effect chain: 20 bytes at `60 00 07 20`") | Alta |
| Codificação | 1 byte por posição = ID do bloco; os 20 valores são uma permutação de 0–19 (observado nos `.tsl` reais, S5) | S1/S2; S5 | Alta |
| No `.tsl` | `fx_chain_position1`…`20` (S1 `sysxWriter.cpp:1483-1502`) e, nos arquivos reais, `params.chainParams` = `{position1..position20, positionList:[20 ints]}` | S1, S5 | Alta |
| Restrição | Divisor → início do canal B → mixer devem ficar nessa ordem | S2 `protocol.md`, `gt1.js` (`chainOrder: [17, 18, 19]`) | Média |

**IDs dos blocos: S1 e S2 DISCORDAM.**

| Valor | S1 `midi.xml` linhas 12555–12576 (rótulo interno) | S2 `protocol.md` / `gt1.js` (`ChainParams.getEffectName` do BTS) |
|---|---|---|
| 0 (`00`) | CS (compressor) | COMP |
| 1 (`01`) | **FV** | **SEND/RETURN** |
| 2 (`02`) | **OD** | **PREAMP A** |
| 3 (`03`) | CH_B (preamp B) | PREAMP B |
| 4 (`04`) | EQ | EQ |
| 5 (`05`) | **PDL** | **FX1** |
| 6 (`06`) | **DD** (delay) | **FX2** |
| 7 (`07`) | **FX2** | **DELAY** |
| 8 (`08`) | CE (chorus) | CHORUS |
| 9 (`09`) | RV (reverb) | REVERB |
| 10 (`0A`) | FX3 (accel) | ACCEL FX |
| 11 (`0B`) | **LP** (loop / send-return) | **PEDAL FX** |
| 12 (`0C`) | **NS_1** | **FOOT VOLUME** |
| 13 (`0D`) | **CH_A** (preamp A) | **NS** |
| 14 (`0E`) | NS_2 | NS2 |
| 15 (`0F`) | **FX1** | **OD/DS** |
| 16 (`10`) | USB | USB out |
| 17 (`11`) | CN_S (divisor) | DIVIDER |
| 18 (`12`) | CN_M1_S2 (início do canal B) | channel B start |
| 19 (`13`) | CN_M (mixer) | MIXER |

Evidência (inferência minha, não é fonte): a cadeia de `Rock Classics1.tsl` (S5, patch "Brown Sugar") é
`[0,1,4,8,10,14,17,5,11,15,2,13,12,6,7,9,18,3,19,16]`.
- Lida com S2, a parte principal fica: FX1 → PEDAL FX → OD/DS → PREAMP A → NS → FV → FX2 → DELAY → REVERB. É exatamente a `simpleChain` do S2 (`gt1.js`) e uma ordem típica de pedaleira.
- Lida com S1: PDL → LP → FX1 → OD → PREAMP → NS → DELAY → FX2 → REVERB, com o FV no começo da cadeia.
- O mesmo vale para `Blues Wah.syx` e para os outros `.tsl` (o valor 7 quase sempre vem logo antes do 9, o que faz sentido como DELAY → REVERB).

Isso **favorece o S2**, mas precisa de teste: ler `60 00 07 20` (20 bytes) e comparar com a tela MEMORY EDIT da pedaleira.

---

## 5. Resumo por bloco de efeito

Endereços no buffer temporário. Os detalhes de cada parâmetro estão na tabela completa (§6). Todos os endereços vêm
do S1 `midi.xml`; a coluna "TSL" é a chave que o S1 grava no `.tsl` (`sysxWriter.cpp`, função `hexToTSL`, linhas
737–1850). As listas de tipos foram comparadas com S2 `docs/effects.md` ("in the order the unit stores them") e com
S4. Blocos visíveis no S1: OD, FX1, CH_A, NS_1, FV, PDL, DD, FX2, RV (`floorBoard.cpp:598-660`). Blocos ocultos:
CS, CH_B, EQ, CE, FX3, LP, NS_2, USB, CN_* (`floorBoard.cpp:697-708`).

| Bloco | On/Off | Tipo | Tipos (ordem = valor bruto 00, 01, …) | Comparação | Conf. |
|---|---|---|---|---|---|
| COMP | `60 00 00 20` | `60 00 00 21` | Boss Comp, Hi-Band, Light, D-Comp, Orange, FAT, Mild (7) — `midi.xml` 6082 | S2 lista 8 (+ "STEREO COMP" no fim). A exportação TSL do COMP está **comentada** no S1 (`sysxWriter.cpp:778-783`: `comp_on_off`, `comp_type`, `comp_sustain`, `comp_attack`, `comp_tone`, `comp_level` em `00 20`…`00 25`). | Média |
| OD/DS | `60 00 00 30` | `60 00 00 31` | Mid Boost, Clean Boost, Treble Boost, Crunch, Natural OD, Warm OD, Fat DS, Lead DS, Metal DS, OCT Fuzz, A-Dist, Blues OD, OD-1, Tubescreamer, Turbo OD, Distortion, RAT, GuV DS, DST+, Metal Zone, '60s Fuzz, Muff Fuzz (22) — `midi.xml` 6117 | Mesma ordem no S2 (`effects.md`) | Alta |
| PREAMP (A) | `60 00 00 50` | `60 00 00 51` | Natural Clean … 5150 Drive (`00`–`18`), `19` = Bogner Uber, `1A` = Orange Rocker (27) — `midi.xml` 6209 | S2 lista os mesmos 27 na mesma ordem. Atenção: o bloco B do `midi.xml` (6380) tem `19` = Custom e Bogner/Orange em `1A`/`1B`. O S2 trata "CUSTOM" como tipo com subtipo (`gt1.js`). O valor exato do Custom no GT-1 está **NÃO RESOLVIDO**. | Alta (`00`–`18`), média (`19`+) |
| PREAMP B | `60 00 01 00` | `60 00 01 01` | ver acima | Oculto no GT-1 (S1 esconde CH_B); usado no modo Dual do divisor | Média |
| EQ | `60 00 01 30` | — | — | TSL `eq_on_off` | Média-alta |
| FX1 | `60 00 01 40` | `60 00 01 41` | ADV.COMP, LIMITER, T.WAH, GRAPHIC EQ, PARA EQ, TONE MODIFY, GUITAR SIM., AC GUITAR SIM, SLOW GEAR, OCTAVE, PITCH SHIFTER, HARMONIST, OVER TONE, FEEDBACKER, AC.PROCESSOR, PHASER, FLANGER, TREMOLO, ROTARY, UNI-V, VIBRATO, CHORUS, SUB DELAY (23) — `midi.xml` 6685 | Mesma ordem no S2 | Alta |
| FX2 | `60 00 03 4C` | `60 00 03 4D` | mesma lista do FX1 (23) — `midi.xml` 9147 | Mesma ordem no S2 | Alta |
| DELAY | `60 00 05 60` | `60 00 05 61` | Standard, Pan, Reverse, Analog, Tape Echo, Modulate, Tera Echo (7) — `midi.xml` 11657 | Igual ao S2 | Alta |
| CHORUS | `60 00 06 00` | modo em `60 00 06 01` | Mono, Stereo1, Stereo2 | Igual ao S2 | Média-alta |
| REVERB | `60 00 06 10` | `60 00 06 11` | Ambience, Room, Hall1, Hall2, Plate, Spring, Mod, Delay (8) — `midi.xml` 11955 | Igual ao S2 | Alta |
| PEDAL FX | `60 00 06 20` | `60 00 06 26` | CRY WAH, VO WAH, Fat WAH, Light WAH, 7string WAH, Reso WAH, Pedal Bend (7) — `midi.xml` 12055 | Igual ao S2 | Alta |
| FOOT VOLUME | — | — | Level em `60 00 06 33` | Volume curve/min/max: **conflito interno no S1** (§8, item 6) | Média/baixa |
| DIVIDER | modo em `60 00 06 40` (Single/Dual) | — | — | TSL comentado | Média |
| MIXER | modo em `60 00 06 50` | — | — | TSL comentado | Média |
| SEND/RETURN | `60 00 06 55` | modo em `60 00 06 56` | Normal, Direct mix, Branch Out | Presente no firmware/TSL, mas o S1 esconde o bloco | Média |
| NS (NS1) | `60 00 06 63` | — | Threshold `06 64`, Release `06 65`, Detect `06 66` | TSL `ns1_*` | Alta |
| NS2 | `60 00 06 68` | — | — | TSL comentado | Média |
| ACCEL FX | — | `60 00 06 70` | S-Bend, Laser Beam, Ring Mod, Twist, Warp, FeedBacker (6) | Igual ao S2 | Média-alta |
| MASTER | Patch Level `60 00 07 10`; EQ master `07 11`–`07 15`; BPM `07 16`–`17` (2 bytes); Key `07 18`; Beat `07 19`; Pitch Detect `07 1A`; categoria `07 0F` | — | — | TSL `patch_level`, `master_*` | Alta |
| CTL/EXP | CTL1 `07 50`–`53`; EXP SW `07 60`–`63`; CTL2 `07 70`–`73`; CTL3 `08 00`–`03`; EXP1 `08 10`–`12`; EXP2 `08 20`–`22` | — | Lista de FUNC do CTL1 (`midi.xml` 13319) | A ordem de exibição bate com S4 PDF p. 17 | Média-alta |
| ASSIGN 1–8 | Assign 1 em `08 30` (on/off), alvo `08 31`–`32` (2 bytes), min `08 33`–`34`, max `08 35`–`36`, source `08 37`, …, waveform `08 3F`. Assign 2 em `08 50`, 3 em `08 70`, 4 em `09 10`, 5 em `09 30`, 6 em `09 50`, 7 em `09 70`, 8 em `0A 10` | — | Lista de alvos: Apêndice A | S4 p. 17 tem o título "ASSIGN 1–6", mas o texto diz "eight sets". O S1 tem 8, com a exportação TSL de 7 e 8 comentada. | Média |
| Manual mode | `07 40`–`07 47` | — | — | — | Média |

---

## 6. Tabela completa de parâmetros (área de patch, buffer temporário)

### 6.1 Como ler

- **Endereço**: endereço no buffer temporário. Para um slot de usuário, troque `60 00` por `10+n/128, n%128`; para preset, `20+n/128, n%128` (§1).
- **Linha midi.xml**: linha do `<DATA>` no `midi.xml` do S1 (arquivo UTF-16; a numeração de linhas é a mesma depois de converter para UTF-8).
- **Valores**: `mín..máx → exib_mín..exib_máx [unidade]` vem do atributo `range` do S1 (`min/max/display_min/display_max`, em hex/decimal como no XML). `XX=Nome` é uma entrada de enum.
- **Chave TSL export**: `nome:linha` em `sysxWriter.cpp` (função `hexToTSL`), convertida de offset de arquivo para endereço por `bloco = off ÷ 141`, `offset = off mod 141 − 11` (formato `.syx` interno do S1: 11 bytes de cabeçalho + 128 de dados + 2). `[2B]` marca uma chave de 2 bytes. "(comentado)" indica que a linha está dentro de um comentário no código.
- **Chave TSL import**: a mesma relação na função `convertFromTSL` (`sysxWriter.cpp`, linhas 3548–4495; os aliases de EZ-TONE e ME-80 depois da linha 4495 foram descartados).
- **Conf.**:
  - **M-A**: `midi.xml` e a exportação TSL ativa concordam sobre o offset. São duas estruturas independentes dentro do S1, e as chaves batem com as dos `.tsl` reais da BOSS (S5): das 1040 chaves de um `.tsl` real, só 36 não têm offset no S1 (lista abaixo).
  - **M-A\***: igual a M-A, mas a chave TSL só aparece em código comentado.
  - **M**: só uma das duas estruturas.
  - **B**: rótulo sem valores.
  - **NÃO ENCONTRADO**: nenhuma definição.
  - **Nenhuma linha foi testada no hardware**, exceto o nome (`60 00 00 00`–`0F`).

Chaves de um `.tsl` real (S5, `Rock Classics1.tsl`) **sem** offset no S1: `fx_feedbacker_name0..11`, `fx_chorus_name0..11`,
`ctrl_exp_pedal_led_status_down/up/ctl1`, `precustom_b_bass_freq`, `precustom_b_treble_freq`, `assign5_target_min`
(o S1 usa `assign5_target_min_h/_l`), `reverb_dd_delaytime` (o S1 usa só `_h/_l`), e os metadados `patchCategoryName`,
`currentPatchNo`, `prevCurrentPatchNo`, `chainParams`, `patchname`. Endereço delas: **NÃO ENCONTRADO**.

### 6.2 Valores de 2 bytes

- No `midi.xml` (S1), um parâmetro de 2 bytes aparece como `<DATA>` aninhados: o 1º byte (hi) escolhe a faixa e o 2º (lo) vai de 0 a 7F. Exemplo: Master BPM `60 00 07 16`, linhas 12488–12496: hi `00` → lo `28..7F` = 40..127; hi `01` → lo `00..79` = 128..249, `7A` = 250. Ou seja, **valor = hi·128 + lo, byte alto primeiro**.
- Confirmado com dados reais da BOSS (S5, `Rock Classics1.tsl`, patch "Layla"): `delay_delay_time = 400`, `delay_delay_time_h = 3`, `delay_delay_time_l = 16` (3·128 + 16 = 400); `master_bpm = 120` com `_h = 0`, `_l = 120` (o BPM é guardado inteiro, sem ×10).
- O S2 diz o mesmo (`protocol.md`, Parameter values: "high byte first: value = hi×128+lo").
- **Nibbles: nenhuma fonte indica codificação em nibbles no GT-1.**
- Cuidado: a função `AppendTSL` do S1 combina os 2 bytes de um jeito errado (concatena strings hex, `sysxWriter.cpp:1855-1864`). Não reproduzir; usar hi·128+lo.

### 6.3 Exibição

Conversão bruto → exibido: linear entre `min..max` e `display_min..display_max` do `range` (ex.: `00..64 → -50..+50`
para TONE; `00..64 → 0..200 %` para Patch Level). O S2 descreve a mesma regra (`protocol.md`, "Display value"). Valores
acima do máximo numérico podem ser notas musicais para parâmetros sincronizados ao tempo (ex.: `65=whole note`…),
conforme listado em cada linha.
Exemplo cruzado: DELAY TIME (`60 00 05 62`) vai de `00 01` a `0F 50` (1–2000 ms) e `0F 51` = 15·128+81 = 2001 =
semicolcheia. Isso bate com o S2 ("DELAY TIME 1–2000 ms, then 2001 = 16th note", `protocol.md`).



#### Bloco `60 00 00 00`..`60 00 00 7F` — rótulo no midi.xml: "" (linha 4515)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 00 00` | 4517 | Name1 | ASCII 20..7D | `patch_name1`:759 |  | M-A |
| `60 00 00 01` | 4613 | Name2 | ASCII 20..7D | `patch_name2`:760 |  | M-A |
| `60 00 00 02` | 4709 | Name3 | ASCII 20..7D | `patch_name3`:761 |  | M-A |
| `60 00 00 03` | 4805 | Name4 | ASCII 20..7D | `patch_name4`:762 |  | M-A |
| `60 00 00 04` | 4901 | Name5 | ASCII 20..7D | `patch_name5`:763 |  | M-A |
| `60 00 00 05` | 4997 | Name6 | ASCII 20..7D | `patch_name6`:764 |  | M-A |
| `60 00 00 06` | 5093 | Name7 | ASCII 20..7D | `patch_name7`:765 |  | M-A |
| `60 00 00 07` | 5189 | Name8 | ASCII 20..7D | `patch_name8`:766 |  | M-A |
| `60 00 00 08` | 5285 | Name9 | ASCII 20..7D | `patch_name9`:767 |  | M-A |
| `60 00 00 09` | 5381 | Name10 | ASCII 20..7D | `patch_name10`:768 |  | M-A |
| `60 00 00 0A` | 5477 | Name11 | ASCII 20..7D | `patch_name11`:769 |  | M-A |
| `60 00 00 0B` | 5573 | Name12 | ASCII 20..7D | `patch_name12`:770 |  | M-A |
| `60 00 00 0C` | 5669 | Name13 | ASCII 20..7D | `patch_name13`:771 |  | M-A |
| `60 00 00 0D` | 5765 | Name14 | ASCII 20..7D | `patch_name14`:772 |  | M-A |
| `60 00 00 0E` | 5861 | Name15 | ASCII 20..7D | `patch_name15`:773 |  | M-A |
| `60 00 00 0F` | 5957 | Name16 | ASCII 20..7D | `patch_name16`:774 |  | M-A |
| `60 00 00 10` | 6053 | OUTPUT / Patch Mode Output Select / OUTPUT SELECT SET TO SYSTEM | 00=JC-120; 01=SMALL AMP; 02=COMBO AMP; 03=STACK AMP; 04=JC-120 RETURN; 05=COMBO RETURN; 06=STACK RETURN; 07=LINE/PHONES | `output_select`:775 |  | M-A |
| `60 00 00 11`..`1F` | 6063–6077 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 00 20` | 6078 | Compressor | 00=Off; 01=On | (comentado) `comp_on_off`:778 |  | M-A* |
| `60 00 00 21` | 6082 | Compressor | 00=Boss Comp; 01=Hi-Band; 02=Light; 03=D-Comp; 04=Orange; 05=FAT; 06=Mild | (comentado) `comp_type`:779 |  | M-A* |
| `60 00 00 22` | 6091 | Compressor | 00..64 → 00..100 | (comentado) `comp_sustain`:780 |  | M-A* |
| `60 00 00 23` | 6094 | Compressor | 00..64 → 00..100 | (comentado) `comp_attack`:781 |  | M-A* |
| `60 00 00 24` | 6097 | Compressor | 00..64 → -50..+50 | (comentado) `comp_tone`:782 |  | M-A* |
| `60 00 00 25` | 6100 | Compressor | 00..64 → 00..100 | (comentado) `comp_level`:783 |  | M-A* |
| `60 00 00 26`..`2F` | 6103–6112 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 00 30` | 6113 | Distortion/OD / OD/DS: / On/Off | 00=Off; 01=On | `od_ds_on_off`:784 | `od_ds_on_off`:3628 | M-A |
| `60 00 00 31` | 6117 | Distortion/OD / OD/DS: / Type | 00=Mid Boost; 01=Clean Boost; 02=Treble Boost; 03=Crunch; 04=Natural OD; 05=Warm OD; 06=Fat DS; 07=Lead DS; 08=Metal DS; 09=OCT Fuzz; 0A=A-Dist; 0B=Blues OD; 0C=OD-1; 0D=Tubescreamer; 0E=Turbo OD; 0F=Distortion; 10=RAT; 11=GuV DS; 12=DST+; 13=Metal Zone; 14='60s Fuzz; 15=Muff Fuzz | `od_ds_type`:785 | `od_ds_type`:3629 | M-A |
| `60 00 00 32` | 6141 | Distortion/OD / OD/DS: / Drive | 00..78 → 00..120 | `od_ds_drive`:786 | `od_ds_drive`:3630 | M-A |
| `60 00 00 33` | 6144 | Distortion/OD / OD/DS: / Bottom | 00..64 → -50..+50 | `od_ds_bottom`:787 | `od_ds_bottom`:3631 | M-A |
| `60 00 00 34` | 6147 | Distortion/OD / OD/DS: / Tone | 00..64 → -50..+50 | `od_ds_tone`:788 | `od_ds_tone`:3632 | M-A |
| `60 00 00 35` | 6150 | Distortion/OD | 00=Off; 01=On | `od_ds_solo_sw`:789 | `od_ds_solo_sw`:3633 | M-A |
| `60 00 00 36` | 6154 | Distortion/OD | 00..64 → 00..100 | `od_ds_solo_level`:790 | `od_ds_solo_level`:3634 | M-A |
| `60 00 00 37` | 6157 | Distortion/OD / OD/DS: / Effect | 00..64 → 00..100 | `od_ds_effect_level`:791 | `od_ds_effect_level`:3635 | M-A |
| `60 00 00 38` | 6160 | Distortion/OD | 00..64 → 00..100 | `od_ds_direct_mix`:792 | `od_ds_direct_mix`:3636 | M-A |
| `60 00 00 39` | 6163 | Distortion/OD | 00=OD-1; 01=OD-2; 02=Crunch; 03=DS-1; 04=DS-2; 05=METAL-1; 06=METAL-2; 07=Fuzz | (comentado) `od_ds_custom_type`:793 | `od_ds_custom_type`:3637 | M-A* |
| `60 00 00 3A` | 6173 | Distortion/OD | 00..64 → -50..+50 | (comentado) `od_ds_custom_bottom`:794 | `od_ds_custom_bottom`:3638 | M-A* |
| `60 00 00 3B` | 6176 | Distortion/OD | 00..64 → -50..+50 | (comentado) `od_ds_custom_top`:795 | `od_ds_custom_top`:3639 | M-A* |
| `60 00 00 3C` | 6179 | Distortion/OD | 00..64 → -50..+50 | (comentado) `od_ds_custom_low`:796 | `od_ds_custom_low`:3640 | M-A* |
| `60 00 00 3D` | 6182 | Distortion/OD | 00..64 → -50..+50 | (comentado) `od_ds_custom_high`:797 | `od_ds_custom_high`:3641 | M-A* |
| `60 00 00 3E` | 6185 | Distortion/OD | 00..64 → -50..+50 | (comentado) `od_ds_custom_character`:798 | `od_ds_custom_character`:3642 | M-A* |
| `60 00 00 3F`..`4F` | 6188–6204 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 00 50` | 6205 | PreAmp A | 00=Off; 01=On | `preamp_a_on_off`:799 | `preamp_a_on_off`:3643 | M-A |
| `60 00 00 51` | 6209 | PreAmp A / PREAMP: / Type | 00=Natural Clean; 01=Full Range; 02=Combo Crunch; 03=Stack Crunch; 04=HiGain Stack; 05=Power Drive; 06=Extreme Lead; 07=Core Metal; 08=JC-120; 09=Clean Twin; 0A=Pro Crunch; 0B=Tweed; 0C=Deluxe Crunch; 0D=VO Drive; 0E=VO Lead; 0F=Match Drive; 10=BG Lead; 11=BG Drive; 12=MS-1959 I; 13=MS-1959 I+II; 14=R-Fier Vintage; 15=R-Fier Modern; 16=T-Amp Lead; 17=SLDN; 18=5150 Drive; 19=Bogner Uber; 1A=Orange Rocker | `preamp_a_type`:800 | `preamp_a_type`:3644 | M-A |
| `60 00 00 52` | 6238 | PreAmp A / PREAMP: / Gain | 00..78 → 00..120 | `preamp_a_gain`:801 | `preamp_a_gain`:3645 | M-A |
| `60 00 00 53` | 6241 | PreAmp A / PREAMP: / T-Comp | 00..14 → -10..+10 | `preamp_a_t_comp`:802 | `preamp_a_t_comp`:3646 | M-A |
| `60 00 00 54` | 6244 | PreAmp A / PREAMP: / Bass | 00..64 → 00..100 | `preamp_a_bass`:803 | `preamp_a_bass`:3647 | M-A |
| `60 00 00 55` | 6247 | PreAmp A / PREAMP: / Middle | 00..64 → 00..100 | `preamp_a_middle`:804 | `preamp_a_middle`:3648 | M-A |
| `60 00 00 56` | 6250 | PreAmp A / PREAMP: / Treble | 00..64 → 00..100 | `preamp_a_treble`:805 | `preamp_a_treble`:3649 | M-A |
| `60 00 00 57` | 6253 | PreAmp A / PREAMP: / Presence | 00..64 → 00..100 | `preamp_a_presence`:806 | `preamp_a_presence`:3650 | M-A |
| `60 00 00 58` | 6256 | PreAmp A / PREAMP: / Level | 00..64 → 00..100 | `preamp_a_level`:807 | `preamp_a_level`:3651 | M-A |
| `60 00 00 59` | 6259 | PreAmp A / PREAMP: / Bright | 00=Off; 01=On | `preamp_a_bright`:808 | `preamp_a_bright`:3652 | M-A |
| `60 00 00 5A` | 6263 | PreAmp A / PREAMP: | 00=Low; 01=Middle; 02=High | `preamp_a_gain_sw`:809 | `preamp_a_gain_sw`:3653 | M-A |
| `60 00 00 5B` | 6268 | PreAmp A / SOLO: | 00=Off; 01=On | `preamp_a_solo_sw`:810 |  | M-A |
| `60 00 00 5C` | 6272 | PreAmp A / SOLO: | 00..64 → 00..100 | `preamp_a_solo_level`:811 |  | M-A |
| `60 00 00 5D` | 6275 | PreAmp A / SPKR A: / Speaker Type | 00=Off; 01=ORIGINAL; 02=1x8"; 03=1x10"; 04=1x12"; 05=2x12"; 06=4x10"; 07=4x12"; 08=8x12" | `preamp_a_sp_type`:812 |  | M-A |
| `60 00 00 5E` | 6286 | PreAmp A | 00=DYN57; 01=DYN421; 02=CND451; 03=CND87; 04=FLAT | (comentado) `preamp_a_mic_type`:813 |  | M-A* |
| `60 00 00 5F` | 6293 | PreAmp A | 00=Off Mic; 01=On Mic | (comentado) `preamp_a_mic_dis`:814 |  | M-A* |
| `60 00 00 60` | 6297 | PreAmp A | 00=Center; 01..0A → 01..10 cm | (comentado) `preamp_a_mic_pos`:815 |  | M-A* |
| `60 00 00 61` | 6301 | PreAmp A | 00..64 → 00..100 | (comentado) `preamp_a_mic_level`:816 |  | M-A* |
| `60 00 00 62` | 6304 | PreAmp A | 00..64 → 00..100 | (comentado) `preamp_a_direct_mix`:817 |  | M-A* |
| `60 00 00 63` | 6307 | PreAmp A | 00=JC Clean; 01=TW Clean; 02=Crunch; 03=Combo Drive; 04=Combo Lead; 05=MS Hi Gain; 06=Modern Stack | (comentado) `preamp_a_custom_type`:818 | `preamp_a_custom_type`:3654 | M-A* |
| `60 00 00 64` | 6316 | PreAmp A | 00..64 → -50..+50 | (comentado) `preamp_a_custom_bottom`:819 | `preamp_a_custom_bottom`:3655 | M-A* |
| `60 00 00 65` | 6319 | PreAmp A | 00..64 → -50..+50 | (comentado) `preamp_a_custom_edge`:820 | `preamp_a_custom_edge`:3656 | M-A* |
| `60 00 00 66` | 6322 | PreAmp A | 00..64 → -50..+50 |  |  | M |
| `60 00 00 67` | 6325 | PreAmp A | 00..64 → -50..+50 |  |  | M |
| `60 00 00 68` | 6328 | PreAmp A | 00..64 → -50..+50 | (comentado) `preamp_a_custom_preamp_low`:821 | `preamp_a_custom_preamp_low`:3657 | M-A* |
| `60 00 00 69` | 6331 | PreAmp A | 00..64 → -50..+50 | (comentado) `preamp_a_custom_preamp_high`:822 | `preamp_a_custom_preamp_high`:3658 | M-A* |
| `60 00 00 6A` | 6334 | PreAmp A | 00..64 → -50..+50 | (comentado) `preamp_a_custom_char`:823 | `preamp_a_custom_char`:3659 | M-A* |
| `60 00 00 6B` | 6337 | PreAmp A | 00..0A → 05..15 " | (comentado) `preamp_a_custom_sp_size`:824 |  | M-A* |
| `60 00 00 6C` | 6340 | PreAmp A | 00..14 → -10..+10 | (comentado) `preamp_a_custom_sp_color_low`:825 |  | M-A* |
| `60 00 00 6D` | 6343 | PreAmp A | 00..14 → -10..+10 | (comentado) `preamp_a_custom_sp_color_high`:826 |  | M-A* |
| `60 00 00 6E` | 6346 | PreAmp A | 00=x1; 01=x2; 02=x4; 03=x8 | (comentado) `preamp_a_custom_sp_num`:827 |  | M-A* |
| `60 00 00 6F` | 6352 | PreAmp A | 00=open; 01=closed | (comentado) `preamp_a_custom_sp_cabinet`:828 |  | M-A* |
| `60 00 00 70`..`7F` | 6356–6371 | (sem definição) | — | — | — | NÃO ENCONTRADO |

#### Bloco `60 00 01 00`..`60 00 01 7F` — rótulo no midi.xml: "" (linha 6374)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 01 00` | 6376 | PreAmp B | 00=Off; 01=On | (comentado) `preamp_b_on_off`:829 |  | M-A* |
| `60 00 01 01` | 6380 | PreAmp B | 00=Natural Clean; 01=Full Range; 02=Combo Crunch; 03=Stack Crunch; 04=HiGain Stack; 05=Power Drive; 06=Extreme Lead; 07=Core Metal; 08=JC-120; 09=Clean Twin; 0A=Pro Crunch; 0B=Tweed; 0C=Deluxe Crunch; 0D=VO Drive; 0E=VO Lead; 0F=Match Drive; 10=BG Lead; 11=BG Drive; 12=MS-1959 I; 13=MS-1959 I+II; 14=R-Fier Vintage; 15=R-Fier Modern; 16=T-Amp Lead; 17=SLDN; 18=5150 Drive; 19=Custom; 1A=Bogner Uber; 1B=Orange Rocker | (comentado) `preamp_b_type`:830 |  | M-A* |
| `60 00 01 02` | 6410 | PreAmp B | 00..78 → 00..120 | (comentado) `preamp_b_gain`:831 |  | M-A* |
| `60 00 01 03` | 6413 | PreAmp B | 00..14 → -10..+10 | (comentado) `preamp_b_t_comp`:832 |  | M-A* |
| `60 00 01 04` | 6416 | PreAmp B | 00..64 → 00..100 | (comentado) `preamp_b_bass`:833 |  | M-A* |
| `60 00 01 05` | 6419 | PreAmp B | 00..64 → 00..100 | (comentado) `preamp_b_middle`:834 |  | M-A* |
| `60 00 01 06` | 6422 | PreAmp B | 00..64 → 00..100 | (comentado) `preamp_b_treble`:835 |  | M-A* |
| `60 00 01 07` | 6425 | PreAmp B | 00..64 → 00..100 | (comentado) `preamp_b_presence`:836 |  | M-A* |
| `60 00 01 08` | 6428 | PreAmp B | 00..64 → 00..100 | (comentado) `preamp_b_level`:837 |  | M-A* |
| `60 00 01 09` | 6431 | PreAmp B | 00=Off; 01=On | (comentado) `preamp_b_bright`:838 |  | M-A* |
| `60 00 01 0A` | 6435 | PreAmp B | 00=Low; 01=Middle; 02=High | (comentado) `preamp_b_gain_sw`:839 |  | M-A* |
| `60 00 01 0B` | 6440 | PreAmp B | 00=Off; 01=On | (comentado) `preamp_b_solo_sw`:840 |  | M-A* |
| `60 00 01 0C` | 6444 | PreAmp B | 00..64 → 00..100 | (comentado) `preamp_b_solo_level`:841 |  | M-A* |
| `60 00 01 0D` | 6447 | PreAmp B | 00=Off; 01=ORIGINAL; 02=1x8"; 03=1x10"; 04=1x12"; 05=2x12"; 06=4x10"; 07=4x12"; 08=8x12"; 09=Custom | (comentado) `preamp_b_sp_type`:842 |  | M-A* |
| `60 00 01 0E` | 6459 | PreAmp B | 00=DYN57; 01=DYN421; 02=CND451; 03=CND87; 04=FLAT | (comentado) `preamp_b_mic_type`:843 |  | M-A* |
| `60 00 01 0F` | 6466 | PreAmp B | 00=Off Mic; 01=On Mic | (comentado) `preamp_b_mic_dis`:844 |  | M-A* |
| `60 00 01 10` | 6470 | PreAmp B | 00=Center; 01..0A → 01..10 cm | (comentado) `preamp_b_mic_pos`:845 |  | M-A* |
| `60 00 01 11` | 6474 | PreAmp B | 00..64 → 00..100 | (comentado) `preamp_b_mic_level`:846 |  | M-A* |
| `60 00 01 12` | 6477 | PreAmp B | 00..64 → 00..100 | (comentado) `preamp_b_direct_mix`:847 |  | M-A* |
| `60 00 01 13` | 6480 | PreAmp B | 00=JC Clean; 01=TW Clean; 02=Crunch; 03=Combo Drive; 04=Combo Lead; 05=MS Hi Gain; 06=Modern Stack | (comentado) `preamp_b_custom_type`:848 |  | M-A* |
| `60 00 01 14` | 6489 | PreAmp B | 00..64 → -50..+50 | (comentado) `preamp_b_custom_bottom`:849 |  | M-A* |
| `60 00 01 15` | 6492 | PreAmp B | 00..64 → -50..+50 | (comentado) `preamp_b_custom_edge`:850 |  | M-A* |
| `60 00 01 16` | 6495 | PreAmp B | 00..64 → -50..+50 |  |  | M |
| `60 00 01 17` | 6498 | PreAmp B | 00..64 → -50..+50 |  |  | M |
| `60 00 01 18` | 6501 | PreAmp B | 00..64 → -50..+50 | (comentado) `preamp_b_custom_preamp_low`:851 |  | M-A* |
| `60 00 01 19` | 6504 | PreAmp B | 00..64 → -50..+50 | (comentado) `preamp_b_custom_preamp_high`:852 |  | M-A* |
| `60 00 01 1A` | 6507 | PreAmp B | 00..64 → -50..+50 | (comentado) `preamp_b_custom_char`:853 |  | M-A* |
| `60 00 01 1B` | 6510 | PreAmp B | 00..0A → 05..15 " | (comentado) `preamp_b_custom_sp_size`:854 |  | M-A* |
| `60 00 01 1C` | 6513 | PreAmp B | 00..14 → -10..+10 | (comentado) `preamp_b_custom_sp_color_low`:855 |  | M-A* |
| `60 00 01 1D` | 6516 | PreAmp B | 00..14 → -10..+10 | (comentado) `preamp_b_custom_sp_color_high`:856 |  | M-A* |
| `60 00 01 1E` | 6519 | PreAmp B | 00=x1; 01=x2; 02=x4; 03=x8 | (comentado) `preamp_b_custom_sp_num`:857 |  | M-A* |
| `60 00 01 1F` | 6525 | PreAmp B | 00=open; 01=closed | (comentado) `preamp_b_custom_sp_cabinet`:858 |  | M-A* |
| `60 00 01 20`..`2F` | 6529–6544 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 01 30` | 6545 | Equalizer | 00=Off; 01=On | `eq_on_off`:859 |  | M-A |
| `60 00 01 31` | 6549 | Equalizer | 00=FLAT; 01=20.0Hz; 02=25.0Hz; 03=31.5Hz; 04=40.0Hz; 05=50.0Hz; 06=63.0Hz; 07=80.0Hz; 08=100Hz; 09=125Hz; 0A=160Hz; 0B=200Hz; 0C=250Hz; 0D=315Hz; 0E=400Hz; 0F=500Hz; 10=630Hz; 11=800Hz | `eq_low_cut`:860 |  | M-A |
| `60 00 01 32` | 6569 | Equalizer | 00..28 → -20..+20 dB | `eq_low_gain`:861 |  | M-A |
| `60 00 01 33` | 6572 | Equalizer | 00=20.0Hz; 01=25.0Hz; 02=31.5Hz; 03=40.0Hz; 04=50.0Hz; 05=63.0Hz; 06=80.0Hz; 07=100Hz; 08=125Hz; 09=160Hz; 0A=200Hz; 0B=250Hz; 0C=315Hz; 0D=400Hz; 0E=500Hz; 0F=630Hz; 10=800Hz; 11=1.00k; 12=1.25k; 13=1.60k; 14=2.00k; 15=2.50k; 16=3.15k; 17=4.00k; 18=5.00k; 19=6.30k; 1A=8.00k; 1B=10.0k | `eq_low_mid_freq`:862 |  | M-A |
| `60 00 01 34` | 6602 | Equalizer | 00=0.5; 01=1; 02=2; 03=4; 04=8; 05=16 | `eq_low_mid_q`:863 |  | M-A |
| `60 00 01 35` | 6610 | Equalizer | 00..28 → -20..+20 dB | `eq_low_mid_gain`:864 |  | M-A |
| `60 00 01 36` | 6613 | Equalizer | 00=20.0Hz; 01=25.0Hz; 02=31.5Hz; 03=40.0Hz; 04=50.0Hz; 05=63.0Hz; 06=80.0Hz; 07=100Hz; 08=125Hz; 09=160Hz; 0A=200Hz; 0B=250Hz; 0C=315Hz; 0D=400Hz; 0E=500Hz; 0F=630Hz; 10=800Hz; 11=1.00k; 12=1.25k; 13=1.60k; 14=2.00k; 15=2.50k; 16=3.15k; 17=4.00k; 18=5.00k; 19=6.30k; 1A=8.00k; 1B=10.0k | `eq_high_mid_freq`:865 |  | M-A |
| `60 00 01 37` | 6643 | Equalizer | 00=0.5; 01=1; 02=2; 03=4; 04=8; 05=16 | `eq_high_mid_q`:866 |  | M-A |
| `60 00 01 38` | 6651 | Equalizer | 00..28 → -20..+20 dB | `eq_high_mid_gain`:867 |  | M-A |
| `60 00 01 39` | 6654 | Equalizer | 00..28 → -20..+20 dB | `eq_high_gain`:868 |  | M-A |
| `60 00 01 3A` | 6657 | Equalizer | 00=630Hz; 01=800Hz; 02=1.00k; 03=1.25k; 04=1.60k; 05=2.00k; 06=2.50k; 07=3.15k; 08=4.00k; 09=5.00k; 0A=6.00k; 0B=8.00k; 0C=10.0k; 0D=12.5k; 0E=FLAT | `eq_high_cut`:869 |  | M-A |
| `60 00 01 3B` | 6674 | Equalizer | 00..28 → -20..+20 dB | `eq_level`:870 |  | M-A |
| `60 00 01 3C`..`3F` | 6677–6680 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 01 40` | 6681 | FX1: / On/Off | 00=Off; 01=On | `fx1_on_off`:871 | `fx1_on_off`:3660 | M-A |
| `60 00 01 41` | 6685 | FX1: / Type | 00=ADV.COMP; 01=LIMITER; 02=T.WAH; 03=GRAPHIC EQ; 04=PARA EQ; 05=TONE MODIFY; 06=GUITAR SIM.; 07=AC GUITAR SIM; 08=SLOW GEAR; 09=OCTAVE; 0A=PITCH SHIFTER; 0B=HARMONIST; 0C=OVER TONE; 0D=FEEDBACKER; 0E=AC.PROCESSOR; 0F=PHASER; 10=FLANGER; 11=TREMOLO; 12=ROTARY; 13=UNI-V; 14=VIBRATO; 15=CHORUS; 16=SUB DELAY | `fx1_fx_type`:872 | `fx1_fx_type`:3661 | M-A |
| `60 00 01 42` | 6710 | FX1: / ODDS: | 00=Mid Boost; 01=Clean Boost; 02=Treble Boost; 03=Crunch; 04=Natural OD; 05=Warm OD; 06=Fat DS; 07=Lead DS; 08=Metal DS; 09=OCT Fuzz; 0A=Blues OD; 0B=OD-1; 0C=Tubescreamer; 0D=Turbo OD; 0E=Dist; 0F=Rat; 10=GuV DS; 11=DST+; 12=Metal Zone; 13='60s Fuzz; 14=Muff Fuzz | `fx1_sub_od_ds_type`:873 | `fx1_sub_od_ds_type`:3662 | M-A |
| `60 00 01 43` | 6733 | FX1: / ODDS: | 00..78 → 00..120 | `fx1_sub_od_ds_drive`:874 | `fx1_sub_od_ds_drive`:3663 | M-A |
| `60 00 01 44` | 6736 | FX1: / ODDS: | 00..64 → -50..+50 | `fx1_sub_od_ds_bottom`:875 | `fx1_sub_od_ds_bottom`:3664 | M-A |
| `60 00 01 45` | 6739 | FX1: / ODDS: | 00..64 → -50..+50 | `fx1_sub_od_ds_tone`:876 | `fx1_sub_od_ds_tone`:3665 | M-A |
| `60 00 01 46` | 6742 | FX1: / ODDS: | 00=Off; 01=On | `fx1_sub_od_ds_solo_sw`:877 | `fx1_sub_od_ds_solo_sw`:3666 | M-A |
| `60 00 01 47` | 6746 | FX1: / ODDS: | 00..64 → 00..100 | `fx1_sub_od_ds_solo_level`:878 | `fx1_sub_od_ds_solo_level`:3667 | M-A |
| `60 00 01 48` | 6749 | FX1: / ODDS: | 00..64 → 00..100 | `fx1_sub_od_ds_effect_level`:879 | `fx1_sub_od_ds_effect_level`:3668 | M-A |
| `60 00 01 49` | 6752 | FX1: / ODDS: | 00..64 → 00..100 | `fx1_sub_od_ds_direct_mix`:880 | `fx1_sub_od_ds_direct_mix`:3669 | M-A |
| `60 00 01 4A` | 6755 | FX1: |  |  |  | B |
| `60 00 01 4B` | 6756 | FX1: |  |  |  | B |
| `60 00 01 4C` | 6757 | FX1: / TW: / Mode | 00=LPF; 01=BPF | `fx1_t_wah_mode`:881 | `fx1_t_wah_mode`:3670 | M-A |
| `60 00 01 4D` | 6761 | FX1: / TW: / Polarity | 00=Down; 01=Up | `fx1_t_wah_polar`:882 | `fx1_t_wah_polar`:3671 | M-A |
| `60 00 01 4E` | 6765 | FX1: / TW: / Sens | 00..64 → 00..100 | `fx1_t_wah_sens`:883 | `fx1_t_wah_sens`:3672 | M-A |
| `60 00 01 4F` | 6768 | FX1: / TW: / Freq | 00..64 → 00..100 | `fx1_t_wah_freq`:884 | `fx1_t_wah_freq`:3673 | M-A |
| `60 00 01 50` | 6771 | FX1: / TW: / Peak | 00..64 → 00..100 | `fx1_t_wah_peak`:885 | `fx1_t_wah_peak`:3674 | M-A |
| `60 00 01 51` | 6774 | FX1: / TW: / Direct Mix | 00..64 → 00..100 | `fx1_t_wah_direct_mix`:886 | `fx1_t_wah_direct_mix`:3675 | M-A |
| `60 00 01 52` | 6777 | FX1: / TW: / Effect | 00..64 → 00..100 | `fx1_t_wah_effect_level`:887 | `fx1_t_wah_effect_level`:3676 | M-A |
| `60 00 01 53` | 6780 | FX1: |  |  |  | B |
| `60 00 01 54` | 6781 | FX1: / AW: | 00=LPF; 01=BPF | `fx1_auto_wah_mode`:888 | `fx1_auto_wah_mode`:3677 | M-A |
| `60 00 01 55` | 6785 | FX1: / AW: | 00..64 → 00..100 | `fx1_auto_wah_freq`:889 | `fx1_auto_wah_freq`:3678 | M-A |
| `60 00 01 56` | 6788 | FX1: / AW: | 00..64 → 00..100 | `fx1_auto_wah_peak`:890 | `fx1_auto_wah_peak`:3679 | M-A |
| `60 00 01 57` | 6791 | FX1: / AW: | 00..64 → 00..100 | `fx1_auto_wah_rate`:891 | `fx1_auto_wah_rate`:3680 | M-A |
| `60 00 01 58` | 6794 | FX1: / AW: | 00..64 → 00..100 | `fx1_auto_wah_depth`:892 | `fx1_auto_wah_depth`:3681 | M-A |
| `60 00 01 59` | 6797 | FX1: / AW: | 00..64 → 00..100 | `fx1_auto_wah_direct_mix`:893 | `fx1_auto_wah_direct_mix`:3682 | M-A |
| `60 00 01 5A` | 6800 | FX1: / AW: | 00..64 → 00..100 | `fx1_auto_wah_effect_level`:894 | `fx1_auto_wah_effect_level`:3683 | M-A |
| `60 00 01 5B` | 6803 | FX1: |  |  |  | B |
| `60 00 01 5C` | 6804 | FX1: / SWAH: | 00=CRY WAH; 01=VO WAH; 02=Fat WAH; 03=Light WAH; 04=7string WAH; 05=Reso WAH |  |  | M |
| `60 00 01 5D` | 6812 | FX1: / SWAH: | 00..64 → 00..100 | `fx1_sub_wah_type`:895 | `fx1_sub_wah_type`:3684 | M-A |
| `60 00 01 5E` | 6815 | FX1: / SWAH: | 00..64 → 00..100 | `fx1_sub_wah_pedal_pos`:896 | `fx1_sub_wah_pedal_pos`:3685 | M-A |
| `60 00 01 5F` | 6818 | FX1: / SWAH: | 00..64 → 00..100 | `fx1_sub_wah_pedal_min`:897 | `fx1_sub_wah_pedal_min`:3686 | M-A |
| `60 00 01 60` | 6821 | FX1: / SWAH: | 00..64 → 00..100 | `fx1_sub_wah_pedal_max`:898 | `fx1_sub_wah_pedal_max`:3687 | M-A |
| `60 00 01 61` | 6824 | FX1: / SWAH: | 00..64 → 00..100 | `fx1_sub_wah_effect_level`:899 | `fx1_sub_wah_effect_level`:3688 | M-A |
| `60 00 01 62` | 6827 | FX1: |  | `fx1_sub_wah_direct_mix`:900 | `fx1_sub_wah_direct_mix`:3689 | M |
| `60 00 01 63` | 6828 | FX1: / ACS: / Type | 00=BOSS Comp; 01=Hi-BAND; 02=Light; 03=D-Comp; 04=Orange; 05=Fat; 06=Mild; 07=Stereo | `fx1_adv_comp_type`:901 | `fx1_adv_comp_type`:3690 | M-A |
| `60 00 01 64` | 6838 | FX1: / ACS: / Sustain | 00..64 → 00..100 | `fx1_adv_comp_sustain`:902 | `fx1_adv_comp_sustain`:3691 | M-A |
| `60 00 01 65` | 6841 | FX1: / ACS: / Attack | 00..64 → 00..100 | `fx1_adv_comp_attack`:903 | `fx1_adv_comp_attack`:3692 | M-A |
| `60 00 01 66` | 6844 | FX1: / ACS: / Tone | 00..64 → -50..+50 | `fx1_adv_comp_tone`:904 | `fx1_adv_comp_tone`:3693 | M-A |
| `60 00 01 67` | 6847 | FX1: / ACS: / Effect | 00..64 → 00..100 | `fx1_adv_comp_level`:905 | `fx1_adv_comp_level`:3694 | M-A |
| `60 00 01 68` | 6850 | FX1: |  |  |  | B |
| `60 00 01 69` | 6851 | FX1: / LM: / Type | 00=BOSS Limiter; 01=Rack 160D; 02=Vtg Rack U | `fx1_limiter_type`:906 | `fx1_limiter_type`:3695 | M-A |
| `60 00 01 6A` | 6856 | FX1: / LM: / Attack | 00..64 → 00..100 | `fx1_limiter_attack`:907 | `fx1_limiter_attack`:3696 | M-A |
| `60 00 01 6B` | 6859 | FX1: / LM: / Thresh | 00..64 → 00..100 | `fx1_limiter_thresh`:908 | `fx1_limiter_thresh`:3697 | M-A |
| `60 00 01 6C` | 6862 | FX1: / LM: / Ratio | 00=1:1; 01=1.2:1; 02=1.4:1; 03=1.6:1; 04=1.8:1; 05=2:1; 06=2.3:1; 07=2.6:1; 08=3:1; 09=3.5:1; 0A=4:1; 0B=5:1; 0C=6:1; 0D=8:1; 0E=10:1; 0F=12:1; 10=20:1; 11=oo:1 | `fx1_limiter_ratio`:909 | `fx1_limiter_ratio`:3698 | M-A |
| `60 00 01 6D` | 6882 | FX1: / LM: / Release | 00..64 → 00..100 | `fx1_limiter_release`:910 | `fx1_limiter_release`:3699 | M-A |
| `60 00 01 6E` | 6885 | FX1: / LM: / Effect | 00..64 → 00..100 | `fx1_limiter_level`:911 | `fx1_limiter_level`:3700 | M-A |
| `60 00 01 6F` | 6888 | FX1: |  |  |  | B |
| `60 00 01 70` | 6889 | FX1: / GEQ: / 100Hz | 00..28 → -20..+20 dB | `fx1_graphic_eq_31hz`:912 | `fx1_graphic_eq_31hz`:3701 | M-A |
| `60 00 01 71` | 6892 | FX1: / GEQ: / 200Hz | 00..28 → -20..+20 dB | `fx1_graphic_eq_62hz`:913 | `fx1_graphic_eq_62hz`:3702 | M-A |
| `60 00 01 72` | 6895 | FX1: / GEQ: / 400Hz | 00..28 → -20..+20 dB | `fx1_graphic_eq_125hz`:914 | `fx1_graphic_eq_125hz`:3703 | M-A |
| `60 00 01 73` | 6898 | FX1: / GEQ: / 800Hz | 00..28 → -20..+20 dB | `fx1_graphic_eq_250hz`:915 | `fx1_graphic_eq_250hz`:3704 | M-A |
| `60 00 01 74` | 6901 | FX1: / GEQ: / 1.6KHz | 00..28 → -20..+20 dB | `fx1_graphic_eq_500hz`:916 | `fx1_graphic_eq_500hz`:3705 | M-A |
| `60 00 01 75` | 6904 | FX1: / GEQ: / 3.2KHz | 00..28 → -20..+20 dB | `fx1_graphic_eq_1khz`:917 | `fx1_graphic_eq_1khz`:3706 | M-A |
| `60 00 01 76` | 6907 | FX1: / GEQ: / 6.4KHz | 00..28 → -20..+20 dB | `fx1_graphic_eq_2khz`:918 | `fx1_graphic_eq_2khz`:3707 | M-A |
| `60 00 01 77` | 6910 | FX1: / GEQ: / 16KHz | 00..28 → -20..+20 dB | `fx1_graphic_eq_4khz`:919 | `fx1_graphic_eq_4khz`:3708 | M-A |
| `60 00 01 78` | 6913 | FX1: / GEQ: | 00..28 → -20..+20 dB | `fx1_graphic_eq_8khz`:920 | `fx1_graphic_eq_8khz`:3709 | M-A |
| `60 00 01 79` | 6916 | FX1: / GEQ: | 00..28 → -20..+20 dB | `fx1_graphic_eq_16khz`:921 | `fx1_graphic_eq_16khz`:3710 | M-A |
| `60 00 01 7A` | 6919 | FX1: / GEQ: / Level | 00..28 → -20..+20 dB | `fx1_graphic_eq_level`:922; `fx1_harmonist_hr1db`:1003 | `fx1_graphic_eq_level`:3711; `fx1_harmonist_hr1db`:3788 | M-A |
| `60 00 01 7B` | 6922 | FX1: |  |  |  | B |
| `60 00 01 7C` | 6923 | FX1: / SEQ: / Lo Cut Off | 00=FLAT; 01=20.0Hz; 02=25.0Hz; 03=31.5Hz; 04=40.0Hz; 05=50.0Hz; 06=63.0Hz; 07=80.0Hz; 08=100Hz; 09=125Hz; 0A=160Hz; 0B=200Hz; 0C=250Hz; 0D=315Hz; 0E=400Hz; 0F=500Hz; 10=630Hz; 11=800Hz | `fx1_parametric_eq_low_cut`:923 | `fx1_parametric_eq_low_cut`:3712 | M-A |
| `60 00 01 7D` | 6943 | FX1: / SEQ: / Lo Gain | 00..28 → -20..+20 dB | `fx1_parametric_eq_low_gain`:924 | `fx1_parametric_eq_low_gain`:3713 | M-A |
| `60 00 01 7E` | 6946 | FX1: / SEQ: / Lo Mid Freq | 00=20.0Hz; 01=25.0Hz; 02=31.5Hz; 03=40.0Hz; 04=50.0Hz; 05=63.0Hz; 06=80.0Hz; 07=100Hz; 08=125Hz; 09=160Hz; 0A=200Hz; 0B=250Hz; 0C=315Hz; 0D=400Hz; 0E=500Hz; 0F=630Hz; 10=800Hz; 11=1.00k; 12=1.25k; 13=1.60k; 14=2.00k; 15=2.50k; 16=3.15k; 17=4.00k; 18=5.00k; 19=6.30k; 1A=8.00k; 1B=10.0k | `fx1_parametric_eq_low_mid_freq`:925 | `fx1_parametric_eq_low_mid_freq`:3714 | M-A |
| `60 00 01 7F` | 6976 | FX1: / SEQ: / Lo Mid Q | 00=0.5; 01=1; 02=2; 03=4; 04=8; 05=16 | `fx1_parametric_eq_low_mid_q`:926 | `fx1_parametric_eq_low_mid_q`:3715 | M-A |

#### Bloco `60 00 02 00`..`60 00 02 7F` — rótulo no midi.xml: "FX1" (linha 6986)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 02 00` | 6988 | FX1: / SEQ: / Lo Mid Gain | 00..28 → -20..+20 dB | `fx1_parametric_eq_low_mid_gain`:927 | `fx1_parametric_eq_low_mid_gain`:3716 | M-A |
| `60 00 02 01` | 6991 | FX1: / SEQ: / Hi Mid Freq | 00=20.0Hz; 01=25.0Hz; 02=31.5Hz; 03=40.0Hz; 04=50.0Hz; 05=63.0Hz; 06=80.0Hz; 07=100Hz; 08=125Hz; 09=160Hz; 0A=200Hz; 0B=250Hz; 0C=315Hz; 0D=400Hz; 0E=500Hz; 0F=630Hz; 10=800Hz; 11=1.00k; 12=1.25k; 13=1.60k; 14=2.00k; 15=2.50k; 16=3.15k; 17=4.00k; 18=5.00k; 19=6.30k; 1A=8.00k; 1B=10.0k | `fx1_parametric_eq_high_mid_freq`:928 | `fx1_parametric_eq_high_mid_freq`:3717 | M-A |
| `60 00 02 02` | 7021 | FX1: / SEQ: / Hi Mid Q | 00=0.5; 01=1; 02=2; 03=4; 04=8; 05=16 | `fx1_parametric_eq_high_mid_q`:929 | `fx1_parametric_eq_high_mid_q`:3718 | M-A |
| `60 00 02 03` | 7029 | FX1: / SEQ: / Hi Mid Gain | 00..28 → -20..+20 dB | `fx1_parametric_eq_high_mid_gain`:930 | `fx1_parametric_eq_high_mid_gain`:3719 | M-A |
| `60 00 02 04` | 7032 | FX1: / SEQ: / Hi Gain | 00..28 → -20..+20 dB | `fx1_parametric_eq_high_gain`:931 | `fx1_parametric_eq_high_gain`:3720 | M-A |
| `60 00 02 05` | 7035 | FX1: / SEQ: / Hi Cut Off | 00=630Hz; 01=800Hz; 02=1.00k; 03=1.25k; 04=1.60k; 05=2.00k; 06=2.50k; 07=3.15k; 08=4.00k; 09=5.00k; 0A=6.00k; 0B=8.00k; 0C=10.0k; 0D=12.5k; 0E=FLAT | `fx1_parametric_eq_high_cut`:932 | `fx1_parametric_eq_high_cut`:3721 | M-A |
| `60 00 02 06` | 7052 | FX1: / SEQ: / Level | 00..28 → -20..+20 dB | `fx1_parametric_eq_level`:933 | `fx1_parametric_eq_level`:3722 | M-A |
| `60 00 02 07` | 7055 | FX1: |  |  |  | B |
| `60 00 02 08` | 7056 | FX1: / TM: / Type | 00=Fat; 01=Presence; 02=Mild; 03=Tight; 04=Enhance; 05=Resonator1; 06=Resonator2; 07=Resonator3 | `fx1_tone_modify_type`:934 | `fx1_tone_modify_type`:3723 | M-A |
| `60 00 02 09` | 7066 | FX1: / TM: / Reson. | 00..64 → 00..100 | `fx1_tone_modify_reso`:935 | `fx1_tone_modify_reso`:3724 | M-A |
| `60 00 02 0A` | 7069 | FX1: / TM: / Low | 00..64 → -50..+50 | `fx1_tone_modify_low`:936 | `fx1_tone_modify_low`:3725 | M-A |
| `60 00 02 0B` | 7072 | FX1: / TM: / High | 00..64 → -50..+50 | `fx1_tone_modify_high`:937 | `fx1_tone_modify_high`:3726 | M-A |
| `60 00 02 0C` | 7075 | FX1: / TM: / Effect | 00..64 → 00..100 | `fx1_tone_modify_level`:938 | `fx1_tone_modify_level`:3727 | M-A |
| `60 00 02 0D` | 7078 | FX1: |  |  |  | B |
| `60 00 02 0E` | 7079 | FX1: / GS: / Type | 00=S->H; 01=H->S; 02=H->HF; 03=S->Hollow; 04=H->Hollow; 05=S->AC; 06=H->AC; 07=P->AC | `fx1_guitar_sim_type`:939 | `fx1_guitar_sim_type`:3728 | M-A |
| `60 00 02 0F` | 7089 | FX1: / GS: / Low | 00..64 → -50..+50 | `fx1_guitar_sim_low`:940 | `fx1_guitar_sim_low`:3729 | M-A |
| `60 00 02 10` | 7092 | FX1: / GS: / High | 00..64 → -50..+50 | `fx1_guitar_sim_high`:941 | `fx1_guitar_sim_high`:3730 | M-A |
| `60 00 02 11` | 7095 | FX1: / GS: / Effect | 00..64 → 00..100 | `fx1_guitar_sim_level`:942 | `fx1_guitar_sim_level`:3731 | M-A |
| `60 00 02 12` | 7098 | FX1: / GS: / Body | 00..64 → 00..100 | `fx1_guitar_sim_body`:943 | `fx1_guitar_sim_body`:3732 | M-A |
| `60 00 02 13` | 7101 | FX1: |  |  |  | B |
| `60 00 02 14` | 7102 | FX1: / SG: / Sens | 00..64 → 00..100 | `fx1_slow_gear_sens`:944 | `fx1_slow_gear_sens`:3733 | M-A |
| `60 00 02 15` | 7105 | FX1: / SG: / Rise Time | 00..64 → 00..100 | `fx1_slow_gear_rise_time`:945 | `fx1_slow_gear_rise_time`:3734 | M-A |
| `60 00 02 16` | 7108 | FX1: / SG: / Level | 00..64 → 00..100 | `fx1_slow_gear_level`:946 | `fx1_slow_gear_level`:3735 | M-A |
| `60 00 02 17` | 7111 | FX1: |  |  |  | B |
| `60 00 02 18` | 7112 | FX1: / DF: | 00..64 → -50..+50 | `fx1_defretter_tone`:947 | `fx1_defretter_tone`:3736 | M-A |
| `60 00 02 19` | 7115 | FX1: / DF: | 00..64 → 00..100 | `fx1_defretter_sens`:948 | `fx1_defretter_sens`:3737 | M-A |
| `60 00 02 1A` | 7118 | FX1: / DF: | 00..64 → 00..100 | `fx1_defretter_attack`:949 | `fx1_defretter_attack`:3738 | M-A |
| `60 00 02 1B` | 7121 | FX1: / DF: | 00..64 → 00..100 | `fx1_defretter_depth`:950 | `fx1_defretter_depth`:3739 | M-A |
| `60 00 02 1C` | 7124 | FX1: / DF: | 00..64 → 00..100 | `fx1_defretter_reso`:951 | `fx1_defretter_reso`:3740 | M-A |
| `60 00 02 1D` | 7127 | FX1: / DF: | 00..64 → 00..100 | `fx1_defretter_effect_level`:952 | `fx1_defretter_effect_level`:3741 | M-A |
| `60 00 02 1E` | 7130 | FX1: / DF: | 00..64 → 00..100 | `fx1_defretter_direct_mix`:953 | `fx1_defretter_direct_mix`:3742 | M-A |
| `60 00 02 1F` | 7133 | FX1: |  |  |  | B |
| `60 00 02 20` | 7134 | FX1: / WSY: | 00=SAW; 01=SQUARE | `fx1_wave_synth_wave`:954 | `fx1_wave_synth_wave`:3743 | M-A |
| `60 00 02 21` | 7138 | FX1: / WSY: | 00..64 → 00..100 | `fx1_wave_synth_cutoff`:955 | `fx1_wave_synth_cutoff`:3744 | M-A |
| `60 00 02 22` | 7141 | FX1: / WSY: | 00..64 → 00..100 | `fx1_wave_synth_reso`:956 | `fx1_wave_synth_reso`:3745 | M-A |
| `60 00 02 23` | 7144 | FX1: / WSY: | 00..64 → 00..100 | `fx1_wave_synth_filter_sens`:957 | `fx1_wave_synth_filter_sens`:3746 | M-A |
| `60 00 02 24` | 7147 | FX1: / WSY: | 00..64 → 00..100 | `fx1_wave_synth_filter_decay`:958 | `fx1_wave_synth_filter_decay`:3747 | M-A |
| `60 00 02 25` | 7150 | FX1: / WSY: | 00..64 → 00..100 | `fx1_wave_synth_filter_depth`:959 | `fx1_wave_synth_filter_depth`:3748 | M-A |
| `60 00 02 26` | 7153 | FX1: / WSY: | 00..64 → 00..100 | `fx1_wave_synth_synth_level`:960 | `fx1_wave_synth_synth_level`:3749 | M-A |
| `60 00 02 27` | 7156 | FX1: / WSY: | 00..64 → 00..100 | `fx1_wave_synth_direct_mix`:961 | `fx1_wave_synth_direct_mix`:3750 | M-A |
| `60 00 02 28` | 7159 | FX1: |  |  |  | B |
| `60 00 02 29` | 7160 | FX1: / STR: | 00..64 → -50..+50 | `fx1_sitar_sim_tone`:962 | `fx1_sitar_sim_tone`:3751 | M-A |
| `60 00 02 2A` | 7163 | FX1: / STR: | 00..64 → 00..100 | `fx1_sitar_sim_sens`:963 | `fx1_sitar_sim_sens`:3752 | M-A |
| `60 00 02 2B` | 7166 | FX1: / STR: | 00..64 → 00..100 | `fx1_sitar_sim_depth`:964 | `fx1_sitar_sim_depth`:3753 | M-A |
| `60 00 02 2C` | 7169 | FX1: / STR: | 00..64 → 00..100 | `fx1_sitar_sim_reso`:965 | `fx1_sitar_sim_reso`:3754 | M-A |
| `60 00 02 2D` | 7172 | FX1: / STR: | 00..64 → 00..100 | `fx1_sitar_sim_buzz`:966 | `fx1_sitar_sim_buzz`:3755 | M-A |
| `60 00 02 2E` | 7175 | FX1: / STR: | 00..64 → 00..100 | `fx1_sitar_sim_effect_level`:967 | `fx1_sitar_sim_effect_level`:3756 | M-A |
| `60 00 02 2F` | 7178 | FX1: / STR: | 00..64 → 00..100 | `fx1_sitar_sim_direct_mix`:968 | `fx1_sitar_sim_direct_mix`:3757 | M-A |
| `60 00 02 30` | 7181 | FX1: |  |  |  | B |
| `60 00 02 31` | 7182 | FX1: / OC: / Octave -1 | 00..64 → 00..100 | `fx1_octave_range`:969 | `fx1_octave_range`:3758 | M-A |
| `60 00 02 32` | 7185 | FX1: / OC: / Octave -2 | 00..64 → 00..100 | `fx1_octave_level`:970 | `fx1_octave_level`:3759 | M-A |
| `60 00 02 33` | 7188 | FX1: / OC: / Direct Mix | 00..64 → 00..100 | `fx1_octave_direct_mix`:971 | `fx1_octave_direct_mix`:3760 | M-A |
| `60 00 02 34` | 7191 | FX1: |  |  |  | B |
| `60 00 02 35` | 7192 | FX1: / PS: / Voice | 00=1-Voice; 01=2-Mono | `fx1_pitch_shifter_voice`:972 | `fx1_pitch_shifter_voice`:3761 | M-A |
| `60 00 02 36` | 7196 | FX1: / PS: / Mode | 00=Fast; 01=Medium; 02=Slow; 03=Mono | `fx1_pitch_shifter_ps1mode`:973 | `fx1_pitch_shifter_ps1mode`:3762 | M-A |
| `60 00 02 37` | 7202 | FX1: / PS: / Pitch | 00..30 → -24..+24 | `fx1_pitch_shifter_ps1pitch`:974 | `fx1_pitch_shifter_ps1pitch`:3763 | M-A |
| `60 00 02 38` | 7205 | FX1: / PS: / Fine | 00..64 → -50..+50 | `fx1_pitch_shifter_ps1fine`:975 | `fx1_pitch_shifter_ps1fine`:3764 | M-A |
| `60 00 02 39` | 7208 | FX1: / PS: / Pre Delay | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(02,2C) → 00..300 ms; especiais: 02 2C=300 | `fx1_pitch_shifter_ps1pre_dly`[2B]:976; `fx1_pitch_shifter_ps1pre_dly_h`:977 | `fx1_pitch_shifter_ps1pre_dly_h`:3765 | M-A |
| `60 00 02 3A` | 7220 | FX1: |  | `fx1_pitch_shifter_ps1pre_dly_l`:978 | `fx1_pitch_shifter_ps1pre_dly_l`:3766 | M |
| `60 00 02 3B` | 7221 | FX1: / PS: / Effect | 00..64 → 00..100 | `fx1_pitch_shifter_ps1level`:979 | `fx1_pitch_shifter_ps1level`:3767 | M-A |
| `60 00 02 3C` | 7224 | FX1: / PS: / Mode | 00=Fast; 01=Medium; 02=Slow; 03=Mono | `fx1_pitch_shifter_ps2mode`:980 | `fx1_pitch_shifter_ps2mode`:3768 | M-A |
| `60 00 02 3D` | 7230 | FX1: / PS: / Pitch | 00..30 → -24..+24 | `fx1_pitch_shifter_ps2pitch`:981 | `fx1_pitch_shifter_ps2pitch`:3769 | M-A |
| `60 00 02 3E` | 7233 | FX1: / PS: / Fine | 00..64 → -50..+50 | `fx1_pitch_shifter_ps2fine`:982 | `fx1_pitch_shifter_ps2fine`:3770 | M-A |
| `60 00 02 3F` | 7236 | FX1: / PS: / Pre Delay | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(02,2C) → 00..300 ms; especiais: 02 2C=300 | `fx1_pitch_shifter_ps2pre_dly`[2B]:983; `fx1_pitch_shifter_ps2pre_dly_h`:984 | `fx1_pitch_shifter_ps2pre_dly_h`:3771 | M-A |
| `60 00 02 40` | 7248 | FX1: |  | `fx1_pitch_shifter_ps2pre_dly_l`:985 | `fx1_pitch_shifter_ps2pre_dly_l`:3772 | M |
| `60 00 02 41` | 7249 | FX1: / PS: / Voice 2 | 00..64 → 00..100 | `fx1_pitch_shifter_ps2level`:986 | `fx1_pitch_shifter_ps2level`:3773 | M-A |
| `60 00 02 42` | 7252 | FX1: / PS: / Feedback | 00..64 → 00..100 | `fx1_pitch_shifter_ps1f_back`:987 | `fx1_pitch_shifter_ps1f_back`:3774 | M-A |
| `60 00 02 43` | 7255 | FX1: / PS: / Direct | 00..64 → 00..100 | `fx1_pitch_shifter_direct_mix`:988 | `fx1_pitch_shifter_direct_mix`:3775 | M-A |
| `60 00 02 44` | 7258 | FX1: |  |  |  | B |
| `60 00 02 45` | 7259 | FX1: / HR: / Voice | 00=1-Voice; 01=2-Mono | `fx1_harmonist_voice`:989 | `fx1_harmonist_voice`:3776 | M-A |
| `60 00 02 46` | 7263 | FX1: / HR: / Harmony | 00=-2oct; 01=-14th; 02=-13th; 03=-12th; 04=-11th; 05=-10th; 06=-9th; 07=-1oct; 08=-7th; 09=-6th; 0A=-5th; 0B=-4th; 0C=-3rd; 0D=-2nd; 0E=Unison; 0F=+2nd; 10=+3rd; 11=+4th; 12=+5th; 13=+6th; 14=+7th; 15=+1oct; 16=+9th; 17=+10th; 18=+11th; 19=+12th; 1A=+13th; 1B=+14th; 1C=+2oct | `fx1_harmonist_hr1harm`:990 | `fx1_harmonist_hr1harm`:3777 | M-A |
| `60 00 02 47` | 7294 | FX1: / HR: / Pre Delay | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(02,2C) → 00..300 ms; especiais: 02 2C=300ms | `fx1_harmonist_hr1pre_dly`[2B]:991; `fx1_harmonist_hr1pre_dly_h`:992 | `fx1_harmonist_hr1pre_dly_h`:3778 | M-A |
| `60 00 02 48` | 7306 | FX1: |  | `fx1_harmonist_hr1pre_dly_l`:993 | `fx1_harmonist_hr1pre_dly_l`:3779 | M |
| `60 00 02 49` | 7307 | FX1: / HR: / Voice | 00..64 → 00..100 | `fx1_harmonist_hr1level`:994 | `fx1_harmonist_hr1level`:3780 | M-A |
| `60 00 02 4A` | 7310 | FX1: / HR: / Harmony | 00=-2oct; 01=-14th; 02=-13th; 03=-12th; 04=-11th; 05=-10th; 06=-9th; 07=-1oct; 08=-7th; 09=-6th; 0A=-5th; 0B=-4th; 0C=-3rd; 0D=-2nd; 0E=Unison; 0F=+2nd; 10=+3rd; 11=+4th; 12=+5th; 13=+6th; 14=+7th; 15=+1oct; 16=+9th; 17=+10th; 18=+11th; 19=+12th; 1A=+13th; 1B=+14th; 1C=+2oct; 1D=User | `fx1_harmonist_hr2harm`:995 | `fx1_harmonist_hr2harm`:3781 | M-A |
| `60 00 02 4B` | 7342 | FX1: / HR: / Pre Delay | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(02,2C) → 00..300 ms; especiais: 02 2C=300ms | `fx1_harmonist_hr2pre_dly`[2B]:996; `fx1_harmonist_hr2pre_dly_h`:997 | `fx1_harmonist_hr2pre_dly_h`:3782 | M-A |
| `60 00 02 4C` | 7354 | FX1: |  | `fx1_harmonist_hr2pre_dly_l`:998 | `fx1_harmonist_hr2pre_dly_l`:3783 | M |
| `60 00 02 4D` | 7355 | FX1: / HR: / Voice 2 | 00..64 → 00..100 | `fx1_harmonist_hr2level`:999 | `fx1_harmonist_hr2level`:3784 | M-A |
| `60 00 02 4E` | 7358 | FX1: / HR: / FeedBack | 00..64 → 00..100 | `fx1_harmonist_hr1f_back`:1008 | `fx1_harmonist_hr1f_back`:3785 | M-A |
| `60 00 02 4F` | 7361 | FX1: / HR: / Direct | 00..64 → 00..100 | `fx1_harmonist_direct_mix`:1000 | `fx1_harmonist_direct_mix`:3786 | M-A |
| `60 00 02 50` | 7364 | FX1: | 00=-2 C; 01=-2 Db; 02=-2 D; 03=-2 Eb; 04=-2 E; 05=-2 F; 06=-2 F#; 07=-2 G; 08=-2 Ab; 09=-2 A; 0A=-2 Bb; 0B=-2 B; 0C=-1 C; 0D=-1 Db; 0E=-1 D; 0F=-1 Eb; 10=-1 E; 11=-1 F; 12=-1 F#; 13=-1 G; 14=-1 Ab; 15=-1 A; 16=-1 Bb; 17=-1 B; 18=C; 19=Db; 1A=D; 1B=Eb; 1C=E; 1D=F; 1E=F#; 1F=G; 20=Ab; 21=A; 22=Bb; 23=B; 24=+1 C; 25=+1 Db; 26=+1 D; 27=+1 Eb; 28=+1 E; 29=+1 F; 2A=+1 F#; 2B=+1 G; 2C=+1 Ab; 2D=+1 A; 2E=+1 Bb; 2F=+1 B; 30=+2 C | `fx1_harmonist_hr1c`:1001 | `fx1_harmonist_hr1c`:3787 | M-A |
| `60 00 02 51` | 7415 | FX1: | 00=-2 Db; 01=-2 D; 02=-2 Eb; 03=-2 E; 04=-2 F; 05=-2 F#; 06=-2 G; 07=-2 Ab; 08=-2 A; 09=-2 Bb; 0A=-2 B; 0B=-2 C; 0C=-1 Db; 0D=-1 D; 0E=-1 Eb; 0F=-1 E; 10=-1 F; 11=-1 F#; 12=-1 G; 13=-1 Ab; 14=-1 A; 15=-1 Bb; 16=-1 B; 17=-1 C; 18=Db; 19=D; 1A=Eb; 1B=E; 1C=F; 1D=F#; 1E=G; 1F=Ab; 20=A; 21=Bb; 22=B; 23=C; 24=+1 Db; 25=+1 D; 26=+1 Eb; 27=+1 E; 28=+1 F; 29=+1 F#; 2A=+1 G; 2B=+1 Ab; 2C=+1 A; 2D=+1 Bb; 2E=+1 B; 2F=+1 C; 30=+2 Db |  |  | M |
| `60 00 02 52` | 7466 | FX1: | 00=-2 D; 01=-2 Eb; 02=-2 E; 03=-2 F; 04=-2 F#; 05=-2 G; 06=-2 Ab; 07=-2 A; 08=-2 Bb; 09=-2 B; 0A=-2 C; 0B=-2 Db; 0C=-1 D; 0D=-1 Eb; 0E=-1 E; 0F=-1 F; 10=-1 F#; 11=-1 G; 12=-1 Ab; 13=-1 A; 14=-1 Bb; 15=-1 B; 16=-1 C; 17=-1 Db; 18=D; 19=Eb; 1A=E; 1B=F; 1C=F#; 1D=G; 1E=Ab; 1F=A; 20=Bb; 21=B; 22=C; 23=Db; 24=+1 D; 25=+1 Eb; 26=+1 E; 27=+1 F; 28=+1 F#; 29=+1 G; 2A=+1 Ab; 2B=+1 A; 2C=+1 Bb; 2D=+1 B; 2E=+1 C; 2F=+1 Db; 30=+2 D | `fx1_harmonist_hr1d`:1002 | `fx1_harmonist_hr1d`:3789 | M-A |
| `60 00 02 53` | 7517 | FX1: | 00=-2 Eb; 01=-2 E; 02=-2 F; 03=-2 F#; 04=-2 G; 05=-2 Ab; 06=-2 A; 07=-2 Bb; 08=-2 B; 09=-2 C; 0A=-2 Db; 0B=-2 D; 0C=-1 Eb; 0D=-1 E; 0E=-1 F; 0F=-1 F#; 10=-1 G; 11=-1 Ab; 12=-1 A; 13=-1 Bb; 14=-1 B; 15=-1 C; 16=-1 Db; 17=-1 D; 18=Eb; 19=E; 1A=F; 1B=F#; 1C=G; 1D=Ab; 1E=A; 1F=Bb; 20=B; 21=C; 22=Db; 23=D; 24=+1 Eb; 25=+1 E; 26=+1 F; 27=+1 F#; 28=+1 G; 29=+1 Ab; 2A=+1 A; 2B=+1 Bb; 2C=+1 B; 2D=+1 C; 2E=+1 Db; 2F=+1 D; 30=+2 Eb | `fx1_harmonist_hr1eb`:1005 | `fx1_harmonist_hr1eb`:3790 | M-A |
| `60 00 02 54` | 7568 | FX1: | 00=--E; 01=--F; 02=--F#; 03=--G; 04=--Ab; 05=--A; 06=--Bb; 07=--B; 08=--C; 09=--Db; 0A=--D; 0B=--Eb; 0C=-E; 0D=-F; 0E=-F#; 0F=-G; 10=-Ab; 11=-A; 12=-Bb; 13=-B; 14=-C; 15=-Db; 16=-D; 17=-Eb; 18=E; 19=F; 1A=F#; 1B=G; 1C=Ab; 1D=A; 1E=Bb; 1F=B; 20=C; 21=Db; 22=D; 23=Eb; 24=+E; 25=+F; 26=+F#; 27=+G; 28=+Ab; 29=+A; 2A=+Bb; 2B=+B; 2C=+C; 2D=+Db; 2E=+D; 2F=+Eb; 30=++E | `fx1_harmonist_hr1e`:1004 | `fx1_harmonist_hr1e`:3791 | M-A |
| `60 00 02 55` | 7619 | FX1: | 00=--F; 01=--F#; 02=--G; 03=--Ab; 04=--A; 05=--Bb; 06=--B; 07=--C; 08=--Db; 09=--D; 0A=--Eb; 0B=--E; 0C=-F; 0D=-F#; 0E=-G; 0F=-Ab; 10=-A; 11=-Bb; 12=-B; 13=-C; 14=-Db; 15=-D; 16=-Eb; 17=-E; 18=F; 19=F#; 1A=G; 1B=Ab; 1C=A; 1D=Bb; 1E=B; 1F=C; 20=Db; 21=D; 22=Eb; 23=E; 24=+F; 25=+F#; 26=+G; 27=+Ab; 28=+A; 29=+Bb; 2A=+B; 2B=+C; 2C=+Db; 2D=+D; 2E=+Eb; 2F=+E; 30=++F | `fx1_harmonist_hr1f`:1006 | `fx1_harmonist_hr1f`:3792 | M-A |
| `60 00 02 56` | 7670 | FX1: | 00=--F#; 01=--G; 02=--Ab; 03=--A; 04=--Bb; 05=--B; 06=--C; 07=--Db; 08=--D; 09=--Eb; 0A=--E; 0B=--F; 0C=-F#; 0D=-G; 0E=-Ab; 0F=-A; 10=-Bb; 11=-B; 12=-C; 13=-Db; 14=-D; 15=-Eb; 16=-E; 17=-F; 18=F#; 19=G; 1A=Ab; 1B=A; 1C=Bb; 1D=B; 1E=C; 1F=Db; 20=D; 21=Eb; 22=E; 23=F; 24=+F#; 25=+G; 26=+Ab; 27=+A; 28=+Bb; 29=+B; 2A=+C; 2B=+Db; 2C=+D; 2D=+Eb; 2E=+E; 2F=+F; 30=++F# | `fx1_harmonist_hr1f_s`:1007 | `fx1_harmonist_hr1f_s`:3793 | M-A |
| `60 00 02 57` | 7721 | FX1: | 00=--G; 01=--Ab; 02=--A; 03=--Bb; 04=--B; 05=--C; 06=--Db; 07=--D; 08=--Eb; 09=--E; 0A=--F; 0B=--F#; 0C=-G; 0D=-Ab; 0E=-A; 0F=-Bb; 10=-B; 11=-C; 12=-Db; 13=-D; 14=-Eb; 15=-E; 16=-F; 17=-F#; 18=G; 19=Ab; 1A=A; 1B=Bb; 1C=B; 1D=C; 1E=Db; 1F=D; 20=Eb; 21=E; 22=F; 23=F#; 24=+G; 25=+Ab; 26=+A; 27=+Bb; 28=+B; 29=+C; 2A=+Db; 2B=+D; 2C=+Eb; 2D=+E; 2E=+F; 2F=+F#; 30=++G | `fx1_harmonist_hr1g`:1009 | `fx1_harmonist_hr1g`:3794 | M-A |
| `60 00 02 58` | 7772 | FX1: | 00=--Ab; 01=--A; 02=--Bb; 03=--B; 04=--C; 05=--Db; 06=--D; 07=--Eb; 08=--E; 09=--F; 0A=--F#; 0B=--G; 0C=-Ab; 0D=-A; 0E=-Bb; 0F=-B; 10=-C; 11=-Db; 12=-D; 13=-Eb; 14=-E; 15=-F; 16=-F#; 17=-G; 18=Ab; 19=A; 1A=Bb; 1B=B; 1C=C; 1D=Db; 1E=D; 1F=Eb; 20=E; 21=F; 22=F#; 23=G; 24=+Ab; 25=+A; 26=+Bb; 27=+B; 28=+C; 29=+Db; 2A=+D; 2B=+Eb; 2C=+E; 2D=+F; 2E=+F#; 2F=+G; 30=++Ab | `fx1_harmonist_hr1ab`:1011 | `fx1_harmonist_hr1ab`:3795 | M-A |
| `60 00 02 59` | 7823 | FX1: | 00=--A; 01=--Bb; 02=--B; 03=--C; 04=--Db; 05=--D; 06=--Eb; 07=--E; 08=--F; 09=--F#; 0A=--G; 0B=--Ab; 0C=-A; 0D=-Bb; 0E=-B; 0F=-C; 10=-Db; 11=-D; 12=-Eb; 13=-E; 14=-F; 15=-F#; 16=-G; 17=-Ab; 18=A; 19=Bb; 1A=B; 1B=C; 1C=Db; 1D=D; 1E=Eb; 1F=E; 20=F; 21=F#; 22=G; 23=Ab; 24=+A; 25=+Bb; 26=+B; 27=+C; 28=+Db; 29=+D; 2A=+Eb; 2B=+E; 2C=+F; 2D=+F#; 2E=+G; 2F=+Ab; 30=++A | `fx1_harmonist_hr1a`:1010 | `fx1_harmonist_hr1a`:3796 | M-A |
| `60 00 02 5A` | 7874 | FX1: | 00=--Bb; 01=--B; 02=--C; 03=--Db; 04=--D; 05=--Eb; 06=--E; 07=--F; 08=--F#; 09=--G; 0A=--Ab; 0B=--A; 0C=-Bb; 0D=-B; 0E=-C; 0F=-Db; 10=-D; 11=-Eb; 12=-E; 13=-F; 14=-F#; 15=-G; 16=-Ab; 17=-A; 18=Bb; 19=B; 1A=C; 1B=Db; 1C=D; 1D=Eb; 1E=E; 1F=F; 20=F#; 21=G; 22=Ab; 23=A; 24=+Bb; 25=+B; 26=+C; 27=+Db; 28=+D; 29=+Eb; 2A=+E; 2B=+F; 2C=+F#; 2D=+G; 2E=+Ab; 2F=+A; 30=++Bb | `fx1_harmonist_hr1bb`:1013 | `fx1_harmonist_hr1bb`:3797 | M-A |
| `60 00 02 5B` | 7925 | FX1: | 00=--B; 01=--C; 02=--Db; 03=--D; 04=--Eb; 05=--E; 06=--F; 07=--F#; 08=--G; 09=--Ab; 0A=--A; 0B=--Bb; 0C=-B; 0D=-C; 0E=-Db; 0F=-D; 10=-Eb; 11=-E; 12=-F; 13=-F#; 14=-G; 15=-Ab; 16=-A; 17=-Bb; 18=B; 19=C; 1A=Db; 1B=D; 1C=Eb; 1D=E; 1E=F; 1F=F#; 20=G; 21=Ab; 22=A; 23=Bb; 24=+B; 25=+C; 26=+Db; 27=+D; 28=+Eb; 29=+E; 2A=+F; 2B=+F#; 2C=+G; 2D=+Ab; 2E=+A; 2F=+Bb; 30=++B | `fx1_harmonist_hr1b`:1012 | `fx1_harmonist_hr1b`:3798 | M-A |
| `60 00 02 5C` | 7976 | FX1: | 00=-2 C; 01=-2 Db; 02=-2 D; 03=-2 Eb; 04=-2 E; 05=-2 F; 06=-2 F#; 07=-2 G; 08=-2 Ab; 09=-2 A; 0A=-2 Bb; 0B=-2 B; 0C=-1 C; 0D=-1 Db; 0E=-1 D; 0F=-1 Eb; 10=-1 E; 11=-1 F; 12=-1 F#; 13=-1 G; 14=-1 Ab; 15=-1 A; 16=-1 Bb; 17=-1 B; 18=C; 19=Db; 1A=D; 1B=Eb; 1C=E; 1D=F; 1E=F#; 1F=G; 20=Ab; 21=A; 22=Bb; 23=B; 24=+1 C; 25=+1 Db; 26=+1 D; 27=+1 Eb; 28=+1 E; 29=+1 F; 2A=+1 F#; 2B=+1 G; 2C=+1 Ab; 2D=+1 A; 2E=+1 Bb; 2F=+1 B; 30=+2 C | `fx1_harmonist_hr2c`:1014 | `fx1_harmonist_hr2c`:3799 | M-A |
| `60 00 02 5D` | 8027 | FX1: | 00=-2 Db; 01=-2 D; 02=-2 Eb; 03=-2 E; 04=-2 F; 05=-2 F#; 06=-2 G; 07=-2 Ab; 08=-2 A; 09=-2 Bb; 0A=-2 B; 0B=-2 C; 0C=-1 Db; 0D=-1 D; 0E=-1 Eb; 0F=-1 E; 10=-1 F; 11=-1 F#; 12=-1 G; 13=-1 Ab; 14=-1 A; 15=-1 Bb; 16=-1 B; 17=-1 C; 18=Db; 19=D; 1A=Eb; 1B=E; 1C=F; 1D=F#; 1E=G; 1F=Ab; 20=A; 21=Bb; 22=B; 23=C; 24=+1 Db; 25=+1 D; 26=+1 Eb; 27=+1 E; 28=+1 F; 29=+1 F#; 2A=+1 G; 2B=+1 Ab; 2C=+1 A; 2D=+1 Bb; 2E=+1 B; 2F=+1 C; 30=+2 Db | `fx1_harmonist_hr2db`:1016 | `fx1_harmonist_hr2db`:3800 | M-A |
| `60 00 02 5E` | 8078 | FX1: | 00=-2 D; 01=-2 Eb; 02=-2 E; 03=-2 F; 04=-2 F#; 05=-2 G; 06=-2 Ab; 07=-2 A; 08=-2 Bb; 09=-2 B; 0A=-2 C; 0B=-2 Db; 0C=-1 D; 0D=-1 Eb; 0E=-1 E; 0F=-1 F; 10=-1 F#; 11=-1 G; 12=-1 Ab; 13=-1 A; 14=-1 Bb; 15=-1 B; 16=-1 C; 17=-1 Db; 18=D; 19=Eb; 1A=E; 1B=F; 1C=F#; 1D=G; 1E=Ab; 1F=A; 20=Bb; 21=B; 22=C; 23=Db; 24=+1 D; 25=+1 Eb; 26=+1 E; 27=+1 F; 28=+1 F#; 29=+1 G; 2A=+1 Ab; 2B=+1 A; 2C=+1 Bb; 2D=+1 B; 2E=+1 C; 2F=+1 Db; 30=+2 D | `fx1_harmonist_hr2d`:1015 | `fx1_harmonist_hr2d`:3801 | M-A |
| `60 00 02 5F` | 8129 | FX1: | 00=-2 Eb; 01=-2 E; 02=-2 F; 03=-2 F#; 04=-2 G; 05=-2 Ab; 06=-2 A; 07=-2 Bb; 08=-2 B; 09=-2 C; 0A=-2 Db; 0B=-2 D; 0C=-1 Eb; 0D=-1 E; 0E=-1 F; 0F=-1 F#; 10=-1 G; 11=-1 Ab; 12=-1 A; 13=-1 Bb; 14=-1 B; 15=-1 C; 16=-1 Db; 17=-1 D; 18=Eb; 19=E; 1A=F; 1B=F#; 1C=G; 1D=Ab; 1E=A; 1F=Bb; 20=B; 21=C; 22=Db; 23=D; 24=+1 Eb; 25=+1 E; 26=+1 F; 27=+1 F#; 28=+1 G; 29=+1 Ab; 2A=+1 A; 2B=+1 Bb; 2C=+1 B; 2D=+1 C; 2E=+1 Db; 2F=+1 D; 30=+2 Eb | `fx1_harmonist_hr2eb`:1018 | `fx1_harmonist_hr2eb`:3802 | M-A |
| `60 00 02 60` | 8180 | FX1: | 00=--E; 01=--F; 02=--F#; 03=--G; 04=--Ab; 05=--A; 06=--Bb; 07=--B; 08=--C; 09=--Db; 0A=--D; 0B=--Eb; 0C=-E; 0D=-F; 0E=-F#; 0F=-G; 10=-Ab; 11=-A; 12=-Bb; 13=-B; 14=-C; 15=-Db; 16=-D; 17=-Eb; 18=E; 19=F; 1A=F#; 1B=G; 1C=Ab; 1D=A; 1E=Bb; 1F=B; 20=C; 21=Db; 22=D; 23=Eb; 24=+E; 25=+F; 26=+F#; 27=+G; 28=+Ab; 29=+A; 2A=+Bb; 2B=+B; 2C=+C; 2D=+Db; 2E=+D; 2F=+Eb; 30=++E | `fx1_harmonist_hr2e`:1017 | `fx1_harmonist_hr2e`:3803 | M-A |
| `60 00 02 61` | 8231 | FX1: | 00=--F; 01=--F#; 02=--G; 03=--Ab; 04=--A; 05=--Bb; 06=--B; 07=--C; 08=--Db; 09=--D; 0A=--Eb; 0B=--E; 0C=-F; 0D=-F#; 0E=-G; 0F=-Ab; 10=-A; 11=-Bb; 12=-B; 13=-C; 14=-Db; 15=-D; 16=-Eb; 17=-E; 18=F; 19=F#; 1A=G; 1B=Ab; 1C=A; 1D=Bb; 1E=B; 1F=C; 20=Db; 21=D; 22=Eb; 23=E; 24=+F; 25=+F#; 26=+G; 27=+Ab; 28=+A; 29=+Bb; 2A=+B; 2B=+C; 2C=+Db; 2D=+D; 2E=+Eb; 2F=+E; 30=++F | `fx1_harmonist_hr2f`:1019 | `fx1_harmonist_hr2f`:3804 | M-A |
| `60 00 02 62` | 8282 | FX1: | 00=--F#; 01=--G; 02=--Ab; 03=--A; 04=--Bb; 05=--B; 06=--C; 07=--Db; 08=--D; 09=--Eb; 0A=--E; 0B=--F; 0C=-F#; 0D=-G; 0E=-Ab; 0F=-A; 10=-Bb; 11=-B; 12=-C; 13=-Db; 14=-D; 15=-Eb; 16=-E; 17=-F; 18=F#; 19=G; 1A=Ab; 1B=A; 1C=Bb; 1D=B; 1E=C; 1F=Db; 20=D; 21=Eb; 22=E; 23=F; 24=+F#; 25=+G; 26=+Ab; 27=+A; 28=+Bb; 29=+B; 2A=+C; 2B=+Db; 2C=+D; 2D=+Eb; 2E=+E; 2F=+F; 30=++F# | `fx1_harmonist_hr2f_s`:1020 | `fx1_harmonist_hr2f_s`:3805 | M-A |
| `60 00 02 63` | 8333 | FX1: | 00=--G; 01=--Ab; 02=--A; 03=--Bb; 04=--B; 05=--C; 06=--Db; 07=--D; 08=--Eb; 09=--E; 0A=--F; 0B=--F#; 0C=-G; 0D=-Ab; 0E=-A; 0F=-Bb; 10=-B; 11=-C; 12=-Db; 13=-D; 14=-Eb; 15=-E; 16=-F; 17=-F#; 18=G; 19=Ab; 1A=A; 1B=Bb; 1C=B; 1D=C; 1E=Db; 1F=D; 20=Eb; 21=E; 22=F; 23=F#; 24=+G; 25=+Ab; 26=+A; 27=+Bb; 28=+B; 29=+C; 2A=+Db; 2B=+D; 2C=+Eb; 2D=+E; 2E=+F; 2F=+F#; 30=++G | `fx1_harmonist_hr2g`:1021 | `fx1_harmonist_hr2g`:3806 | M-A |
| `60 00 02 64` | 8384 | FX1: | 00=--Ab; 01=--A; 02=--Bb; 03=--B; 04=--C; 05=--Db; 06=--D; 07=--Eb; 08=--E; 09=--F; 0A=--F#; 0B=--G; 0C=-Ab; 0D=-A; 0E=-Bb; 0F=-B; 10=-C; 11=-Db; 12=-D; 13=-Eb; 14=-E; 15=-F; 16=-F#; 17=-G; 18=Ab; 19=A; 1A=Bb; 1B=B; 1C=C; 1D=Db; 1E=D; 1F=Eb; 20=E; 21=F; 22=F#; 23=G; 24=+Ab; 25=+A; 26=+Bb; 27=+B; 28=+C; 29=+Db; 2A=+D; 2B=+Eb; 2C=+E; 2D=+F; 2E=+F#; 2F=+G; 30=++Ab | `fx1_harmonist_hr2ab`:1023 | `fx1_harmonist_hr2ab`:3807 | M-A |
| `60 00 02 65` | 8435 | FX1: | 00=--A; 01=--Bb; 02=--B; 03=--C; 04=--Db; 05=--D; 06=--Eb; 07=--E; 08=--F; 09=--F#; 0A=--G; 0B=--Ab; 0C=-A; 0D=-Bb; 0E=-B; 0F=-C; 10=-Db; 11=-D; 12=-Eb; 13=-E; 14=-F; 15=-F#; 16=-G; 17=-Ab; 18=A; 19=Bb; 1A=B; 1B=C; 1C=Db; 1D=D; 1E=Eb; 1F=E; 20=F; 21=F#; 22=G; 23=Ab; 24=+A; 25=+Bb; 26=+B; 27=+C; 28=+Db; 29=+D; 2A=+Eb; 2B=+E; 2C=+F; 2D=+F#; 2E=+G; 2F=+Ab; 30=++A | `fx1_harmonist_hr2a`:1022 | `fx1_harmonist_hr2a`:3808 | M-A |
| `60 00 02 66` | 8486 | FX1: | 00=--Bb; 01=--B; 02=--C; 03=--Db; 04=--D; 05=--Eb; 06=--E; 07=--F; 08=--F#; 09=--G; 0A=--Ab; 0B=--A; 0C=-Bb; 0D=-B; 0E=-C; 0F=-Db; 10=-D; 11=-Eb; 12=-E; 13=-F; 14=-F#; 15=-G; 16=-Ab; 17=-A; 18=Bb; 19=B; 1A=C; 1B=Db; 1C=D; 1D=Eb; 1E=E; 1F=F; 20=F#; 21=G; 22=Ab; 23=A; 24=+Bb; 25=+B; 26=+C; 27=+Db; 28=+D; 29=+Eb; 2A=+E; 2B=+F; 2C=+F#; 2D=+G; 2E=+Ab; 2F=+A; 30=++Bb | `fx1_harmonist_hr2bb`:1025 | `fx1_harmonist_hr2bb`:3809 | M-A |
| `60 00 02 67` | 8537 | FX1: | 00=--B; 01=--C; 02=--Db; 03=--D; 04=--Eb; 05=--E; 06=--F; 07=--F#; 08=--G; 09=--Ab; 0A=--A; 0B=--Bb; 0C=-B; 0D=-C; 0E=-Db; 0F=-D; 10=-Eb; 11=-E; 12=-F; 13=-F#; 14=-G; 15=-Ab; 16=-A; 17=-Bb; 18=B; 19=C; 1A=Db; 1B=D; 1C=Eb; 1D=E; 1E=F; 1F=F#; 20=G; 21=Ab; 22=A; 23=Bb; 24=+B; 25=+C; 26=+Db; 27=+D; 28=+Eb; 29=+E; 2A=+F; 2B=+F#; 2C=+G; 2D=+Ab; 2E=+A; 2F=+Bb; 30=++B | `fx1_harmonist_hr2b`:1024 | `fx1_harmonist_hr2b`:3810 | M-A |
| `60 00 02 68` | 8588 | FX1: |  |  |  | B |
| `60 00 02 69` | 8589 | FX1: / SH: | 00=Off; 01=On | `fx1_sound_hold_hold`:1026 | `fx1_sound_hold_hold`:3811 | M-A |
| `60 00 02 6A` | 8593 | FX1: / SH: | 00..64 → 00..100 | `fx1_sound_hold_rise_time`:1027 | `fx1_sound_hold_rise_time`:3812 | M-A |
| `60 00 02 6B` | 8596 | FX1: / SH: | 00..78 → 00..120 | `fx1_sound_hold_effect_level`:1028 | `fx1_sound_hold_effect_level`:3813 | M-A |
| `60 00 02 6C` | 8599 | FX1: |  |  |  | B |
| `60 00 02 6D` | 8600 | FX1: / AC: / Type | 00=Small; 01=Medium; 02=Bright; 03=Power | `fx1_ac_processor_type`:1029 | `fx1_ac_processor_type`:3814 | M-A |
| `60 00 02 6E` | 8606 | FX1: / AC: / Bass | 00..64 → -50..+50 | `fx1_ac_processor_bass`:1030 | `fx1_ac_processor_bass`:3815 | M-A |
| `60 00 02 6F` | 8609 | FX1: / AC: / Middle | 00..64 → -50..+50 | `fx1_ac_processor_middle`:1031 | `fx1_ac_processor_middle`:3816 | M-A |
| `60 00 02 70` | 8612 | FX1: / AC: / Mid.Freq | 00=20.0Hz; 01=25.0Hz; 02=31.5Hz; 03=40.0Hz; 04=50.0Hz; 05=63.0Hz; 06=80.0Hz; 07=100Hz; 08=125Hz; 09=160Hz; 0A=200Hz; 0B=250Hz; 0C=315Hz; 0D=400Hz; 0E=500Hz; 0F=630Hz; 10=800Hz; 11=1.00kHz; 12=1.25kHz; 13=1.60kHz; 14=2.00kHz; 15=2.50kHz; 16=3.15kHz; 17=4.00kHz; 18=5.00kHz; 19=6.30kHz; 1A=8.00kHz; 1B=10.0kHz | `fx1_ac_processor_middle_freq`:1032 | `fx1_ac_processor_middle_freq`:3817 | M-A |
| `60 00 02 71` | 8642 | FX1: / AC: / Treble | 00..64 → -50..+50 | `fx1_ac_processor_treble`:1033 | `fx1_ac_processor_treble`:3818 | M-A |
| `60 00 02 72` | 8645 | FX1: / AC: / Presence | 00..64 → -50..+50 | `fx1_ac_processor_presence`:1034 | `fx1_ac_processor_presence`:3819 | M-A |
| `60 00 02 73` | 8648 | FX1: / AC: / Effect | 00..64 → 00..100 | `fx1_ac_processor_level`:1035 | `fx1_ac_processor_level`:3820 | M-A |
| `60 00 02 74` | 8651 | FX1: |  |  |  | B |
| `60 00 02 75` | 8652 | FX1: / PH: / Type | 00=4stage; 01=8stage; 02=12stage; 03=Bi-Phase | `fx1_phaser_type`:1036 | `fx1_phaser_type`:3821 | M-A |
| `60 00 02 76` | 8658 | FX1: / PH: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx1_phaser_rate`:1037 | `fx1_phaser_rate`:3822 | M-A |
| `60 00 02 77` | 8674 | FX1: / PH: / Depth | 00..64 → 00..100 | `fx1_phaser_depth`:1038 | `fx1_phaser_depth`:3823 | M-A |
| `60 00 02 78` | 8677 | FX1: / PH: / Manual | 00..64 → 00..100 | `fx1_phaser_manual`:1039 | `fx1_phaser_manual`:3824 | M-A |
| `60 00 02 79` | 8680 | FX1: / PH: / Reson. | 00..64 → 00..100 | `fx1_phaser_reso`:1040 | `fx1_phaser_reso`:3825 | M-A |
| `60 00 02 7A` | 8683 | FX1: / PH: / Step Rate | 00=Off; 01..65 → 00..100; 65=100 | `fx1_phaser_step_rate`:1041 | `fx1_phaser_step_rate`:3826 | M-A |
| `60 00 02 7B` | 8688 | FX1: / PH: / Effect | 00..64 → 00..100 | `fx1_phaser_effect_level`:1042 | `fx1_phaser_effect_level`:3827 | M-A |
| `60 00 02 7C` | 8691 | FX1: / PH: / Direct | 00..64 → 00..100 | `fx1_phaser_direct_mix`:1043 | `fx1_phaser_direct_mix`:3828 | M-A |
| `60 00 02 7D` | 8694 | FX1: |  |  |  | B |
| `60 00 02 7E` | 8695 | FX1: / FL: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx1_flanger_rate`:1044 | `fx1_flanger_rate`:3829 | M-A |
| `60 00 02 7F` | 8711 | FX1: / FL: / Depth | 00..64 → 00..100 | `fx1_flanger_depth`:1045 | `fx1_flanger_depth`:3830 | M-A |

#### Bloco `60 00 03 00`..`60 00 03 7F` — rótulo no midi.xml: "FX1_FX2" (linha 8716)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 03 00` | 8718 | FX1: / FL: / Manual | 00..64 → 00..100 | `fx1_flanger_manual`:1046 | `fx1_flanger_manual`:3831 | M-A |
| `60 00 03 01` | 8721 | FX1: / FL: / Reson. | 00..64 → 00..100 | `fx1_flanger_reso`:1047 | `fx1_flanger_reso`:3832 | M-A |
| `60 00 03 02` | 8724 | FX1: / FL: / Separ | 00..64 → 00..100 | `fx1_flanger_separation`:1048 | `fx1_flanger_separation`:3833 | M-A |
| `60 00 03 03` | 8727 | FX1: / FL: / Low Cut | 00=FLAT; 01=55.0Hz; 02=110Hz; 03=165Hz; 04=200Hz; 05=280Hz; 06=340Hz; 07=400Hz; 08=500Hz; 09=630Hz; 0A=800Hz | `fx1_flanger_low_cut`:1049 | `fx1_flanger_low_cut`:3834 | M-A |
| `60 00 03 04` | 8740 | FX1: / FL: / Effect | 00..64 → 00..100 | `fx1_flanger_effect_level`:1050 | `fx1_flanger_effect_level`:3835 | M-A |
| `60 00 03 05` | 8743 | FX1: / FL: / Direct | 00..64 → 00..100 | `fx1_flanger_direct_mix`:1051 | `fx1_flanger_direct_mix`:3836 | M-A |
| `60 00 03 06` | 8746 | FX1: |  |  |  | B |
| `60 00 03 07` | 8747 | FX1: / TR: / Shape | 00..64 → 00..100 | `fx1_tremolo_wave_shape`:1052 | `fx1_tremolo_wave_shape`:3837 | M-A |
| `60 00 03 08` | 8750 | FX1: / TR: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx1_tremolo_rate`:1053 | `fx1_tremolo_rate`:3838 | M-A |
| `60 00 03 09` | 8766 | FX1: / TR: / Depth | 00..64 → 00..100 | `fx1_tremolo_depth`:1054 | `fx1_tremolo_depth`:3839 | M-A |
| `60 00 03 0A` | 8769 | FX1: / TR: / Level | 00..64 → 00..100 | `fx1_tremolo_level`:1055 | `fx1_tremolo_level`:3840 | M-A |
| `60 00 03 0B` | 8772 | FX1: |  |  |  | B |
| `60 00 03 0C` | 8773 | FX1: / RT1: / Speed | 00=Slow; 01=Fast | `fx1_rotary_speed_select`:1056 | `fx1_rotary_speed_select`:3841 | M-A |
| `60 00 03 0D` | 8777 | FX1: / RT1: / Rate (Slow) | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx1_rotary_rate_slow`:1057 | `fx1_rotary_rate_slow`:3842 | M-A |
| `60 00 03 0E` | 8793 | FX1: / RT1: / Rate (Fast) | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx1_rotary_rate_fast`:1058 | `fx1_rotary_rate_fast`:3843 | M-A |
| `60 00 03 0F` | 8809 | FX1: / RT1: / Rise Time | 00..64 → 00..100 | `fx1_rotary_rise_time`:1059 | `fx1_rotary_rise_time`:3844 | M-A |
| `60 00 03 10` | 8812 | FX1: / RT1: / Fall Time | 00..64 → 00..100 | `fx1_rotary_fall_time`:1060 | `fx1_rotary_fall_time`:3845 | M-A |
| `60 00 03 11` | 8815 | FX1: / RT1: / Depth | 00..64 → 00..100 | `fx1_rotary_depth`:1061 | `fx1_rotary_depth`:3846 | M-A |
| `60 00 03 12` | 8818 | FX1: / RT1: / Level | 00..64 → 00..100 | `fx1_rotary_level`:1062 | `fx1_rotary_level`:3847 | M-A |
| `60 00 03 13` | 8821 | FX1: |  |  |  | B |
| `60 00 03 14` | 8822 | FX1: / UV: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx1_uni_v_rate`:1063 | `fx1_uni_v_rate`:3848 | M-A |
| `60 00 03 15` | 8838 | FX1: / UV: / Depth | 00..64 → 00..100 | `fx1_uni_v_depth`:1064 | `fx1_uni_v_depth`:3849 | M-A |
| `60 00 03 16` | 8841 | FX1: / UV: / Effect | 00..64 → 00..100 | `fx1_uni_v_level`:1065 | `fx1_uni_v_level`:3850 | M-A |
| `60 00 03 17` | 8844 | FX1: |  |  |  | B |
| `60 00 03 18` | 8845 | FX1: / PAN: / Type | 00=Auto; 01=Manual | `fx1_pan_type`:1066 | `fx1_pan_type`:3851 | M-A |
| `60 00 03 19` | 8849 | FX1: / PAN: / Position | 00..31 → 100..2 L; 32=Centre; 33=2 R; 34=4 R; 35=6 R; 36=8 R; 37=10 R; 38=12 R; 39=14 R; 3A=16 R; 3B=18 R; 3C=20 R; 3D=22 R; 3E=24 R; 3F=26 R; 40=28 R; 41=30 R; 42=32 R; 43=34 R; 44=36 R; 45=38 R; 46=40 R; 47=42 R; 48=44 R; 49=46 R; 4A=48 R; 4B=50 R; 4C=52 R; 4D=54 R; 4E=56 R; 4F=58 R; 50=60 R; 51=62 R; 52=64 R; 53=66 R; 54=68 R; 55=70 R; 56=72 R; 57=74 R; 58=76 R; 59=78 R; 5A=80 R; 5B=82 R; 5C=84 R; 5D=86 R; 5E=88 R; 5F=90 R; 60=92 R; 61=94 R; 62=96 R; 63=98 R; 64=100 R | `fx1_pan_pos`:1067 | `fx1_pan_pos`:3852 | M-A |
| `60 00 03 1A` | 8903 | FX1: / PAN: / Waveshape | 00..64 → 00..100 | `fx1_pan_wave_shape`:1068 | `fx1_pan_wave_shape`:3853 | M-A |
| `60 00 03 1B` | 8906 | FX1: / PAN: / Rate | 00..64 → 00..100 | `fx1_pan_rate`:1069 | `fx1_pan_rate`:3854 | M-A |
| `60 00 03 1C` | 8909 | FX1: / PAN: / Depth | 00..64 → 00..100 | `fx1_pan_depth`:1070 | `fx1_pan_depth`:3855 | M-A |
| `60 00 03 1D` | 8912 | FX1: / PAN: / Level | 00..64 → 00..100 | `fx1_pan_level`:1071 | `fx1_pan_level`:3856 | M-A |
| `60 00 03 1E` | 8915 | FX1: |  |  |  | B |
| `60 00 03 1F` | 8916 | FX1: / SL: | 00=P1; 01=P2; 02=P3; 03=P4; 04=P5; 05=P6; 06=P7; 07=P8; 08=P9; 09=P10; 0A=P11; 0B=P12; 0C=P13; 0D=P14; 0E=P15; 0F=P16; 10=P17; 11=P18; 12=P19; 13=P20 | `fx1_slicer_pattern`:1072 | `fx1_slicer_pattern`:3857 | M-A |
| `60 00 03 20` | 8938 | FX1: / SL: | 00..64 → 00..100 | `fx1_slicer_rate`:1073 | `fx1_slicer_rate`:3858 | M-A |
| `60 00 03 21` | 8941 | FX1: / SL: | 00..64 → 00..100 | `fx1_slicer_trigger_sens`:1074 | `fx1_slicer_trigger_sens`:3859 | M-A |
| `60 00 03 22` | 8944 | FX1: / SL: | 00..64 → 00..100 | `fx1_slicer_effect_level`:1075 | `fx1_slicer_effect_level`:3860 | M-A |
| `60 00 03 23` | 8947 | FX1: / SL: | 00..64 → 00..100 | `fx1_slicer_direct_mix`:1076 | `fx1_slicer_direct_mix`:3861 | M-A |
| `60 00 03 24` | 8950 | FX1: |  |  |  | B |
| `60 00 03 25` | 8951 | FX1: / VB: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx1_vibrato_rate`:1077 | `fx1_vibrato_rate`:3862 | M-A |
| `60 00 03 26` | 8967 | FX1: / VB: / Depth | 00..64 → 00..100 | `fx1_vibrato_depth`:1078 | `fx1_vibrato_depth`:3863 | M-A |
| `60 00 03 27` | 8970 | FX1: / VB: / Off/On | 00=Off; 01=On | `fx1_vibrato_trigger`:1079 | `fx1_vibrato_trigger`:3864 | M-A |
| `60 00 03 28` | 8974 | FX1: / VB: / Rise Time | 00..64 → 00..100 | `fx1_vibrato_rise_time`:1080 | `fx1_vibrato_rise_time`:3865 | M-A |
| `60 00 03 29` | 8977 | FX1: / VB: / Level | 00..64 → 00..100 | `fx1_vibrato_level`:1081 | `fx1_vibrato_level`:3866 | M-A |
| `60 00 03 2A` | 8980 | FX1: |  |  |  | B |
| `60 00 03 2B` | 8981 | FX1: / RM: | 00=Normal; 01=Intelligent | `fx1_ring_mod_mode`:1082 | `fx1_ring_mod_mode`:3867 | M-A |
| `60 00 03 2C` | 8985 | FX1: / RM: | 00..64 → 00..100 | `fx1_ring_mod_freq`:1083 | `fx1_ring_mod_freq`:3868 | M-A |
| `60 00 03 2D` | 8988 | FX1: / RM: | 00..64 → 00..100 | `fx1_ring_mod_effect_level`:1084 | `fx1_ring_mod_effect_level`:3869 | M-A |
| `60 00 03 2E` | 8991 | FX1: / RM: | 00..64 → 00..100 | `fx1_ring_mod_direct_mix`:1085 | `fx1_ring_mod_direct_mix`:3870 | M-A |
| `60 00 03 2F` | 8994 | FX1: |  |  |  | B |
| `60 00 03 30` | 8995 | FX1: / HU: | 00=Picking; 01=Auto | `fx1_humanizer_mode`:1086 | `fx1_humanizer_mode`:3871 | M-A |
| `60 00 03 31` | 8999 | FX1: / HU: | 00=A; 01=E; 02=I; 03=O; 04=U | `fx1_humanizer_vowel1`:1087 | `fx1_humanizer_vowel1`:3872 | M-A |
| `60 00 03 32` | 9006 | FX1: / HU: | 00=A; 01=E; 02=I; 03=O; 04=U | `fx1_humanizer_vowel2`:1088 | `fx1_humanizer_vowel2`:3873 | M-A |
| `60 00 03 33` | 9013 | FX1: / HU: | 00..64 → 00..100 | `fx1_humanizer_sens`:1089 | `fx1_humanizer_sens`:3874 | M-A |
| `60 00 03 34` | 9016 | FX1: / HU: | 00..64 → 00..100 | `fx1_humanizer_rate`:1090 | `fx1_humanizer_rate`:3875 | M-A |
| `60 00 03 35` | 9019 | FX1: / HU: | 00..64 → 00..100 | `fx1_humanizer_depth`:1091 | `fx1_humanizer_depth`:3876 | M-A |
| `60 00 03 36` | 9022 | FX1: / HU: | 00..64 → 00..100 | `fx1_humanizer_manual`:1092 | `fx1_humanizer_manual`:3877 | M-A |
| `60 00 03 37` | 9025 | FX1: / HU: | 00..64 → 00..100 | `fx1_humanizer_level`:1093 | `fx1_humanizer_level`:3878 | M-A |
| `60 00 03 38` | 9028 | FX1: |  |  |  | B |
| `60 00 03 39` | 9029 | FX1: / 2CE: | 00=100Hz; 01=125Hz; 02=160Hz; 03=200Hz; 04=250Hz; 05=315Hz; 06=400Hz; 07=500Hz; 08=630Hz; 09=800Hz; 0A=1.00kHz; 0B=1.25kHz; 0C=1.60kHz; 0D=2.00kHz; 0E=2.50kHz; 0F=3.15kHz; 10=4.00kHz | `fx1_2x2_chorus_xover_freq`:1094 | `fx1_2x2_chorus_xover_freq`:3879 | M-A |
| `60 00 03 3A` | 9048 | FX1: / 2CE: | 00..64 → 00..100 | `fx1_2x2_chorus_low_rate`:1095 | `fx1_2x2_chorus_low_rate`:3880 | M-A |
| `60 00 03 3B` | 9051 | FX1: / 2CE: | 00..64 → 00..100 | `fx1_2x2_chorus_low_depth`:1096 | `fx1_2x2_chorus_low_depth`:3881 | M-A |
| `60 00 03 3C` | 9054 | FX1: / 2CE: | 00..50 → 0.0..40.0 ms | `fx1_2x2_chorus_low_pre_delay`:1097 | `fx1_2x2_chorus_low_pre_delay`:3882 | M-A |
| `60 00 03 3D` | 9057 | FX1: / 2CE: | 00..64 → 00..100 | `fx1_2x2_chorus_low_level`:1098 | `fx1_2x2_chorus_low_level`:3883 | M-A |
| `60 00 03 3E` | 9060 | FX1: / 2CE: | 00..64 → 00..100 | `fx1_2x2_chorus_high_rate`:1099 | `fx1_2x2_chorus_high_rate`:3884 | M-A |
| `60 00 03 3F` | 9063 | FX1: / 2CE: | 00..64 → 00..100 | `fx1_2x2_chorus_high_depth`:1100 | `fx1_2x2_chorus_high_depth`:3885 | M-A |
| `60 00 03 40` | 9066 | FX1: / 2CE: | 00..50 → 0.0..40.0 ms | `fx1_2x2_chorus_high_pre_delay`:1101 | `fx1_2x2_chorus_high_pre_delay`:3886 | M-A |
| `60 00 03 41` | 9069 | FX1: / 2CE: | 00..64 → 00..100 | `fx1_2x2_chorus_high_level`:1102 | `fx1_2x2_chorus_high_level`:3887 | M-A |
| `60 00 03 42` | 9072 | FX1: / 2CE: | 00..64 → 00..100 | `fx1_2x2_chorus_direct_level`:1103 | `fx1_2x2_chorus_direct_level`:3888 | M-A |
| `60 00 03 43` | 9075 | FX1: / SDD: / Type | 00=Mono; 01=Pan | `fx1_sub_delay_type`:1104 | `fx1_sub_delay_type`:3889 | M-A |
| `60 00 03 44` | 9079 | FX1: / SDD: / Delay Time | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,01)..(07,68) → 01..1000 ms; especiais: 07 69=sixteenth note, 07 6A=eighth note triplet, 07 6B=doted sixteenth note, 07 6C=eighth note, 07 6D=quarter note triplet, 07 6E=doted eighth note, 07 6F=quarter note | `fx1_sub_delay_time`[2B]:1105; `fx1_sub_delay_time_h`:1106 | `fx1_sub_delay_time_h`:3890 | M-A |
| `60 00 03 45` | 9112 | FX1: |  | `fx1_sub_delay_time_l`:1107 | `fx1_sub_delay_time_l`:3891 | M |
| `60 00 03 46` | 9113 | FX1: / SDD: / Feedback | 00..64 → 00..100 | `fx1_sub_delay_f_back`:1108 | `fx1_sub_delay_f_back`:3892 | M-A |
| `60 00 03 47` | 9116 | FX1: / SDD: / High Cut | 00=630Hz; 01=800Hz; 02=1.00K; 03=1.25K; 04=1.60K; 05=2.00K; 06=2.50K; 07=3.15K; 08=4.00K; 09=5.00K; 0A=6.30K; 0B=8.00K; 0C=10.0K; 0D=12.5k; 0E=FLAT | `fx1_sub_delay_high_cut`:1109 | `fx1_sub_delay_high_cut`:3893 | M-A |
| `60 00 03 48` | 9133 | FX1: / SDD: / Effect | 00..78 → 00..120 | `fx1_sub_delay_effect_level`:1110 | `fx1_sub_delay_effect_level`:3894 | M-A |
| `60 00 03 49` | 9136 | FX1: / SDD: / Direct Mix | 00..64 → 00..100 | `fx1_sub_delay_direct_mix`:1111 | `fx1_sub_delay_direct_mix`:3895 | M-A |
| `60 00 03 4A` | 9139 | FX1: / SDD: / Tap Time | 00..64 → 00..100 % | `fx1_sub_delay_tap_time`:1112 | `fx1_sub_delay_tap_time`:3896 | M-A |
| `60 00 03 4B` | 9142 | FX1: |  |  |  | B |
| `60 00 03 4C` | 9143 | FX2: / EFFECTS: / On/Off | 00=Off; 01=On | `fx2_on_off`:1113 | `fx2_on_off`:3897 | M-A |
| `60 00 03 4D` | 9147 | FX2: / EFFECTS: / Type | 00=ADV.COMP; 01=LIMITER; 02=T.WAH; 03=GRAPHIC EQ; 04=PARA EQ; 05=TONE MODIFY; 06=GUITAR SIM.; 07=AC GUITAR SIM; 08=SLOW GEAR; 09=OCTAVE; 0A=PITCH SHIFTER; 0B=HARMONIST; 0C=OVER TONE; 0D=FEEDBACKER; 0E=AC.PROCESSOR; 0F=PHASER; 10=FLANGER; 11=TREMOLO; 12=ROTARY; 13=UNI-V; 14=VIBRATO; 15=CHORUS; 16=SUB DELAY | `fx2_fx_type`:1114 | `fx2_fx_type`:3898 | M-A |
| `60 00 03 4E` | 9172 | FX2: / ODDS: | 00=Mid Boost; 01=Clean Boost; 02=Treble Boost; 03=Crunch; 04=Natural OD; 05=Warm OD; 06=Fat DS; 07=Lead DS; 08=Metal DS; 09=OCT Fuzz; 0A=Blues OD; 0B=OD-1; 0C=Tubescreamer; 0D=Turbo OD; 0E=Dist; 0F=Rat; 10=GuV DS; 11=DST+; 12=Metal Zone; 13='60s Fuzz; 14=Muff Fuzz; 15=A-Dist | `fx2_sub_od_ds_type`:1115 | `fx2_sub_od_ds_type`:3899 | M-A |
| `60 00 03 4F` | 9196 | FX2: / ODDS: | 00..78 → 00..120 | `fx2_sub_od_ds_drive`:1116 | `fx2_sub_od_ds_drive`:3900 | M-A |
| `60 00 03 50` | 9199 | FX2: / ODDS: | 00..64 → -50..+50 | `fx2_sub_od_ds_bottom`:1117 | `fx2_sub_od_ds_bottom`:3901 | M-A |
| `60 00 03 51` | 9202 | FX2: / ODDS: | 00..64 → -50..+50 | `fx2_sub_od_ds_tone`:1118 | `fx2_sub_od_ds_tone`:3902 | M-A |
| `60 00 03 52` | 9205 | FX2: / ODDS: | 00=Off; 01=On | `fx2_sub_od_ds_solo_sw`:1119 | `fx2_sub_od_ds_solo_sw`:3903 | M-A |
| `60 00 03 53` | 9209 | FX2: / ODDS: | 00..64 → 00..100 | `fx2_sub_od_ds_solo_level`:1120 | `fx2_sub_od_ds_solo_level`:3904 | M-A |
| `60 00 03 54` | 9212 | FX2: / ODDS: | 00..64 → 00..100 | `fx2_sub_od_ds_effect_level`:1121 | `fx2_sub_od_ds_effect_level`:3905 | M-A |
| `60 00 03 55` | 9215 | FX2: / ODDS: | 00..64 → 00..100 | `fx2_sub_od_ds_direct_mix`:1122 | `fx2_sub_od_ds_direct_mix`:3906 | M-A |
| `60 00 03 56` | 9218 | FX2: |  |  |  | B |
| `60 00 03 57` | 9219 | FX2: |  |  |  | B |
| `60 00 03 58` | 9220 | FX2: / TW: / Mode | 00=LPF; 01=BPF | `fx2_t_wah_mode`:1123 | `fx2_t_wah_mode`:3907 | M-A |
| `60 00 03 59` | 9224 | FX2: / TW: / Polarity | 00=Down; 01=Up | `fx2_t_wah_polar`:1124 | `fx2_t_wah_polar`:3908 | M-A |
| `60 00 03 5A` | 9228 | FX2: / TW: / Sens | 00..64 → 00..100 | `fx2_t_wah_sens`:1125 | `fx2_t_wah_sens`:3909 | M-A |
| `60 00 03 5B` | 9231 | FX2: / TW: / Freq | 00..64 → 00..100 | `fx2_t_wah_freq`:1126 | `fx2_t_wah_freq`:3910 | M-A |
| `60 00 03 5C` | 9234 | FX2: / TW: / Peak | 00..64 → 00..100 | `fx2_t_wah_peak`:1127 | `fx2_t_wah_peak`:3911 | M-A |
| `60 00 03 5D` | 9237 | FX2: / TW: / Direct Mix | 00..64 → 00..100 | `fx2_t_wah_direct_mix`:1128 | `fx2_t_wah_direct_mix`:3912 | M-A |
| `60 00 03 5E` | 9240 | FX2: / TW: / Effect | 00..64 → 00..100 | `fx2_t_wah_effect_level`:1129 | `fx2_t_wah_effect_level`:3913 | M-A |
| `60 00 03 5F` | 9243 | FX2: |  |  |  | B |
| `60 00 03 60` | 9244 | FX2: / AW: | 00=LPF; 01=BPF | `fx2_auto_wah_mode`:1130 | `fx2_auto_wah_mode`:3914 | M-A |
| `60 00 03 61` | 9248 | FX2: / AW: | 00..64 → 00..100 | `fx2_auto_wah_freq`:1131 | `fx2_auto_wah_freq`:3915 | M-A |
| `60 00 03 62` | 9251 | FX2: / AW: | 00..64 → 00..100 | `fx2_auto_wah_peak`:1132 | `fx2_auto_wah_peak`:3916 | M-A |
| `60 00 03 63` | 9254 | FX2: / AW: | 00..64 → 00..100 | `fx2_auto_wah_rate`:1133 | `fx2_auto_wah_rate`:3917 | M-A |
| `60 00 03 64` | 9257 | FX2: / AW: | 00..64 → 00..100 | `fx2_auto_wah_depth`:1134 | `fx2_auto_wah_depth`:3918 | M-A |
| `60 00 03 65` | 9260 | FX2: / AW: | 00..64 → 00..100 | `fx2_auto_wah_direct_mix`:1135 | `fx2_auto_wah_direct_mix`:3919 | M-A |
| `60 00 03 66` | 9263 | FX2: / AW: | 00..64 → 00..100 | `fx2_auto_wah_effect_level`:1136 | `fx2_auto_wah_effect_level`:3920 | M-A |
| `60 00 03 67` | 9266 | FX2: |  |  |  | B |
| `60 00 03 68` | 9267 | FX2: / SWAH: | 00=CRY WAH; 01=VO WAH; 02=Fat WAH; 03=Light WAH; 04=7string WAH; 05=Reso WAH | `fx2_sub_wah_type`:1137 | `fx2_sub_wah_type`:3921 | M-A |
| `60 00 03 69` | 9275 | FX2: / SWAH: | 00..64 → 00..100 | `fx2_sub_wah_pedal_pos`:1138 | `fx2_sub_wah_pedal_pos`:3922 | M-A |
| `60 00 03 6A` | 9278 | FX2: / SWAH: | 00..64 → 00..100 | `fx2_sub_wah_pedal_min`:1139 | `fx2_sub_wah_pedal_min`:3923 | M-A |
| `60 00 03 6B` | 9281 | FX2: / SWAH: | 00..64 → 00..100 | `fx2_sub_wah_pedal_max`:1140 | `fx2_sub_wah_pedal_max`:3924 | M-A |
| `60 00 03 6C` | 9284 | FX2: / SWAH: | 00..64 → 00..100 | `fx2_sub_wah_effect_level`:1141 | `fx2_sub_wah_effect_level`:3925 | M-A |
| `60 00 03 6D` | 9287 | FX2: / SWAH: | 00..64 → 00..100 | `fx2_sub_wah_direct_mix`:1142 | `fx2_sub_wah_direct_mix`:3926 | M-A |
| `60 00 03 6E` | 9290 | FX2: |  |  |  | B |
| `60 00 03 6F` | 9291 | FX2: / ACS: / Type | 00=BOSS Comp; 01=Hi-BAND; 02=Light; 03=D-Comp; 04=Orange; 05=Fat; 06=Mild; 07=Stereo | `fx2_adv_comp_type`:1143 | `fx2_adv_comp_type`:3927 | M-A |
| `60 00 03 70` | 9301 | FX2: / ACS: / Sustain | 00..64 → 00..100 | `fx2_adv_comp_sustain`:1144 | `fx2_adv_comp_sustain`:3928 | M-A |
| `60 00 03 71` | 9304 | FX2: / ACS: / Attack | 00..64 → 00..100 | `fx2_adv_comp_attack`:1145 | `fx2_adv_comp_attack`:3929 | M-A |
| `60 00 03 72` | 9307 | FX2: / ACS: / Tone | 00..64 → -50..+50 | `fx2_adv_comp_tone`:1146 | `fx2_adv_comp_tone`:3930 | M-A |
| `60 00 03 73` | 9310 | FX2: / ACS: / Effect | 00..64 → 00..100 | `fx2_adv_comp_level`:1147 | `fx2_adv_comp_level`:3931 | M-A |
| `60 00 03 74` | 9313 | FX2: |  |  |  | B |
| `60 00 03 75` | 9314 | FX2: / LM: / Type | 00=BOSS Limiter; 01=Rack 160D; 02=Vtg Rack U | `fx2_limiter_type`:1148 | `fx2_limiter_type`:3932 | M-A |
| `60 00 03 76` | 9319 | FX2: / LM: / Attack | 00..64 → 00..100 | `fx2_limiter_attack`:1149 | `fx2_limiter_attack`:3933 | M-A |
| `60 00 03 77` | 9322 | FX2: / LM: / Thresh | 00..64 → 00..100 | `fx2_limiter_thresh`:1150 | `fx2_limiter_thresh`:3934 | M-A |
| `60 00 03 78` | 9325 | FX2: / LM: / Ratio | 00=1:1; 01=1.2:1; 02=1.4:1; 03=1.6:1; 04=1.8:1; 05=2:1; 06=2.3:1; 07=2.6:1; 08=3:1; 09=3.5:1; 0A=4:1; 0B=5:1; 0C=6:1; 0D=8:1; 0E=10:1; 0F=12:1; 10=20:1; 11=oo:1 | `fx2_limiter_ratio`:1151 | `fx2_limiter_ratio`:3935 | M-A |
| `60 00 03 79` | 9345 | FX2: / LM: / Release | 00..64 → 00..100 | `fx2_limiter_release`:1152 | `fx2_limiter_release`:3936 | M-A |
| `60 00 03 7A` | 9348 | FX2: / LM: / Effect | 00..64 → 00..100 | `fx2_limiter_level`:1153 | `fx2_limiter_level`:3937 | M-A |
| `60 00 03 7B` | 9351 | FX2: |  |  |  | B |
| `60 00 03 7C` | 9352 | FX2: / GEQ: / 100Hz | 00..28 → -20..+20 dB | `fx2_graphic_eq_31hz`:1154 | `fx2_graphic_eq_31hz`:3938 | M-A |
| `60 00 03 7D` | 9355 | FX2: / GEQ: / 200Hz | 00..28 → -20..+20 dB | `fx2_graphic_eq_62hz`:1155 | `fx2_graphic_eq_62hz`:3939 | M-A |
| `60 00 03 7E` | 9358 | FX2: / GEQ: / 400Hz | 00..28 → -20..+20 dB | `fx2_graphic_eq_125hz`:1156 | `fx2_graphic_eq_125hz`:3940 | M-A |
| `60 00 03 7F` | 9361 | FX2: / GEQ: / 800Hz | 00..28 → -20..+20 dB | `fx2_graphic_eq_250hz`:1157 | `fx2_graphic_eq_250hz`:3941 | M-A |

#### Bloco `60 00 04 00`..`60 00 04 7F` — rótulo no midi.xml: "FX2_1" (linha 9366)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 04 00` | 9368 | FX2: / GEQ: / 1.6KHz | 00..28 → -20..+20 dB | `fx2_graphic_eq_500hz`:1158 | `fx2_graphic_eq_500hz`:3942 | M-A |
| `60 00 04 01` | 9371 | FX2: / GEQ: / 3.2KHz | 00..28 → -20..+20 dB | `fx2_graphic_eq_1khz`:1159 | `fx2_graphic_eq_1khz`:3943 | M-A |
| `60 00 04 02` | 9374 | FX2: / GEQ: / 6.4KHz | 00..28 → -20..+20 dB | `fx2_graphic_eq_2khz`:1160 | `fx2_graphic_eq_2khz`:3944 | M-A |
| `60 00 04 03` | 9377 | FX2: / GEQ: / 16KHz | 00..28 → -20..+20 dB | `fx2_graphic_eq_4khz`:1161 | `fx2_graphic_eq_4khz`:3945 | M-A |
| `60 00 04 04` | 9380 | FX2: / GEQ: | 00..28 → -20..+20 dB | `fx2_graphic_eq_8khz`:1162 | `fx2_graphic_eq_8khz`:3946 | M-A |
| `60 00 04 05` | 9383 | FX2: / GEQ: | 00..28 → -20..+20 dB | `fx2_graphic_eq_16khz`:1163 | `fx2_graphic_eq_16khz`:3947 | M-A |
| `60 00 04 06` | 9386 | FX2: / GEQ: / Level | 00..28 → -20..+20 dB | `fx2_graphic_eq_level`:1164 | `fx2_graphic_eq_level`:3948 | M-A |
| `60 00 04 07` | 9389 | FX2: |  |  |  | B |
| `60 00 04 08` | 9390 | FX2: / SEQ: / Lo Cut Off | 00=FLAT; 01=20.0Hz; 02=25.0Hz; 03=31.5Hz; 04=40.0Hz; 05=50.0Hz; 06=63.0Hz; 07=80.0Hz; 08=100Hz; 09=125Hz; 0A=160Hz; 0B=200Hz; 0C=250Hz; 0D=315Hz; 0E=400Hz; 0F=500Hz; 10=630Hz; 11=800Hz | `fx2_parametric_eq_low_cut`:1165 | `fx2_parametric_eq_low_cut`:3949 | M-A |
| `60 00 04 09` | 9410 | FX2: / SEQ: / Lo Gain | 00..28 → -20..+20 dB | `fx2_parametric_eq_low_gain`:1166 | `fx2_parametric_eq_low_gain`:3950 | M-A |
| `60 00 04 0A` | 9413 | FX2: / SEQ: / Lo Mid Freq | 00=20.0Hz; 01=25.0Hz; 02=31.5Hz; 03=40.0Hz; 04=50.0Hz; 05=63.0Hz; 06=80.0Hz; 07=100Hz; 08=125Hz; 09=160Hz; 0A=200Hz; 0B=250Hz; 0C=315Hz; 0D=400Hz; 0E=500Hz; 0F=630Hz; 10=800Hz; 11=1.00k; 12=1.25k; 13=1.60k; 14=2.00k; 15=2.50k; 16=3.15k; 17=4.00k; 18=5.00k; 19=6.30k; 1A=8.00k; 1B=10.0k | `fx2_parametric_eq_low_mid_freq`:1167 | `fx2_parametric_eq_low_mid_freq`:3951 | M-A |
| `60 00 04 0B` | 9443 | FX2: / SEQ: / Lo Mid Q | 00=0.5; 01=1; 02=2; 03=4; 04=8; 05=16 | `fx2_parametric_eq_low_mid_q`:1168 | `fx2_parametric_eq_low_mid_q`:3952 | M-A |
| `60 00 04 0C` | 9451 | FX2: / SEQ: / Lo Mid Gain | 00..28 → -20..+20 dB | `fx2_parametric_eq_low_mid_gain`:1169 | `fx2_parametric_eq_low_mid_gain`:3953 | M-A |
| `60 00 04 0D` | 9454 | FX2: / SEQ: / Hi Mid Freq | 00=20.0Hz; 01=25.0Hz; 02=31.5Hz; 03=40.0Hz; 04=50.0Hz; 05=63.0Hz; 06=80.0Hz; 07=100Hz; 08=125Hz; 09=160Hz; 0A=200Hz; 0B=250Hz; 0C=315Hz; 0D=400Hz; 0E=500Hz; 0F=630Hz; 10=800Hz; 11=1.00k; 12=1.25k; 13=1.60k; 14=2.00k; 15=2.50k; 16=3.15k; 17=4.00k; 18=5.00k; 19=6.30k; 1A=8.00k; 1B=10.0k | `fx2_parametric_eq_high_mid_freq`:1170 | `fx2_parametric_eq_high_mid_freq`:3954 | M-A |
| `60 00 04 0E` | 9484 | FX2: / SEQ: / Hi Mid Q | 00=0.5; 01=1; 02=2; 03=4; 04=8; 05=16 | `fx2_parametric_eq_high_mid_q`:1171 | `fx2_parametric_eq_high_mid_q`:3955 | M-A |
| `60 00 04 0F` | 9492 | FX2: / SEQ: / Hi Mid Gain | 00..28 → -20..+20 dB | `fx2_parametric_eq_high_mid_gain`:1172 | `fx2_parametric_eq_high_mid_gain`:3956 | M-A |
| `60 00 04 10` | 9495 | FX2: / SEQ: / Hi Gain | 00..28 → -20..+20 dB | `fx2_parametric_eq_high_gain`:1173 | `fx2_parametric_eq_high_gain`:3957 | M-A |
| `60 00 04 11` | 9498 | FX2: / SEQ: / Hi Cut Off | 00=630Hz; 01=800Hz; 02=1.00k; 03=1.25k; 04=1.60k; 05=2.00k; 06=2.50k; 07=3.15k; 08=4.00k; 09=5.00k; 0A=6.00k; 0B=8.00k; 0C=10.0k; 0D=12.5k; 0E=FLAT | `fx2_parametric_eq_high_cut`:1174 | `fx2_parametric_eq_high_cut`:3958 | M-A |
| `60 00 04 12` | 9515 | FX2: / SEQ: / Level | 00..28 → -20..+20 dB | `fx2_parametric_eq_level`:1175 | `fx2_parametric_eq_level`:3959 | M-A |
| `60 00 04 13` | 9518 | FX2: |  |  |  | B |
| `60 00 04 14` | 9519 | FX2: / TM: / Type | 00=Fat; 01=Presence; 02=Mild; 03=Tight; 04=Enhance; 05=Resonator1; 06=Resonator2; 07=Resonator3 | `fx2_tone_modify_type`:1176 | `fx2_tone_modify_type`:3960 | M-A |
| `60 00 04 15` | 9529 | FX2: / TM: / Reson. | 00..64 → 00..100 | `fx2_tone_modify_reso`:1177 | `fx2_tone_modify_reso`:3961 | M-A |
| `60 00 04 16` | 9532 | FX2: / TM: / Low | 00..64 → -50..+50 | `fx2_tone_modify_low`:1178 | `fx2_tone_modify_low`:3962 | M-A |
| `60 00 04 17` | 9535 | FX2: / TM: / High | 00..64 → -50..+50 | `fx2_tone_modify_high`:1179 | `fx2_tone_modify_high`:3963 | M-A |
| `60 00 04 18` | 9538 | FX2: / TM: / Effect | 00..64 → 00..100 | `fx2_tone_modify_level`:1180 | `fx2_tone_modify_level`:3964 | M-A |
| `60 00 04 19` | 9541 | FX2: |  |  |  | B |
| `60 00 04 1A` | 9542 | FX2: / GS: / Type | 00=S->H; 01=H->S; 02=H->HF; 03=S->Hollow; 04=H->Hollow; 05=S->AC; 06=H->AC; 07=P->AC | `fx2_guitar_sim_type`:1181 | `fx2_guitar_sim_type`:3965 | M-A |
| `60 00 04 1B` | 9552 | FX2: / GS: / Low | 00..64 → -50..+50 | `fx2_guitar_sim_low`:1182 | `fx2_guitar_sim_low`:3966 | M-A |
| `60 00 04 1C` | 9555 | FX2: / GS: / High | 00..64 → -50..+50 | `fx2_guitar_sim_high`:1183 | `fx2_guitar_sim_high`:3967 | M-A |
| `60 00 04 1D` | 9558 | FX2: / GS: / Effect | 00..64 → 00..100 | `fx2_guitar_sim_level`:1184 | `fx2_guitar_sim_level`:3968 | M-A |
| `60 00 04 1E` | 9561 | FX2: / GS: / Body | 00..64 → 00..100 | `fx2_guitar_sim_body`:1185 | `fx2_guitar_sim_body`:3969 | M-A |
| `60 00 04 1F` | 9564 | FX2: |  |  |  | B |
| `60 00 04 20` | 9565 | FX2: / SG: / Sens | 00..64 → 00..100 | `fx2_slow_gear_sens`:1186 | `fx2_slow_gear_sens`:3970 | M-A |
| `60 00 04 21` | 9568 | FX2: / SG: / Rise Time | 00..64 → 00..100 | `fx2_slow_gear_rise_time`:1187 | `fx2_slow_gear_rise_time`:3971 | M-A |
| `60 00 04 22` | 9571 | FX2: / SG: / Level | 00..64 → 00..100 | `fx2_slow_gear_level`:1188 | `fx2_slow_gear_level`:3972 | M-A |
| `60 00 04 23` | 9574 | FX2: |  |  |  | B |
| `60 00 04 24` | 9575 | FX2: / DF: | 00..64 → -50..+50 | `fx2_defretter_tone`:1189 | `fx2_defretter_tone`:3973 | M-A |
| `60 00 04 25` | 9578 | FX2: / DF: | 00..64 → 00..100 | `fx2_defretter_sens`:1190 | `fx2_defretter_sens`:3974 | M-A |
| `60 00 04 26` | 9581 | FX2: / DF: | 00..64 → 00..100 | `fx2_defretter_attack`:1191 | `fx2_defretter_attack`:3975 | M-A |
| `60 00 04 27` | 9584 | FX2: / DF: | 00..64 → 00..100 | `fx2_defretter_depth`:1192 | `fx2_defretter_depth`:3976 | M-A |
| `60 00 04 28` | 9587 | FX2: / DF: | 00..64 → 00..100 | `fx2_defretter_reso`:1193 | `fx2_defretter_reso`:3977 | M-A |
| `60 00 04 29` | 9590 | FX2: / DF: | 00..64 → 00..100 | `fx2_defretter_effect_level`:1194 | `fx2_defretter_effect_level`:3978 | M-A |
| `60 00 04 2A` | 9593 | FX2: / DF: | 00..64 → 00..100 | `fx2_defretter_direct_mix`:1195 | `fx2_defretter_direct_mix`:3979 | M-A |
| `60 00 04 2B` | 9596 | FX2: |  |  |  | B |
| `60 00 04 2C` | 9597 | FX2: / WSY: | 00=SAW; 01=SQUARE | `fx2_wave_synth_wave`:1196 | `fx2_wave_synth_wave`:3980 | M-A |
| `60 00 04 2D` | 9601 | FX2: / WSY: | 00..64 → 00..100 | `fx2_wave_synth_cutoff`:1197 | `fx2_wave_synth_cutoff`:3981 | M-A |
| `60 00 04 2E` | 9604 | FX2: / WSY: | 00..64 → 00..100 | `fx2_wave_synth_reso`:1198 | `fx2_wave_synth_reso`:3982 | M-A |
| `60 00 04 2F` | 9607 | FX2: / WSY: | 00..64 → 00..100 | `fx2_wave_synth_filter_sens`:1199 | `fx2_wave_synth_filter_sens`:3983 | M-A |
| `60 00 04 30` | 9610 | FX2: / WSY: | 00..64 → 00..100 | `fx2_wave_synth_filter_decay`:1200 | `fx2_wave_synth_filter_decay`:3984 | M-A |
| `60 00 04 31` | 9613 | FX2: / WSY: | 00..64 → 00..100 | `fx2_wave_synth_filter_depth`:1201 | `fx2_wave_synth_filter_depth`:3985 | M-A |
| `60 00 04 32` | 9616 | FX2: / WSY: | 00..64 → 00..100 | `fx2_wave_synth_synth_level`:1202 | `fx2_wave_synth_synth_level`:3986 | M-A |
| `60 00 04 33` | 9619 | FX2: / WSY: | 00..64 → 00..100 | `fx2_wave_synth_direct_mix`:1203 | `fx2_wave_synth_direct_mix`:3987 | M-A |
| `60 00 04 34` | 9622 | FX2: |  |  |  | B |
| `60 00 04 35` | 9623 | FX2: / STR: | 00..64 → -50..+50 | `fx2_sitar_sim_tone`:1204 | `fx2_sitar_sim_tone`:3988 | M-A |
| `60 00 04 36` | 9626 | FX2: / STR: | 00..64 → 00..100 | `fx2_sitar_sim_sens`:1205 | `fx2_sitar_sim_sens`:3989 | M-A |
| `60 00 04 37` | 9629 | FX2: / STR: | 00..64 → 00..100 | `fx2_sitar_sim_depth`:1206 | `fx2_sitar_sim_depth`:3990 | M-A |
| `60 00 04 38` | 9632 | FX2: / STR: | 00..64 → 00..100 | `fx2_sitar_sim_reso`:1207 | `fx2_sitar_sim_reso`:3991 | M-A |
| `60 00 04 39` | 9635 | FX2: / STR: | 00..64 → 00..100 | `fx2_sitar_sim_buzz`:1208 | `fx2_sitar_sim_buzz`:3992 | M-A |
| `60 00 04 3A` | 9638 | FX2: / STR: | 00..64 → 00..100 | `fx2_sitar_sim_effect_level`:1209 | `fx2_sitar_sim_effect_level`:3993 | M-A |
| `60 00 04 3B` | 9641 | FX2: / STR: | 00..64 → 00..100 | `fx2_sitar_sim_direct_mix`:1210 | `fx2_sitar_sim_direct_mix`:3994 | M-A |
| `60 00 04 3C` | 9644 | FX2: |  |  |  | B |
| `60 00 04 3D` | 9645 | FX2: / OC: / Octave -2 | 00..64 → 00..100 | `fx2_octave_range`:1211 | `fx2_octave_range`:3995 | M-A |
| `60 00 04 3E` | 9648 | FX2: / OC: / Octave -1 | 00..64 → 00..100 | `fx2_octave_level`:1212 | `fx2_octave_level`:3996 | M-A |
| `60 00 04 3F` | 9651 | FX2: / OC: / Direct Mix | 00..64 → 00..100 | `fx2_octave_direct_mix`:1213 | `fx2_octave_direct_mix`:3997 | M-A |
| `60 00 04 40` | 9654 | FX2: |  |  |  | B |
| `60 00 04 41` | 9655 | FX2: / PS: / Voice | 00=1-Voice; 01=2-Mono | `fx2_pitch_shifter_voice`:1214 | `fx2_pitch_shifter_voice`:3998 | M-A |
| `60 00 04 42` | 9659 | FX2: / PS: / Mode | 00=Fast; 01=Medium; 02=Slow; 03=Mono | `fx2_pitch_shifter_ps1mode`:1215 | `fx2_pitch_shifter_ps1mode`:3999 | M-A |
| `60 00 04 43` | 9665 | FX2: / PS: / Pitch | 00..30 → -24..+24 | `fx2_pitch_shifter_ps1pitch`:1216 | `fx2_pitch_shifter_ps1pitch`:4000 | M-A |
| `60 00 04 44` | 9668 | FX2: / PS: / Fine | 00..64 → -50..+50 | `fx2_pitch_shifter_ps1fine`:1217 | `fx2_pitch_shifter_ps1fine`:4001 | M-A |
| `60 00 04 45` | 9671 | FX2: / PS: / Pre Delay | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(02,2C) → 00..300 ms; especiais: 02 2C=300ms | `fx2_pitch_shifter_ps1pre_dly`[2B]:1218; `fx2_pitch_shifter_ps1pre_dly_h`:1219 | `fx2_pitch_shifter_ps1pre_dly_h`:4002 | M-A |
| `60 00 04 46` | 9683 | FX2: |  | `fx2_pitch_shifter_ps1pre_dly_l`:1220 | `fx2_pitch_shifter_ps1pre_dly_l`:4003 | M |
| `60 00 04 47` | 9684 | FX2: / PS: / Voice 1 | 00..64 → 00..100 | `fx2_pitch_shifter_ps1level`:1221 | `fx2_pitch_shifter_ps1level`:4004 | M-A |
| `60 00 04 48` | 9687 | FX2: / PS: / Mode | 00=Fast; 01=Medium; 02=Slow; 03=Mono | `fx2_pitch_shifter_ps2mode`:1222 | `fx2_pitch_shifter_ps2mode`:4005 | M-A |
| `60 00 04 49` | 9693 | FX2: / PS: / Pitch | 00..30 → -24..+24 | `fx2_pitch_shifter_ps2pitch`:1223 | `fx2_pitch_shifter_ps2pitch`:4006 | M-A |
| `60 00 04 4A` | 9696 | FX2: / PS: / Fine | 00..64 → -50..+50 | `fx2_pitch_shifter_ps2fine`:1224 | `fx2_pitch_shifter_ps2fine`:4007 | M-A |
| `60 00 04 4B` | 9699 | FX2: / PS: / Pre Delay | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(02,2C) → 00..300 ms; especiais: 02 2C=300ms | `fx2_pitch_shifter_ps2pre_dly`[2B]:1225; `fx2_pitch_shifter_ps2pre_dly_h`:1226; `fx2_pitch_shifter_ps2pre_dly_l`:1227 | `fx2_pitch_shifter_ps2pre_dly_h`:4008; `fx2_pitch_shifter_ps2pre_dly_l`:4009 | M-A |
| `60 00 04 4C` | 9711 | FX2: |  |  |  | B |
| `60 00 04 4D` | 9712 | FX2: / PS: / Voice 2 | 00..64 → 00..100 | `fx2_pitch_shifter_ps2level`:1228 | `fx2_pitch_shifter_ps2level`:4010 | M-A |
| `60 00 04 4E` | 9715 | FX2: / PS: / Feedback | 00..64 → 00..100 | `fx2_pitch_shifter_ps1f_back`:1229 | `fx2_pitch_shifter_ps1f_back`:4011 | M-A |
| `60 00 04 4F` | 9718 | FX2: / PS: / Direct | 00..64 → 00..100 | `fx2_pitch_shifter_direct_mix`:1230 | `fx2_pitch_shifter_direct_mix`:4012 | M-A |
| `60 00 04 50` | 9721 | FX2: |  |  |  | B |
| `60 00 04 51` | 9722 | FX2: / HR: / Voice | 00=1-Voice; 01=2-Mono | `fx2_harmonist_voice`:1231 | `fx2_harmonist_voice`:4013 | M-A |
| `60 00 04 52` | 9726 | FX2: / HR: / Harmony | 00=-2oct; 01=-14th; 02=-13th; 03=-12th; 04=-11th; 05=-10th; 06=-9th; 07=-1oct; 08=-7th; 09=-6th; 0A=-5th; 0B=-4th; 0C=-3rd; 0D=-2nd; 0E=Unison; 0F=+2nd; 10=+3rd; 11=+4th; 12=+5th; 13=+6th; 14=+7th; 15=+1oct; 16=+9th; 17=+10th; 18=+11th; 19=+12th; 1A=+13th; 1B=+14th; 1C=+2oct | `fx2_harmonist_hr1harm`:1232 | `fx2_harmonist_hr1harm`:4014 | M-A |
| `60 00 04 53` | 9757 | FX2: / HR: / Pre Delay | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(02,2C) → 00..300 ms; especiais: 02 2C=300ms | `fx2_harmonist_hr1pre_dly`[2B]:1233; `fx2_harmonist_hr1pre_dly_h`:1234 | `fx2_harmonist_hr1pre_dly_h`:4015 | M-A |
| `60 00 04 54` | 9769 | FX2: |  | `fx2_harmonist_hr1pre_dly_l`:1235 | `fx2_harmonist_hr1pre_dly_l`:4016 | M |
| `60 00 04 55` | 9770 | FX2: / HR: / Voice | 00..64 → 00..100 | `fx2_harmonist_hr1level`:1236 | `fx2_harmonist_hr1level`:4017 | M-A |
| `60 00 04 56` | 9773 | FX2: / HR: / Harmony | 00=-2oct; 01=-14th; 02=-13th; 03=-12th; 04=-11th; 05=-10th; 06=-9th; 07=-1oct; 08=-7th; 09=-6th; 0A=-5th; 0B=-4th; 0C=-3rd; 0D=-2nd; 0E=Unison; 0F=+2nd; 10=+3rd; 11=+4th; 12=+5th; 13=+6th; 14=+7th; 15=+1oct; 16=+9th; 17=+10th; 18=+11th; 19=+12th; 1A=+13th; 1B=+14th; 1C=+2oct; 1D=User | `fx2_harmonist_hr2harm`:1237 | `fx2_harmonist_hr2harm`:4018 | M-A |
| `60 00 04 57` | 9805 | FX2: / HR: / Pre Delay | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(02,2C) → 00..300 ms; especiais: 02 2C=300ms | `fx2_harmonist_hr2pre_dly`[2B]:1238; `fx2_harmonist_hr2pre_dly_h`:1239; `fx2_harmonist_hr2pre_dly_l`:1240 | `fx2_harmonist_hr2pre_dly_h`:4019; `fx2_harmonist_hr2pre_dly_l`:4020 | M-A |
| `60 00 04 58` | 9817 | FX2: |  |  |  | B |
| `60 00 04 59` | 9818 | FX2: / HR: / Voice 2 | 00..64 → 00..100 | `fx2_harmonist_hr2level`:1241 | `fx2_harmonist_hr2level`:4021 | M-A |
| `60 00 04 5A` | 9821 | FX2: / HR: / FeedBack | 00..64 → 00..100 | `fx2_harmonist_hr1f_back`:1242 | `fx2_harmonist_hr1f_back`:4022 | M-A |
| `60 00 04 5B` | 9824 | FX2: / HR: / Direct Mix | 00..64 → 00..100 | `fx2_harmonist_direct_mix`:1243 | `fx2_harmonist_direct_mix`:4023 | M-A |
| `60 00 04 5C` | 9827 | FX2: | 00=-2 C; 01=-2 Db; 02=-2 D; 03=-2 Eb; 04=-2 E; 05=-2 F; 06=-2 F#; 07=-2 G; 08=-2 Ab; 09=-2 A; 0A=-2 Bb; 0B=-2 B; 0C=-1 C; 0D=-1 Db; 0E=-1 D; 0F=-1 Eb; 10=-1 E; 11=-1 F; 12=-1 F#; 13=-1 G; 14=-1 Ab; 15=-1 A; 16=-1 Bb; 17=-1 B; 18=C; 19=Db; 1A=D; 1B=Eb; 1C=E; 1D=F; 1E=F#; 1F=G; 20=Ab; 21=A; 22=Bb; 23=B; 24=+1 C; 25=+1 Db; 26=+1 D; 27=+1 Eb; 28=+1 E; 29=+1 F; 2A=+1 F#; 2B=+1 G; 2C=+1 Ab; 2D=+1 A; 2E=+1 Bb; 2F=+1 B; 30=+2 C | `fx2_harmonist_hr1c`:1244 | `fx2_harmonist_hr1c`:4024 | M-A |
| `60 00 04 5D` | 9878 | FX2: | 00=-2 Db; 01=-2 D; 02=-2 Eb; 03=-2 E; 04=-2 F; 05=-2 F#; 06=-2 G; 07=-2 Ab; 08=-2 A; 09=-2 Bb; 0A=-2 B; 0B=-2 C; 0C=-1 Db; 0D=-1 D; 0E=-1 Eb; 0F=-1 E; 10=-1 F; 11=-1 F#; 12=-1 G; 13=-1 Ab; 14=-1 A; 15=-1 Bb; 16=-1 B; 17=-1 C; 18=Db; 19=D; 1A=Eb; 1B=E; 1C=F; 1D=F#; 1E=G; 1F=Ab; 20=A; 21=Bb; 22=B; 23=C; 24=+1 Db; 25=+1 D; 26=+1 Eb; 27=+1 E; 28=+1 F; 29=+1 F#; 2A=+1 G; 2B=+1 Ab; 2C=+1 A; 2D=+1 Bb; 2E=+1 B; 2F=+1 C; 30=+2 Db | `fx2_harmonist_hr1db`:1245 | `fx2_harmonist_hr1db`:4025 | M-A |
| `60 00 04 5E` | 9929 | FX2: | 00=-2 D; 01=-2 Eb; 02=-2 E; 03=-2 F; 04=-2 F#; 05=-2 G; 06=-2 Ab; 07=-2 A; 08=-2 Bb; 09=-2 B; 0A=-2 C; 0B=-2 Db; 0C=-1 D; 0D=-1 Eb; 0E=-1 E; 0F=-1 F; 10=-1 F#; 11=-1 G; 12=-1 Ab; 13=-1 A; 14=-1 Bb; 15=-1 B; 16=-1 C; 17=-1 Db; 18=D; 19=Eb; 1A=E; 1B=F; 1C=F#; 1D=G; 1E=Ab; 1F=A; 20=Bb; 21=B; 22=C; 23=Db; 24=+1 D; 25=+1 Eb; 26=+1 E; 27=+1 F; 28=+1 F#; 29=+1 G; 2A=+1 Ab; 2B=+1 A; 2C=+1 Bb; 2D=+1 B; 2E=+1 C; 2F=+1 Db; 30=+2 D | `fx2_harmonist_hr1d`:1246 | `fx2_harmonist_hr1d`:4026 | M-A |
| `60 00 04 5F` | 9980 | FX2: | 00=-2 Eb; 01=-2 E; 02=-2 F; 03=-2 F#; 04=-2 G; 05=-2 Ab; 06=-2 A; 07=-2 Bb; 08=-2 B; 09=-2 C; 0A=-2 Db; 0B=-2 D; 0C=-1 Eb; 0D=-1 E; 0E=-1 F; 0F=-1 F#; 10=-1 G; 11=-1 Ab; 12=-1 A; 13=-1 Bb; 14=-1 B; 15=-1 C; 16=-1 Db; 17=-1 D; 18=Eb; 19=E; 1A=F; 1B=F#; 1C=G; 1D=Ab; 1E=A; 1F=Bb; 20=B; 21=C; 22=Db; 23=D; 24=+1 Eb; 25=+1 E; 26=+1 F; 27=+1 F#; 28=+1 G; 29=+1 Ab; 2A=+1 A; 2B=+1 Bb; 2C=+1 B; 2D=+1 C; 2E=+1 Db; 2F=+1 D; 30=+2 Eb | `fx2_harmonist_hr1eb`:1247 | `fx2_harmonist_hr1eb`:4027 | M-A |
| `60 00 04 60` | 10031 | FX2: | 00=--E; 01=--F; 02=--F#; 03=--G; 04=--Ab; 05=--A; 06=--Bb; 07=--B; 08=--C; 09=--Db; 0A=--D; 0B=--Eb; 0C=-E; 0D=-F; 0E=-F#; 0F=-G; 10=-Ab; 11=-A; 12=-Bb; 13=-B; 14=-C; 15=-Db; 16=-D; 17=-Eb; 18=E; 19=F; 1A=F#; 1B=G; 1C=Ab; 1D=A; 1E=Bb; 1F=B; 20=C; 21=Db; 22=D; 23=Eb; 24=+E; 25=+F; 26=+F#; 27=+G; 28=+Ab; 29=+A; 2A=+Bb; 2B=+B; 2C=+C; 2D=+Db; 2E=+D; 2F=+Eb; 30=++E | `fx2_harmonist_hr1e`:1248 | `fx2_harmonist_hr1e`:4028 | M-A |
| `60 00 04 61` | 10082 | FX2: | 00=--F; 01=--F#; 02=--G; 03=--Ab; 04=--A; 05=--Bb; 06=--B; 07=--C; 08=--Db; 09=--D; 0A=--Eb; 0B=--E; 0C=-F; 0D=-F#; 0E=-G; 0F=-Ab; 10=-A; 11=-Bb; 12=-B; 13=-C; 14=-Db; 15=-D; 16=-Eb; 17=-E; 18=F; 19=F#; 1A=G; 1B=Ab; 1C=A; 1D=Bb; 1E=B; 1F=C; 20=Db; 21=D; 22=Eb; 23=E; 24=+F; 25=+F#; 26=+G; 27=+Ab; 28=+A; 29=+Bb; 2A=+B; 2B=+C; 2C=+Db; 2D=+D; 2E=+Eb; 2F=+E; 30=++F | `fx2_harmonist_hr1f`:1249 | `fx2_harmonist_hr1f`:4029 | M-A |
| `60 00 04 62` | 10133 | FX2: | 00=--F#; 01=--G; 02=--Ab; 03=--A; 04=--Bb; 05=--B; 06=--C; 07=--Db; 08=--D; 09=--Eb; 0A=--E; 0B=--F; 0C=-F#; 0D=-G; 0E=-Ab; 0F=-A; 10=-Bb; 11=-B; 12=-C; 13=-Db; 14=-D; 15=-Eb; 16=-E; 17=-F; 18=F#; 19=G; 1A=Ab; 1B=A; 1C=Bb; 1D=B; 1E=C; 1F=Db; 20=D; 21=Eb; 22=E; 23=F; 24=+F#; 25=+G; 26=+Ab; 27=+A; 28=+Bb; 29=+B; 2A=+C; 2B=+Db; 2C=+D; 2D=+Eb; 2E=+E; 2F=+F; 30=++F# | `fx2_harmonist_hr1f_s`:1250 | `fx2_harmonist_hr1f_s`:4030 | M-A |
| `60 00 04 63` | 10184 | FX2: | 00=--G; 01=--Ab; 02=--A; 03=--Bb; 04=--B; 05=--C; 06=--Db; 07=--D; 08=--Eb; 09=--E; 0A=--F; 0B=--F#; 0C=-G; 0D=-Ab; 0E=-A; 0F=-Bb; 10=-B; 11=-C; 12=-Db; 13=-D; 14=-Eb; 15=-E; 16=-F; 17=-F#; 18=G; 19=Ab; 1A=A; 1B=Bb; 1C=B; 1D=C; 1E=Db; 1F=D; 20=Eb; 21=E; 22=F; 23=F#; 24=+G; 25=+Ab; 26=+A; 27=+Bb; 28=+B; 29=+C; 2A=+Db; 2B=+D; 2C=+Eb; 2D=+E; 2E=+F; 2F=+F#; 30=++G | `fx2_harmonist_hr1g`:1251 | `fx2_harmonist_hr1g`:4031 | M-A |
| `60 00 04 64` | 10235 | FX2: | 00=--Ab; 01=--A; 02=--Bb; 03=--B; 04=--C; 05=--Db; 06=--D; 07=--Eb; 08=--E; 09=--F; 0A=--F#; 0B=--G; 0C=-Ab; 0D=-A; 0E=-Bb; 0F=-B; 10=-C; 11=-Db; 12=-D; 13=-Eb; 14=-E; 15=-F; 16=-F#; 17=-G; 18=Ab; 19=A; 1A=Bb; 1B=B; 1C=C; 1D=Db; 1E=D; 1F=Eb; 20=E; 21=F; 22=F#; 23=G; 24=+Ab; 25=+A; 26=+Bb; 27=+B; 28=+C; 29=+Db; 2A=+D; 2B=+Eb; 2C=+E; 2D=+F; 2E=+F#; 2F=+G; 30=++Ab | `fx2_harmonist_hr1ab`:1252 | `fx2_harmonist_hr1ab`:4032 | M-A |
| `60 00 04 65` | 10286 | FX2: | 00=--A; 01=--Bb; 02=--B; 03=--C; 04=--Db; 05=--D; 06=--Eb; 07=--E; 08=--F; 09=--F#; 0A=--G; 0B=--Ab; 0C=-A; 0D=-Bb; 0E=-B; 0F=-C; 10=-Db; 11=-D; 12=-Eb; 13=-E; 14=-F; 15=-F#; 16=-G; 17=-Ab; 18=A; 19=Bb; 1A=B; 1B=C; 1C=Db; 1D=D; 1E=Eb; 1F=E; 20=F; 21=F#; 22=G; 23=Ab; 24=+A; 25=+Bb; 26=+B; 27=+C; 28=+Db; 29=+D; 2A=+Eb; 2B=+E; 2C=+F; 2D=+F#; 2E=+G; 2F=+Ab; 30=++A | `fx2_harmonist_hr1a`:1253 | `fx2_harmonist_hr1a`:4033 | M-A |
| `60 00 04 66` | 10337 | FX2: | 00=--Bb; 01=--B; 02=--C; 03=--Db; 04=--D; 05=--Eb; 06=--E; 07=--F; 08=--F#; 09=--G; 0A=--Ab; 0B=--A; 0C=-Bb; 0D=-B; 0E=-C; 0F=-Db; 10=-D; 11=-Eb; 12=-E; 13=-F; 14=-F#; 15=-G; 16=-Ab; 17=-A; 18=Bb; 19=B; 1A=C; 1B=Db; 1C=D; 1D=Eb; 1E=E; 1F=F; 20=F#; 21=G; 22=Ab; 23=A; 24=+Bb; 25=+B; 26=+C; 27=+Db; 28=+D; 29=+Eb; 2A=+E; 2B=+F; 2C=+F#; 2D=+G; 2E=+Ab; 2F=+A; 30=++Bb | `fx2_harmonist_hr1bb`:1254 | `fx2_harmonist_hr1bb`:4034 | M-A |
| `60 00 04 67` | 10388 | FX2: | 00=--B; 01=--C; 02=--Db; 03=--D; 04=--Eb; 05=--E; 06=--F; 07=--F#; 08=--G; 09=--Ab; 0A=--A; 0B=--Bb; 0C=-B; 0D=-C; 0E=-Db; 0F=-D; 10=-Eb; 11=-E; 12=-F; 13=-F#; 14=-G; 15=-Ab; 16=-A; 17=-Bb; 18=B; 19=C; 1A=Db; 1B=D; 1C=Eb; 1D=E; 1E=F; 1F=F#; 20=G; 21=Ab; 22=A; 23=Bb; 24=+B; 25=+C; 26=+Db; 27=+D; 28=+Eb; 29=+E; 2A=+F; 2B=+F#; 2C=+G; 2D=+Ab; 2E=+A; 2F=+Bb; 30=++B | `fx2_harmonist_hr1b`:1255 | `fx2_harmonist_hr1b`:4035 | M-A |
| `60 00 04 68` | 10439 | FX2: | 00=-2 C; 01=-2 Db; 02=-2 D; 03=-2 Eb; 04=-2 E; 05=-2 F; 06=-2 F#; 07=-2 G; 08=-2 Ab; 09=-2 A; 0A=-2 Bb; 0B=-2 B; 0C=-1 C; 0D=-1 Db; 0E=-1 D; 0F=-1 Eb; 10=-1 E; 11=-1 F; 12=-1 F#; 13=-1 G; 14=-1 Ab; 15=-1 A; 16=-1 Bb; 17=-1 B; 18=C; 19=Db; 1A=D; 1B=Eb; 1C=E; 1D=F; 1E=F#; 1F=G; 20=Ab; 21=A; 22=Bb; 23=B; 24=+1 C; 25=+1 Db; 26=+1 D; 27=+1 Eb; 28=+1 E; 29=+1 F; 2A=+1 F#; 2B=+1 G; 2C=+1 Ab; 2D=+1 A; 2E=+1 Bb; 2F=+1 B; 30=+2 C | `fx2_harmonist_hr2c`:1256 | `fx2_harmonist_hr2c`:4036 | M-A |
| `60 00 04 69` | 10490 | FX2: | 00=-2 Db; 01=-2 D; 02=-2 Eb; 03=-2 E; 04=-2 F; 05=-2 F#; 06=-2 G; 07=-2 Ab; 08=-2 A; 09=-2 Bb; 0A=-2 B; 0B=-2 C; 0C=-1 Db; 0D=-1 D; 0E=-1 Eb; 0F=-1 E; 10=-1 F; 11=-1 F#; 12=-1 G; 13=-1 Ab; 14=-1 A; 15=-1 Bb; 16=-1 B; 17=-1 C; 18=Db; 19=D; 1A=Eb; 1B=E; 1C=F; 1D=F#; 1E=G; 1F=Ab; 20=A; 21=Bb; 22=B; 23=C; 24=+1 Db; 25=+1 D; 26=+1 Eb; 27=+1 E; 28=+1 F; 29=+1 F#; 2A=+1 G; 2B=+1 Ab; 2C=+1 A; 2D=+1 Bb; 2E=+1 B; 2F=+1 C; 30=+2 Db | `fx2_harmonist_hr2db`:1257 | `fx2_harmonist_hr2db`:4037 | M-A |
| `60 00 04 6A` | 10541 | FX2: | 00=-2 D; 01=-2 Eb; 02=-2 E; 03=-2 F; 04=-2 F#; 05=-2 G; 06=-2 Ab; 07=-2 A; 08=-2 Bb; 09=-2 B; 0A=-2 C; 0B=-2 Db; 0C=-1 D; 0D=-1 Eb; 0E=-1 E; 0F=-1 F; 10=-1 F#; 11=-1 G; 12=-1 Ab; 13=-1 A; 14=-1 Bb; 15=-1 B; 16=-1 C; 17=-1 Db; 18=D; 19=Eb; 1A=E; 1B=F; 1C=F#; 1D=G; 1E=Ab; 1F=A; 20=Bb; 21=B; 22=C; 23=Db; 24=+1 D; 25=+1 Eb; 26=+1 E; 27=+1 F; 28=+1 F#; 29=+1 G; 2A=+1 Ab; 2B=+1 A; 2C=+1 Bb; 2D=+1 B; 2E=+1 C; 2F=+1 Db; 30=+2 D | `fx2_harmonist_hr2d`:1258 | `fx2_harmonist_hr2d`:4038 | M-A |
| `60 00 04 6B` | 10592 | FX2: | 00=-2 Eb; 01=-2 E; 02=-2 F; 03=-2 F#; 04=-2 G; 05=-2 Ab; 06=-2 A; 07=-2 Bb; 08=-2 B; 09=-2 C; 0A=-2 Db; 0B=-2 D; 0C=-1 Eb; 0D=-1 E; 0E=-1 F; 0F=-1 F#; 10=-1 G; 11=-1 Ab; 12=-1 A; 13=-1 Bb; 14=-1 B; 15=-1 C; 16=-1 Db; 17=-1 D; 18=Eb; 19=E; 1A=F; 1B=F#; 1C=G; 1D=Ab; 1E=A; 1F=Bb; 20=B; 21=C; 22=Db; 23=D; 24=+1 Eb; 25=+1 E; 26=+1 F; 27=+1 F#; 28=+1 G; 29=+1 Ab; 2A=+1 A; 2B=+1 Bb; 2C=+1 B; 2D=+1 C; 2E=+1 Db; 2F=+1 D; 30=+2 Eb | `fx2_harmonist_hr2eb`:1259 | `fx2_harmonist_hr2eb`:4039 | M-A |
| `60 00 04 6C` | 10643 | FX2: | 00=--E; 01=--F; 02=--F#; 03=--G; 04=--Ab; 05=--A; 06=--Bb; 07=--B; 08=--C; 09=--Db; 0A=--D; 0B=--Eb; 0C=-E; 0D=-F; 0E=-F#; 0F=-G; 10=-Ab; 11=-A; 12=-Bb; 13=-B; 14=-C; 15=-Db; 16=-D; 17=-Eb; 18=E; 19=F; 1A=F#; 1B=G; 1C=Ab; 1D=A; 1E=Bb; 1F=B; 20=C; 21=Db; 22=D; 23=Eb; 24=+E; 25=+F; 26=+F#; 27=+G; 28=+Ab; 29=+A; 2A=+Bb; 2B=+B; 2C=+C; 2D=+Db; 2E=+D; 2F=+Eb; 30=++E | `fx2_harmonist_hr2e`:1260 | `fx2_harmonist_hr2e`:4040 | M-A |
| `60 00 04 6D` | 10694 | FX2: | 00=--F; 01=--F#; 02=--G; 03=--Ab; 04=--A; 05=--Bb; 06=--B; 07=--C; 08=--Db; 09=--D; 0A=--Eb; 0B=--E; 0C=-F; 0D=-F#; 0E=-G; 0F=-Ab; 10=-A; 11=-Bb; 12=-B; 13=-C; 14=-Db; 15=-D; 16=-Eb; 17=-E; 18=F; 19=F#; 1A=G; 1B=Ab; 1C=A; 1D=Bb; 1E=B; 1F=C; 20=Db; 21=D; 22=Eb; 23=E; 24=+F; 25=+F#; 26=+G; 27=+Ab; 28=+A; 29=+Bb; 2A=+B; 2B=+C; 2C=+Db; 2D=+D; 2E=+Eb; 2F=+E; 30=++F | `fx2_harmonist_hr2f`:1261 | `fx2_harmonist_hr2f`:4041 | M-A |
| `60 00 04 6E` | 10745 | FX2: | 00=--F#; 01=--G; 02=--Ab; 03=--A; 04=--Bb; 05=--B; 06=--C; 07=--Db; 08=--D; 09=--Eb; 0A=--E; 0B=--F; 0C=-F#; 0D=-G; 0E=-Ab; 0F=-A; 10=-Bb; 11=-B; 12=-C; 13=-Db; 14=-D; 15=-Eb; 16=-E; 17=-F; 18=F#; 19=G; 1A=Ab; 1B=A; 1C=Bb; 1D=B; 1E=C; 1F=Db; 20=D; 21=Eb; 22=E; 23=F; 24=+F#; 25=+G; 26=+Ab; 27=+A; 28=+Bb; 29=+B; 2A=+C; 2B=+Db; 2C=+D; 2D=+Eb; 2E=+E; 2F=+F; 30=++F# | `fx2_harmonist_hr2f_s`:1262 | `fx2_harmonist_hr2f_s`:4042 | M-A |
| `60 00 04 6F` | 10796 | FX2: | 00=--G; 01=--Ab; 02=--A; 03=--Bb; 04=--B; 05=--C; 06=--Db; 07=--D; 08=--Eb; 09=--E; 0A=--F; 0B=--F#; 0C=-G; 0D=-Ab; 0E=-A; 0F=-Bb; 10=-B; 11=-C; 12=-Db; 13=-D; 14=-Eb; 15=-E; 16=-F; 17=-F#; 18=G; 19=Ab; 1A=A; 1B=Bb; 1C=B; 1D=C; 1E=Db; 1F=D; 20=Eb; 21=E; 22=F; 23=F#; 24=+G; 25=+Ab; 26=+A; 27=+Bb; 28=+B; 29=+C; 2A=+Db; 2B=+D; 2C=+Eb; 2D=+E; 2E=+F; 2F=+F#; 30=++G | `fx2_harmonist_hr2g`:1263 | `fx2_harmonist_hr2g`:4043 | M-A |
| `60 00 04 70` | 10847 | FX2: | 00=--Ab; 01=--A; 02=--Bb; 03=--B; 04=--C; 05=--Db; 06=--D; 07=--Eb; 08=--E; 09=--F; 0A=--F#; 0B=--G; 0C=-Ab; 0D=-A; 0E=-Bb; 0F=-B; 10=-C; 11=-Db; 12=-D; 13=-Eb; 14=-E; 15=-F; 16=-F#; 17=-G; 18=Ab; 19=A; 1A=Bb; 1B=B; 1C=C; 1D=Db; 1E=D; 1F=Eb; 20=E; 21=F; 22=F#; 23=G; 24=+Ab; 25=+A; 26=+Bb; 27=+B; 28=+C; 29=+Db; 2A=+D; 2B=+Eb; 2C=+E; 2D=+F; 2E=+F#; 2F=+G; 30=++Ab | `fx2_harmonist_hr2ab`:1264 | `fx2_harmonist_hr2ab`:4044 | M-A |
| `60 00 04 71` | 10898 | FX2: | 00=--A; 01=--Bb; 02=--B; 03=--C; 04=--Db; 05=--D; 06=--Eb; 07=--E; 08=--F; 09=--F#; 0A=--G; 0B=--Ab; 0C=-A; 0D=-Bb; 0E=-B; 0F=-C; 10=-Db; 11=-D; 12=-Eb; 13=-E; 14=-F; 15=-F#; 16=-G; 17=-Ab; 18=A; 19=Bb; 1A=B; 1B=C; 1C=Db; 1D=D; 1E=Eb; 1F=E; 20=F; 21=F#; 22=G; 23=Ab; 24=+A; 25=+Bb; 26=+B; 27=+C; 28=+Db; 29=+D; 2A=+Eb; 2B=+E; 2C=+F; 2D=+F#; 2E=+G; 2F=+Ab; 30=++A | `fx2_harmonist_hr2a`:1265 | `fx2_harmonist_hr2a`:4045 | M-A |
| `60 00 04 72` | 10949 | FX2: | 00=--Bb; 01=--B; 02=--C; 03=--Db; 04=--D; 05=--Eb; 06=--E; 07=--F; 08=--F#; 09=--G; 0A=--Ab; 0B=--A; 0C=-Bb; 0D=-B; 0E=-C; 0F=-Db; 10=-D; 11=-Eb; 12=-E; 13=-F; 14=-F#; 15=-G; 16=-Ab; 17=-A; 18=Bb; 19=B; 1A=C; 1B=Db; 1C=D; 1D=Eb; 1E=E; 1F=F; 20=F#; 21=G; 22=Ab; 23=A; 24=+Bb; 25=+B; 26=+C; 27=+Db; 28=+D; 29=+Eb; 2A=+E; 2B=+F; 2C=+F#; 2D=+G; 2E=+Ab; 2F=+A; 30=++Bb | `fx2_harmonist_hr2bb`:1266 | `fx2_harmonist_hr2bb`:4046 | M-A |
| `60 00 04 73` | 11000 | FX2: | 00=--B; 01=--C; 02=--Db; 03=--D; 04=--Eb; 05=--E; 06=--F; 07=--F#; 08=--G; 09=--Ab; 0A=--A; 0B=--Bb; 0C=-B; 0D=-C; 0E=-Db; 0F=-D; 10=-Eb; 11=-E; 12=-F; 13=-F#; 14=-G; 15=-Ab; 16=-A; 17=-Bb; 18=B; 19=C; 1A=Db; 1B=D; 1C=Eb; 1D=E; 1E=F; 1F=F#; 20=G; 21=Ab; 22=A; 23=Bb; 24=+B; 25=+C; 26=+Db; 27=+D; 28=+Eb; 29=+E; 2A=+F; 2B=+F#; 2C=+G; 2D=+Ab; 2E=+A; 2F=+Bb; 30=++B | `fx2_harmonist_hr2b`:1267 | `fx2_harmonist_hr2b`:4047 | M-A |
| `60 00 04 74` | 11051 | FX2: |  |  |  | B |
| `60 00 04 75` | 11052 | FX2: / SH: | 00=Off; 01=On | `fx2_sound_hold_hold`:1268 | `fx2_sound_hold_hold`:4048 | M-A |
| `60 00 04 76` | 11056 | FX2: / SH: | 00..64 → 00..100 | `fx2_sound_hold_rise_time`:1269 | `fx2_sound_hold_rise_time`:4049 | M-A |
| `60 00 04 77` | 11059 | FX2: / SH: | 00..78 → 00..120 | `fx2_sound_hold_effect_level`:1270 | `fx2_sound_hold_effect_level`:4050 | M-A |
| `60 00 04 78` | 11062 | FX2: |  |  |  | B |
| `60 00 04 79` | 11063 | FX2: / AC: / Type | 00=Small; 01=Medium; 02=Bright; 03=Power | `fx2_ac_processor_type`:1271 | `fx2_ac_processor_type`:4051 | M-A |
| `60 00 04 7A` | 11069 | FX2: / AC: / Bass | 00..64 → -50..+50 | `fx2_ac_processor_bass`:1272 | `fx2_ac_processor_bass`:4052 | M-A |
| `60 00 04 7B` | 11072 | FX2: / AC: / Middle | 00..64 → -50..+50 | `fx2_ac_processor_middle`:1273 | `fx2_ac_processor_middle`:4053 | M-A |
| `60 00 04 7C` | 11075 | FX2: / AC: / Mid.Freq | 00=20.0Hz; 01=25.0Hz; 02=31.5Hz; 03=40.0Hz; 04=50.0Hz; 05=63.0Hz; 06=80.0Hz; 07=100Hz; 08=125Hz; 09=160Hz; 0A=200Hz; 0B=250Hz; 0C=315Hz; 0D=400Hz; 0E=500Hz; 0F=630Hz; 10=800Hz; 11=1.00kHz; 12=1.25kHz; 13=1.60kHz; 14=2.00kHz; 15=2.50kHz; 16=3.15kHz; 17=4.00kHz; 18=5.00kHz; 19=6.30kHz; 1A=8.00kHz; 1B=10.0kHz | `fx2_ac_processor_middle_freq`:1274 | `fx2_ac_processor_middle_freq`:4054 | M-A |
| `60 00 04 7D` | 11105 | FX2: / AC: / Treble | 00..64 → -50..+50 | `fx2_ac_processor_treble`:1275 | `fx2_ac_processor_treble`:4055 | M-A |
| `60 00 04 7E` | 11108 | FX2: / AC: / Presence | 00..64 → -50..+50 | `fx2_ac_processor_presence`:1276 | `fx2_ac_processor_presence`:4056 | M-A |
| `60 00 04 7F` | 11111 | FX2: / AC: / Effect | 00..64 → 00..100 | `fx2_ac_processor_level`:1277 | `fx2_ac_processor_level`:4057 | M-A |

#### Bloco `60 00 05 00`..`60 00 05 7F` — rótulo no midi.xml: "FX2_2_DD" (linha 11116)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 05 00` | 11118 | FX2: |  | `fx2_phaser_type`:1278 | `fx2_phaser_type`:4058 | M |
| `60 00 05 01` | 11119 | FX2: / PH: / Type | 00=4stage; 01=8stage; 02=12stage; 03=Bi-Phase | `fx2_phaser_rate`:1279 | `fx2_phaser_rate`:4059 | M-A |
| `60 00 05 02` | 11125 | FX2: / PH: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx2_phaser_depth`:1280 | `fx2_phaser_depth`:4060 | M-A |
| `60 00 05 03` | 11141 | FX2: / PH: / Depth | 00..64 → 00..100 | `fx2_phaser_manual`:1281 | `fx2_phaser_manual`:4061 | M-A |
| `60 00 05 04` | 11144 | FX2: / PH: / Manual | 00..64 → 00..100 | `fx2_phaser_reso`:1282 | `fx2_phaser_reso`:4062 | M-A |
| `60 00 05 05` | 11147 | FX2: / PH: / Reson. | 00..64 → 00..100 | `fx2_phaser_step_rate`:1283 | `fx2_phaser_step_rate`:4063 | M-A |
| `60 00 05 06` | 11150 | FX2: / PH: / Step Rate | 00=Off; 01..65 → 00..100; 65=100 | `fx2_phaser_effect_level`:1284 | `fx2_phaser_effect_level`:4064 | M-A |
| `60 00 05 07` | 11155 | FX2: / PH: / Effect | 00..64 → 00..100 | `fx2_phaser_direct_mix`:1285 | `fx2_phaser_direct_mix`:4065 | M-A |
| `60 00 05 08` | 11158 | FX2: / PH: / Direct | 00..64 → 00..100 |  |  | M |
| `60 00 05 09` | 11161 | FX2: |  |  |  | B |
| `60 00 05 0A` | 11162 | FX2: / FL: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx2_flanger_rate`:1286 | `fx2_flanger_rate`:4066 | M-A |
| `60 00 05 0B` | 11178 | FX2: / FL: / Depth | 00..64 → 00..100 | `fx2_flanger_depth`:1287 | `fx2_flanger_depth`:4067 | M-A |
| `60 00 05 0C` | 11181 | FX2: / FL: / Manual | 00..64 → 00..100 | `fx2_flanger_manual`:1288 | `fx2_flanger_manual`:4068 | M-A |
| `60 00 05 0D` | 11184 | FX2: / FL: / Reson. | 00..64 → 00..100 | `fx2_flanger_reso`:1289 | `fx2_flanger_reso`:4069 | M-A |
| `60 00 05 0E` | 11187 | FX2: / FL: / Separ | 00..64 → 00..100 | `fx2_flanger_separation`:1290 | `fx2_flanger_separation`:4070 | M-A |
| `60 00 05 0F` | 11190 | FX2: / FL: / Low Cut | 00=FLAT; 01=55.0Hz; 02=110Hz; 03=165Hz; 04=200Hz; 05=280Hz; 06=340Hz; 07=400Hz; 08=500Hz; 09=630Hz; 0A=800Hz | `fx2_flanger_low_cut`:1291 | `fx2_flanger_low_cut`:4071 | M-A |
| `60 00 05 10` | 11203 | FX2: / FL: / Effect | 00..64 → 00..100 | `fx2_flanger_effect_level`:1292 | `fx2_flanger_effect_level`:4072 | M-A |
| `60 00 05 11` | 11206 | FX2: / FL: / Direct | 00..64 → 00..100 | `fx2_flanger_direct_mix`:1293 | `fx2_flanger_direct_mix`:4073 | M-A |
| `60 00 05 12` | 11209 | FX2: |  |  |  | B |
| `60 00 05 13` | 11210 | FX2: / TR: / Shape | 00..64 → 00..100 | `fx2_tremolo_wave_shape`:1294 | `fx2_tremolo_wave_shape`:4074 | M-A |
| `60 00 05 14` | 11213 | FX2: / TR: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx2_tremolo_rate`:1295 | `fx2_tremolo_rate`:4075 | M-A |
| `60 00 05 15` | 11229 | FX2: / TR: / Depth | 00..64 → 00..100 | `fx2_tremolo_depth`:1296 | `fx2_tremolo_depth`:4076 | M-A |
| `60 00 05 16` | 11232 | FX2: / TR: / Level | 00..64 → 00..100 | `fx2_tremolo_level`:1297 | `fx2_tremolo_level`:4077 | M-A |
| `60 00 05 17` | 11235 | FX2: |  |  |  | B |
| `60 00 05 18` | 11236 | FX2: / RT: / Speed | 00=Slow; 01=Fast | `fx2_rotary_speed_select`:1298 | `fx2_rotary_speed_select`:4078 | M-A |
| `60 00 05 19` | 11240 | FX2: / RT: / Rate (Slow) | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx2_rotary_rate_slow`:1299 | `fx2_rotary_rate_slow`:4079 | M-A |
| `60 00 05 1A` | 11256 | FX2: / RT: / Rate (Fast) | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx2_rotary_rate_fast`:1300 | `fx2_rotary_rate_fast`:4080 | M-A |
| `60 00 05 1B` | 11272 | FX2: / RT: / Rise Time | 00..64 → 00..100 | `fx2_rotary_rise_time`:1301 | `fx2_rotary_rise_time`:4081 | M-A |
| `60 00 05 1C` | 11275 | FX2: / RT: / Fall Time | 00..64 → 00..100 | `fx2_rotary_fall_time`:1302 | `fx2_rotary_fall_time`:4082 | M-A |
| `60 00 05 1D` | 11278 | FX2: / RT: / Depth | 00..64 → 00..100 | `fx2_rotary_depth`:1303 | `fx2_rotary_depth`:4083 | M-A |
| `60 00 05 1E` | 11281 | FX2: / RT: / Level | 00..64 → 00..100 | `fx2_rotary_level`:1304 | `fx2_rotary_level`:4084 | M-A |
| `60 00 05 1F` | 11284 | FX2: |  |  |  | B |
| `60 00 05 20` | 11285 | FX2: / UV: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx2_uni_v_rate`:1305 | `fx2_uni_v_rate`:4085 | M-A |
| `60 00 05 21` | 11301 | FX2: / UV: / Depth | 00..64 → 00..100 | `fx2_uni_v_depth`:1306 | `fx2_uni_v_depth`:4086 | M-A |
| `60 00 05 22` | 11304 | FX2: / UV: / Effect | 00..64 → 00..100 | `fx2_uni_v_level`:1307 | `fx2_uni_v_level`:4087 | M-A |
| `60 00 05 23` | 11307 | FX2: |  |  |  | B |
| `60 00 05 24` | 11308 | FX2: / PAN: / Type | 00=Auto; 01=Manual | `fx2_pan_type`:1308 | `fx2_pan_type`:4088 | M-A |
| `60 00 05 25` | 11312 | FX2: / PAN: / Position | 00..31 → 100..2 L; 32=Centre; 33=2 R; 34=4 R; 35=6 R; 36=8 R; 37=10 R; 38=12 R; 39=14 R; 3A=16 R; 3B=18 R; 3C=20 R; 3D=22 R; 3E=24 R; 3F=26 R; 40=28 R; 41=30 R; 42=32 R; 43=34 R; 44=36 R; 45=38 R; 46=40 R; 47=42 R; 48=44 R; 49=46 R; 4A=48 R; 4B=50 R; 4C=52 R; 4D=54 R; 4E=56 R; 4F=58 R; 50=60 R; 51=62 R; 52=64 R; 53=66 R; 54=68 R; 55=70 R; 56=72 R; 57=74 R; 58=76 R; 59=78 R; 5A=80 R; 5B=82 R; 5C=84 R; 5D=86 R; 5E=88 R; 5F=90 R; 60=92 R; 61=94 R; 62=96 R; 63=98 R; 64=100 R | `fx2_pan_pos`:1309 | `fx2_pan_pos`:4089 | M-A |
| `60 00 05 26` | 11366 | FX2: / PAN: / Waveshape | 00..64 → 00..100 | `fx2_pan_wave_shape`:1310 | `fx2_pan_wave_shape`:4090 | M-A |
| `60 00 05 27` | 11369 | FX2: / PAN: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx2_pan_rate`:1311 | `fx2_pan_rate`:4091 | M-A |
| `60 00 05 28` | 11385 | FX2: / PAN: / Depth | 00..64 → 00..100 | `fx2_pan_depth`:1312 | `fx2_pan_depth`:4092 | M-A |
| `60 00 05 29` | 11388 | FX2: / PAN: / Level | 00..64 → 00..100 | `fx2_pan_level`:1313 | `fx2_pan_level`:4093 | M-A |
| `60 00 05 2A` | 11391 | FX2: |  |  |  | B |
| `60 00 05 2B` | 11392 | FX2: / SL: | 00=P1; 01=P2; 02=P3; 03=P4; 04=P5; 05=P6; 06=P7; 07=P8; 08=P9; 09=P10; 0A=P11; 0B=P12; 0C=P13; 0D=P14; 0E=P15; 0F=P16; 10=P17; 11=P18; 12=P19; 13=P20 | `fx2_slicer_pattern`:1314 | `fx2_slicer_pattern`:4094 | M-A |
| `60 00 05 2C` | 11414 | FX2: / SL: | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx2_slicer_rate`:1315 | `fx2_slicer_rate`:4095 | M-A |
| `60 00 05 2D` | 11430 | FX2: / SL: | 00..64 → 00..100 | `fx2_slicer_trigger_sens`:1316 | `fx2_slicer_trigger_sens`:4096 | M-A |
| `60 00 05 2E` | 11433 | FX2: / SL: | 00..64 → 00..100 | `fx2_slicer_effect_level`:1317 | `fx2_slicer_effect_level`:4097 | M-A |
| `60 00 05 2F` | 11436 | FX2: / SL: | 00..64 → 00..100 | `fx2_slicer_direct_mix`:1318 | `fx2_slicer_direct_mix`:4098 | M-A |
| `60 00 05 30` | 11439 | FX2: |  |  |  | B |
| `60 00 05 31` | 11440 | FX2: / VB: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx2_vibrato_rate`:1319 | `fx2_vibrato_rate`:4099 | M-A |
| `60 00 05 32` | 11456 | FX2: / VB: / Depth | 00..64 → 00..100 | `fx2_vibrato_depth`:1320 | `fx2_vibrato_depth`:4100 | M-A |
| `60 00 05 33` | 11459 | FX2: / VB: / Off/On | 00=Off; 01=On | `fx2_vibrato_trigger`:1321 | `fx2_vibrato_trigger`:4101 | M-A |
| `60 00 05 34` | 11463 | FX2: / VB: / Rise Time | 00..64 → 00..100 | `fx2_vibrato_rise_time`:1322 | `fx2_vibrato_rise_time`:4102 | M-A |
| `60 00 05 35` | 11466 | FX2: / VB: / Level | 00..64 → 00..100 | `fx2_vibrato_level`:1323 | `fx2_vibrato_level`:4103 | M-A |
| `60 00 05 36` | 11469 | FX2: |  |  |  | B |
| `60 00 05 37` | 11470 | FX2: / RM: | 00=Normal; 01=Intelligent | `fx2_ring_mod_mode`:1324 | `fx2_ring_mod_mode`:4104 | M-A |
| `60 00 05 38` | 11474 | FX2: / RM: | 00..64 → 00..100 | `fx2_ring_mod_freq`:1325 | `fx2_ring_mod_freq`:4105 | M-A |
| `60 00 05 39` | 11477 | FX2: / RM: | 00..64 → 00..100 | `fx2_ring_mod_effect_level`:1326 | `fx2_ring_mod_effect_level`:4106 | M-A |
| `60 00 05 3A` | 11480 | FX2: / RM: | 00..64 → 00..100 | `fx2_ring_mod_direct_mix`:1327 | `fx2_ring_mod_direct_mix`:4107 | M-A |
| `60 00 05 3B` | 11483 | FX2: |  |  |  | B |
| `60 00 05 3C` | 11484 | FX2: / HU: | 00=Picking; 01=Auto | `fx2_humanizer_mode`:1328 | `fx2_humanizer_mode`:4108 | M-A |
| `60 00 05 3D` | 11488 | FX2: / HU: | 00=A; 01=E; 02=I; 03=O; 04=U | `fx2_humanizer_vowel1`:1329 | `fx2_humanizer_vowel1`:4109 | M-A |
| `60 00 05 3E` | 11495 | FX2: / HU: | 00=A; 01=E; 02=I; 03=O; 04=U | `fx2_humanizer_vowel2`:1330 | `fx2_humanizer_vowel2`:4110 | M-A |
| `60 00 05 3F` | 11502 | FX2: / HU: | 00..64 → 00..100 | `fx2_humanizer_sens`:1331 | `fx2_humanizer_sens`:4111 | M-A |
| `60 00 05 40` | 11505 | FX2: / HU: | 00..64 → 00..100 | `fx2_humanizer_rate`:1332 | `fx2_humanizer_rate`:4112 | M-A |
| `60 00 05 41` | 11508 | FX2: / HU: | 00..64 → 00..100 | `fx2_humanizer_depth`:1333 | `fx2_humanizer_depth`:4113 | M-A |
| `60 00 05 42` | 11511 | FX2: / HU: | 00..64 → 00..100 | `fx2_humanizer_manual`:1334 | `fx2_humanizer_manual`:4114 | M-A |
| `60 00 05 43` | 11514 | FX2: / HU: | 00..64 → 00..100 | `fx2_humanizer_level`:1335 | `fx2_humanizer_level`:4115 | M-A |
| `60 00 05 44` | 11517 | FX2: |  |  |  | B |
| `60 00 05 45` | 11518 | FX2: / 2CE: | 00=100Hz; 01=125Hz; 02=160Hz; 03=200Hz; 04=250Hz; 05=315Hz; 06=400Hz; 07=500Hz; 08=630Hz; 09=800Hz; 0A=1.00kHz; 0B=1.25kHz; 0C=1.60kHz; 0D=2.00kHz; 0E=2.50kHz; 0F=3.15kHz; 10=4.00kHz | `fx2_2x2_chorus_xover_freq`:1336 | `fx2_2x2_chorus_xover_freq`:4116 | M-A |
| `60 00 05 46` | 11537 | FX2: / 2CE: | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx2_2x2_chorus_low_rate`:1337 | `fx2_2x2_chorus_low_rate`:4117 | M-A |
| `60 00 05 47` | 11553 | FX2: / 2CE: | 00..64 → 00..100 | `fx2_2x2_chorus_low_depth`:1338 | `fx2_2x2_chorus_low_depth`:4118 | M-A |
| `60 00 05 48` | 11556 | FX2: / 2CE: | 00..50 → 0.0..40.0 ms | `fx2_2x2_chorus_low_pre_delay`:1339 | `fx2_2x2_chorus_low_pre_delay`:4119 | M-A |
| `60 00 05 49` | 11559 | FX2: / 2CE: | 00..64 → 00..100 | `fx2_2x2_chorus_low_level`:1340 | `fx2_2x2_chorus_low_level`:4120 | M-A |
| `60 00 05 4A` | 11562 | FX2: / 2CE: | 00..64 → 00..100 | `fx2_2x2_chorus_high_rate`:1341 | `fx2_2x2_chorus_high_rate`:4121 | M-A |
| `60 00 05 4B` | 11565 | FX2: / 2CE: | 00..64 → 00..100 | `fx2_2x2_chorus_high_depth`:1342 | `fx2_2x2_chorus_high_depth`:4122 | M-A |
| `60 00 05 4C` | 11568 | FX2: / 2CE: | 00..50 → 0.0..40.0 ms | `fx2_2x2_chorus_high_pre_delay`:1343 | `fx2_2x2_chorus_high_pre_delay`:4123 | M-A |
| `60 00 05 4D` | 11571 | FX2: / 2CE: | 00..64 → 00..100 | `fx2_2x2_chorus_high_level`:1344 | `fx2_2x2_chorus_high_level`:4124 | M-A |
| `60 00 05 4E` | 11574 | FX2: / 2CE: | 00..64 → 00..100 | `fx2_2x2_chorus_direct_level`:1345 | `fx2_2x2_chorus_direct_level`:4125 | M-A |
| `60 00 05 4F` | 11577 | FX2: / SDD: / Type | 00=Mono; 01=Pan | `fx2_sub_delay_type`:1346 | `fx2_sub_delay_type`:4126 | M-A |
| `60 00 05 50` | 11581 | FX2: / SDD: / Delay Time | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,01)..(07,68) → 01..1000 ms; especiais: 07 69=sixteenth note, 07 6A=eighth note triplet, 07 6B=doted sixteenth note, 07 6C=eighth note, 07 6D=quarter note triplet, 07 6E=doted eighth note, 07 6F=quarter note | `fx2_sub_delay_time`[2B]:1347; `fx2_sub_delay_time_h`:1348 | `fx2_sub_delay_time_h`:4127 | M-A |
| `60 00 05 51` | 11614 | FX2: |  | `fx2_sub_delay_time_l`:1349 | `fx2_sub_delay_time_l`:4128 | M |
| `60 00 05 52` | 11615 | FX2: / SDD: / Feedback | 00..64 → 00..100 | `fx2_sub_delay_f_back`:1350 | `fx2_sub_delay_f_back`:4129 | M-A |
| `60 00 05 53` | 11618 | FX2: / SDD: / High Cut | 00=630Hz; 01=800Hz; 02=1.00K; 03=1.25K; 04=1.60K; 05=2.00K; 06=2.50K; 07=3.15K; 08=4.00K; 09=5.00K; 0A=6.30K; 0B=8.00K; 0C=10.0K; 0D=12.5k; 0E=FLAT | `fx2_sub_delay_high_cut`:1351 | `fx2_sub_delay_high_cut`:4130 | M-A |
| `60 00 05 54` | 11635 | FX2: / SDD: / Effect | 00..78 → 00..120 | `fx2_sub_delay_effect_level`:1352 | `fx2_sub_delay_effect_level`:4131 | M-A |
| `60 00 05 55` | 11638 | FX2: / SDD: / Direct Mix | 00..64 → 00..100 | `fx2_sub_delay_direct_mix`:1353 | `fx2_sub_delay_direct_mix`:4132 | M-A |
| `60 00 05 56` | 11641 | FX2: / SDD: / Tap Time | 00..64 → 00..100 % | `fx2_sub_delay_tap_time`:1354 | `fx2_sub_delay_tap_time`:4133 | M-A |
| `60 00 05 57`..`5F` | 11644–11652 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 05 60` | 11653 | Delay / DD: / On/Off | 00=Off; 01=On | `delay_on_off`:1355 | `delay_on_off`:4134 | M-A |
| `60 00 05 61` | 11657 | Delay / DD: / Type | 00=Standard; 01=Pan; 02=Reverse; 03=Analog; 04=Tape Echo; 05=Modulate; 06=Tera Echo | `delay_type`:1356 | `delay_type`:4135 | M-A |
| `60 00 05 62` | 11666 | Delay / DD: / Time | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,01)..(0F,50) → 01..2000 ms; especiais: 0F 51=sixteenth note, 0F 52=eighth note triplet, 0F 53=doted sixteenth note, 0F 54=eighth note, 0F 55=quarter note triplet, 0F 56=doted eighth note, 0F 57=quarter note, 0F 58=half note triplet, 0F 59=doted quarter note, 0F 5A=half note, 0F 5B=whole note triplet, 0F 5C=doted half note, 0F 5D=whole note | `delay_delay_time`[2B]:1357; `delay_delay_time_h`:1358 | `delay_delay_time_h`:4136 | M-A |
| `60 00 05 63` | 11729 | Delay |  | `delay_delay_time_l`:1359 | `delay_delay_time_l`:4137 | M |
| `60 00 05 64` | 11730 | Delay / DD: / Feedback | 00..64 → 00..100 | `delay_f_back`:1360 | `delay_f_back`:4138 | M-A |
| `60 00 05 65` | 11733 | Delay / DD: / High Cut | 00=630Hz; 01=800Hz; 02=1.00K; 03=1.25K; 04=1.60K; 05=2.00K; 06=2.50K; 07=3.15K; 08=4.00K; 09=5.00K; 0A=6.30K; 0B=8.00K; 0C=10.0K; 0D=12.5k; 0E=FLAT | `delay_high_cut`:1361 | `delay_high_cut`:4139 | M-A |
| `60 00 05 66` | 11750 | Delay / DD: / Effect | 00..78 → 00..120 | `delay_effect_level`:1362 | `delay_effect_level`:4140 | M-A |
| `60 00 05 67` | 11753 | Delay / DD: / Direct | 00..64 → 00..100 | `delay_direct_mix`:1363 | `delay_direct_mix`:4141 | M-A |
| `60 00 05 68` | 11756 | Delay / DD: / Tap Time | 00..64 → 00..100 % | `delay_tap_time`:1364 | `delay_tap_time`:4142 | M-A |
| `60 00 05 69` | 11759 | Delay | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,01)..(07,68) → 01..1000 ms; especiais: 07 68=1000 | (comentado) `delay_d1_time`[2B]:1365; `delay_d1_time_h`:1366 | `delay_d1_time_h`:4143 | M-A* |
| `60 00 05 6A` | 11786 | Delay |  | (comentado) `delay_d1_time_l`:1367 | `delay_d1_time_l`:4144 | M |
| `60 00 05 6B` | 11787 | Delay | 00..64 → 00..100 | (comentado) `delay_d1_f_back`:1368 | `delay_d1_f_back`:4145 | M-A* |
| `60 00 05 6C` | 11790 | Delay | 00=630Hz; 01=800Hz; 02=1.00K; 03=1.25K; 04=1.60K; 05=2.00K; 06=2.50K; 07=3.15K; 08=4.00K; 09=5.00K; 0A=6.30K; 0B=8.00K; 0C=10.0K; 0D=12.5k; 0E=FLAT | (comentado) `delay_d1_hi_cut`:1369 | `delay_d1_hi_cut`:4146 | M-A* |
| `60 00 05 6D` | 11807 | Delay | 00..78 → 00..120 | (comentado) `delay_d1_level`:1370 | `delay_d1_level`:4147 | M-A* |
| `60 00 05 6E` | 11810 | Delay | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,01)..(07,68) → 01..1000 ms; especiais: 07 68=1000 | (comentado) `delay_d2_time`[2B]:1371; `delay_d2_time_h`:1372 | `delay_d2_time_h`:4148 | M-A* |
| `60 00 05 6F` | 11837 | Delay |  | (comentado) `delay_d2_time_l`:1373 | `delay_d2_time_l`:4149 | M |
| `60 00 05 70` | 11838 | Delay | 00..64 → 00..100 | (comentado) `delay_d2_f_back`:1374 | `delay_d2_f_back`:4150 | M-A* |
| `60 00 05 71` | 11841 | Delay | 00=630Hz; 01=800Hz; 02=1.00K; 03=1.25K; 04=1.60K; 05=2.00K; 06=2.50K; 07=3.15K; 08=4.00K; 09=5.00K; 0A=6.30K; 0B=8.00K; 0C=10.0K; 0D=12.5k; 0E=FLAT | (comentado) `delay_d2_hi_cut`:1375 | `delay_d2_hi_cut`:4151 | M-A* |
| `60 00 05 72` | 11858 | Delay | 00..78 → 00..120 | (comentado) `delay_d2_level`:1376 | `delay_d2_level`:4152 | M-A* |
| `60 00 05 73` | 11861 | Delay / DD: Modulate / Rate | 00..64 → 00..100 | `delay_mod_rate`:1377 | `delay_mod_rate`:4153 | M-A |
| `60 00 05 74` | 11864 | Delay / DD: Modulate / Depth | 00..64 → 00..100 | `delay_mod_depth`:1378 | `delay_mod_depth`:4154 | M-A |
| `60 00 05 75`..`7F` | 11867–11877 | (sem definição) | — | — | — | NÃO ENCONTRADO |

#### Bloco `60 00 06 00`..`60 00 06 7F` — rótulo no midi.xml: "CE_RV_PDL" (linha 11880)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 06 00` | 11882 | Chorus | 00=Off; 01=On | `chorus_on_off`:1379 |  | M-A |
| `60 00 06 01` | 11886 | Chorus | 00=Mono; 01=Stereo1; 02=Stereo2 | `chorus_mode`:1380 |  | M-A |
| `60 00 06 02` | 11891 | Chorus | 00..64 → 00..100; 64=100 | `chorus_rate`:1381 |  | M-A |
| `60 00 06 03` | 11895 | Chorus | 00..64 → 00..100 | `chorus_depth`:1382 |  | M-A |
| `60 00 06 04` | 11898 | Chorus | 00..50 → 0.0..40.0 ms | `chorus_pre_delay`:1383 |  | M-A |
| `60 00 06 05` | 11901 | Chorus | 00=FLAT; 01=20.0Hz; 02=25.0Hz; 03=31.5Hz; 04=40.0Hz; 05=50.0Hz; 06=63.0Hz; 07=80.0Hz; 08=100Hz; 09=125Hz; 0A=160Hz; 0B=200Hz; 0C=250Hz; 0D=315Hz; 0E=400Hz; 0F=500Hz; 10=630Hz; 11=800Hz | `chorus_low_cut`:1384 |  | M-A |
| `60 00 06 06` | 11921 | Chorus | 00=630Hz; 01=800Hz; 02=1.00k; 03=1.25k; 04=1.60k; 05=2.00k; 06=2.50k; 07=3.15k; 08=4.00k; 09=5.00k; 0A=6.00k; 0B=8.00k; 0C=10.0k; 0D=12.5k; 0E=FLAT | `chorus_high_cut`:1385 |  | M-A |
| `60 00 06 07` | 11938 | Chorus | 00..64 → 00..100 | `chorus_effect_level`:1386 |  | M-A |
| `60 00 06 08` | 11941 | Chorus | 00..64 → 00..100 | `chorus_direct_level`:1387 |  | M-A |
| `60 00 06 09`..`0F` | 11944–11950 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 06 10` | 11951 | Reverb / REVERB: / On/Off | 00=Off; 01=On | `reverb_on_off`:1388 | `reverb_on_off`:4155 | M-A |
| `60 00 06 11` | 11955 | Reverb / REVERB: / Type | 00=Ambience; 01=Room; 02=Hall1; 03=Hall2; 04=Plate; 05=Spring; 06=Mod; 07=Delay | `reverb_type`:1389 | `reverb_type`:4156 | M-A |
| `60 00 06 12` | 11965 | Reverb / RV: / Reverb Time | 00..63 → 0.1..10.0 sec | `reverb_time`:1390 | `reverb_time`:4157 | M-A |
| `60 00 06 13` | 11968 | Reverb / RV: / Pre Delay | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(03,73) → 00..499 ms; especiais: 03 74=500 ms | `reverb_pre_delay`[2B]:1391; `reverb_pre_delay_h`:1392 | `reverb_pre_delay_h`:4158 | M-A |
| `60 00 06 14` | 11983 | Reverb |  | `reverb_pre_delay_l`:1393 | `reverb_pre_delay_l`:4159 | M |
| `60 00 06 15` | 11984 | Reverb / RV: / Low Cut | 00=FLAT; 01=20.0Hz; 02=25.0Hz; 03=31.5Hz; 04=40.0Hz; 05=50.0Hz; 06=63.0Hz; 07=80.0Hz; 08=100Hz; 09=125Hz; 0A=160Hz; 0B=200Hz; 0C=250Hz; 0D=315Hz; 0E=400Hz; 0F=500Hz; 10=630Hz; 11=800Hz | `reverb_low_cut`:1394 | `reverb_low_cut`:4160 | M-A |
| `60 00 06 16` | 12004 | Reverb / RV: / High Cut | 00=630Hz; 01=800Hz; 02=1.00k; 03=1.25k; 04=1.60k; 05=2.00k; 06=2.50k; 07=3.15k; 08=4.00k; 09=5.00k; 0A=6.00k; 0B=8.00k; 0C=10.0k; 0D=12.5k; 0E=FLAT | `reverb_high_cut`:1395 | `reverb_high_cut`:4161 | M-A |
| `60 00 06 17` | 12021 | Reverb / RV: / Density | 00..0A → 00..10 | `reverb_density`:1396 | `reverb_density`:4162 | M-A |
| `60 00 06 18` | 12024 | Reverb / RV: / Effect | 00..64 → 00..100 | `reverb_effect_level`:1397 | `reverb_effect_level`:4163 | M-A |
| `60 00 06 19` | 12027 | Reverb / RV: / Direct Mix | 00..64 → 00..100 | `reverb_direct_mix`:1398 | `reverb_direct_mix`:4164 | M-A |
| `60 00 06 1A` | 12030 | Reverb / RV: / Spring Sens | 00..64 → 00..100 | `reverb_spring_sens`:1399 | `reverb_spring_sens`:4165 | M-A |
| `60 00 06 1B`..`1F` | 12033–12037 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 06 20` | 12038 | Pedal FX / Pedal FX: / On/Off | 00=Off; 01=On | `pedal_fx_on_off`:1400 | `pedal_fx_on_off`:4166 | M-A |
| `60 00 06 21` | 12042 | Pedal FX |  |  |  | B |
| `60 00 06 22` | 12043 | Pedal FX / PB: / Pitch | 00..30 → -24..24 | `pedal_fx_pedal_bend_pitch`:1401 | `pedal_fx_pedal_bend_pitch`:4167 | M-A |
| `60 00 06 23` | 12046 | Pedal FX / PB: / Pedal Position | 00..64 → 00..100 | `pedal_fx_pedal_bend_position`:1402 | `pedal_fx_pedal_bend_position`:4168 | M-A |
| `60 00 06 24` | 12049 | Pedal FX / PB: / Effect | 00..64 → 00..100 | `pedal_fx_pedal_bend_effect_level`:1403 | `pedal_fx_pedal_bend_effect_level`:4169 | M-A |
| `60 00 06 25` | 12052 | Pedal FX | 00..64 → 00..100 | `pedal_fx_pedal_bend_direct_mix`:1404 | `pedal_fx_pedal_bend_direct_mix`:4170 | M-A |
| `60 00 06 26` | 12055 | Pedal FX / WAH: / Type | 00=CRY WAH; 01=VO WAH; 02=Fat WAH; 03=Light WAH; 04=7string WAH; 05=Reso WAH; 06=Pedal Bend | `pedal_fx_wah_type`:1405 | `pedal_fx_wah_type`:4171 | M-A |
| `60 00 06 27` | 12064 | Pedal FX / WAH: / Pedal Position | 00..64 → 00..100 | `pedal_fx_wah_position`:1406 | `pedal_fx_wah_position`:4172 | M-A |
| `60 00 06 28` | 12067 | Pedal FX / WAH: / Pedal Min | 00..64 → 00..100 | `pedal_fx_wah_pedal_min`:1407 | `pedal_fx_wah_pedal_min`:4173 | M-A |
| `60 00 06 29` | 12070 | Pedal FX / WAH: / Pedal Max | 00..64 → 00..100 | `pedal_fx_wah_pedal_max`:1408 | `pedal_fx_wah_pedal_max`:4174 | M-A |
| `60 00 06 2A` | 12073 | Pedal FX / WAH: / Effect | 00..64 → 00..100 | `pedal_fx_wah_effect_level`:1409 | `pedal_fx_wah_effect_level`:4175 | M-A |
| `60 00 06 2B` | 12076 | Pedal FX | 00..64 → 00..100 | `pedal_fx_wah_direct_mix`:1410 | `pedal_fx_wah_direct_mix`:4176 | M-A |
| `60 00 06 2C`..`2F` | 12079–12082 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 06 30` | 12083 | Pedal FX | 00=Slow 1; 01=Slow 2; 02=Normal; 03=Fast |  |  | M |
| `60 00 06 31` | 12089 | Pedal FX / FV: / Vol Min | 00..64 → 00..100 |  |  | M |
| `60 00 06 32` | 12092 | Pedal FX / FV: / Vol Max | 00..64 → 00..100 |  |  | M |
| `60 00 06 33` | 12095 | Pedal FX / FV: / Level | 00..64 → 00..100 | `foot_volume_level`:1414 | `foot_volume_level`:4180 | M-A |
| `60 00 06 34` | 12098 |  |  | `foot_volume_volume_min`:1412 | `foot_volume_volume_min`:4178 | M |
| `60 00 06 35` | 12099 |  |  | `foot_volume_volume_max`:1413 | `foot_volume_volume_max`:4179 | M |
| `60 00 06 36` | 12100 |  |  | `foot_volume_volume_curve`:1411 | `foot_volume_volume_curve`:4177 | M |
| `60 00 06 37`..`3F` | 12101–12109 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 06 40` | 12110 | Divider | 00=Single; 01=Dual | (comentado) `divider_mode`:1415 |  | M-A* |
| `60 00 06 41` | 12114 | Divider | 00=Channel A; 01=Channel B | (comentado) `divider_ch_select`:1416 |  | M-A* |
| `60 00 06 42` | 12118 | Divider | 00=Off; 01=Polar+; 02=Polar- | (comentado) `divider_ch_a_dynamic`:1417 |  | M-A* |
| `60 00 06 43` | 12123 | Divider | 00..64 → 00..100 | (comentado) `divider_ch_a_dynamic_sens`:1418 |  | M-A* |
| `60 00 06 44` | 12126 | Divider | 00=Off; 01=Low Pass; 02=High Pass | (comentado) `divider_ch_a_filter`:1419 |  | M-A* |
| `60 00 06 45` | 12131 | Divider | 00=100Hz; 01=125Hz; 02=160Hz; 03=200Hz; 04=250Hz; 05=315Hz; 06=400Hz; 07=500Hz; 08=630Hz; 09=800Hz; 0A=1.00K; 0B=1.25K; 0C=1.60K; 0D=2.00K; 0E=2.50k; 0F=3.15k; 10=4.00k | (comentado) `divider_ch_a_cutoff_freq`:1420 |  | M-A* |
| `60 00 06 46` | 12150 | Divider | 00=Off; 01=Polar+; 02=Polar- | (comentado) `divider_ch_b_dynamic`:1421 |  | M-A* |
| `60 00 06 47` | 12155 | Divider | 00..64 → 00..100 | (comentado) `divider_ch_b_dynamic_sens`:1422 |  | M-A* |
| `60 00 06 48` | 12158 | Divider | 00=Off; 01=Low Pass; 02=High Pass | (comentado) `divider_ch_b_filter`:1423 |  | M-A* |
| `60 00 06 49` | 12163 | Divider | 00=100Hz; 01=125Hz; 02=160Hz; 03=200Hz; 04=250Hz; 05=315Hz; 06=400Hz; 07=500Hz; 08=630Hz; 09=800Hz; 0A=1.00K; 0B=1.25K; 0C=1.60K; 0D=2.00K; 0E=2.50k; 0F=3.15k; 10=4.00k | (comentado) `divider_ch_b_cutoff_freq`:1424 |  | M-A* |
| `60 00 06 4A`..`4F` | 12182–12187 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 06 50` | 12188 | Mixer | 00=Stereo; 01=Pan L/R | (comentado) `mixer_mode`:1425 |  | M-A* |
| `60 00 06 51` | 12192 | Mixer | 00..31 → 100..2 L; 32=Centre; 33=2 R; 34=4 R; 35=6 R; 36=8 R; 37=10 R; 38=12 R; 39=14 R; 3A=16 R; 3B=18 R; 3C=20 R; 3D=22 R; 3E=24 R; 3F=26 R; 40=28 R; 41=30 R; 42=32 R; 43=34 R; 44=36 R; 45=38 R; 46=40 R; 47=42 R; 48=44 R; 49=46 R; 4A=48 R; 4B=50 R; 4C=52 R; 4D=54 R; 4E=56 R; 4F=58 R; 50=60 R; 51=62 R; 52=64 R; 53=66 R; 54=68 R; 55=70 R; 56=72 R; 57=74 R; 58=76 R; 59=78 R; 5A=80 R; 5B=82 R; 5C=84 R; 5D=86 R; 5E=88 R; 5F=90 R; 60=92 R; 61=94 R; 62=96 R; 63=98 R; 64=100 R | (comentado) `mixer_ch_a_b_balance`:1426 |  | M-A* |
| `60 00 06 52` | 12246 | Mixer | 00..64 → 00..100 | (comentado) `mixer_spread`:1427 |  | M-A* |
| `60 00 06 53`..`54` | 12249–12250 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 06 55` | 12251 | Send/Return / SR: / On/Off | 00=Off; 01=On | `send_return_on_off`:1428 | `send_return_on_off`:4181 | M-A |
| `60 00 06 56` | 12255 | Send/Return / SR: / Mode | 00=Normal; 01=Direct mix; 02=Branch Out | `send_return_mode`:1429 | `send_return_mode`:4182 | M-A |
| `60 00 06 57` | 12260 | Send/Return / SR: / Send | 00..64 → 00..200 % | `send_return_send_level`:1430 | `send_return_send_level`:4183 | M-A |
| `60 00 06 58` | 12263 | Send/Return / SR: / Return | 00..64 → 00..200 % | `send_return_return_level`:1431 | `send_return_return_level`:4184 | M-A |
| `60 00 06 59` | 12266 | Send/Return / SR: / Adjust | 00..64 → 00..100 | `send_return_adjust`:1432 | `send_return_adjust`:4185 | M-A |
| `60 00 06 5A`..`5F` | 12269–12274 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 06 60` | 12275 | Amp Control | 00=Open; 01=Close | `amp_control`:1433 |  | M-A |
| `60 00 06 61`..`62` | 12279–12280 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 06 63` | 12281 | Noise Suppressor 1 / NS: / On/Off | 00=Off; 01=On | `ns1_on_off`:1434 | `ns1_on_off`:4186 | M-A |
| `60 00 06 64` | 12285 | Noise Suppressor 1 / NS: / Threshold | 00=Off; 01..64 → 01..100 | `ns1_threshold`:1435 | `ns1_threshold`:4187 | M-A |
| `60 00 06 65` | 12289 | Noise Suppressor 1 / NS: / Release | 00..64 → 00..100 | `ns1_release`:1436 | `ns1_release`:4188 | M-A |
| `60 00 06 66` | 12292 | Noise Suppressor 1 / NS: / Detect | 00=Input; 01=NS Input; 02=FV output | `ns1_detect`:1437 | `ns1_detect`:4189 | M-A |
| `60 00 06 67` | 12297 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 06 68` | 12298 | Noise Suppressor 2 | 00=Off; 01=On | (comentado) `ns2_on_off`:1438 |  | M-A* |
| `60 00 06 69` | 12302 | Noise Suppressor 2 | 00..64 → 00..100 | (comentado) `ns2_threshold`:1439 |  | M-A* |
| `60 00 06 6A` | 12305 | Noise Suppressor 2 | 00..64 → 00..100 | (comentado) `ns2_release`:1440 |  | M-A* |
| `60 00 06 6B` | 12308 | Noise Suppressor 2 | 00=Input; 01=NS Input; 02=FV output | (comentado) `ns2_detect`:1441 |  | M-A* |
| `60 00 06 6C`..`6F` | 12313–12316 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 06 70` | 12317 | Accel Fx | 00=S-Bend; 01=Laser Beam; 02=Ring Mod; 03=Twist; 04=Warp; 05=FeedBacker | (comentado) `accel_fx_type`:1442 |  | M-A* |
| `60 00 06 71` | 12325 | Accel Fx | 00=-3 Octave; 01=-2 Octave; 02=-1 Octave; 03=+1 Octave; 04=+2 Octave; 05=+3 Octave; 06=+4 Octave | (comentado) `accel_fx_s_bend_pitch`:1443 |  | M-A* |
| `60 00 06 72` | 12334 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_s_bend_rise_time`:1444 |  | M-A* |
| `60 00 06 73` | 12337 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_s_bend_fall_time`:1445 |  | M-A* |
| `60 00 06 74` | 12340 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_laser_beam_rate`:1446 |  | M-A* |
| `60 00 06 75` | 12343 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_laser_beam_depth`:1447 |  | M-A* |
| `60 00 06 76` | 12346 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_laser_beam_rise_time`:1448 |  | M-A* |
| `60 00 06 77` | 12349 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_laser_beam_fall_time`:1449 |  | M-A* |
| `60 00 06 78` | 12352 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_ring_mod_freq`:1450 |  | M-A* |
| `60 00 06 79` | 12355 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_ring_mod_rise_time`:1451 |  | M-A* |
| `60 00 06 7A` | 12358 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_ring_mod_fall_time`:1452 |  | M-A* |
| `60 00 06 7B` | 12361 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_ring_mod_ring_level`:1453 |  | M-A* |
| `60 00 06 7C` | 12364 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_ring_mod_octave_level`:1454 |  | M-A* |
| `60 00 06 7D` | 12367 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_ring_mod_direct_mix`:1455 |  | M-A* |
| `60 00 06 7E` | 12370 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_twist_level`:1456 |  | M-A* |
| `60 00 06 7F` | 12373 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_twist_rise_time`:1457 |  | M-A* |

#### Bloco `60 00 07 00`..`60 00 07 7F` — rótulo no midi.xml: "07" (linha 12378)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 07 00` | 12380 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_twist_fall_time`:1458 |  | M-A* |
| `60 00 07 01` | 12383 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_warp_level`:1459 |  | M-A* |
| `60 00 07 02` | 12386 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_warp_rise_time`:1460 |  | M-A* |
| `60 00 07 03` | 12389 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_warp_fall_time`:1461 |  | M-A* |
| `60 00 07 04` | 12392 | Accel Fx | 00=Normal; 01=Osc | (comentado) `accel_fx_feedbacker_mode`:1462 |  | M-A* |
| `60 00 07 05` | 12396 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_feedbacker_depth`:1463 |  | M-A* |
| `60 00 07 06` | 12399 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_feedbacker_rise_time`:1464 |  | M-A* |
| `60 00 07 07` | 12402 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_feedbacker_octave_rise_time`:1465 |  | M-A* |
| `60 00 07 08` | 12405 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_feedbacker_f_back_level`:1466 |  | M-A* |
| `60 00 07 09` | 12408 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_feedbacker_octave_f_back_level`:1467 |  | M-A* |
| `60 00 07 0A` | 12411 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_feedbacker_vib_rate`:1468 |  | M-A* |
| `60 00 07 0B` | 12414 | Accel Fx | 00..64 → 00..100 | (comentado) `accel_fx_feedbacker_vib_depth`:1469 |  | M-A* |
| `60 00 07 0C`..`0E` | 12417–12419 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 07 0F` | 12420 | Master / Master: / Catagory 1 | 00=[Category 1] Jazz; 01=[Category 1] Blues; 02=[Category 1] Country; 03=[Category 1] Surf Rock; 04=[Category 1] Soul/Funk; 05=[Category 1] West Coast; 06=[Category 1] Rock; 07=[Category 1] Punk Rock; 08=[Category 1] Hard Rock; 09=[Category 1] Studio; 0A=[Category 1] Metal; 0B=[Category 1] Acoustic; 0C=[Category 1] Vocal; 0D=[Category 1] User 1; 0E=[Category 1] User 2; 0F=[Category 1] User 3 | `patch_category`:1470 | `patch_category`:4190 | M-A |
| `60 00 07 10` | 12438 | Master / Master: / Patch Level | 00..64 → 00..200 % | `patch_level`:1471 | `patch_level`:4191 | M-A |
| `60 00 07 11` | 12441 | Master / Master: / Low | 00..28 → -20..+20 dB | `master_eq_low_gain`:1472 | `master_eq_low_gain`:4192 | M-A |
| `60 00 07 12` | 12444 | Master / Master: / Mid Freq | 00=20.0Hz; 01=25.0Hz; 02=31.5Hz; 03=40.0Hz; 04=50.0Hz; 05=63.0Hz; 06=80.0Hz; 07=100Hz; 08=125Hz; 09=160Hz; 0A=200Hz; 0B=250Hz; 0C=315Hz; 0D=400Hz; 0E=500Hz; 0F=630Hz; 10=800Hz; 11=1.00k; 12=1.25k; 13=1.60k; 14=2.00k; 15=2.50k; 16=3.15k; 17=4.00k; 18=5.00k; 19=6.30k; 1A=8.00k; 1B=10.0k | `master_eq_mid_freq`:1473 | `master_eq_mid_freq`:4193 | M-A |
| `60 00 07 13` | 12474 | Master / Master: / Mid Q | 00=0.5; 01=1; 02=2; 03=4; 04=8; 05=16 | `master_eq_mid_q`:1474 | `master_eq_mid_q`:4194 | M-A |
| `60 00 07 14` | 12482 | Master / Master: / Mid Gain | 00..28 → -20..+20 dB | `master_eq_mid_gain`:1475 | `master_eq_mid_gain`:4195 | M-A |
| `60 00 07 15` | 12485 | Master / Master: / High | 00..28 → -20..+20 dB | `master_eq_high_gain`:1476 | `master_eq_high_gain`:4196 | M-A |
| `60 00 07 16` | 12488 | Master / Master: / BPM/Tempo | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,28)..(01,79) → 40..249; especiais: 01 7A=250 | `master_bpm`[2B]:1477; `master_bpm_h`:1478 | `master_bpm_h`:4197 | M-A |
| `60 00 07 17` | 12497 | Master |  | `master_bpm_l`:1479 | `master_bpm_l`:4198 | M |
| `60 00 07 18` | 12498 | Master / Master: / Master Key | 00=C (Am); 01=Db (Bbm); 02=D (Bm); 03=Eb (Cm); 04=E (C#m); 05=F (Dm); 06=F# (D#m); 07=G (Em); 08=Ab (Fm); 09=A (F#m); 0A=Bb (Gm); 0B=B (G#m) | `master_key`:1480 | `master_key`:4199 | M-A |
| `60 00 07 19` | 12512 | Master / Master: / Master Beat | 00=1/1; 01=2/1; 02=3/1; 03=4/1; 04=5/1; 05=6/1; 06=7/1; 07=8/1; 08=1/2; 09=2/2; 0A=3/2; 0B=4/2; 0C=5/2; 0D=6/2; 0E=7/2; 0F=8/2; 10=1/4; 11=2/4; 12=3/4; 13=4/4; 14=5/4; 15=6/4; 16=7/4; 17=8/4; 18=1/8; 19=2/8; 1A=3/8; 1B=4/8; 1C=5/8; 1D=6/8; 1E=7/8; 1F=8/8 | `master_beat`:1481 | `master_beat`:4200 | M-A |
| `60 00 07 1A` | 12546 | Master / Master: / Pitch Detect | 00=Off; 01=On | `pitch_detection`:1482 | `pitch_detection`:4201 | M-A |
| `60 00 07 1B`..`1F` | 12550–12554 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 07 20` | 12555 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position1`:1483; `position1`:1769; `fx_chain_position1`:1790 | `fx_chain_position1`:4202 | M-A |
| `60 00 07 21` | 12577 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position2`:1484; `position2`:1770; `fx_chain_position2`:1791 | `fx_chain_position2`:4203 | M-A |
| `60 00 07 22` | 12599 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position3`:1485; `position3`:1771; `fx_chain_position3`:1792 | `fx_chain_position3`:4204 | M-A |
| `60 00 07 23` | 12621 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position4`:1486; `position4`:1772; `fx_chain_position4`:1793 | `fx_chain_position4`:4205 | M-A |
| `60 00 07 24` | 12643 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position5`:1487; `position5`:1773; `fx_chain_position5`:1794 | `fx_chain_position5`:4206 | M-A |
| `60 00 07 25` | 12665 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position6`:1488; `position6`:1774; `fx_chain_position6`:1795 | `fx_chain_position6`:4207 | M-A |
| `60 00 07 26` | 12687 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position7`:1489; `position7`:1775; `fx_chain_position7`:1796 | `fx_chain_position7`:4208 | M-A |
| `60 00 07 27` | 12709 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position8`:1490; `position8`:1776; `fx_chain_position8`:1797 | `fx_chain_position8`:4209 | M-A |
| `60 00 07 28` | 12731 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position9`:1491; `position9`:1777; `fx_chain_position9`:1798 | `fx_chain_position9`:4210 | M-A |
| `60 00 07 29` | 12753 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position10`:1492; `position10`:1778; `fx_chain_position10`:1799 | `fx_chain_position10`:4211 | M-A |
| `60 00 07 2A` | 12775 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position11`:1493; `position11`:1779; `fx_chain_position11`:1800 | `fx_chain_position11`:4212 | M-A |
| `60 00 07 2B` | 12797 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position12`:1494; `position12`:1780; `fx_chain_position12`:1801 | `fx_chain_position12`:4213 | M-A |
| `60 00 07 2C` | 12819 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position13`:1495; `position13`:1781; `fx_chain_position13`:1802 | `fx_chain_position13`:4214 | M-A |
| `60 00 07 2D` | 12841 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position14`:1496; `position14`:1782; `fx_chain_position14`:1803 | `fx_chain_position14`:4215 | M-A |
| `60 00 07 2E` | 12863 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position15`:1497; `position15`:1783; `fx_chain_position15`:1804 | `fx_chain_position15`:4216 | M-A |
| `60 00 07 2F` | 12885 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position16`:1498; `position16`:1784; `fx_chain_position16`:1805 | `fx_chain_position16`:4217 | M-A |
| `60 00 07 30` | 12907 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position17`:1499; `position17`:1785; `fx_chain_position17`:1806 | `fx_chain_position17`:4218 | M-A |
| `60 00 07 31` | 12929 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position18`:1500; `position18`:1786; `fx_chain_position18`:1807 | `fx_chain_position18`:4219 | M-A |
| `60 00 07 32` | 12951 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position19`:1501; `position19`:1787; `fx_chain_position19`:1808 | `fx_chain_position19`:4220 | M-A |
| `60 00 07 33` | 12973 | Chain | 00=CS; 01=FV; 02=OD; 03=CH_B; 04=EQ; 05=PDL; 06=DD; 07=FX2; 08=CE; 09=RV; 0A=FX3; 0B=LP; 0C=NS_1; 0D=CH_A; 0E=NS_2; 0F=FX1; 10=USB; 11=CN_S; 12=CN_M1_S2; 13=CN_M | `fx_chain_position20`:1502; `position20`:1788; `fx_chain_position20`:1809 | `fx_chain_position20`:4221 | M-A |
| `60 00 07 34`..`3F` | 12995–13006 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 07 40` | 13007 | Manual Mode | 00=Off; 01=Accel; 02=Phrase Loop; 03=P.Loop Rec/Play; 04=P.Loop Stop/Play; 05=P.Loop Clear; 06=Channel A/B; 07=OD Solo; 08=CH A/B Solo; 09=CH A+B Solo; 0A=Compressor; 0B=Distortion; 0C=Preamp; 0D=EQ; 0E=FX1; 0F=FX2; 10=Delay; 11=Chorus; 12=Reverb; 13=Pedal FX; 14=Send/Return; 15=Amp Control; 16=Tuner; 17=Manual Mode; 18=BPM Tap; 19=Delay Tap; 1A=Midi Start; 1B=MMC play; 1C=Level +10; 1D=Level +20; 1E=Level -10; 1F=Level -20; 20=Number Inc; 21=Number Dec; 22=Bank Inc; 23=Bank Dec | `manual_mode_bank_down`:1503 |  | M-A |
| `60 00 07 41` | 13045 | Manual Mode | 00=Off; 01=Accel; 02=Phrase Loop; 03=P.Loop Rec/Play; 04=P.Loop Stop/Play; 05=P.Loop Clear; 06=Channel A/B; 07=OD Solo; 08=CH A/B Solo; 09=CH A+B Solo; 0A=Compressor; 0B=Distortion; 0C=Preamp; 0D=EQ; 0E=FX1; 0F=FX2; 10=Delay; 11=Chorus; 12=Reverb; 13=Pedal FX; 14=Send/Return; 15=Amp Control; 16=Tuner; 17=Manual Mode; 18=BPM Tap; 19=Delay Tap; 1A=Midi Start; 1B=MMC play; 1C=Level +10; 1D=Level +20; 1E=Level -10; 1F=Level -20; 20=Number Inc; 21=Number Dec; 22=Bank Inc; 23=Bank Dec | `manual_mode_bank_up`:1504 |  | M-A |
| `60 00 07 42` | 13083 | Manual Mode | 00=Off; 01=Accel; 02=Phrase Loop; 03=P.Loop Rec/Play; 04=P.Loop Stop/Play; 05=P.Loop Clear; 06=Channel A/B; 07=OD Solo; 08=CH A/B Solo; 09=CH A+B Solo; 0A=Compressor; 0B=Distortion; 0C=Preamp; 0D=EQ; 0E=FX1; 0F=FX2; 10=Delay; 11=Chorus; 12=Reverb; 13=Pedal FX; 14=Send/Return; 15=Amp Control; 16=Tuner; 17=Manual Mode; 18=BPM Tap; 19=Delay Tap; 1A=Midi Start; 1B=MMC play; 1C=Level +10; 1D=Level +20; 1E=Level -10; 1F=Level -20; 20=Number Inc; 21=Number Dec; 22=Bank Inc; 23=Bank Dec | `manual_mode_number_pedal1`:1505 |  | M-A |
| `60 00 07 43` | 13121 | Manual Mode | 00=Off; 01=Accel; 02=Phrase Loop; 03=P.Loop Rec/Play; 04=P.Loop Stop/Play; 05=P.Loop Clear; 06=Channel A/B; 07=OD Solo; 08=CH A/B Solo; 09=CH A+B Solo; 0A=Compressor; 0B=Distortion; 0C=Preamp; 0D=EQ; 0E=FX1; 0F=FX2; 10=Delay; 11=Chorus; 12=Reverb; 13=Pedal FX; 14=Send/Return; 15=Amp Control; 16=Tuner; 17=Manual Mode; 18=BPM Tap; 19=Delay Tap; 1A=Midi Start; 1B=MMC play; 1C=Level +10; 1D=Level +20; 1E=Level -10; 1F=Level -20; 20=Number Inc; 21=Number Dec; 22=Bank Inc; 23=Bank Dec | `manual_mode_number_pedal2`:1506 |  | M-A |
| `60 00 07 44` | 13159 | Manual Mode | 00=Off; 01=Accel; 02=Phrase Loop; 03=P.Loop Rec/Play; 04=P.Loop Stop/Play; 05=P.Loop Clear; 06=Channel A/B; 07=OD Solo; 08=CH A/B Solo; 09=CH A+B Solo; 0A=Compressor; 0B=Distortion; 0C=Preamp; 0D=EQ; 0E=FX1; 0F=FX2; 10=Delay; 11=Chorus; 12=Reverb; 13=Pedal FX; 14=Send/Return; 15=Amp Control; 16=Tuner; 17=Manual Mode; 18=BPM Tap; 19=Delay Tap; 1A=Midi Start; 1B=MMC play; 1C=Level +10; 1D=Level +20; 1E=Level -10; 1F=Level -20; 20=Number Inc; 21=Number Dec; 22=Bank Inc; 23=Bank Dec | `manual_mode_number_pedal3`:1507 |  | M-A |
| `60 00 07 45` | 13197 | Manual Mode | 00=Off; 01=Accel; 02=Phrase Loop; 03=P.Loop Rec/Play; 04=P.Loop Stop/Play; 05=P.Loop Clear; 06=Channel A/B; 07=OD Solo; 08=CH A/B Solo; 09=CH A+B Solo; 0A=Compressor; 0B=Distortion; 0C=Preamp; 0D=EQ; 0E=FX1; 0F=FX2; 10=Delay; 11=Chorus; 12=Reverb; 13=Pedal FX; 14=Send/Return; 15=Amp Control; 16=Tuner; 17=Manual Mode; 18=BPM Tap; 19=Delay Tap; 1A=Midi Start; 1B=MMC play; 1C=Level +10; 1D=Level +20; 1E=Level -10; 1F=Level -20; 20=Number Inc; 21=Number Dec; 22=Bank Inc; 23=Bank Dec | `manual_mode_number_pedal4`:1508 |  | M-A |
| `60 00 07 46` | 13235 | Manual Mode | 00=Off; 01=Accel; 02=Phrase Loop; 03=P.Loop Rec/Play; 04=P.Loop Stop/Play; 05=P.Loop Clear; 06=Channel A/B; 07=OD Solo; 08=CH A/B Solo; 09=CH A+B Solo; 0A=Compressor; 0B=Distortion; 0C=Preamp; 0D=EQ; 0E=FX1; 0F=FX2; 10=Delay; 11=Chorus; 12=Reverb; 13=Pedal FX; 14=Send/Return; 15=Amp Control; 16=Tuner; 17=Manual Mode; 18=BPM Tap; 19=Delay Tap; 1A=Midi Start; 1B=MMC play; 1C=Level +10; 1D=Level +20; 1E=Level -10; 1F=Level -20; 20=Number Inc; 21=Number Dec; 22=Bank Inc; 23=Bank Dec | `manual_mode_phrase_loop`:1509 |  | M-A |
| `60 00 07 47` | 13273 | Manual Mode | 00=Off; 01=Accel; 02=Phrase Loop; 03=P.Loop Rec/Play; 04=P.Loop Stop/Play; 05=P.Loop Clear; 06=Channel A/B; 07=OD Solo; 08=CH A/B Solo; 09=CH A+B Solo; 0A=Compressor; 0B=Distortion; 0C=Preamp; 0D=EQ; 0E=FX1; 0F=FX2; 10=Delay; 11=Chorus; 12=Reverb; 13=Pedal FX; 14=Send/Return; 15=Amp Control; 16=Tuner; 17=Manual Mode; 18=BPM Tap; 19=Delay Tap; 1A=Midi Start; 1B=MMC play; 1C=Level +10; 1D=Level +20; 1E=Level -10; 1F=Level -20; 20=Number Inc; 21=Number Dec; 22=Bank Inc; 23=Bank Dec | `manual_mode_accel_ctrl`:1510 |  | M-A |
| `60 00 07 48`..`4F` | 13311–13318 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 07 50` | 13319 | Ctrl/Pedal / CTL 1: / Function | 00=Off; 01=OD Solo; 02=PreAmp Solo; 03=FX1 sw; 04=OD/DS sw; 05=PreAmp sw; 06=FX2 sw; 07=Delay sw; 08=Reverb sw; 09=Pedal FX sw; 0A=Tuner; 0B=BPM Tap; 0C=Delay Tap; 0D=Level +10; 0E=Level +20; 0F=Level -10; 10=Level -20; 11=Number Inc; 12=Number Dec; 13=LED On/Off | `ctl_exp_accel_ctl_func`:1511 | `ctl_exp_accel_ctl_func`:4222 | M-A |
| `60 00 07 51` | 13341 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_accel_ctl_min`:1512 | `ctl_exp_accel_ctl_min`:4223 | M-A |
| `60 00 07 52` | 13345 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_accel_ctl_max`:1513 | `ctl_exp_accel_ctl_max`:4224 | M-A |
| `60 00 07 53` | 13349 | Ctrl/Pedal / CTL 1: / Source Mode | 00=Moment; 01=Toggle | `ctl_exp_accel_ctl_src_mode`:1514 | `ctl_exp_accel_ctl_src_mode`:4225 | M-A |
| `60 00 07 54`..`5F` | 13353–13364 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 07 60` | 13365 | Ctrl/Pedal / EXP 1 SW: / Function | 00=Off; 01=OD Solo; 02=PreAmp Solo; 03=FX1 sw; 04=OD/DS sw; 05=PreAmp sw; 06=FX2 sw; 07=Delay sw; 08=Reverb sw; 09=Pedal FX sw; 0A=Tuner; 0B=Level +10; 0C=Level +20; 0D=Level -10; 0E=Level -20 | `ctl_exp_exp_sw_func`:1515 | `ctl_exp_exp_sw_func`:4226 | M-A |
| `60 00 07 61` | 13382 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_exp_sw_min`:1516 | `ctl_exp_exp_sw_min`:4227 | M-A |
| `60 00 07 62` | 13386 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_exp_sw_max`:1517 | `ctl_exp_exp_sw_max`:4228 | M-A |
| `60 00 07 63` | 13390 | Ctrl/Pedal / EXP 1 SW: / Source Mode | 00=Moment; 01=Toggle | `ctl_exp_exp_sw_src_mode`:1518 | `ctl_exp_exp_sw_src_mode`:4229 | M-A |
| `60 00 07 64`..`6F` | 13394–13405 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 07 70` | 13406 | Ctrl/Pedal / CTL 2: / Function | 00=Off; 01=OD Solo; 02=PreAmp Solo; 03=FX1 sw; 04=OD/DS sw; 05=PreAmp sw; 06=FX2 sw; 07=Delay sw; 08=Reverb sw; 09=Pedal FX sw; 0A=Tuner; 0B=BPM Tap; 0C=Delay Tap; 0D=Level +10; 0E=Level +20; 0F=Level -10; 10=Level -20; 11=Number Inc; 12=Number Dec | `ctl_exp_sub_ctl1_func`:1519 | `ctl_exp_sub_ctl1_func`:4230 | M-A |
| `60 00 07 71` | 13427 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_sub_ctl1_min`:1520 | `ctl_exp_sub_ctl1_min`:4231 | M-A |
| `60 00 07 72` | 13431 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_sub_ctl1_max`:1521 | `ctl_exp_sub_ctl1_max`:4232 | M-A |
| `60 00 07 73` | 13435 | Ctrl/Pedal / CTL 2: / Source Mode | 00=Moment; 01=Toggle | `ctl_exp_sub_ctl1_src_mode`:1522 | `ctl_exp_sub_ctl1_src_mode`:4233 | M-A |
| `60 00 07 74`..`7F` | 13439–13450 | (sem definição) | — | — | — | NÃO ENCONTRADO |

#### Bloco `60 00 08 00`..`60 00 08 7F` — rótulo no midi.xml: "08" (linha 13453)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 08 00` | 13455 | Ctrl/Pedal / CTL 3: / Function | 00=Off; 01=OD Solo; 02=PreAmp Solo; 03=FX1 sw; 04=OD/DS sw; 05=PreAmp sw; 06=FX2 sw; 07=Delay sw; 08=Reverb sw; 09=Pedal FX sw; 0A=Tuner; 0B=BPM Tap; 0C=Delay Tap; 0D=Level +10; 0E=Level +20; 0F=Level -10; 10=Level -20; 11=Number Inc; 12=Number Dec | `ctl_exp_sub_ctl2_func`:1523 | `ctl_exp_sub_ctl2_func`:4234 | M-A |
| `60 00 08 01` | 13476 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_sub_ctl2_min`:1524 | `ctl_exp_sub_ctl2_min`:4235 | M-A |
| `60 00 08 02` | 13480 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_sub_ctl2_max`:1525 | `ctl_exp_sub_ctl2_max`:4236 | M-A |
| `60 00 08 03` | 13484 | Ctrl/Pedal / CTL 3: / Source Mode | 00=Moment; 01=Toggle | `ctl_exp_sub_ctl2_src_mode`:1526 | `ctl_exp_sub_ctl2_src_mode`:4237 | M-A |
| `60 00 08 04`..`0F` | 13488–13499 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 08 10` | 13500 | Ctrl/Pedal / EXP 1: / Mode | 00=OFF; 01=Foot Volume; 02=Pedal FX; 03=Pedal FX/FV | `ctl_exp_exp_func`:1527 | `ctl_exp_exp_func`:4238 | M-A |
| `60 00 08 11` | 13506 | Ctrl/Pedal / EXP 1: / Patch Level Min | 00..64 → 00..200 % | `ctl_exp_sub_exp_patch_level_min`:1528 | `ctl_exp_sub_exp_patch_level_min`:4239 | M-A |
| `60 00 08 12` | 13509 | Ctrl/Pedal / EXP 1: / Patch Level Max | 00..64 → 00..200 % | `ctl_exp_sub_exp_patch_level_max`:1529 | `ctl_exp_sub_exp_patch_level_max`:4240 | M-A |
| `60 00 08 13`..`1F` | 13512–13524 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 08 20` | 13525 | Ctrl/Pedal / EXP 2: / Function | 00=Off; 01=Foot Volume | `ctl_exp_sub_exp_func`:1530 | `ctl_exp_sub_exp_func`:4241 | M-A |
| `60 00 08 21` | 13529 | Ctrl/Pedal | 00..64 → 00..200 % | `ctl_exp_exp_patch_level_min`:1531 | `ctl_exp_exp_patch_level_min`:4242 | M-A |
| `60 00 08 22` | 13532 | Ctrl/Pedal | 00..64 → 00..200 % | `ctl_exp_exp_patch_level_max`:1532 | `ctl_exp_exp_patch_level_max`:4243 | M-A |
| `60 00 08 23`..`2F` | 13535–13547 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 08 30` | 13548 | Assign-1 / Assign-1: / On/Off | 00=Off; 01=On | `assign1_on_off`:1533 | `assign1_on_off`:4246 | M-A |
| `60 00 08 31` | 13552 | Assign-1 / Assign-1: / Target | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 13552) | `assign1_target`[2B]:1534; `assign1_target_h`:1535 | `assign1_target_h`:4248 | M-A |
| `60 00 08 32` | 13877 | Assign-1 |  | `assign1_target_l`:1536 | `assign1_target_l`:4249 | M |
| `60 00 08 33` | 13878 | Assign-1 / Assign-1: / Min | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign1_target_min`[2B]:1537; `assign1_target_min_h`:1538 | `assign1_target_min_h`:4251 | M-A |
| `60 00 08 34` | 13974 | Assign-1 |  | `assign1_target_min_l`:1539 | `assign1_target_min_l`:4252 | M |
| `60 00 08 35` | 13975 | Assign-1 / Assign-1: / Max | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign1_target_max`[2B]:1540; `assign1_target_max_h`:1541 | `assign1_target_max_h`:4254 | M-A |
| `60 00 08 36` | 14071 | Assign-1 |  | `assign1_target_max_l`:1542 | `assign1_target_max_l`:4255 | M |
| `60 00 08 37` | 14072 | Assign-1 / Assign-1: / Source | 00=EXP PDL 1; 01=CTL 1; 02=EXP PDL 2; 03=CTL 2; 04=CTL 3; 05=INT PEDAL; 06=Wave PEDAL | `assign1_source`:1543 | `assign1_source`:4256 | M-A |
| `60 00 08 38` | 14081 | Assign-1 / Assign-1: / Source Mode | 00=Moment; 01=Toggle | `assign1_source_mode`:1544 | `assign1_source_mode`:4257 | M-A |
| `60 00 08 39` | 14085 | Assign-1 / Assign-1: | 00..7E → 00..126 | `assign1_act_range_lo`:1545 | `assign1_act_range_lo`:4258 | M-A |
| `60 00 08 3A` | 14088 | Assign-1 / Assign-1: | 01..7F → 01..127 | `assign1_act_range_hi`:1546 | `assign1_act_range_hi`:4259 | M-A |
| `60 00 08 3B` | 14091 | Assign-1 / Assign-1: / Internal Pedal Trigger | 00=Patch Change; 01=EXP 1 Pedal Low; 02=EXP 1 Pedal Mid; 03=EXP 1 Pedal High; 04=EXP 1 Pedal Switch; 05=CTL 1 Pedal; 06=EXP 2 Pedal; 07=CTL 2 Pedal; 08=CTL 3 Pedal | `assign1_int_pdl_trigger`:1547 | `assign1_int_pdl_trigger`:4260 | M-A |
| `60 00 08 3C` | 14102 | Assign-1 / Assign-1: / Int Pdl Time | 00..64 → 00..100 | `assign1_int_pdl_time`:1548 | `assign1_int_pdl_time`:4261 | M-A |
| `60 00 08 3D` | 14105 | Assign-1 / Assign-1: / Int Pdl Curve | 00=Linear; 01=Slow Rise; 02=Fast  Rise | `assign1_int_pdl_curve`:1549 | `assign1_int_pdl_curve`:4262 | M-A |
| `60 00 08 3E` | 14110 | Assign-1 / Assign-1: / Wave Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `assign1_wave_rate`:1550 | `assign1_wave_rate`:4263 | M-A |
| `60 00 08 3F` | 14126 | Assign-1 / Assign-1: / Wave Form | 00=Saw; 01=Triangle; 02=Sine | `assign1_waveform`:1551 | `assign1_waveform`:4264 | M-A |
| `60 00 08 40`..`4F` | 14131–14146 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 08 50` | 14147 | Assign-2 / Assign-2: / On/Off | 00=Off; 01=On | `assign2_on_off`:1552 | `assign2_on_off`:4265 | M-A |
| `60 00 08 51` | 14151 | Assign-2 / Assign-2: / Target | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 14151) | `assign2_target`[2B]:1553; `assign2_target_h`:1554 | `assign2_target_h`:4267 | M-A |
| `60 00 08 52` | 14476 | Assign-2 |  | `assign2_target_l`:1555 | `assign2_target_l`:4268 | M |
| `60 00 08 53` | 14477 | Assign-2 / Assign-2: / Min | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign2_target_min`[2B]:1556; `assign2_target_min_h`:1557 | `assign2_target_min_h`:4270 | M-A |
| `60 00 08 54` | 14573 | Assign-2 |  | `assign2_target_min_l`:1558 | `assign2_target_min_l`:4271 | M |
| `60 00 08 55` | 14574 | Assign-2 / Assign-2: / Max | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign2_target_max`[2B]:1559; `assign2_target_max_h`:1560 | `assign2_target_max_h`:4273 | M-A |
| `60 00 08 56` | 14670 | Assign-2 |  | `assign2_target_max_l`:1561 | `assign2_target_max_l`:4274 | M |
| `60 00 08 57` | 14671 | Assign-2 / Assign-2: / Source | 00=EXP PDL 1; 01=CTL 1; 02=EXP PDL 2; 03=CTL 2; 04=CTL 3; 05=INT PEDAL; 06=Wave PEDAL | `assign2_source`:1562 | `assign2_source`:4275 | M-A |
| `60 00 08 58` | 14680 | Assign-2 / Assign-2: / Source Mode | 00=Moment; 01=Toggle | `assign2_source_mode`:1563 | `assign2_source_mode`:4276 | M-A |
| `60 00 08 59` | 14684 | Assign-2 / Assign-2: | 00..7E → 00..126 | `assign2_act_range_lo`:1564 | `assign2_act_range_lo`:4277 | M-A |
| `60 00 08 5A` | 14687 | Assign-2 / Assign-2: | 01..7F → 01..127 | `assign2_act_range_hi`:1565 | `assign2_act_range_hi`:4278 | M-A |
| `60 00 08 5B` | 14690 | Assign-2 / Assign-2: / Internal Pedal Trigger | 00=Patch Change; 01=EXP 1 Pedal Low; 02=EXP 1 Pedal Mid; 03=EXP 1 Pedal High; 04=EXP 1 Pedal Switch; 05=CTL 1 Pedal; 06=EXP 2 Pedal; 07=CTL 2 Pedal; 08=CTL 3 Pedal | `assign2_int_pdl_trigger`:1566 | `assign2_int_pdl_trigger`:4279 | M-A |
| `60 00 08 5C` | 14701 | Assign-2 / Assign-2: / Int Pdl Time | 00..64 → 00..100 | `assign2_int_pdl_time`:1567 | `assign2_int_pdl_time`:4280 | M-A |
| `60 00 08 5D` | 14704 | Assign-2 / Assign-2: / Int Pdl Curve | 00=Linear; 01=Slow Rise; 02=Fast  Rise | `assign2_int_pdl_curve`:1568 | `assign2_int_pdl_curve`:4281 | M-A |
| `60 00 08 5E` | 14709 | Assign-2 / Assign-2: / Wave Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `assign2_wave_rate`:1569 | `assign2_wave_rate`:4282 | M-A |
| `60 00 08 5F` | 14725 | Assign-2 / Assign-2: / Wave Form | 00=Saw; 01=Triangle; 02=Sine | `assign2_waveform`:1570 | `assign2_waveform`:4283 | M-A |
| `60 00 08 60`..`6F` | 14730–14745 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 08 70` | 14746 | Assign-3 / Assign-3: / On/Off | 00=Off; 01=On | `assign3_on_off`:1571 | `assign3_on_off`:4284 | M-A |
| `60 00 08 71` | 14750 | Assign-3 / Assign-3: / Target | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 14750) | `assign3_target`[2B]:1572; `assign3_target_h`:1573 | `assign3_target_h`:4286 | M-A |
| `60 00 08 72` | 15075 | Assign-3 |  | `assign3_target_l`:1574 | `assign3_target_l`:4287 | M |
| `60 00 08 73` | 15076 | Assign-3 / Assign-3: / Min | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign3_target_min`[2B]:1575; `assign3_target_min_h`:1576 | `assign3_target_min_h`:4289 | M-A |
| `60 00 08 74` | 15172 | Assign-3 |  | `assign3_target_min_l`:1577 | `assign3_target_min_l`:4290 | M |
| `60 00 08 75` | 15173 | Assign-3 / Assign-3: / Max | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign3_target_max`[2B]:1578; `assign3_target_max_h`:1579 | `assign3_target_max_h`:4292 | M-A |
| `60 00 08 76` | 15269 | Assign-3 |  | `assign3_target_max_l`:1580 | `assign3_target_max_l`:4293 | M |
| `60 00 08 77` | 15270 | Assign-3 / Assign-3: / Source | 00=EXP PDL 1; 01=CTL 1; 02=EXP PDL 2; 03=CTL 2; 04=CTL 3; 05=INT PEDAL; 06=Wave PEDAL | `assign3_source`:1581 | `assign3_source`:4294 | M-A |
| `60 00 08 78` | 15279 | Assign-3 / Assign-3: / Source Mode | 00=Moment; 01=Toggle | `assign3_source_mode`:1582 | `assign3_source_mode`:4295 | M-A |
| `60 00 08 79` | 15283 | Assign-3 / Assign-3: | 00..7E → 00..126 | `assign3_act_range_lo`:1583 | `assign3_act_range_lo`:4296 | M-A |
| `60 00 08 7A` | 15286 | Assign-3 / Assign-3: | 01..7F → 01..127 | `assign3_act_range_hi`:1584 | `assign3_act_range_hi`:4297 | M-A |
| `60 00 08 7B` | 15289 | Assign-3 / Assign-3: / Internal Pedal Trigger | 00=Patch Change; 01=EXP 1 Pedal Low; 02=EXP 1 Pedal Mid; 03=EXP 1 Pedal High; 04=EXP 1 Pedal Switch; 05=CTL 1 Pedal; 06=EXP 2 Pedal; 07=CTL 2 Pedal; 08=CTL 3 Pedal | `assign3_int_pdl_trigger`:1585 | `assign3_int_pdl_trigger`:4298 | M-A |
| `60 00 08 7C` | 15300 | Assign-3 / Assign-3: / Int Pdl Time | 00..64 → 00..100 | `assign3_int_pdl_time`:1586 | `assign3_int_pdl_time`:4299 | M-A |
| `60 00 08 7D` | 15303 | Assign-3 / Assign-3: / Int Pdl Curve | 00=Linear; 01=Slow Rise; 02=Fast  Rise | `assign3_int_pdl_curve`:1587 | `assign3_int_pdl_curve`:4300 | M-A |
| `60 00 08 7E` | 15308 | Assign-3 / Assign-3: / Wave Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `assign3_wave_rate`:1588 | `assign3_wave_rate`:4301 | M-A |
| `60 00 08 7F` | 15324 | Assign-3 / Assign-3: / Wave Form | 00=Saw; 01=Triangle; 02=Sine | `assign3_waveform`:1589 | `assign3_waveform`:4302 | M-A |

#### Bloco `60 00 09 00`..`60 00 09 7F` — rótulo no midi.xml: "09" (linha 15331)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 09 00`..`0F` | 15333–15348 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 09 10` | 15349 | Assign-4 / Assign-4: / On/Off | 00=Off; 01=On | `assign4_on_off`:1590 | `assign4_on_off`:4303 | M-A |
| `60 00 09 11` | 15353 | Assign-4 / Assign-4: / Target | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 15353) | `assign4_target`[2B]:1591; `assign4_target_h`:1592 | `assign4_target_h`:4305 | M-A |
| `60 00 09 12` | 15678 | Assign-4 |  | `assign4_target_l`:1593 | `assign4_target_l`:4306 | M |
| `60 00 09 13` | 15679 | Assign-4 / Assign-4: / Min | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign4_target_min`[2B]:1594; `assign4_target_min_h`:1595 | `assign4_target_min_h`:4308 | M-A |
| `60 00 09 14` | 15775 | Assign-4 |  | `assign4_target_min_l`:1596 | `assign4_target_min_l`:4309 | M |
| `60 00 09 15` | 15776 | Assign-4 / Assign-4: / Max | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign4_target_max`[2B]:1597; `assign4_target_max_h`:1598 | `assign4_target_max_h`:4311 | M-A |
| `60 00 09 16` | 15872 | Assign-4 |  | `assign4_target_max_l`:1599 | `assign4_target_max_l`:4312 | M |
| `60 00 09 17` | 15873 | Assign-4 / Assign-4: / Source | 00=EXP PDL 1; 01=CTL 1; 02=EXP PDL 2; 03=CTL 2; 04=CTL 3; 05=INT PEDAL; 06=Wave PEDAL | `assign4_source`:1600 | `assign4_source`:4313 | M-A |
| `60 00 09 18` | 15882 | Assign-4 / Assign-4: / Source Mode | 00=Moment; 01=Toggle | `assign4_source_mode`:1601 | `assign4_source_mode`:4314 | M-A |
| `60 00 09 19` | 15886 | Assign-4 / Assign-4: | 00..7E → 00..126 | `assign4_act_range_lo`:1602 | `assign4_act_range_lo`:4315 | M-A |
| `60 00 09 1A` | 15889 | Assign-4 / Assign-4: | 01..7F → 01..127 | `assign4_act_range_hi`:1603 | `assign4_act_range_hi`:4316 | M-A |
| `60 00 09 1B` | 15892 | Assign-4 / Assign-4: / Internal Pedal Trigger | 00=Patch Change; 01=EXP 1 Pedal Low; 02=EXP 1 Pedal Mid; 03=EXP 1 Pedal High; 04=EXP 1 Pedal Switch; 05=CTL 1 Pedal; 06=EXP 2 Pedal; 07=CTL 2 Pedal; 08=CTL 3 Pedal | `assign4_int_pdl_trigger`:1604 | `assign4_int_pdl_trigger`:4317 | M-A |
| `60 00 09 1C` | 15903 | Assign-4 / Assign-4: / Int Pdl Time | 00..64 → 00..100 | `assign4_int_pdl_time`:1605 | `assign4_int_pdl_time`:4318 | M-A |
| `60 00 09 1D` | 15906 | Assign-4 / Assign-4: / Int Pdl Curve | 00=Linear; 01=Slow Rise; 02=Fast  Rise | `assign4_int_pdl_curve`:1606 | `assign4_int_pdl_curve`:4319 | M-A |
| `60 00 09 1E` | 15911 | Assign-4 / Assign-4: / Wave Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `assign4_wave_rate`:1607 | `assign4_wave_rate`:4320 | M-A |
| `60 00 09 1F` | 15927 | Assign-4 / Assign-4: / Wave Form | 00=Saw; 01=Triangle; 02=Sine | `assign4_waveform`:1608 | `assign4_waveform`:4321 | M-A |
| `60 00 09 20`..`2F` | 15932–15947 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 09 30` | 15948 | Assign-5 / Assign-5: / On/Off | 00=Off; 01=On | `assign5_on_off`:1609 | `assign5_on_off`:4322 | M-A |
| `60 00 09 31` | 15952 | Assign-5 / Assign-5: / Target | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 15952) | `assign5_target`[2B]:1610; `assign5_target_h`:1611 | `assign5_target_h`:4324 | M-A |
| `60 00 09 32` | 16277 | Assign-5 |  | `assign5_target_l`:1612 | `assign5_target_l`:4325 | M |
| `60 00 09 33` | 16278 | Assign-5 / Assign-5: / Min | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign5_target_min_h`:1613 | `assign5_target_min_h`:4326 | M-A |
| `60 00 09 34` | 16374 | Assign-5 |  | `assign5_target_min_l`:1614 | `assign5_target_min_l`:4327 | M |
| `60 00 09 35` | 16375 | Assign-5 / Assign-5: / Max | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign5_target_max`[2B]:1615; `assign5_target_max_h`:1616 | `assign5_target_max_h`:4329 | M-A |
| `60 00 09 36` | 16471 | Assign-5 |  | `assign5_target_max_l`:1617 | `assign5_target_max_l`:4330 | M |
| `60 00 09 37` | 16472 | Assign-5 / Assign-5: / Source | 00=EXP PDL 1; 01=CTL 1; 02=EXP PDL 2; 03=CTL 2; 04=CTL 3; 05=INT PEDAL; 06=Wave PEDAL | `assign5_source`:1618 | `assign5_source`:4331 | M-A |
| `60 00 09 38` | 16481 | Assign-5 / Assign-5: / Source Mode | 00=Moment; 01=Toggle | `assign5_source_mode`:1619 | `assign5_source_mode`:4332 | M-A |
| `60 00 09 39` | 16485 | Assign-5 / Assign-5: | 00..7E → 00..126 | `assign5_act_range_lo`:1620 | `assign5_act_range_lo`:4333 | M-A |
| `60 00 09 3A` | 16488 | Assign-5 / Assign-5: | 01..7F → 01..127 | `assign5_act_range_hi`:1621 | `assign5_act_range_hi`:4334 | M-A |
| `60 00 09 3B` | 16491 | Assign-5 / Assign-5: / Internal Pedal Trigger | 00=Patch Change; 01=EXP 1 Pedal Low; 02=EXP 1 Pedal Mid; 03=EXP 1 Pedal High; 04=EXP 1 Pedal Switch; 05=CTL 1 Pedal; 06=EXP 2 Pedal; 07=CTL 2 Pedal; 08=CTL 3 Pedal | `assign5_int_pdl_trigger`:1622 | `assign5_int_pdl_trigger`:4335 | M-A |
| `60 00 09 3C` | 16502 | Assign-5 / Assign-5: / Int Pdl Time | 00..64 → 00..100 | `assign5_int_pdl_time`:1623 | `assign5_int_pdl_time`:4336 | M-A |
| `60 00 09 3D` | 16505 | Assign-5 / Assign-5: / Int Pdl Curve | 00=Linear; 01=Slow Rise; 02=Fast  Rise | `assign5_int_pdl_curve`:1624 | `assign5_int_pdl_curve`:4337 | M-A |
| `60 00 09 3E` | 16510 | Assign-5 / Assign-5: / Wave Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `assign5_wave_rate`:1625 | `assign5_wave_rate`:4338 | M-A |
| `60 00 09 3F` | 16526 | Assign-5 / Assign-5: / Wave Form | 00=Saw; 01=Triangle; 02=Sine | `assign5_waveform`:1626 | `assign5_waveform`:4339 | M-A |
| `60 00 09 40`..`4F` | 16531–16546 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 09 50` | 16547 | Assign-6 / Assign-6: / On/Off | 00=Off; 01=On | `assign6_on_off`:1627 | `assign6_on_off`:4340 | M-A |
| `60 00 09 51` | 16551 | Assign-6 / Assign-6: / Target | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 16551) | `assign6_target`[2B]:1628; `assign6_target_h`:1629 | `assign6_target_h`:4342 | M-A |
| `60 00 09 52` | 16876 | Assign-6 |  | `assign6_target_l`:1630 | `assign6_target_l`:4343 | M |
| `60 00 09 53` | 16877 | Assign-6 / Assign-6: / Min | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign6_target_min`[2B]:1631; `assign6_target_min_h`:1632 | `assign6_target_min_h`:4345 | M-A |
| `60 00 09 54` | 16973 | Assign-6 |  | `assign6_target_min_l`:1633 | `assign6_target_min_l`:4346 | M |
| `60 00 09 55` | 16974 | Assign-6 / Assign-6: / Max | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | `assign6_target_max`[2B]:1634; `assign6_target_max_h`:1635 | `assign6_target_max_h`:4348 | M-A |
| `60 00 09 56` | 17070 | Assign-6 |  | `assign6_target_max_l`:1636 | `assign6_target_max_l`:4349 | M |
| `60 00 09 57` | 17071 | Assign-6 / Assign-6: / Source | 00=EXP PDL 1; 01=CTL 1; 02=EXP PDL 2; 03=CTL 2; 04=CTL 3; 05=INT PEDAL; 06=Wave PEDAL | `assign6_source`:1637 | `assign6_source`:4350 | M-A |
| `60 00 09 58` | 17080 | Assign-6 / Assign-6: / Source Mode | 00=Moment; 01=Toggle | `assign6_source_mode`:1638 | `assign6_source_mode`:4351 | M-A |
| `60 00 09 59` | 17084 | Assign-6 / Assign-6: | 00..7E → 00..126 | `assign6_act_range_lo`:1639 | `assign6_act_range_lo`:4352 | M-A |
| `60 00 09 5A` | 17087 | Assign-6 / Assign-6: | 01..7F → 01..127 | `assign6_act_range_hi`:1640 | `assign6_act_range_hi`:4353 | M-A |
| `60 00 09 5B` | 17090 | Assign-6 / Assign-6: / Internal Pedal Trigger | 00=Patch Change; 01=EXP 1 Pedal Low; 02=EXP 1 Pedal Mid; 03=EXP 1 Pedal High; 04=EXP 1 Pedal Switch; 05=CTL 1 Pedal; 06=EXP 2 Pedal; 07=CTL 2 Pedal; 08=CTL 3 Pedal | `assign6_int_pdl_trigger`:1641 | `assign6_int_pdl_trigger`:4354 | M-A |
| `60 00 09 5C` | 17101 | Assign-6 / Assign-6: / Int Pdl Time | 00..64 → 00..100 | `assign6_int_pdl_time`:1642 | `assign6_int_pdl_time`:4355 | M-A |
| `60 00 09 5D` | 17104 | Assign-6 / Assign-6: / Int Pdl Curve | 00=Linear; 01=Slow Rise; 02=Fast  Rise | `assign6_int_pdl_curve`:1643 | `assign6_int_pdl_curve`:4356 | M-A |
| `60 00 09 5E` | 17109 | Assign-6 / Assign-6: / Wave Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `assign6_wave_rate`:1644 | `assign6_wave_rate`:4357 | M-A |
| `60 00 09 5F` | 17125 | Assign-6 / Assign-6: / Wave Form | 00=Saw; 01=Triangle; 02=Sine | `assign6_waveform`:1645 | `assign6_waveform`:4358 | M-A |
| `60 00 09 60`..`6F` | 17130–17145 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 09 70` | 17146 | Assign-7 / Assign-7: / On/Off | 00=Off; 01=On | (comentado) `assign7_on_off`:1646 | `assign7_on_off`:4359 | M-A* |
| `60 00 09 71` | 17150 | Assign-7 / Assign-7: / Target | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 17150) | (comentado) `assign7_target`[2B]:1647; `assign7_target_h`:1648 | `assign7_target_h`:4361 | M-A* |
| `60 00 09 72` | 17475 | Assign-7 |  | (comentado) `assign7_target_l`:1649 | `assign7_target_l`:4362 | M |
| `60 00 09 73` | 17476 | Assign-7 / Assign-7: / Min | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | (comentado) `assign7_target_min`[2B]:1650; `assign7_target_min_h`:1651 | `assign7_target_min_h`:4364 | M-A* |
| `60 00 09 74` | 17572 | Assign-7 |  | (comentado) `assign7_target_min_l`:1652 | `assign7_target_min_l`:4365 | M |
| `60 00 09 75` | 17573 | Assign-7 / Assign-7: / Max | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | (comentado) `assign7_target_max`[2B]:1653; `assign7_target_max_h`:1654 | `assign7_target_max_h`:4367 | M-A* |
| `60 00 09 76` | 17669 | Assign-7 |  | (comentado) `assign7_target_max_l`:1655 | `assign7_target_max_l`:4368 | M |
| `60 00 09 77` | 17670 | Assign-7 / Assign-7: / Source | 00=EXP PDL 1; 01=CTL 1; 02=EXP PDL 2; 03=CTL 2; 04=CTL 3; 05=INT PEDAL; 06=Wave PEDAL | (comentado) `assign7_source`:1656 | `assign7_source`:4369 | M-A* |
| `60 00 09 78` | 17679 | Assign-7 / Assign-7: / Source Mode | 00=Moment; 01=Toggle | (comentado) `assign7_source_mode`:1657 | `assign7_source_mode`:4370 | M-A* |
| `60 00 09 79` | 17683 | Assign-7 / Assign-7: | 00..7E → 00..126 | (comentado) `assign7_act_range_lo`:1658 | `assign7_act_range_lo`:4371 | M-A* |
| `60 00 09 7A` | 17686 | Assign-7 / Assign-7: | 01..7F → 01..127 | (comentado) `assign7_act_range_hi`:1659 | `assign7_act_range_hi`:4372 | M-A* |
| `60 00 09 7B` | 17689 | Assign-7 / Assign-7: / Internal Pedal Trigger | 00=Patch Change; 01=EXP 1 Pedal Low; 02=EXP 1 Pedal Mid; 03=EXP 1 Pedal High; 04=EXP 1 Pedal Switch; 05=CTL 1 Pedal; 06=EXP 2 Pedal; 07=CTL 2 Pedal; 08=CTL 3 Pedal | (comentado) `assign7_int_pdl_trigger`:1660 | `assign7_int_pdl_trigger`:4373 | M-A* |
| `60 00 09 7C` | 17700 | Assign-7 / Assign-7: / Int Pdl Time | 00..64 → 00..100 | (comentado) `assign7_int_pdl_time`:1661 | `assign7_int_pdl_time`:4374 | M-A* |
| `60 00 09 7D` | 17703 | Assign-7 / Assign-7: / Int Pdl Curve | 00=Linear; 01=Slow Rise; 02=Fast  Rise | (comentado) `assign7_int_pdl_curve`:1662 | `assign7_int_pdl_curve`:4375 | M-A* |
| `60 00 09 7E` | 17708 | Assign-7 / Assign-7: / Wave Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | (comentado) `assign7_wave_rate`:1663 | `assign7_wave_rate`:4376 | M-A* |
| `60 00 09 7F` | 17724 | Assign-7 / Assign-7: / Wave Form | 00=Saw; 01=Triangle; 02=Sine | (comentado) `assign7_waveform`:1664 | `assign7_waveform`:4377 | M-A* |

#### Bloco `60 00 0A 00`..`60 00 0A 7F` — rótulo no midi.xml: "0A" (linha 17731)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 0A 00`..`0F` | 17733–17748 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 0A 10` | 17749 | Assign-8 / Assign-8: / On/Off | 00=Off; 01=On | (comentado) `assign8_on_off`:1665 | `assign8_on_off`:4378 | M-A* |
| `60 00 0A 11` | 17753 | Assign-8 / Assign-8: / Target | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 17753) | (comentado) `assign8_target`[2B]:1666; `assign8_target_h`:1667 | `assign8_target_h`:4380 | M-A* |
| `60 00 0A 12` | 18078 | Assign-8 |  | (comentado) `assign8_target_l`:1668 | `assign8_target_l`:4381 | M |
| `60 00 0A 13` | 18079 | Assign-8 / Assign-8: / Min | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | (comentado) `assign8_target_min`[2B]:1669; `assign8_target_min_h`:1670 | `assign8_target_min_h`:4383 | M-A* |
| `60 00 0A 14` | 18175 | Assign-8 |  | (comentado) `assign8_target_min_l`:1671 | `assign8_target_min_l`:4384 | M |
| `60 00 0A 15` | 18176 | Assign-8 / Assign-8: / Max | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(1A,47) → 00..3400; especiais: 1A 48=sixteenth note, 1A 49=eighth note triplet, 1A 4A=doted sixteenth note, 1A 4B=eighth note, 1A 4C=quarter note triplet, 1A 4D=doted eighth note, 1A 4E=quarter note, 1A 4F=half note triplet, 1A 50=doted quarter note, 1A 51=half note, 1A 52=whole note triplet, 1A 53=doted half note, 1A 54=whole note | (comentado) `assign8_target_max`[2B]:1672; `assign8_target_max_h`:1673 | `assign8_target_max_h`:4386 | M-A* |
| `60 00 0A 16` | 18272 | Assign-8 |  | (comentado) `assign8_target_max_l`:1674 | `assign8_target_max_l`:4387 | M |
| `60 00 0A 17` | 18273 | Assign-8 / Assign-8: / Source | 00=EXP PDL 1; 01=CTL 1; 02=EXP PDL 2; 03=CTL 2; 04=CTL 3; 05=INT PEDAL; 06=Wave PEDAL | (comentado) `assign8_source`:1675 | `assign8_source`:4388 | M-A* |
| `60 00 0A 18` | 18282 | Assign-8 / Assign-8: / Source Mode | 00=Moment; 01=Toggle | (comentado) `assign8_source_mode`:1676 | `assign8_source_mode`:4389 | M-A* |
| `60 00 0A 19` | 18286 | Assign-8 / Assign-8: | 00..7E → 00..126 | (comentado) `assign8_act_range_lo`:1677 | `assign8_act_range_lo`:4390 | M-A* |
| `60 00 0A 1A` | 18289 | Assign-8 / Assign-8: | 01..7F → 01..127 | (comentado) `assign8_act_range_hi`:1678 | `assign8_act_range_hi`:4391 | M-A* |
| `60 00 0A 1B` | 18292 | Assign-8 / Assign-8: / Internal Pedal Trigger | 00=Patch Change; 01=EXP 1 Pedal Low; 02=EXP 1 Pedal Mid; 03=EXP 1 Pedal High; 04=EXP 1 Pedal Switch; 05=CTL 1 Pedal; 06=EXP 2 Pedal; 07=CTL 2 Pedal; 08=CTL 3 Pedal | (comentado) `assign8_int_pdl_trigger`:1679 | `assign8_int_pdl_trigger`:4392 | M-A* |
| `60 00 0A 1C` | 18303 | Assign-8 / Assign-8: / Int Pdl Time | 00..64 → 00..100 | (comentado) `assign8_int_pdl_time`:1680 | `assign8_int_pdl_time`:4393 | M-A* |
| `60 00 0A 1D` | 18306 | Assign-8 / Assign-8: / Int Pdl Curve | 00=Linear; 01=Slow Rise; 02=Fast  Rise | (comentado) `assign8_int_pdl_curve`:1681 | `assign8_int_pdl_curve`:4394 | M-A* |
| `60 00 0A 1E` | 18311 | Assign-8 / Assign-8: / Wave Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | (comentado) `assign8_wave_rate`:1682 | `assign8_wave_rate`:4395 | M-A* |
| `60 00 0A 1F` | 18327 | Assign-8 / Assign-8: / Wave Form | 00=Saw; 01=Triangle; 02=Sine | (comentado) `assign8_waveform`:1683 | `assign8_waveform`:4396 | M-A* |
| `60 00 0A 20`..`2F` | 18332–18347 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 0A 30` | 18348 | Common input sense | 00..64 → 00..100 | (comentado) `assign_common_input_sens`:1684 | `assign_common_input_sens`:4397 | M-A* |
| `60 00 0A 31`..`3E` | 18351–18364 | (sem definição) | — | — | — | NÃO ENCONTRADO |
| `60 00 0A 3F`..`7F` | 18365–24509 | Text (65 bytes) | ASCII 20..7D | — | — | M |

#### Bloco `60 00 0B 00`..`60 00 0B 7F` — rótulo no midi.xml: "Text_1" (linha 24607)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 0B 00`..`7F` | 24609–36801 | Text (128 bytes) | ASCII 20..7D | — | — | M |

#### Bloco `60 00 0C 00`..`60 00 0C 7F` — rótulo no midi.xml: "Text_2" (linha 36899)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 0C 00`..`7F` | 36901–49093 | Text (128 bytes) | ASCII 20..7D | — | — | M |

#### Bloco `60 00 0D 00`..`60 00 0D 7F` — rótulo no midi.xml: "Text_3" (linha 49191)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 0D 00`..`7F` | 49193–61385 | Text (128 bytes) | ASCII 20..7D | — | — | M |

#### Bloco `60 00 0E 00`..`60 00 0E 7F` — rótulo no midi.xml: "Text_4" (linha 61483)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 0E 00`..`7F` | 61485–73677 | Text (128 bytes) | ASCII 20..7D | — | — | M |

#### Bloco `60 00 0F 00`..`60 00 0F 7F` — rótulo no midi.xml: "Text_5" (linha 73775)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 0F 00`..`7F` | 73777–85969 | Text (128 bytes) | ASCII 20..7D | — | — | M |

#### Bloco `60 00 10 00`..`60 00 10 7F` — rótulo no midi.xml: "Ver_2" (linha 86067)

| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |
|---|---|---|---|---|---|---|
| `60 00 10 00`..`0F` | 86069–87509 | (sem rótulo) (16 bytes) | ASCII 20..7D | — | — | M |
| `60 00 10 10` | 87605 | FX1: / ACS: / High | 00..64 → -50..+50 | `fx1_acsim_high`:1686 | `fx1_acsim_high`:4400 | M-A |
| `60 00 10 11` | 87608 | FX1: / ACS: / Body | 00..64 → 00..100 | `fx1_acsim_body`:1687 | `fx1_acsim_body`:4401 | M-A |
| `60 00 10 12` | 87611 | FX1: / ACS: / Low | 00..64 → -50..+50 | `fx1_acsim_low`:1688 | `fx1_acsim_low`:4402 | M-A |
| `60 00 10 13` | 87614 | FX1: | 00..64 → 00..100 |  |  | M |
| `60 00 10 14` | 87617 | FX1: / ACS: / Level | 00..64 → 00..100 | `fx1_acsim_level`:1689 | `fx1_acsim_level`:4403 | M-A |
| `60 00 10 15` | 87620 | FX1: | 00..64 → -50..+50 |  |  | M |
| `60 00 10 16` | 87623 | FX1: / RT2: / Balance | 00..64 → -50..+50 | `fx1_rotary2_balance`:1690 | `fx1_rotary2_balance`:4404 | M-A |
| `60 00 10 17` | 87626 | FX1: / RT2: / Speed | 00=Slow; 01=Fast | `fx1_rotary2_speed_sel`:1691 | `fx1_rotary2_speed_sel`:4405 | M-A |
| `60 00 10 18` | 87630 | FX1: / RT2: / Rate (Slow) | 00..64 → 00..100 | `fx1_rotary2_rate_slow`:1692 | `fx1_rotary2_rate_slow`:4406 | M-A |
| `60 00 10 19` | 87633 | FX1: / RT2: / Rate (Fast) | 00..64 → 00..100 | `fx1_rotary2_rate_fast`:1693 | `fx1_rotary2_rate_fast`:4407 | M-A |
| `60 00 10 1A` | 87636 | FX1: / RT2: / Rise Time | 00..64 → 00..100 | `fx1_rotary2_risetime`:1694 | `fx1_rotary2_risetime`:4408 | M-A |
| `60 00 10 1B` | 87639 | FX1: / RT2: / Fall Time | 00..64 → 00..100 | `fx1_rotary2_falltime`:1695 | `fx1_rotary2_falltime`:4409 | M-A |
| `60 00 10 1C` | 87642 | FX1: / RT2: / Depth | 00..64 → 00..100 | `fx1_rotary2_depth`:1696 | `fx1_rotary2_depth`:4410 | M-A |
| `60 00 10 1D` | 87645 | FX1: / RT2: / Effect | 00..64 → 00..100 | `fx1_rotary2_level`:1697 | `fx1_rotary2_level`:4411 | M-A |
| `60 00 10 1E` | 87648 | FX1: / RT2: / Direct | 00..64 → 00..100 | `fx1_rotary2_direct_mix`:1698 | `fx1_rotary2_direct_mix`:4412 | M-A |
| `60 00 10 1F` | 87651 | FX2: / ACS: / High | 00..64 → -50..+50 | `fx2_acsim_high`:1699 | `fx2_acsim_high`:4413 | M-A |
| `60 00 10 20` | 87654 | FX2: / ACS: / Body | 00..64 → 00..100 | `fx2_acsim_body`:1700 | `fx2_acsim_body`:4414 | M-A |
| `60 00 10 21` | 87657 | FX2: / ACS: / Low | 00..64 → -50..+50 | `fx2_acsim_low`:1701 | `fx2_acsim_low`:4415 | M-A |
| `60 00 10 22` | 87660 | FX2: | 00..64 → 00..100 |  |  | M |
| `60 00 10 23` | 87663 | FX2: / ACS: / Level | 00..64 → 00..100 | `fx2_acsim_level`:1702 | `fx2_acsim_level`:4416 | M-A |
| `60 00 10 24` | 87666 | FX2: | 00..64 → -50..+50 |  |  | M |
| `60 00 10 25` | 87669 | FX2: / RT2: / Balance | 00..64 → -50..+50 | `fx2_rotary2_balance`:1703 | `fx2_rotary2_balance`:4417 | M-A |
| `60 00 10 26` | 87672 | FX2: / RT2: / Speed | 00=Slow; 01=Fast | `fx2_rotary2_speed_sel`:1704 | `fx2_rotary2_speed_sel`:4418 | M-A |
| `60 00 10 27` | 87676 | FX2: / RT2: / Rate (Slow) | 00..64 → 00..100 | `fx2_rotary2_rate_slow`:1705 | `fx2_rotary2_rate_slow`:4419 | M-A |
| `60 00 10 28` | 87679 | FX2: / RT2: / Rate (Fast) | 00..64 → 00..100 | `fx2_rotary2_rate_fast`:1706 | `fx2_rotary2_rate_fast`:4420 | M-A |
| `60 00 10 29` | 87682 | FX2: / RT2: / Rise Time | 00..64 → 00..100 | `fx2_rotary2_risetime`:1707 | `fx2_rotary2_risetime`:4421 | M-A |
| `60 00 10 2A` | 87685 | FX2: / RT2: / Fall Time | 00..64 → 00..100 | `fx2_rotary2_falltime`:1708 | `fx2_rotary2_falltime`:4422 | M-A |
| `60 00 10 2B` | 87688 | FX2: / RT2: / Depth | 00..64 → 00..100 | `fx2_rotary2_depth`:1709 | `fx2_rotary2_depth`:4423 | M-A |
| `60 00 10 2C` | 87691 | FX2: / RT2: / Effect | 00..64 → 00..100 | `fx2_rotary2_level`:1710 | `fx2_rotary2_level`:4424 | M-A |
| `60 00 10 2D` | 87694 | FX2: / RT2: / Direct | 00..64 → 00..100 | `fx2_rotary2_direct_mix`:1711 | `fx2_rotary2_direct_mix`:4425 | M-A |
| `60 00 10 2E` | 87697 | FX2: | ASCII 20..7D |  |  | M |
| `60 00 10 2F` | 87793 | FX2: / TER: / Mode | 00=Mono; 01=Stereo1; 02=Stereo2 | `prm_fx2_teraecho_mode`:1712 | `prm_fx2_teraecho_mode`:4426 | M-A |
| `60 00 10 30` | 87798 | FX2: / TER: / S Time | 00..64 → 00..100 | `prm_fx2_teraecho_time`:1713 | `prm_fx2_teraecho_time`:4427 | M-A |
| `60 00 10 31` | 87801 | FX2: / TER: / FeedBack | 00..64 → 00..100 | `prm_fx2_teraecho_feedback`:1714 | `prm_fx2_teraecho_feedback`:4428 | M-A |
| `60 00 10 32` | 87804 | FX2: / TER: / Tone | 00..64 → -50..+50 | `prm_fx2_teraecho_tone`:1715 | `prm_fx2_teraecho_tone`:4429 | M-A |
| `60 00 10 33` | 87807 | FX2: / TER: / Effect | 00..64 → 00..100 | `prm_fx2_teraecho_effect_level`:1716 | `prm_fx2_teraecho_effect_level`:4430 | M-A |
| `60 00 10 34` | 87810 | FX2: / TER: / Direct | 00..64 → 00..100 | `prm_fx2_teraecho_direct_mix`:1717 | `prm_fx2_teraecho_direct_mix`:4431 | M-A |
| `60 00 10 35` | 87813 | FX2: / TER: / Hold | 00=Off; 01=On | `prm_fx2_teraecho_hold`:1718 | `prm_fx2_teraecho_hold`:4432 | M-A |
| `60 00 10 36` | 87817 | FX2: | 00..64 → 00..100 |  |  | M |
| `60 00 10 37` | 87820 | FX2: / OVT: / DeTune | 00..64 → 00..100 | `prm_fx2_overtone_detune`:1719 | `prm_fx2_overtone_detune`:4433 | M-A |
| `60 00 10 38` | 87823 | FX2: / OVT: / Tone | 00..64 → -50..+50 | `prm_fx2_overtone_tone`:1720 | `prm_fx2_overtone_tone`:4434 | M-A |
| `60 00 10 39` | 87826 | FX2: / OVT: / Upper | 00..64 → 00..100 | `prm_fx2_overtone_upper_level`:1721 | `prm_fx2_overtone_upper_level`:4435 | M-A |
| `60 00 10 3A` | 87829 | FX2: / OVT: / Lower | 00..64 → 00..100 | `prm_fx2_overtone_lower_level`:1722 | `prm_fx2_overtone_lower_level`:4436 | M-A |
| `60 00 10 3B` | 87832 | FX2: / OVT: / Direct | 00..64 → 00..100 | `prm_fx2_overtone_direct_level`:1723 | `prm_fx2_overtone_direct_level`:4437 | M-A |
| `60 00 10 3C`..`3E` | 87835–88027 | (sem rótulo) (3 bytes) | ASCII 20..7D | — | — | M |
| `60 00 10 3F` | 88123 | FX1: / OVT: / DeTune | 00..64 → 00..100 | `fx1_overtone_detune`:1725 | `fx1_overtone_detune`:4439 | M-A |
| `60 00 10 40` | 88126 | FX1: / OVT: / Tone | 00..64 → -50..+50 | `fx1_overtone_tone`:1726 | `fx1_overtone_tone`:4440 | M-A |
| `60 00 10 41` | 88129 | FX1: / OVT: / Upper | 00..64 → 00..100 | `fx1_overtone_upper_level`:1727 | `fx1_overtone_upper_level`:4441 | M-A |
| `60 00 10 42` | 88132 | FX1: / OVT: / Lower | 00..64 → 00..100 | `fx1_overtone_lower_level`:1728 | `fx1_overtone_lower_level`:4442 | M-A |
| `60 00 10 43` | 88135 | FX1: / OVT: / Direct | 00..64 → 00..100 | `fx1_overtone_direct_level`:1729 | `fx1_overtone_direct_level`:4443 | M-A |
| `60 00 10 44`..`45` | 88138–88234 | FX1: (2 bytes) | ASCII 20..7D | — | — | M |
| `60 00 10 46` | 88330 | FX1: / FB: / Depth | 00..64 → 00..100 | `fx1_feedbacker_depth`:1730 | `fx1_feedbacker_depth`:4444 | M-A |
| `60 00 10 47`..`4C` | 88333–88813 | FX1: (6 bytes) | ASCII 20..7D | — | — | M |
| `60 00 10 4D` | 88909 | FX1: / FB: / F.B. Trigger | 00=Off; 01=On | `fx1_feedbacker_trigger`:1731 | `fx1_feedbacker_trigger`:4445 | M-A |
| `60 00 10 4E` | 88913 | FX1: / CE: / Mode | 00=Mono; 01=Stereo1; 02=Stereo2 | `fx1_chorus_mode`:1732 | `fx1_chorus_mode`:4446 | M-A |
| `60 00 10 4F` | 88918 | FX1: / CE: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx1_chorus_rate`:1733 | `fx1_chorus_rate`:4447 | M-A |
| `60 00 10 50` | 88934 | FX1: / CE: / Depth | 00..64 → 00..100 | `fx1_chorus_depth`:1734 | `fx1_chorus_depth`:4448 | M-A |
| `60 00 10 51` | 88937 | FX1: / CE: | 00..50 → 0.0..40.0 ms |  |  | M |
| `60 00 10 52` | 88940 | FX1: / CE: / Low Cut | 00=FLAT; 01=20.0Hz; 02=25.0Hz; 03=31.5Hz; 04=40.0Hz; 05=50.0Hz; 06=63.0Hz; 07=80.0Hz; 08=100Hz; 09=125Hz; 0A=160Hz; 0B=200Hz; 0C=250Hz; 0D=315Hz; 0E=400Hz; 0F=500Hz; 10=630Hz; 11=800Hz | `fx1_chorus_lowcut`:1735 | `fx1_chorus_lowcut`:4449 | M-A |
| `60 00 10 53` | 88960 | FX1: / CE: / Hi Cut | 00=630Hz; 01=800Hz; 02=1.00k; 03=1.25k; 04=1.60k; 05=2.00k; 06=2.50k; 07=3.15k; 08=4.00k; 09=5.00k; 0A=6.00k; 0B=8.00k; 0C=10.0k; 0D=12.5k; 0E=FLAT | `fx1_chorus_hicut`:1736 | `fx1_chorus_hicut`:4450 | M-A |
| `60 00 10 54` | 88977 | FX1: / CE: / Effect Level | 00..64 → 00..100 | `fx1_chorus_e_level`:1737 | `fx1_chorus_e_level`:4451 | M-A |
| `60 00 10 55` | 88980 |  | 00..64 → 00..100 |  |  | M |
| `60 00 10 56`..`57` | 88983–89079 | (sem rótulo) (2 bytes) | ASCII 20..7D | — | — | M |
| `60 00 10 58` | 89175 | FX2: / FB: / Depth | 00..64 → 00..100 | `fx2_feedbacker_depth`:1738 | `fx2_feedbacker_depth`:4452 | M-A |
| `60 00 10 59`..`5E` | 89178–89658 | FX2: (6 bytes) | ASCII 20..7D | — | — | M |
| `60 00 10 5F` | 89754 | FX2: / FB: / F.B. Trigger | 00=Off; 01=On | `fx2_feedbacker_trigger`:1739 | `fx2_feedbacker_trigger`:4453 | M-A |
| `60 00 10 60` | 89758 | FX2: / CE: / Mode | 00=Mono; 01=Stereo1; 02=Stereo2 | `fx2_chorus_mode`:1740 | `fx2_chorus_mode`:4454 | M-A |
| `60 00 10 61` | 89763 | FX2: / CE: / Rate | 00..64 → 00..100; 65=whole note; 66=doted half note; 67=whole note triplet; 68=half note; 69=doted quarter note; 6A=half note triplet; 6B=quarter note; 6C=doted eighth note; 6D=quarter note triplet; 6E=eighth note; 6F=doted sixteenth note; 70=eighth note triplet; 71=sixteenth note | `fx2_chorus_rate`:1741 | `fx2_chorus_rate`:4455 | M-A |
| `60 00 10 62` | 89779 | FX2: / CE: / Depth | 00..64 → 00..100 | `fx2_chorus_depth`:1742 | `fx2_chorus_depth`:4456 | M-A |
| `60 00 10 63` | 89782 | FX2: | 00..50 → 0.0..40.0 ms |  |  | M |
| `60 00 10 64` | 89785 | FX2: / CE: / Low Cut | 00=FLAT; 01=20.0Hz; 02=25.0Hz; 03=31.5Hz; 04=40.0Hz; 05=50.0Hz; 06=63.0Hz; 07=80.0Hz; 08=100Hz; 09=125Hz; 0A=160Hz; 0B=200Hz; 0C=250Hz; 0D=315Hz; 0E=400Hz; 0F=500Hz; 10=630Hz; 11=800Hz | `fx2_chorus_lowcut`:1743 | `fx2_chorus_lowcut`:4457 | M-A |
| `60 00 10 65` | 89805 | FX2: / CE: / Hi Cut | 00=630Hz; 01=800Hz; 02=1.00k; 03=1.25k; 04=1.60k; 05=2.00k; 06=2.50k; 07=3.15k; 08=4.00k; 09=5.00k; 0A=6.00k; 0B=8.00k; 0C=10.0k; 0D=12.5k; 0E=FLAT | `fx2_chorus_hicut`:1744 | `fx2_chorus_hicut`:4458 | M-A |
| `60 00 10 66` | 89822 | FX2: / CE: / Effect Level | 00..64 → 00..100 | `fx2_chorus_e_level`:1745 | `fx2_chorus_e_level`:4459 | M-A |
| `60 00 10 67` | 89825 |  | 00..64 → 00..100 |  |  | M |
| `60 00 10 68`..`69` | 89828–89924 | (sem rótulo) (2 bytes) | ASCII 20..7D | — | — | M |
| `60 00 10 6A` | 90020 | DELAY: / TER: / S Time | 00..64 → 00..100 | `dly_teraecho_time`:1746 | `dly_teraecho_time`:4460 | M-A |
| `60 00 10 6B` | 90023 | DELAY: / TER: / FeedBack | 00..64 → 00..100 | `dly_teraecho_feedback`:1747 | `dly_teraecho_feedback`:4461 | M-A |
| `60 00 10 6C` | 90026 | DELAY: / TER: / Tone | 00..64 → -50..+50 | `dly_teraecho_tone`:1748 | `dly_teraecho_tone`:4462 | M-A |
| `60 00 10 6D` | 90029 | DELAY: / TER: / Effect | 00..64 → 00..100 | `dly_teraecho_effect_level`:1749 | `dly_teraecho_effect_level`:4463 | M-A |
| `60 00 10 6E` | 90032 | DELAY: / TER: / Direct | 00..64 → 00..100 | `dly_teraecho_direct_level`:1750 | `dly_teraecho_direct_level`:4464 | M-A |
| `60 00 10 6F` | 90035 | DELAY: / TER: / Hold | 00=Off; 01=On | `dly_teraecho_hold`:1751 | `dly_teraecho_hold`:4465 | M-A |
| `60 00 10 70` | 90039 | REVERB: / DD: / Delay Time | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,01)..(05,0A) → 01..650 ms; especiais: 05 0B=sixteenth note, 05 0C=eighth note triplet, 05 0D=doted sixteenth note, 05 0E=eighth note, 05 0F=quarter note triplet, 05 10=doted eighth note, 05 11=quarter note | `reverb_dd_delaytime_h`:1752 | `reverb_dd_delaytime_h`:4466 | M-A |
| `60 00 10 71` | 90066 | REVERB: |  | `reverb_dd_delaytime_l`:1753 | `reverb_dd_delaytime_l`:4467 | M |
| `60 00 10 72` | 90067 | REVERB: / DD: / Feedback | 00..64 → 00..100 | `reverb_dd_feedback`:1754 | `reverb_dd_feedback`:4468 | M-A |
| `60 00 10 73` | 90070 | REVERB: / DD: / High Cut | 00=630Hz; 01=800Hz; 02=1.00K; 03=1.25K; 04=1.60K; 05=2.00K; 06=2.50K; 07=3.15K; 08=4.00K; 09=5.00K; 0A=6.30K; 0B=8.00K; 0C=10.0K; 0D=12.5k; 0E=FLAT | `reverb_dd_highcut`:1755 | `reverb_dd_highcut`:4469 | M-A |
| `60 00 10 74` | 90087 | REVERB: / DD: / Effect | 00..78 → 00..120 | `reverb_dd_effectlevel`:1756 | `reverb_dd_effectlevel`:4470 | M-A |
| `60 00 10 75` | 90090 | REVERB: / DD: / Direct | 00..64 → 00..100 | `reverb_dd_directlevel`:1757 | `reverb_dd_directlevel`:4471 | M-A |
| `60 00 10 76` | 90093 | MASTER: / Catagory 2 | 00=[Category 2] Jazz; 01=[Category 2] Blues; 02=[Category 2] Country; 03=[Category 2] Surf Rock; 04=[Category 2] Soul/Funk; 05=[Category 2] West Coast; 06=[Category 2] Rock; 07=[Category 2] Punk Rock; 08=[Category 2] Hard Rock; 09=[Category 2] Studio; 0A=[Category 2] Metal; 0B=[Category 2] Acoustic; 0C=[Category 2] Vocal; 0D=[Category 2] User 1; 0E=[Category 2] User 2; 0F=[Category 2] User 3 | `patch_category2`:1758 | `patch_category2`:4472 | M-A |
| `60 00 10 77` | 90111 | Ctrl/Pedal / DOWN: / Function | 00=Off; 01=OD Solo; 02=PreAmp Solo; 03=FX1 sw; 04=OD/DS sw; 05=PreAmp sw; 06=FX2 sw; 07=Delay sw; 08=Reverb sw; 09=Pedal FX sw; 0A=Tuner; 0B=BPM Tap; 0C=Delay Tap; 0D=Level +10; 0E=Level +20; 0F=Level -10; 10=Level -20; 11=Number Inc; 12=Number Dec; 13=LED On/Off | `ctl_exp_pedal_down_func`:1759 | `ctl_exp_pedal_down_func`:4473 | M-A |
| `60 00 10 78` | 90133 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_pedal_down_min`:1760 | `ctl_exp_pedal_down_min`:4474 | M-A |
| `60 00 10 79` | 90137 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_pedal_down_max`:1761 | `ctl_exp_pedal_down_max`:4475 | M-A |
| `60 00 10 7A` | 90141 | Ctrl/Pedal / DOWN: / Source Mode | 00=Moment; 01=Toggle | `ctl_exp_pedal_down_src_mode`:1762 | `ctl_exp_pedal_down_src_mode`:4476 | M-A |
| `60 00 10 7B` | 90145 | Ctrl/Pedal / UP: / Function | 00=Off; 01=OD Solo; 02=PreAmp Solo; 03=FX1 sw; 04=OD/DS sw; 05=PreAmp sw; 06=FX2 sw; 07=Delay sw; 08=Reverb sw; 09=Pedal FX sw; 0A=Tuner; 0B=BPM Tap; 0C=Delay Tap; 0D=Level +10; 0E=Level +20; 0F=Level -10; 10=Level -20; 11=Number Inc; 12=Number Dec; 13=LED On/Off | `ctl_exp_pedal_up_func`:1763 | `ctl_exp_pedal_up_func`:4477 | M-A |
| `60 00 10 7C` | 90167 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_pedal_up_min`:1764 | `ctl_exp_pedal_up_min`:4478 | M-A |
| `60 00 10 7D` | 90171 | Ctrl/Pedal | 00=Off (Stop); 01=On (Start) | `ctl_exp_pedal_up_max`:1765 | `ctl_exp_pedal_up_max`:4479 | M-A |
| `60 00 10 7E` | 90175 | Ctrl/Pedal / UP: / Source Mode | 00=Moment; 01=Toggle | `ctl_exp_pedal_up_src_mode`:1766 | `ctl_exp_pedal_up_src_mode`:4480 | M-A |
| `60 00 10 7F` | 90179 |  | ASCII 20..7D |  |  | M |

---

## 7. Área de sistema (S1 `midi.xml`, seção `<System>`, linhas 45–4513)

Confiança **baixa a média**: muitos rótulos são do GT-100 (por exemplo, "PreAmp #1/#2" de sistema e "Midi In Select:
MIDI Port", mas o GT-1 só tem MIDI pela USB). Nada aqui foi verificado. Endereço = `00` + os três níveis do XML
(S1 `MidiTable.cpp:599-605`, ramo `System` de `dataChange`: `00 hex1 hex2 hex3`). O S2 só confirma o número do
patch atual (`00 01 00 00`, §1). A tabela abaixo é a seção `<System>` inteira, sem as entradas vazias.

| Endereço | Linha midi.xml | Rótulo | Valores: bruto → exibição |
|---|---|---|---|
| `00 00 00 00` | 48 | LCD Contrast / Contrast | 00..0F → 1..16 |
| `00 00 00 01` | 51 | LCD Contrast | 00..0F → 1..16 |
| `00 00 00 10` | 68 | PLAY OPTION | 00=Wait; 01=Immediate |
| `00 00 00 11` | 72 | PLAY OPTION / Exp1 Hold | 00=Off; 01=On |
| `00 00 00 12` | 76 | PLAY OPTION / Knob Lock | 00=Off; 01=On |
| `00 00 00 13` | 80 | PLAY OPTION |  |
| `00 00 00 14` | 81 | PLAY OPTION / Bank Extent Min | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(00,62) → 01..49 U; especiais: 00 63=50 P |
| `00 00 00 16` | 89 | PLAY OPTION / Bank Extent Max | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(00,62) → 01..49 U; especiais: 00 63=50 P |
| `00 00 00 18` | 97 | PLAY OPTION / Pedal Light | 00=Off; 01=On |
| `00 00 00 20` | 108 | TUNER / Tuner Pitch | 00=435 Hz; 01=436 Hz; 02=437 Hz; 03=438 Hz; 04=439 Hz; 05=440 Hz; 06=441 Hz; 07=442 Hz; 08=443 Hz; 09=444 Hz; 0A=445 Hz |
| `00 00 00 21` | 121 | TUNER / Tuner Output | 00=Mute; 01=Bypassed; 02=Thru |
| `00 00 00 30` | 140 | PLAY OPTION | 00=Off; 01=On |
| `00 00 00 31` | 144 | PLAY OPTION | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,28)..(01,79) → 40..249; especiais: 01 7A=250 |
| `00 00 00 32` | 153 | PLAY OPTION |  |
| `00 00 00 33` | 154 | PLAY OPTION | 00=1/1; 01=2/1; 02=3/1; 03=4/1; 04=5/1; 05=6/1; 06=7/1; 07=8/1; 08=1/2; 09=2/2; 0A=3/2; 0B=4/2; 0C=5/2; 0D=6/2; 0E=7/2; 0F=8/2; 10=1/4; 11=2/4; 12=3/4; 13=4/4; 14=5/4; 15=6/4; 16=7/4; 17=8/4; 18=1/8; 19=2/8; 1A=3/8; 1B=4/8; 1C=5/8; 1D=6/8; 1E=7/8; 1F=8/8 |
| `00 00 00 34` | 188 | PLAY OPTION | 00..64 → 0..100 |
| `00 00 00 40` | 202 | OUTPUT SELECT | 00=Patch; 01=System |
| `00 00 00 41` | 206 | PLAY OPTION | 00=Patch; 01=System 1; 02=System 2; 03=System 3 |
| `00 00 00 42` | 212 | CONTROLLER / CTL 1 | 00=Patch; 01=System |
| `00 00 00 43` | 216 | CONTROLLER / EXP 1 | 00=Patch; 01=System |
| `00 00 00 44` | 220 | CONTROLLER / EXP 1 SW | 00=Patch; 01=System |
| `00 00 00 45` | 224 | CONTROLLER / CTL 2 | 00=Patch; 01=System |
| `00 00 00 46` | 228 | CONTROLLER / CTL 3 | 00=Patch; 01=System |
| `00 00 00 47` | 232 | CONTROLLER / EXP 2 | 00=Patch; 01=System |
| `00 00 00 50` | 244 | USB | 00=Normal; 01=Dry Out; 02=Re-Amp |
| `00 00 00 51` | 249 | USB | 00..28 → -20..+20 dB |
| `00 00 00 52` | 252 | USB / Effect Level | 00..64 → 0..200 % |
| `00 00 00 53` | 255 | USB / Mix Level | 00..64 → 0..200 % |
| `00 00 00 54` | 258 | USB | 00=Off; 01=On |
| `00 00 00 55` | 262 | USB | 00..64 → 0..200 % |
| `00 00 00 57` | 266 | USB | 00..64 → 0..200 % |
| `00 00 00 60` | 277 | Auto Off | 00=Off; 01=On |
| `00 00 00 70` | 296 | OUTPUT SELECT / Output Select | 00=JC-120; 01=Small Amp; 02=Combo Amp; 03=Stack Amp; 04=JC-120 return; 05=Combo return; 06=Stack return; 07=Line/Phones |
| `00 00 00 71` | 306 | INPUT OUTPUT | 00..28 → -20..+20 dB |
| `00 00 00 72` | 309 | INPUT OUTPUT | 00..28 → -20..+20 dB |
| `00 00 00 73` | 312 | INPUT OUTPUT | 00..28 → -20..+20 dB |
| `00 00 00 74` | 315 | INPUT OUTPUT | 00=20.0Hz; 01=25.0Hz; 02=31.5Hz; 03=40.0Hz; 04=50.0Hz; 05=63.0Hz; 06=80.0Hz; 07=100Hz; 08=125Hz; 09=160Hz; 0A=200Hz; 0B=250Hz; 0C=315Hz; 0D=400Hz; 0E=500Hz; 0F=630Hz; 10=800Hz; 11=1.00k; 12=1.25k; 13=1.60k; 14=2.00k; 15=2.50k; 16=3.15k; 17=4.00k; 18=5.00k; 19=6.30k; 1A=8.00k; 1B=10.0k |
| `00 00 00 75` | 345 | INPUT OUTPUT | 00=0.5; 01=1; 02=2; 03=4; 04=8; 05=16 |
| `00 00 00 76` | 353 | INPUT OUTPUT | 00..28 → -20..+20 dB |
| `00 00 00 77` | 356 | INPUT OUTPUT | 00..28 → -20..+20 dB |
| `00 00 00 78` | 359 | INPUT OUTPUT | 00..64 → 0..200 % |
| `00 00 00 79` | 362 | INPUT OUTPUT | 00=-10 dB; 01=+4 dB |
| `00 00 00 7A` | 366 | INPUT OUTPUT | 00..64 → 0..100 |
| `00 00 00 7B` | 369 | INPUT OUTPUT | 00=0dB; 01=+12dB; 02=+24dB |
| `00 00 00 7C` | 374 | INPUT OUTPUT | 00=Off; 01=On |
| `00 00 01 00` | 383 | PHRASE LOOP / Mode | 00=Performance; 01=Patch Edit |
| `00 00 01 01` | 387 | PHRASE LOOP / Pedal Function | 00=Off; 01=Phrase Loop |
| `00 00 01 02` | 391 | PHRASE LOOP / Record Mode | 00=Mono; 01=Stereo |
| `00 00 01 04` | 396 | PHRASE LOOP / Play Level | 00..78 → 00..120 |
| `00 00 01 10` | 410 | PreAmp #1 / PreAmp A / On/Off | 00=Off; 01=On |
| `00 00 01 11` | 414 | PreAmp #1 / PreAmp A / Type | 00=Natural Clean; 01=Full Range; 02=Combo Crunch; 03=Stack Crunch; 04=HiGain Stack; 05=Power Drive; 06=Extreme Lead; 07=Core Metal; 08=JC-120; 09=Clean Twin; 0A=Pro Crunch; 0B=Tweed; 0C=Deluxe Crunch; 0D=VO Drive; 0E=VO Lead; 0F=Match Drive; 10=BG Lead; 11=BG Drive; 12=MS-1959 I; 13=MS-1959 I+II; 14=R-Fier Vintage; 15=R-Fier Modern; 16=T-Amp Lead; 17=SLDN; 18=5150 Drive; 19=Custom; 1A=Bogner Uber; 1B=Orange Rocker |
| `00 00 01 12` | 444 | PreAmp #1 / PreAmp A / Gain | 00..78 → 00..120 |
| `00 00 01 13` | 447 | PreAmp #1 / PreAmp A / T-Comp | 00..14 → -10..+10 |
| `00 00 01 14` | 450 | PreAmp #1 / PreAmp A / Bass | 00..64 → 00..100 |
| `00 00 01 15` | 453 | PreAmp #1 / PreAmp A / Middle | 00..64 → 00..100 |
| `00 00 01 16` | 456 | PreAmp #1 / PreAmp A / Treble | 00..64 → 00..100 |
| `00 00 01 17` | 459 | PreAmp #1 / PreAmp A / Presence | 00..64 → 00..100 |
| `00 00 01 18` | 462 | PreAmp #1 / PreAmp A / Level | 00..64 → 00..100 |
| `00 00 01 19` | 465 | PreAmp #1 / PreAmp A / Bright | 00=Off; 01=On |
| `00 00 01 1A` | 469 | PreAmp #1 / PreAmp A / Gain SW | 00=Low; 01=Middle; 02=High |
| `00 00 01 1B` | 474 | PreAmp #1 / PreAmp A / On/Off | 00=Off; 01=On |
| `00 00 01 1C` | 478 | PreAmp #1 / PreAmp A / Level | 00..64 → 00..100 |
| `00 00 01 1D` | 481 | Speaker  #1 / Speaker A / Speaker Type | 00=Off; 01=ORIGINAL; 02=1x8"; 03=1x10"; 04=1x12"; 05=2x12"; 06=4x10"; 07=4x12"; 08=8x12"; 09=Custom |
| `00 00 01 1E` | 493 | Speaker  #1 / Speaker A / Mic Type | 00=DYN57; 01=DYN421; 02=CND451; 03=CND87; 04=FLAT |
| `00 00 01 1F` | 500 | Speaker  #1 / Speaker A / Mic Dis. | 00=Off Mic; 01=On Mic |
| `00 00 01 20` | 504 | Speaker  #1 / Speaker A / Mic Pos. | 00=Center; 01..0A → 01..10 cm |
| `00 00 01 21` | 508 | Speaker  #1 / Speaker A / Mic Level | 00..64 → 00..100 |
| `00 00 01 22` | 511 | Speaker  #1 / Speaker A / Direct Mix | 00..64 → 00..100 |
| `00 00 01 23` | 514 | Custom #1 / Custom A / Type | 00=JC Clean; 01=TW Clean; 02=Crunch; 03=Combo Drive; 04=Combo Lead; 05=MS Hi Gain; 06=Modern Stack |
| `00 00 01 24` | 523 | Custom #1 / Custom A / Bottom | 00..64 → -50..+50 |
| `00 00 01 25` | 526 | Custom #1 / Custom A / Edge | 00..64 → -50..+50 |
| `00 00 01 28` | 531 | Custom #1 / Custom A / Pre Low | 00..64 → -50..+50 |
| `00 00 01 29` | 534 | Custom #1 / Custom A / Pre High | 00..64 → -50..+50 |
| `00 00 01 2A` | 537 | Custom #1 / Custom A / Character | 00..64 → -50..+50 |
| `00 00 01 2B` | 540 | Custom #1 / Custom A / spkr size | 00..0A → 05..15 " |
| `00 00 01 2C` | 543 | Custom #1 / Custom A / color low | 00..14 → -10..+10 |
| `00 00 01 2D` | 546 | Custom #1 / Custom A / color high | 00..14 → -10..+10 |
| `00 00 01 2E` | 549 | Custom #1 / Custom A / speakers | 00=x1; 01=x2; 02=x4; 03=x8 |
| `00 00 01 2F` | 555 | Custom #1 / Custom A / cabinet back | 00=open; 01=closed |
| `00 00 01 30` | 559 | PreAmp #1 / PreAmp B / On/Off | 00=Off; 01=On |
| `00 00 01 31` | 563 | PreAmp #1 / PreAmp B / Type | 00=Natural Clean; 01=Full Range; 02=Combo Crunch; 03=Stack Crunch; 04=HiGain Stack; 05=Power Drive; 06=Extreme Lead; 07=Core Metal; 08=JC-120; 09=Clean Twin; 0A=Pro Crunch; 0B=Tweed; 0C=Deluxe Crunch; 0D=VO Drive; 0E=VO Lead; 0F=Match Drive; 10=BG Lead; 11=BG Drive; 12=MS-1959 I; 13=MS-1959 I+II; 14=R-Fier Vintage; 15=R-Fier Modern; 16=T-Amp Lead; 17=SLDN; 18=5150 Drive; 19=Custom; 1A=Bogner Uber; 1B=Orange Rocker |
| `00 00 01 32` | 593 | PreAmp #1 / PreAmp B / Gain | 00..78 → 00..120 |
| `00 00 01 33` | 596 | PreAmp #1 / PreAmp B / T-Comp | 00..14 → -10..+10 |
| `00 00 01 34` | 599 | PreAmp #1 / PreAmp B / Bass | 00..64 → 00..100 |
| `00 00 01 35` | 602 | PreAmp #1 / PreAmp B / Middle | 00..64 → 00..100 |
| `00 00 01 36` | 605 | PreAmp #1 / PreAmp B / Treble | 00..64 → 00..100 |
| `00 00 01 37` | 608 | PreAmp #1 / PreAmp B / Presence | 00..64 → 00..100 |
| `00 00 01 38` | 611 | PreAmp #1 / PreAmp B / Level | 00..64 → 00..100 |
| `00 00 01 39` | 614 | PreAmp #1 / PreAmp B / Bright | 00=Off; 01=On |
| `00 00 01 3A` | 618 | PreAmp #1 / PreAmp B / Gain SW | 00=Low; 01=Middle; 02=High |
| `00 00 01 3B` | 623 | PreAmp #1 / PreAmp B / On/Off | 00=Off; 01=On |
| `00 00 01 3C` | 627 | PreAmp #1 / PreAmp B / Level | 00..64 → 00..100 |
| `00 00 01 3D` | 630 | Speaker  #1 / Speaker B / Speaker Type | 00=Off; 01=ORIGINAL; 02=1x8"; 03=1x10"; 04=1x12"; 05=2x12"; 06=4x10"; 07=4x12"; 08=8x12"; 09=Custom |
| `00 00 01 3E` | 642 | Speaker  #1 / Speaker B / Mic Type | 00=DYN57; 01=DYN421; 02=CND451; 03=CND87; 04=FLAT |
| `00 00 01 3F` | 649 | Speaker  #1 / Speaker B / Mic Dis. | 00=Off Mic; 01=On Mic |
| `00 00 01 40` | 653 | Speaker  #1 / Speaker B / Mic Pos. | 00=Center; 01..0A → 01..10 cm |
| `00 00 01 41` | 657 | Speaker  #1 / Speaker B / Mic Level | 00..64 → 00..100 |
| `00 00 01 42` | 660 | Speaker  #1 / Speaker B / Direct Mix | 00..64 → 00..100 |
| `00 00 01 43` | 663 | Custom #1 / Custom B / Type | 00=JC Clean; 01=TW Clean; 02=Crunch; 03=Combo Drive; 04=Combo Lead; 05=MS Hi Gain; 06=Modern Stack |
| `00 00 01 44` | 672 | Custom #1 / Custom B / Bottom | 00..64 → -50..+50 |
| `00 00 01 45` | 675 | Custom #1 / Custom B / Edge | 00..64 → -50..+50 |
| `00 00 01 48` | 680 | Custom #1 / Custom B / Pre Low | 00..64 → -50..+50 |
| `00 00 01 49` | 683 | Custom #1 / Custom B / Pre High | 00..64 → -50..+50 |
| `00 00 01 4A` | 686 | Custom #1 / Custom B / Character | 00..64 → -50..+50 |
| `00 00 01 4B` | 689 | Custom #1 / Custom B / spkr size | 00..0A → 05..15 " |
| `00 00 01 4C` | 692 | Custom #1 / Custom B / color low | 00..14 → -10..+10 |
| `00 00 01 4D` | 695 | Custom #1 / Custom B / color high | 00..14 → -10..+10 |
| `00 00 01 4E` | 698 | Custom #1 / Custom B / speakers | 00=x1; 01=x2; 02=x4; 03=x8 |
| `00 00 01 4F` | 704 | Custom #1 / Custom B / cabinet back | 00=open; 01=closed |
| `00 00 01 50` | 708 | PreAmp #2 / PreAmp A / On/Off | 00=Off; 01=On |
| `00 00 01 51` | 712 | PreAmp #2 / PreAmp A / Type | 00=Natural Clean; 01=Full Range; 02=Combo Crunch; 03=Stack Crunch; 04=HiGain Stack; 05=Power Drive; 06=Extreme Lead; 07=Core Metal; 08=JC-120; 09=Clean Twin; 0A=Pro Crunch; 0B=Tweed; 0C=Deluxe Crunch; 0D=VO Drive; 0E=VO Lead; 0F=Match Drive; 10=BG Lead; 11=BG Drive; 12=MS-1959 I; 13=MS-1959 I+II; 14=R-Fier Vintage; 15=R-Fier Modern; 16=T-Amp Lead; 17=SLDN; 18=5150 Drive; 19=Custom; 1A=Bogner Uber; 1B=Orange Rocker |
| `00 00 01 52` | 742 | PreAmp #2 / PreAmp A / Gain | 00..78 → 00..120 |
| `00 00 01 53` | 745 | PreAmp #2 / PreAmp A / T-Comp | 00..14 → -10..+10 |
| `00 00 01 54` | 748 | PreAmp #2 / PreAmp A / Bass | 00..64 → 00..100 |
| `00 00 01 55` | 751 | PreAmp #2 / PreAmp A / Middle | 00..64 → 00..100 |
| `00 00 01 56` | 754 | PreAmp #2 / PreAmp A / Treble | 00..64 → 00..100 |
| `00 00 01 57` | 757 | PreAmp #2 / PreAmp A / Presence | 00..64 → 00..100 |
| `00 00 01 58` | 760 | PreAmp #2 / PreAmp A / Level | 00..64 → 00..100 |
| `00 00 01 59` | 763 | PreAmp #2 / PreAmp A / Bright | 00=Off; 01=On |
| `00 00 01 5A` | 767 | PreAmp #2 / PreAmp A / Gain SW | 00=Low; 01=Middle; 02=High |
| `00 00 01 5B` | 772 | PreAmp #2 / PreAmp A / On/Off | 00=Off; 01=On |
| `00 00 01 5C` | 776 | PreAmp #2 / PreAmp A / Level | 00..64 → 00..100 |
| `00 00 01 5D` | 779 | Speaker  #2 / Speaker A / Speaker Type | 00=Off; 01=ORIGINAL; 02=1x8"; 03=1x10"; 04=1x12"; 05=2x12"; 06=4x10"; 07=4x12"; 08=8x12"; 09=Custom |
| `00 00 01 5E` | 791 | Speaker  #2 / Speaker A / Mic Type | 00=DYN57; 01=DYN421; 02=CND451; 03=CND87; 04=FLAT |
| `00 00 01 5F` | 798 | Speaker  #2 / Speaker A / Mic Dis. | 00=Off Mic; 01=On Mic |
| `00 00 01 60` | 802 | Speaker  #2 / Speaker A / Mic Pos. | 00=Center; 01..0A → 01..10 cm |
| `00 00 01 61` | 806 | Speaker  #2 / Speaker A / Mic Level | 00..64 → 00..100 |
| `00 00 01 62` | 809 | Speaker  #2 / Speaker A / Direct Mix | 00..64 → 00..100 |
| `00 00 01 63` | 812 | Custom #2 / Custom A / Type | 00=JC Clean; 01=TW Clean; 02=Crunch; 03=Combo Drive; 04=Combo Lead; 05=MS Hi Gain; 06=Modern Stack |
| `00 00 01 64` | 821 | Custom #2 / Custom A / Bottom | 00..64 → -50..+50 |
| `00 00 01 65` | 824 | Custom #2 / Custom A / Edge | 00..64 → -50..+50 |
| `00 00 01 68` | 829 | Custom #2 / Custom A / Pre Low | 00..64 → -50..+50 |
| `00 00 01 69` | 832 | Custom #2 / Custom A / Pre High | 00..64 → -50..+50 |
| `00 00 01 6A` | 835 | Custom #2 / Custom A / Character | 00..64 → -50..+50 |
| `00 00 01 6B` | 838 | Custom #2 / Custom A / spkr size | 00..0A → 05..15 " |
| `00 00 01 6C` | 841 | Custom #2 / Custom A / color low | 00..14 → -10..+10 |
| `00 00 01 6D` | 844 | Custom #2 / Custom A / color high | 00..14 → -10..+10 |
| `00 00 01 6E` | 847 | Custom #2 / Custom A / speakers | 00=x1; 01=x2; 02=x4; 03=x8 |
| `00 00 01 6F` | 853 | Custom #2 / Custom A / cabinet back | 00=open; 01=closed |
| `00 00 01 70` | 857 | PreAmp #2 / PreAmp B / On/Off | 00=Off; 01=On |
| `00 00 01 71` | 861 | PreAmp #2 / PreAmp B / Type | 00=Natural Clean; 01=Full Range; 02=Combo Crunch; 03=Stack Crunch; 04=HiGain Stack; 05=Power Drive; 06=Extreme Lead; 07=Core Metal; 08=JC-120; 09=Clean Twin; 0A=Pro Crunch; 0B=Tweed; 0C=Deluxe Crunch; 0D=VO Drive; 0E=VO Lead; 0F=Match Drive; 10=BG Lead; 11=BG Drive; 12=MS-1959 I; 13=MS-1959 I+II; 14=R-Fier Vintage; 15=R-Fier Modern; 16=T-Amp Lead; 17=SLDN; 18=5150 Drive; 19=Custom; 1A=Bogner Uber; 1B=Orange Rocker |
| `00 00 01 72` | 891 | PreAmp #2 / PreAmp B / Gain | 00..78 → 00..120 |
| `00 00 01 73` | 894 | PreAmp #2 / PreAmp B / T-Comp | 00..14 → -10..+10 |
| `00 00 01 74` | 897 | PreAmp #2 / PreAmp B / Bass | 00..64 → 00..100 |
| `00 00 01 75` | 900 | PreAmp #2 / PreAmp B / Middle | 00..64 → 00..100 |
| `00 00 01 76` | 903 | PreAmp #2 / PreAmp B / Treble | 00..64 → 00..100 |
| `00 00 01 77` | 906 | PreAmp #2 / PreAmp B / Presence | 00..64 → 00..100 |
| `00 00 01 78` | 909 | PreAmp #2 / PreAmp B / Level | 00..64 → 00..100 |
| `00 00 01 79` | 912 | PreAmp #2 / PreAmp B / Bright | 00=Off; 01=On |
| `00 00 01 7A` | 916 | PreAmp #2 / PreAmp B / Gain SW | 00=Low; 01=Middle; 02=High |
| `00 00 01 7B` | 921 | PreAmp #2 / PreAmp B / On/Off | 00=Off; 01=On |
| `00 00 01 7C` | 925 | PreAmp #2 / PreAmp B / Level | 00..64 → 00..100 |
| `00 00 01 7D` | 928 | Speaker  #2 / Speaker B / Speaker Type | 00=Off; 01=ORIGINAL; 02=1x8"; 03=1x10"; 04=1x12"; 05=2x12"; 06=4x10"; 07=4x12"; 08=8x12"; 09=Custom |
| `00 00 01 7E` | 940 | Speaker  #2 / Speaker B / Mic Type | 00=DYN57; 01=DYN421; 02=CND451; 03=CND87; 04=FLAT |
| `00 00 01 7F` | 947 | Speaker  #2 / Speaker B / Mic Dis. | 00=Off Mic; 01=On Mic |
| `00 00 02 00` | 953 | Speaker  #2 | 00=Center; 01..0A → 01..10 cm |
| `00 00 02 01` | 957 | Speaker  #2 | 00..64 → 00..100 |
| `00 00 02 02` | 960 | Speaker  #2 | 00..64 → 00..100 |
| `00 00 02 03` | 963 | Custom #2 | 00=JC Clean; 01=TW Clean; 02=Crunch; 03=Combo Drive; 04=Combo Lead; 05=MS Hi Gain; 06=Modern Stack |
| `00 00 02 04` | 972 | Custom #2 | 00..64 → -50..+50 |
| `00 00 02 05` | 975 | Custom #2 | 00..64 → -50..+50 |
| `00 00 02 08` | 980 | Custom #2 | 00..64 → -50..+50 |
| `00 00 02 09` | 983 | Custom #2 | 00..64 → -50..+50 |
| `00 00 02 0A` | 986 | Custom #2 | 00..64 → -50..+50 |
| `00 00 02 0B` | 989 | Custom #2 | 00..0A → 05..15 " |
| `00 00 02 0C` | 992 | Custom #2 | 00..14 → -10..+10 |
| `00 00 02 0D` | 995 | Custom #2 | 00..14 → -10..+10 |
| `00 00 02 0E` | 998 | Custom #2 | 00=x1; 01=x2; 02=x4; 03=x8 |
| `00 00 02 0F` | 1004 | Custom #2 | 00=open; 01=closed |
| `00 00 02 10` | 1008 | PreAmp #3 | 00=Off; 01=On |
| `00 00 02 11` | 1012 | PreAmp #3 | 00=Natural Clean; 01=Full Range; 02=Combo Crunch; 03=Stack Crunch; 04=HiGain Stack; 05=Power Drive; 06=Extreme Lead; 07=Core Metal; 08=JC-120; 09=Clean Twin; 0A=Pro Crunch; 0B=Tweed; 0C=Deluxe Crunch; 0D=VO Drive; 0E=VO Lead; 0F=Match Drive; 10=BG Lead; 11=BG Drive; 12=MS-1959 I; 13=MS-1959 I+II; 14=R-Fier Vintage; 15=R-Fier Modern; 16=T-Amp Lead; 17=SLDN; 18=5150 Drive; 19=Custom; 1A=Bogner Uber; 1B=Orange Rocker |
| `00 00 02 12` | 1042 | PreAmp #3 | 00..78 → 00..120 |
| `00 00 02 13` | 1045 | PreAmp #3 | 00..14 → -10..+10 |
| `00 00 02 14` | 1048 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 15` | 1051 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 16` | 1054 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 17` | 1057 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 18` | 1060 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 19` | 1063 | PreAmp #3 | 00=Off; 01=On |
| `00 00 02 1A` | 1067 | PreAmp #3 | 00=Low; 01=Middle; 02=High |
| `00 00 02 1B` | 1072 | PreAmp #3 | 00=Off; 01=On |
| `00 00 02 1C` | 1076 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 1D` | 1079 | Speaker  #3 | 00=Off; 01=ORIGINAL; 02=1x8"; 03=1x10"; 04=1x12"; 05=2x12"; 06=4x10"; 07=4x12"; 08=8x12"; 09=Custom |
| `00 00 02 1E` | 1091 | Speaker  #3 | 00=DYN57; 01=DYN421; 02=CND451; 03=CND87; 04=FLAT |
| `00 00 02 1F` | 1098 | Speaker  #3 | 00=Off Mic; 01=On Mic |
| `00 00 02 20` | 1102 | Speaker  #3 | 00=Center; 01..0A → 01..10 cm |
| `00 00 02 21` | 1106 | Speaker  #3 | 00..64 → 00..100 |
| `00 00 02 22` | 1109 | Speaker  #3 | 00..64 → 00..100 |
| `00 00 02 23` | 1112 | Custom #3 | 00=JC Clean; 01=TW Clean; 02=Crunch; 03=Combo Drive; 04=Combo Lead; 05=MS Hi Gain; 06=Modern Stack |
| `00 00 02 24` | 1121 | Custom #3 | 00..64 → -50..+50 |
| `00 00 02 25` | 1124 | Custom #3 | 00..64 → -50..+50 |
| `00 00 02 28` | 1129 | Custom #3 | 00..64 → -50..+50 |
| `00 00 02 29` | 1132 | Custom #3 | 00..64 → -50..+50 |
| `00 00 02 2A` | 1135 | Custom #3 | 00..64 → -50..+50 |
| `00 00 02 2B` | 1138 | Custom #3 | 00..0A → 05..15 " |
| `00 00 02 2C` | 1141 | Custom #3 | 00..14 → -10..+10 |
| `00 00 02 2D` | 1144 | Custom #3 | 00..14 → -10..+10 |
| `00 00 02 2E` | 1147 | Custom #3 | 00=x1; 01=x2; 02=x4; 03=x8 |
| `00 00 02 2F` | 1153 | Custom #3 | 00=open; 01=closed |
| `00 00 02 30` | 1157 | PreAmp #3 | 00=Off; 01=On |
| `00 00 02 31` | 1161 | PreAmp #3 | 00=Natural Clean; 01=Full Range; 02=Combo Crunch; 03=Stack Crunch; 04=HiGain Stack; 05=Power Drive; 06=Extreme Lead; 07=Core Metal; 08=JC-120; 09=Clean Twin; 0A=Pro Crunch; 0B=Tweed; 0C=Deluxe Crunch; 0D=VO Drive; 0E=VO Lead; 0F=Match Drive; 10=BG Lead; 11=BG Drive; 12=MS-1959 I; 13=MS-1959 I+II; 14=R-Fier Vintage; 15=R-Fier Modern; 16=T-Amp Lead; 17=SLDN; 18=5150 Drive; 19=Custom; 1A=Bogner Uber; 1B=Orange Rocker |
| `00 00 02 32` | 1191 | PreAmp #3 | 00..78 → 00..120 |
| `00 00 02 33` | 1194 | PreAmp #3 | 00..14 → -10..+10 |
| `00 00 02 34` | 1197 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 35` | 1200 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 36` | 1203 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 37` | 1206 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 38` | 1209 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 39` | 1212 | PreAmp #3 | 00=Off; 01=On |
| `00 00 02 3A` | 1216 | PreAmp #3 | 00=Low; 01=Middle; 02=High |
| `00 00 02 3B` | 1221 | PreAmp #3 | 00=Off; 01=On |
| `00 00 02 3C` | 1225 | PreAmp #3 | 00..64 → 00..100 |
| `00 00 02 3D` | 1228 | Speaker  #3 | 00=Off; 01=ORIGINAL; 02=1x8"; 03=1x10"; 04=1x12"; 05=2x12"; 06=4x10"; 07=4x12"; 08=8x12"; 09=Custom |
| `00 00 02 3E` | 1240 | Speaker  #3 | 00=DYN57; 01=DYN421; 02=CND451; 03=CND87; 04=FLAT |
| `00 00 02 3F` | 1247 | Speaker  #3 | 00=Off Mic; 01=On Mic |
| `00 00 02 40` | 1251 | Speaker  #3 | 00=Center; 01..0A → 01..10 cm |
| `00 00 02 41` | 1255 | Speaker  #3 | 00..64 → 00..100 |
| `00 00 02 42` | 1258 | Speaker  #3 | 00..64 → 00..100 |
| `00 00 02 43` | 1261 | Custom #3 | 00=JC Clean; 01=TW Clean; 02=Crunch; 03=Combo Drive; 04=Combo Lead; 05=MS Hi Gain; 06=Modern Stack |
| `00 00 02 44` | 1270 | Custom #3 | 00..64 → -50..+50 |
| `00 00 02 45` | 1273 | Custom #3 | 00..64 → -50..+50 |
| `00 00 02 48` | 1278 | Custom #3 | 00..64 → -50..+50 |
| `00 00 02 49` | 1281 | Custom #3 | 00..64 → -50..+50 |
| `00 00 02 4A` | 1284 | Custom #3 | 00..64 → -50..+50 |
| `00 00 02 4B` | 1287 | Custom #3 | 00..0A → 05..15 " |
| `00 00 02 4C` | 1290 | Custom #3 | 00..14 → -10..+10 |
| `00 00 02 4D` | 1293 | Custom #3 | 00..14 → -10..+10 |
| `00 00 02 4E` | 1296 | Custom #3 | 00=x1; 01=x2; 02=x4; 03=x8 |
| `00 00 02 4F` | 1302 | Custom #3 | 00=open; 01=closed |
| `00 00 02 50` | 1306 | CONTROLLER / Knob Setting / Knob 1 | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 1306) |
| `00 00 02 52` | 1625 | CONTROLLER / Knob Setting / Knob 2 | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 1625) |
| `00 00 02 54` | 1944 | CONTROLLER / Knob Setting / Knob 3 | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 1944) |
| `00 00 02 56` | 2263 | CONTROLLER | 2 bytes (hi,lo), valor=hi·128+lo |
| `00 00 02 58` | 2349 | CONTROLLER | 2 bytes (hi,lo), valor=hi·128+lo |
| `00 00 02 5A` | 2435 | CONTROLLER | 2 bytes (hi,lo), valor=hi·128+lo |
| `00 00 02 5C` | 2521 | CONTROLLER | 2 bytes (hi,lo), valor=hi·128+lo |
| `00 00 02 5E` | 2607 | CONTROLLER | 2 bytes (hi,lo), valor=hi·128+lo |
| `00 00 02 60` | 2693 | CONTROLLER / CTL 1 / Function | 00=OFF; 01=OD/DS Solo; 02=PreAmp Solo; 03=FX-1; 04=OD/DS; 05=PreAmp; 06=FX-2; 07=Delay; 08=Reverb; 09=Pedal FX; 0A=Tuner; 0B=BPM tap; 0C=Delay tap; 0D=Level +10; 0E=Level +20; 0F=Level -10; 10=Level -20; 11=Number Inc; 12=Number Dec; 13=LED On/Off |
| `00 00 02 61` | 2715 | CONTROLLER | 00=Off (Stop); 01=On (Start) |
| `00 00 02 62` | 2719 | CONTROLLER | 00=Off (Stop); 01=On (Start) |
| `00 00 02 63` | 2723 | CONTROLLER / CTL 1 / Source Mode | 00=Moment; 01=Toggle |
| `00 00 02 64` | 2727 | CONTROLLER / EXP 1 SW / Function | 00=OFF; 01=OD/DS Solo; 02=PreAmp Solo; 03=FX-1; 04=OD/DS; 05=PreAmp; 06=FX-2; 07=Delay; 08=Reverb; 09=Pedal FX; 0A=Tuner; 0B=Level +10; 0C=Level +20; 0D=Level -10; 0E=Level -20 |
| `00 00 02 65` | 2744 | CONTROLLER | 00=Off (Stop); 01=On (Start) |
| `00 00 02 66` | 2748 | CONTROLLER | 00=Off (Stop); 01=On (Start) |
| `00 00 02 67` | 2752 | CONTROLLER / EXP 1 SW / Source Mode | 00=Moment; 01=Toggle |
| `00 00 02 68` | 2756 | CONTROLLER / CTL 2 / Function | 00=OFF; 01=OD/DS Solo; 02=PreAmp Solo; 03=FX-1; 04=OD/DS; 05=PreAmp; 06=FX-2; 07=Delay; 08=Reverb; 09=Pedal FX; 0A=Tuner; 0B=BPM tap; 0C=Delay tap; 0D=Level +10; 0E=Level +20; 0F=Level -10; 10=Level -20; 11=Number Inc; 12=Number Dec |
| `00 00 02 69` | 2777 | CONTROLLER | 00=Off (Stop); 01=On (Start) |
| `00 00 02 6A` | 2781 | CONTROLLER | 00=Off (Stop); 01=On (Start) |
| `00 00 02 6B` | 2785 | CONTROLLER / CTL 2 / Source Mode | 00=Moment; 01=Toggle |
| `00 00 02 6C` | 2789 | CONTROLLER / CTL 3 / Function | 00=OFF; 01=OD/DS Solo; 02=PreAmp Solo; 03=FX-1; 04=OD/DS; 05=PreAmp; 06=FX-2; 07=Delay; 08=Reverb; 09=Pedal FX; 0A=Tuner; 0B=BPM tap; 0C=Delay tap; 0D=Level +10; 0E=Level +20; 0F=Level -10; 10=Level -20; 11=Number Inc; 12=Number Dec |
| `00 00 02 6D` | 2810 | CONTROLLER | 00=Off (Stop); 01=On (Start) |
| `00 00 02 6E` | 2814 | CONTROLLER | 00=Off (Stop); 01=On (Start) |
| `00 00 02 6F` | 2818 | CONTROLLER / CTL 3 / Source Mode | 00=Moment; 01=Toggle |
| `00 00 02 70` | 2822 | CONTROLLER / EXP Pedal / Function | 00=Off; 01=Foot Volume; 02=Pedal FX; 03=Pedal FX/FV |
| `00 00 02 71` | 2828 | CONTROLLER | 00..64 → 00..200 |
| `00 00 02 72` | 2831 | CONTROLLER | 00..64 → 00..200 |
| `00 00 02 73` | 2834 | CONTROLLER / EXP 2 / Function | 00=Off; 01=Foot Volume |
| `00 00 02 74` | 2838 | CONTROLLER | 00..64 → 00..200 |
| `00 00 02 75` | 2841 | CONTROLLER | 00..64 → 00..200 |
| `00 00 03 00` | 2846 | GTR TO MIDI | 00=Off; 01=On |
| `00 00 03 01` | 2850 | GTR TO MIDI | 00=Multi; 01=Single |
| `00 00 03 02` | 2854 | GTR TO MIDI | 01..18 → 01..24 |
| `00 00 03 03` | 2857 | GTR TO MIDI | 00=Off; 01=On |
| `00 00 03 04` | 2861 | GTR TO MIDI | 00=FEEL 1; 01=FEEL 2; 02=FEEL 3; 03=FEEL 4; 04=No Dynamics; 05=Strum |
| `00 00 03 05` | 2869 | GTR TO MIDI | 00=OFF; 01=Type 1; 02=Type 2; 03=Type 3 |
| `00 00 03 06` | 2875 | GTR TO MIDI |  |
| `00 00 03 07` | 2876 | GTR TO MIDI |  |
| `00 00 03 08` | 2877 | GTR TO MIDI |  |
| `00 00 03 09` | 2878 | GTR TO MIDI |  |
| `00 00 03 0A` | 2879 | GTR TO MIDI |  |
| `00 00 03 0B` | 2880 | GTR TO MIDI |  |
| `00 00 03 0C` | 2881 | GTR TO MIDI |  |
| `00 00 03 0D` | 2882 | GTR TO MIDI |  |
| `00 00 03 0E` | 2883 | GTR TO MIDI |  |
| `00 00 03 0F` | 2884 | GTR TO MIDI |  |
| `00 00 03 10` | 2885 | GTR TO MIDI |  |
| `00 00 03 11` | 2886 | GTR TO MIDI |  |
| `00 00 03 12` | 2887 | GTR TO MIDI |  |
| `00 00 03 13` | 2888 | GTR TO MIDI |  |
| `00 00 03 14` | 2889 | GTR TO MIDI |  |
| `00 00 03 15` | 2890 | GTR TO MIDI |  |
| `00 00 03 16` | 2891 | GTR TO MIDI |  |
| `00 00 03 20` | 2901 | GTR TO MIDI | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 2901) |
| `00 00 03 21` | 3313 | GTR TO MIDI |  |
| `00 00 03 22` | 3314 | GTR TO MIDI | 2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha 3314) |
| `00 00 03 23` | 3725 | GTR TO MIDI |  |
| `00 00 03 24` | 3726 | GTR TO MIDI | 00=OFF; 01=TUNER |
| `00 00 03 25` | 3730 | GTR TO MIDI | 00=Monophonic; 01=Polyphonic |
| `00 00 03 26` | 3734 | GTR TO MIDI | 00=Regular; 01=Drop D |
| `00 00 03 27` | 3738 | GTR TO MIDI | 00=-5; 01=-4; 02=-3; 03=-2; 04=-1; 05=0; 06=+1; 07=+2; 08=+3; 09=+4; 0A=+5 |
| `00 00 03 28` | 3751 |  | 00=-5; 01=-4; 02=-3; 03=-2; 04=-1; 05=0; 06=+1; 07=+2; 08=+3; 09=+4; 0A=+5 |
| `00 00 03 29` | 3764 |  | 00=-5; 01=-4; 02=-3; 03=-2; 04=-1; 05=0; 06=+1; 07=+2; 08=+3; 09=+4; 0A=+5 |
| `00 00 03 2A` | 3777 |  | 00=-5; 01=-4; 02=-3; 03=-2; 04=-1; 05=0; 06=+1; 07=+2; 08=+3; 09=+4; 0A=+5 |
| `00 00 03 2B` | 3790 |  | 00=-5; 01=-4; 02=-3; 03=-2; 04=-1; 05=0; 06=+1; 07=+2; 08=+3; 09=+4; 0A=+5 |
| `00 00 03 2C` | 3803 |  | 00=-5; 01=-4; 02=-3; 03=-2; 04=-1; 05=0; 06=+1; 07=+2; 08=+3; 09=+4; 0A=+5 |
| `00 00 03 2D` | 3816 |  | 00=-5; 01=-4; 02=-3; 03=-2; 04=-1; 05=0; 06=+1; 07=+2; 08=+3; 09=+4; 0A=+5 |
| `00 00 03 2E` | 3829 |  | 00=-5; 01=-4; 02=-3; 03=-2; 04=-1; 05=0; 06=+1; 07=+2; 08=+3; 09=+4; 0A=+5 |
| `00 00 03 2F` | 3842 |  | 00=-5; 01=-4; 02=-3; 03=-2; 04=-1; 05=0; 06=+1; 07=+2; 08=+3; 09=+4; 0A=+5 |
| `00 00 03 30` | 3855 |  | 00=-5; 01=-4; 02=-3; 03=-2; 04=-1; 05=0; 06=+1; 07=+2; 08=+3; 09=+4; 0A=+5 |
| `00 00 03 31` | 3868 | PLAY OPTION / Exp2 Hold | 00=Off; 01=On |
| `00 00 03 32` | 3872 |  | 00=-5; 01=-4; 02=-3; 03=-2; 04=-1; 05=0; 06=+1; 07=+2; 08=+3; 09=+4; 0A=+5 |
| `00 00 03 33` | 3885 | PLAY OPTION / Down + Up | 00=Off; 01=Tuner; 02=Loop; 03=Patch + 1; 04=Patch - 1 |
| `00 00 03 34` | 3892 | PLAY OPTION / Up + CTL | 00=Off; 01=Tuner; 02=Loop; 03=Patch + 1; 04=Patch - 1 |
| `00 00 03 35` | 3899 | CONTROLLER / Down | 00=Patch; 01=System |
| `00 00 03 36` | 3903 | CONTROLLER / Up | 00=Patch; 01=System |
| `00 00 03 37` | 3907 |  | 00..64 → 00..100 |
| `00 00 03 38` | 3910 | Extra / OD/DS / Solo Level | 00..64 → 00..100 |
| `00 00 03 39` | 3913 | Extra / PreAmp / Solo Level | 00..64 → 00..100 |
| `00 00 03 3A` | 3916 | Extra / DOWN: / Function | 00=Off; 01=OD Solo; 02=PreAmp Solo; 03=FX1 sw; 04=OD/DS sw; 05=PreAmp sw; 06=FX2 sw; 07=Delay sw; 08=Reverb sw; 09=Pedal FX sw; 0A=Tuner; 0B=BPM Tap; 0C=Delay Tap; 0D=Level +10; 0E=Level +20; 0F=Level -10; 10=Level -20; 11=Number Inc; 12=Number Dec; 13=LED On/Off |
| `00 00 03 3B` | 3938 | Extra |  |
| `00 00 03 3C` | 3939 | Extra |  |
| `00 00 03 3D` | 3940 | Extra / DOWN: / Source Mode | 00=Moment; 01=Toggle |
| `00 00 03 3E` | 3944 | Extra / UP: / Function | 00=Off; 01=OD Solo; 02=PreAmp Solo; 03=FX1 sw; 04=OD/DS sw; 05=PreAmp sw; 06=FX2 sw; 07=Delay sw; 08=Reverb sw; 09=Pedal FX sw; 0A=Tuner; 0B=BPM Tap; 0C=Delay Tap; 0D=Level +10; 0E=Level +20; 0F=Level -10; 10=Level -20; 11=Number Inc; 12=Number Dec; 13=LED On/Off |
| `00 00 03 3F` | 3966 | Extra |  |
| `00 00 03 40` | 3967 | Extra |  |
| `00 00 03 41` | 3968 | Extra / UP: / Source Mode | 00=Moment; 01=Toggle |
| `00 01 00 00` | 3976 | experiment / Patch | 2 bytes (hi,lo), valor=hi·128+lo; (hi,lo)=(00,00)..(00,62) → 01..49 U; especiais: 00 63=50 P |
| `00 01 00 01` | 3983 | experiment |  |
| `00 02 00 00` | 3988 | MIDI SETTING / RX Channel | 00=1; 01=2; 02=3; 03=4; 04=5; 05=6; 06=7; 07=8; 08=9; 09=10; 0A=11; 0B=12; 0C=13; 0D=14; 0E=15; 0F=16 |
| `00 02 00 01` | 4006 | MIDI SETTING / OMNI Mode | 00=Off; 01=On |
| `00 02 00 02` | 4010 | MIDI SETTING / TX Channel | 00=1; 01=2; 02=3; 03=4; 04=5; 05=6; 06=7; 07=8; 08=9; 09=10; 0A=11; 0B=12; 0C=13; 0D=14; 0E=15; 0F=16; 10=same as RX |
| `00 02 00 03` | 4029 | MIDI SETTING / Sync Clock | 00=Auto; 01=Internal |
| `00 02 00 04` | 4033 | MIDI SETTING / Midi In Select | 00=USB (Auto); 01=MIDI Port |
| `00 02 00 05` | 4037 | MIDI SETTING / PC Out | 00=Off; 01=On |
| `00 02 00 06` | 4041 | MIDI SETTING / PH Loop OUT | 00=Off; 01=CC#01 Midi Controller; 02=CC#02 Midi Controller; 03=CC#03 Midi Controller; 04=CC#04 Midi Controller; 05=CC#05 Midi Controller; 06=CC#06 Midi Controller; 07=CC#07 Midi Controller; 08=CC#08 Midi Controller; 09=CC#09 Midi Controller; 0A=CC#10 Midi Controller; 0B=CC#11 Midi Controller; 0C=CC#12 Midi Controller; 0D=CC#13 Midi Controller; 0E=CC#14 Midi Controller; 0F=CC#15 Midi Controller; 10=CC#16 Midi Controller; 11=CC#17 Midi Controller; 12=CC#18 Midi Controller; 13=CC#19 Midi Controller; 14=CC#20 Midi Controller; 15=CC#21 Midi Controller; 16=CC#22 Midi Controller; 17=CC#23 Midi Controller; 18=CC#24 Midi Controller; 19=CC#25 Midi Controller; 1A=CC#26 Midi Controller; 1B=CC#27 Midi Controller; 1C=CC#28 Midi Controller; 1D=CC#29 Midi Controller; 1E=CC#30 Midi Controller; 1F=CC#31 Midi Controller; 20=CC#64 Midi Controller; 21=CC#65 Midi Controller; 22=CC#66 Midi Controller; 23=CC#67 Midi Controller; 24=CC#68 Midi Controller; 25=CC#69 Midi Controller; 26=CC#70 Midi Controller; 27=CC#71 Midi Controller; 28=CC#72 Midi Controller; 29=CC#73 Midi Controller; 2A=CC#74 Midi Controller; 2B=CC#75 Midi Controller; 2C=CC#76 Midi Controller; 2D=CC#77 Midi Controller; 2E=CC#78 Midi Controller; 2F=CC#79 Midi Controller; 30=CC#80 Midi Controller; 31=CC#81 Midi Controller; 32=CC#82 Midi Controller; 33=CC#83 Midi Controller; 34=CC#84 Midi Controller; 35=CC#85 Midi Controller; 36=CC#86 Midi Controller; 37=CC#87 Midi Controller; 38=CC#88 Midi Controller; 39=CC#89 Midi Controller; 3A=CC#90 Midi Controller; 3B=CC#91 Midi Controller; 3C=CC#92 Midi Controller; 3D=CC#93 Midi Controller; 3E=CC#94 Midi Controller; 3F=CC#95 Midi Controller |
| `00 02 00 07` | 4107 | MIDI SETTING / Accel/CTL OUT | 00=Off; 01=CC#01 Midi Controller; 02=CC#02 Midi Controller; 03=CC#03 Midi Controller; 04=CC#04 Midi Controller; 05=CC#05 Midi Controller; 06=CC#06 Midi Controller; 07=CC#07 Midi Controller; 08=CC#08 Midi Controller; 09=CC#09 Midi Controller; 0A=CC#10 Midi Controller; 0B=CC#11 Midi Controller; 0C=CC#12 Midi Controller; 0D=CC#13 Midi Controller; 0E=CC#14 Midi Controller; 0F=CC#15 Midi Controller; 10=CC#16 Midi Controller; 11=CC#17 Midi Controller; 12=CC#18 Midi Controller; 13=CC#19 Midi Controller; 14=CC#20 Midi Controller; 15=CC#21 Midi Controller; 16=CC#22 Midi Controller; 17=CC#23 Midi Controller; 18=CC#24 Midi Controller; 19=CC#25 Midi Controller; 1A=CC#26 Midi Controller; 1B=CC#27 Midi Controller; 1C=CC#28 Midi Controller; 1D=CC#29 Midi Controller; 1E=CC#30 Midi Controller; 1F=CC#31 Midi Controller; 20=CC#64 Midi Controller; 21=CC#65 Midi Controller; 22=CC#66 Midi Controller; 23=CC#67 Midi Controller; 24=CC#68 Midi Controller; 25=CC#69 Midi Controller; 26=CC#70 Midi Controller; 27=CC#71 Midi Controller; 28=CC#72 Midi Controller; 29=CC#73 Midi Controller; 2A=CC#74 Midi Controller; 2B=CC#75 Midi Controller; 2C=CC#76 Midi Controller; 2D=CC#77 Midi Controller; 2E=CC#78 Midi Controller; 2F=CC#79 Midi Controller; 30=CC#80 Midi Controller; 31=CC#81 Midi Controller; 32=CC#82 Midi Controller; 33=CC#83 Midi Controller; 34=CC#84 Midi Controller; 35=CC#85 Midi Controller; 36=CC#86 Midi Controller; 37=CC#87 Midi Controller; 38=CC#88 Midi Controller; 39=CC#89 Midi Controller; 3A=CC#90 Midi Controller; 3B=CC#91 Midi Controller; 3C=CC#92 Midi Controller; 3D=CC#93 Midi Controller; 3E=CC#94 Midi Controller; 3F=CC#95 Midi Controller |
| `00 02 00 08` | 4173 | MIDI SETTING / EXP Pedal OUT | 00=Off; 01=CC#01 Midi Controller; 02=CC#02 Midi Controller; 03=CC#03 Midi Controller; 04=CC#04 Midi Controller; 05=CC#05 Midi Controller; 06=CC#06 Midi Controller; 07=CC#07 Midi Controller; 08=CC#08 Midi Controller; 09=CC#09 Midi Controller; 0A=CC#10 Midi Controller; 0B=CC#11 Midi Controller; 0C=CC#12 Midi Controller; 0D=CC#13 Midi Controller; 0E=CC#14 Midi Controller; 0F=CC#15 Midi Controller; 10=CC#16 Midi Controller; 11=CC#17 Midi Controller; 12=CC#18 Midi Controller; 13=CC#19 Midi Controller; 14=CC#20 Midi Controller; 15=CC#21 Midi Controller; 16=CC#22 Midi Controller; 17=CC#23 Midi Controller; 18=CC#24 Midi Controller; 19=CC#25 Midi Controller; 1A=CC#26 Midi Controller; 1B=CC#27 Midi Controller; 1C=CC#28 Midi Controller; 1D=CC#29 Midi Controller; 1E=CC#30 Midi Controller; 1F=CC#31 Midi Controller; 20=CC#64 Midi Controller; 21=CC#65 Midi Controller; 22=CC#66 Midi Controller; 23=CC#67 Midi Controller; 24=CC#68 Midi Controller; 25=CC#69 Midi Controller; 26=CC#70 Midi Controller; 27=CC#71 Midi Controller; 28=CC#72 Midi Controller; 29=CC#73 Midi Controller; 2A=CC#74 Midi Controller; 2B=CC#75 Midi Controller; 2C=CC#76 Midi Controller; 2D=CC#77 Midi Controller; 2E=CC#78 Midi Controller; 2F=CC#79 Midi Controller; 30=CC#80 Midi Controller; 31=CC#81 Midi Controller; 32=CC#82 Midi Controller; 33=CC#83 Midi Controller; 34=CC#84 Midi Controller; 35=CC#85 Midi Controller; 36=CC#86 Midi Controller; 37=CC#87 Midi Controller; 38=CC#88 Midi Controller; 39=CC#89 Midi Controller; 3A=CC#90 Midi Controller; 3B=CC#91 Midi Controller; 3C=CC#92 Midi Controller; 3D=CC#93 Midi Controller; 3E=CC#94 Midi Controller; 3F=CC#95 Midi Controller |
| `00 02 00 09` | 4239 | MIDI SETTING / EXP Pedal SW OUT | 00=Off; 01=CC#01 Midi Controller; 02=CC#02 Midi Controller; 03=CC#03 Midi Controller; 04=CC#04 Midi Controller; 05=CC#05 Midi Controller; 06=CC#06 Midi Controller; 07=CC#07 Midi Controller; 08=CC#08 Midi Controller; 09=CC#09 Midi Controller; 0A=CC#10 Midi Controller; 0B=CC#11 Midi Controller; 0C=CC#12 Midi Controller; 0D=CC#13 Midi Controller; 0E=CC#14 Midi Controller; 0F=CC#15 Midi Controller; 10=CC#16 Midi Controller; 11=CC#17 Midi Controller; 12=CC#18 Midi Controller; 13=CC#19 Midi Controller; 14=CC#20 Midi Controller; 15=CC#21 Midi Controller; 16=CC#22 Midi Controller; 17=CC#23 Midi Controller; 18=CC#24 Midi Controller; 19=CC#25 Midi Controller; 1A=CC#26 Midi Controller; 1B=CC#27 Midi Controller; 1C=CC#28 Midi Controller; 1D=CC#29 Midi Controller; 1E=CC#30 Midi Controller; 1F=CC#31 Midi Controller; 20=CC#64 Midi Controller; 21=CC#65 Midi Controller; 22=CC#66 Midi Controller; 23=CC#67 Midi Controller; 24=CC#68 Midi Controller; 25=CC#69 Midi Controller; 26=CC#70 Midi Controller; 27=CC#71 Midi Controller; 28=CC#72 Midi Controller; 29=CC#73 Midi Controller; 2A=CC#74 Midi Controller; 2B=CC#75 Midi Controller; 2C=CC#76 Midi Controller; 2D=CC#77 Midi Controller; 2E=CC#78 Midi Controller; 2F=CC#79 Midi Controller; 30=CC#80 Midi Controller; 31=CC#81 Midi Controller; 32=CC#82 Midi Controller; 33=CC#83 Midi Controller; 34=CC#84 Midi Controller; 35=CC#85 Midi Controller; 36=CC#86 Midi Controller; 37=CC#87 Midi Controller; 38=CC#88 Midi Controller; 39=CC#89 Midi Controller; 3A=CC#90 Midi Controller; 3B=CC#91 Midi Controller; 3C=CC#92 Midi Controller; 3D=CC#93 Midi Controller; 3E=CC#94 Midi Controller; 3F=CC#95 Midi Controller |
| `00 02 00 0A` | 4305 | MIDI SETTING / Sub CTL 1 OUT | 00=Off; 01=CC#01 Midi Controller; 02=CC#02 Midi Controller; 03=CC#03 Midi Controller; 04=CC#04 Midi Controller; 05=CC#05 Midi Controller; 06=CC#06 Midi Controller; 07=CC#07 Midi Controller; 08=CC#08 Midi Controller; 09=CC#09 Midi Controller; 0A=CC#10 Midi Controller; 0B=CC#11 Midi Controller; 0C=CC#12 Midi Controller; 0D=CC#13 Midi Controller; 0E=CC#14 Midi Controller; 0F=CC#15 Midi Controller; 10=CC#16 Midi Controller; 11=CC#17 Midi Controller; 12=CC#18 Midi Controller; 13=CC#19 Midi Controller; 14=CC#20 Midi Controller; 15=CC#21 Midi Controller; 16=CC#22 Midi Controller; 17=CC#23 Midi Controller; 18=CC#24 Midi Controller; 19=CC#25 Midi Controller; 1A=CC#26 Midi Controller; 1B=CC#27 Midi Controller; 1C=CC#28 Midi Controller; 1D=CC#29 Midi Controller; 1E=CC#30 Midi Controller; 1F=CC#31 Midi Controller; 20=CC#64 Midi Controller; 21=CC#65 Midi Controller; 22=CC#66 Midi Controller; 23=CC#67 Midi Controller; 24=CC#68 Midi Controller; 25=CC#69 Midi Controller; 26=CC#70 Midi Controller; 27=CC#71 Midi Controller; 28=CC#72 Midi Controller; 29=CC#73 Midi Controller; 2A=CC#74 Midi Controller; 2B=CC#75 Midi Controller; 2C=CC#76 Midi Controller; 2D=CC#77 Midi Controller; 2E=CC#78 Midi Controller; 2F=CC#79 Midi Controller; 30=CC#80 Midi Controller; 31=CC#81 Midi Controller; 32=CC#82 Midi Controller; 33=CC#83 Midi Controller; 34=CC#84 Midi Controller; 35=CC#85 Midi Controller; 36=CC#86 Midi Controller; 37=CC#87 Midi Controller; 38=CC#88 Midi Controller; 39=CC#89 Midi Controller; 3A=CC#90 Midi Controller; 3B=CC#91 Midi Controller; 3C=CC#92 Midi Controller; 3D=CC#93 Midi Controller; 3E=CC#94 Midi Controller; 3F=CC#95 Midi Controller |
| `00 02 00 0B` | 4371 | MIDI SETTING / Sub CTL 2 OUT | 00=Off; 01=CC#01 Midi Controller; 02=CC#02 Midi Controller; 03=CC#03 Midi Controller; 04=CC#04 Midi Controller; 05=CC#05 Midi Controller; 06=CC#06 Midi Controller; 07=CC#07 Midi Controller; 08=CC#08 Midi Controller; 09=CC#09 Midi Controller; 0A=CC#10 Midi Controller; 0B=CC#11 Midi Controller; 0C=CC#12 Midi Controller; 0D=CC#13 Midi Controller; 0E=CC#14 Midi Controller; 0F=CC#15 Midi Controller; 10=CC#16 Midi Controller; 11=CC#17 Midi Controller; 12=CC#18 Midi Controller; 13=CC#19 Midi Controller; 14=CC#20 Midi Controller; 15=CC#21 Midi Controller; 16=CC#22 Midi Controller; 17=CC#23 Midi Controller; 18=CC#24 Midi Controller; 19=CC#25 Midi Controller; 1A=CC#26 Midi Controller; 1B=CC#27 Midi Controller; 1C=CC#28 Midi Controller; 1D=CC#29 Midi Controller; 1E=CC#30 Midi Controller; 1F=CC#31 Midi Controller; 20=CC#64 Midi Controller; 21=CC#65 Midi Controller; 22=CC#66 Midi Controller; 23=CC#67 Midi Controller; 24=CC#68 Midi Controller; 25=CC#69 Midi Controller; 26=CC#70 Midi Controller; 27=CC#71 Midi Controller; 28=CC#72 Midi Controller; 29=CC#73 Midi Controller; 2A=CC#74 Midi Controller; 2B=CC#75 Midi Controller; 2C=CC#76 Midi Controller; 2D=CC#77 Midi Controller; 2E=CC#78 Midi Controller; 2F=CC#79 Midi Controller; 30=CC#80 Midi Controller; 31=CC#81 Midi Controller; 32=CC#82 Midi Controller; 33=CC#83 Midi Controller; 34=CC#84 Midi Controller; 35=CC#85 Midi Controller; 36=CC#86 Midi Controller; 37=CC#87 Midi Controller; 38=CC#88 Midi Controller; 39=CC#89 Midi Controller; 3A=CC#90 Midi Controller; 3B=CC#91 Midi Controller; 3C=CC#92 Midi Controller; 3D=CC#93 Midi Controller; 3E=CC#94 Midi Controller; 3F=CC#95 Midi Controller |
| `00 02 00 0C` | 4437 | MIDI SETTING / Sub EXP Pedal OUT | 00=Off; 01=CC#01 Midi Controller; 02=CC#02 Midi Controller; 03=CC#03 Midi Controller; 04=CC#04 Midi Controller; 05=CC#05 Midi Controller; 06=CC#06 Midi Controller; 07=CC#07 Midi Controller; 08=CC#08 Midi Controller; 09=CC#09 Midi Controller; 0A=CC#10 Midi Controller; 0B=CC#11 Midi Controller; 0C=CC#12 Midi Controller; 0D=CC#13 Midi Controller; 0E=CC#14 Midi Controller; 0F=CC#15 Midi Controller; 10=CC#16 Midi Controller; 11=CC#17 Midi Controller; 12=CC#18 Midi Controller; 13=CC#19 Midi Controller; 14=CC#20 Midi Controller; 15=CC#21 Midi Controller; 16=CC#22 Midi Controller; 17=CC#23 Midi Controller; 18=CC#24 Midi Controller; 19=CC#25 Midi Controller; 1A=CC#26 Midi Controller; 1B=CC#27 Midi Controller; 1C=CC#28 Midi Controller; 1D=CC#29 Midi Controller; 1E=CC#30 Midi Controller; 1F=CC#31 Midi Controller; 20=CC#64 Midi Controller; 21=CC#65 Midi Controller; 22=CC#66 Midi Controller; 23=CC#67 Midi Controller; 24=CC#68 Midi Controller; 25=CC#69 Midi Controller; 26=CC#70 Midi Controller; 27=CC#71 Midi Controller; 28=CC#72 Midi Controller; 29=CC#73 Midi Controller; 2A=CC#74 Midi Controller; 2B=CC#75 Midi Controller; 2C=CC#76 Midi Controller; 2D=CC#77 Midi Controller; 2E=CC#78 Midi Controller; 2F=CC#79 Midi Controller; 30=CC#80 Midi Controller; 31=CC#81 Midi Controller; 32=CC#82 Midi Controller; 33=CC#83 Midi Controller; 34=CC#84 Midi Controller; 35=CC#85 Midi Controller; 36=CC#86 Midi Controller; 37=CC#87 Midi Controller; 38=CC#88 Midi Controller; 39=CC#89 Midi Controller; 3A=CC#90 Midi Controller; 3B=CC#91 Midi Controller; 3C=CC#92 Midi Controller; 3D=CC#93 Midi Controller; 3E=CC#94 Midi Controller; 3F=CC#95 Midi Controller |
| `00 02 00 0D` | 4503 | MIDI SETTING / Map Select | 00=Fixed; 01=Programmable |
| `00 02 00 0E` | 4507 | MIDI SETTING / Midi Out Select | 00=Both; 01=USB only |

---

## 8. Contradições e pontos em aberto

| # | Assunto | S1 (FxFloorBoard) | S2 (Open GT-1) / oficial | Avaliação |
|---|---|---|---|---|
| 1 | IDs dos blocos da cadeia (§4) | `midi.xml` 12555–12576 (FV=1, OD=2, PDL=5, DD=6, FX2=7, LP=11, NS_1=12, CH_A=13, FX1=15) | `gt1.js` BLOCKS (S/R=1, PREAMP A=2, FX1=5, FX2=6, DELAY=7, PEDAL=11, FV=12, NS=13, OD/DS=15) | Os `.tsl` reais fazem mais sentido lidos com S2. **Testar no hardware.** |
| 2 | Número de memórias de usuário | 200 (`globalVariables.h:51-53`) | 99 (S3 p. 4 e p. 12; S2 `gt1.js`) | Usar 99 |
| 3 | Tamanho do patch | 17 × 128 bytes até `60 00 10 7F` (`globalVariables.h:63`) | Até `60 00 11 19`; o BTS escreve `11 00`–`11 3F` (`protocol.md`, `gt1.js`) | O bloco `11` não está mapeado: **NÃO ENCONTRADO** |
| 4 | Número do patch em `00 01 00 00` | Começa em 1; `>127 → hi=01, lo=n-127` (`SysxIO.cpp:865-869`) | Começa em 0; hi·128+lo; 0–98 = U, 99–197 = P | Preferir S2 (marcado "verified") |
| 5 | Offsets do PHASER do FX2 | `midi.xml` (11116 em diante): Type em `05 01`, Rate `05 02`, … Direct `05 08`. `sysxWriter.cpp:1278-1285`: `fx2_phaser_type` em `05 00`, `fx2_phaser_rate` em `05 01`, … (deslocado em 1, e sem `direct_mix`) | O BTS não escreve `05 00` (o chunk começa em `05 01`) | O `midi.xml` está certo e o `sysxWriter` do S1 está deslocado em 1. Isso também bate com o layout espelhado do FX1, em que o phaser começa em `02 75` nas duas estruturas. |
| 6 | FOOT VOLUME | `midi.xml` 12083–12095: Curve `06 30`, Vol Min `06 31`, Vol Max `06 32`, Level `06 33` (o `stompbox_fv.cpp:45-47` usa `31`, `32`, `33`). `sysxWriter.cpp:1411-1414`: level `06 33`, min `06 34`, max `06 35`, curve `06 36` | O chunk do BTS cobre as duas versões | **NÃO RESOLVIDO** (só Level `06 33` é consenso) |
| 7 | Lista de tipos do PREAMP | Bloco A (00 51): 27 tipos, sem Custom; bloco B (01 01): 28, com Custom em `19` | S2: 27 tipos, mais um subtipo CUSTOM | Valor do Custom: **NÃO RESOLVIDO** |
| 8 | Tipos do COMP | 7 | S2: 8 (+ STEREO COMP) | O 8º valor (`07`) é provável, mas só tem uma fonte |
| 9 | Moldura da resposta ao RQ1 | Offsets fixos que sugerem DT1 de ~241 bytes (`bankTreeList.cpp:286-335`) | "up to 128 data bytes each" | Remontar pelo endereço; não supor tamanho |
| 10 | Quantidade de ASSIGNs | 8 (`midi.xml`; exportação de 7 e 8 comentada) | S4 p. 17: título "ASSIGN 1–6", texto "eight sets"; o chunk do BTS cobre até `0A 30` | Provavelmente 8; confirmar |
| 11 | Model ID no `midi.xml` | Cabeçalho `00 00 60` (linhas 22–30) | Hardware: `00 00 00 30` | Não é contradição real: formato interno do S1, trocado em `midiIO.cpp:501` |
| 12 | Texto do usuário em `60 00 0B`–`0F` | O S1 grava texto nesses blocos | O BTS nunca escreve lá | Não escrever lá até testar |

---

## 9. Formato `.tsl` (BOSS TONE STUDIO, GT-1)

Observado em arquivos reais (S5) e no `default.tsl` do S1:

```
{
  "device": "GT-1",
  "version": "1.0.0",
  "liveSetData": { "url", "orderNumber", "path", "name", "image", "id" },
  "patchList": [
    {
      "params": { <1040 chaves>: int, ...,
                  "chainParams": { "position1".."position20": int, "positionList": [20 ints] },
                  "patchname": "string", "patchCategoryName": null },
      "orderNumber", "patchNo", "logPatchName", "id", "tcPatch", "patchID", "liveSetId",
      "note", "category", "category2", "name"
    }, ...
  ]
}
```

- Cada chave numérica guarda o **valor bruto do byte**, em decimal (ex.: `patch_name1: 66` = 'B'; `od_ds_drive` 0–120).
- Parâmetros de 2 bytes aparecem três vezes: `<chave>` (valor completo = hi·128+lo), `<chave>_h` e `<chave>_l` (ex.: `delay_delay_time`, `master_bpm`, `reverb_pre_delay`).
- O mapa chave → endereço é a coluna "Chave TSL" da §6. Ressalvas: §8, itens 5 e 6, e as 36 chaves sem offset (§6.1).
- O nome do patch aparece em `patch_name1..16` (bytes) e em `patchname` / `name` (string).
- A categoria vai em `category` (string). No S1, ela é lida de `60 00 07 0F` (`sysxWriter.cpp:1840-1846`).
- O S2 lê os offsets do próprio BTS (`TemporaryParams.setData`) e não os publica. Uma segunda fonte para a tabela só existe se alguém rodar essa extração (ferramentas em `tools/` do S2).

---

## 10. Testes sugeridos no hardware (não executados)

1. Ler `60 00 07 20` (20 bytes) com um patch cuja ordem aparece na tela MEMORY EDIT e decidir entre S1 e S2 (§4).
2. Ligar o modo editor (`7F 00 00 01` = `01`), ler `00 01 00 00` (2 bytes) com U01 ativo e depois com P01 ativo (resultado esperado pelo S2: `00 00` e `00 63`).
3. RQ1 `10 62 00 00` (U99) e `10 63 00 00` (índice 99), 16 bytes, para confirmar o limite de 99.
4. RQ1 `60 00 11 00`, tamanho `00 00 00 20`, para ver o que existe no bloco `11`.
5. Mudar no aparelho o phaser do FX2 e o FOOT VOLUME (curve/min/max) e ler `60 00 05 00`–`08` e `60 00 06 30`–`36` (§8, itens 5 e 6).
6. Antes de qualquer escrita, guardar um backup do patch de destino.

---

## Apêndice A. Lista de alvos dos ASSIGNs (S1 `midi.xml`)

Os 8 ASSIGNs (`08 31`, `08 51`, `08 71`, `09 11`, `09 31`, `09 51`, `09 71`, `0A 11`) têm listas idênticas (mesmo hash
calculado sobre o XML). Valor de 2 bytes (`hi lo`), valor = hi·128+lo. Confiança média: lista do S1, não comparada
com o BTS.

Fonte: midi.xml linha 13552 (Assign-1 Target, 60 00 08 31–32).

| hi | lo | valor (hi·128+lo) | alvo |
|---|---|---|---|
| 00 | 00 | 0 | FX1: Off/On |
| 00 | 01 | 1 | FX1: Type |
| 00 | 02 | 2 | FX1: Adv-Comp Type |
| 00 | 03 | 3 | FX1: Adv-Comp Sustain |
| 00 | 04 | 4 | FX1: Adv-Comp Attack |
| 00 | 05 | 5 | FX1: Adv-Comp Tone |
| 00 | 06 | 6 | FX1: Adv-Comp Level |
| 00 | 07 | 7 | FX1: Limiter Type |
| 00 | 08 | 8 | FX1: Limiter Attack |
| 00 | 09 | 9 | FX1: Limiter Threshold |
| 00 | 0A | 10 | FX1: Limiter Ratio |
| 00 | 0B | 11 | FX1: Limiter Release |
| 00 | 0C | 12 | FX1: Limiter Level |
| 00 | 0D | 13 | FX1: T-Wah Mode |
| 00 | 0E | 14 | FX1: T-Wah Polarity |
| 00 | 0F | 15 | FX1: T-Wah Sens |
| 00 | 10 | 16 | FX1: T-Wah Frequency |
| 00 | 11 | 17 | FX1: T-Wah Peak |
| 00 | 12 | 18 | FX1: T-Wah Effect Level |
| 00 | 13 | 19 | FX1: Graphic-EQ 100Hz |
| 00 | 14 | 20 | FX1: Graphic-EQ 200Hz |
| 00 | 15 | 21 | FX1: Graphic-EQ 400Hz |
| 00 | 16 | 22 | FX1: Graphic-EQ 800Hz |
| 00 | 17 | 23 | FX1: Graphic-EQ 1.6kHz |
| 00 | 18 | 24 | FX1: Graphic-EQ 3.2kHz |
| 00 | 19 | 25 | FX1: Graphic-EQ 6.4kHz |
| 00 | 1A | 26 | FX1: Graphic-EQ Level |
| 00 | 1B | 27 | FX1: Para-EQ Low Gain |
| 00 | 1C | 28 | FX1: Para-EQ Low-Mid Freq |
| 00 | 1D | 29 | FX1: Para-EQ Low-Mid Q |
| 00 | 1E | 30 | FX1: Para-EQ Low-Mid Gain |
| 00 | 1F | 31 | FX1: Para-EQ Hi-Mid Freq |
| 00 | 20 | 32 | FX1: Para-EQ Hi-Mid Q |
| 00 | 21 | 33 | FX1: Para-EQ High-Mid Gain |
| 00 | 22 | 34 | FX1: Para-EQ High Gain |
| 00 | 23 | 35 | FX1: Para-EQ Level |
| 00 | 24 | 36 | FX1: Tone-Mod Type |
| 00 | 25 | 37 | FX1: Tone-Mod Resonance |
| 00 | 26 | 38 | FX1: Tone-Mod Low |
| 00 | 27 | 39 | FX1: Tone-Mod High |
| 00 | 28 | 40 | FX1: Tone-Mod Level |
| 00 | 29 | 41 | FX1: Guitar-Sim Type |
| 00 | 2A | 42 | FX1: Guitar-Sim Low |
| 00 | 2B | 43 | FX1: Guitar-Sim High |
| 00 | 2C | 44 | FX1: Guitar-Sim Body |
| 00 | 2D | 45 | FX1: Guitar-Sim Level |
| 00 | 2E | 46 | FX1: AC-Sim Body |
| 00 | 2F | 47 | FX1: AC-Sim Low |
| 00 | 30 | 48 | FX1: AC-Sim High |
| 00 | 31 | 49 | FX1: AC-Sim Level |
| 00 | 32 | 50 | FX1: Slow-Gear Sens |
| 00 | 33 | 51 | FX1: Slow-Gear RiseTime |
| 00 | 34 | 52 | FX1: Slow-Gear Level |
| 00 | 35 | 53 | FX1: Octaver -2 |
| 00 | 36 | 54 | FX1: Octaver -1 |
| 00 | 37 | 55 | FX1: Octaver Direct Level |
| 00 | 38 | 56 | FX1:  Pitch-S Pitch |
| 00 | 39 | 57 | FX1: Pitch-S Pitch Fine |
| 00 | 3A | 58 | FX1: Pitch-S Pitch Pre Dly |
| 00 | 3B | 59 | FX1: Pitch-S Pitch Level |
| 00 | 3C | 60 | FX1: Pitch-S Pitch Feedback |
| 00 | 3D | 61 | FX1: Pitch-S Direct Level |
| 00 | 3E | 62 | FX1: Harmonist Harmony |
| 00 | 3F | 63 | FX1: Harmonist PreDly |
| 00 | 40 | 64 | FX1: Harmonist Harmonist Level |
| 00 | 41 | 65 | FX1: Harmonist Feedback |
| 00 | 42 | 66 | FX1: Harmonist Direct Level |
| 00 | 43 | 67 | FX1: OverTone Lower Level |
| 00 | 44 | 68 | FX1: OverTone Upper Level |
| 00 | 45 | 69 | FX1: OverTone Direct Mix |
| 00 | 46 | 70 | FX1: OverTone Detune |
| 00 | 47 | 71 | FX1: OverTone Tone |
| 00 | 48 | 72 | FX1: Feedbacker Depth |
| 00 | 49 | 73 | FX1: Feedbacker Trigger |
| 00 | 4A | 74 | FX1: Acoustic-Pro Type |
| 00 | 4B | 75 | FX1: Acoustic-Pro Bass |
| 00 | 4C | 76 | FX1: Acoustic-Pro Middle |
| 00 | 4D | 77 | FX1: Acoustic-Pro Treble |
| 00 | 4E | 78 | FX1: Acoustic-Pro Presence |
| 00 | 4F | 79 | FX1: Acoustic-Pro Level |
| 00 | 50 | 80 | FX1: Phaser Type |
| 00 | 51 | 81 | FX1: Phaser Rate |
| 00 | 52 | 82 | FX1: Phaser Depth |
| 00 | 53 | 83 | FX1: Phaser Manual |
| 00 | 54 | 84 | FX1: Phaser Resonance |
| 00 | 55 | 85 | FX1: Phaser Effect Level |
| 00 | 56 | 86 | FX1: Flanger Rate |
| 00 | 57 | 87 | FX1: Flanger Depth |
| 00 | 58 | 88 | FX1: Flanger Manual |
| 00 | 59 | 89 | FX1: Flanger Resonance |
| 00 | 5A | 90 | FX1: Flanger Low Cut |
| 00 | 5B | 91 | FX1: Flanger Effect Level |
| 00 | 5C | 92 | FX1: Tremolo Wave Shape |
| 00 | 5D | 93 | FX1: Tremolo Rate |
| 00 | 5E | 94 | FX1: Tremolo Depth |
| 00 | 5F | 95 | FX1: Tremolo Level |
| 00 | 60 | 96 | FX1: Rotary Speed Select |
| 00 | 61 | 97 | FX1: Rotary Rate Slow |
| 00 | 62 | 98 | FX1: Rotary Rate Fast |
| 00 | 63 | 99 | FX1: Rotary Transition |
| 00 | 64 | 100 | FX1: Rotary Balance |
| 00 | 65 | 101 | FX1: Rotary Level |
| 00 | 66 | 102 | FX1: Uni-Vibe Rate |
| 00 | 67 | 103 | FX1: Uni-Vibe Depth |
| 00 | 68 | 104 | FX1: Uni-Vibe Level |
| 00 | 69 | 105 | FX1: Vibrato Rate |
| 00 | 6A | 106 | FX1: Vibrato Depth |
| 00 | 6B | 107 | FX1: Vibrato Trigger |
| 00 | 6C | 108 | FX1: Vibrato RiseTime |
| 00 | 6D | 109 | FX1: Vibrato Level |
| 00 | 6E | 110 | FX1: Chorus Rate |
| 00 | 6F | 111 | FX1: Chorus Depth |
| 00 | 70 | 112 | FX1: Chorus Level |
| 00 | 71 | 113 | FX1: Chorus Mode |
| 00 | 72 | 114 | FX1: Chorus Low Cut |
| 00 | 73 | 115 | FX1: Chorus High Cut |
| 00 | 74 | 116 | FX1: SDD Type |
| 00 | 75 | 117 | FX1: SDD Delay Time |
| 00 | 76 | 118 | FX1: SDD Feedback |
| 00 | 77 | 119 | FX1: SDD High Cut |
| 00 | 78 | 120 | FX1: SDD Effect Level |
| 00 | 79 | 121 | FX1: SDD Direct Mix |
| 00 | 7A | 122 | FX1: SDD Tap Time |
| 00 | 7B | 123 | OD: On/Off |
| 00 | 7C | 124 | OD: Type |
| 00 | 7D | 125 | OD: Drive |
| 00 | 7E | 126 | OD: Bottom Level |
| 00 | 7F | 127 | OD: Tone |
| 01 | 00 | 128 | OD: Effect Level |
| 01 | 01 | 129 | OD: Direct Mix |
| 01 | 02 | 130 | PRE: On/Off |
| 01 | 03 | 131 | PRE_Amp: Type |
| 01 | 04 | 132 | PRE_Amp: Gain |
| 01 | 05 | 133 | PRE_Amp: Level |
| 01 | 06 | 134 | PRE_Amp: Bass |
| 01 | 07 | 135 | PRE_Amp: Middle |
| 01 | 08 | 136 | PRE_Amp: Treble |
| 01 | 09 | 137 | PRE_Amp: Presence |
| 01 | 0A | 138 | PRE_Amp: Bright |
| 01 | 0B | 139 | PRE_Amp: Speaker Type |
| 01 | 0C | 140 | FX2: Off/On |
| 01 | 0D | 141 | FX2: Type |
| 01 | 0E | 142 | FX2: Adv-Comp Type |
| 01 | 0F | 143 | FX2: Adv-Comp Sustain |
| 01 | 10 | 144 | FX2: Adv-Comp Attack |
| 01 | 11 | 145 | FX2: Adv-Comp Tone |
| 01 | 12 | 146 | FX2: Adv-Comp Level |
| 01 | 13 | 147 | FX2: Limiter Type |
| 01 | 14 | 148 | FX2: Limiter Attack |
| 01 | 15 | 149 | FX2: Limiter Threshold |
| 01 | 16 | 150 | FX2: Limiter Ratio |
| 01 | 17 | 151 | FX2: Limiter Release |
| 01 | 18 | 152 | FX2: Limiter Level |
| 01 | 19 | 153 | FX2: T-Wah Mode |
| 01 | 1A | 154 | FX2: T-Wah Polarity |
| 01 | 1B | 155 | FX2: T-Wah Sens |
| 01 | 1C | 156 | FX2: T-Wah Frequency |
| 01 | 1D | 157 | FX2: T-Wah Peak |
| 01 | 1E | 158 | FX2: T-Wah Effect Level |
| 01 | 1F | 159 | FX2: Graphic-EQ 100Hz |
| 01 | 20 | 160 | FX2: Graphic-EQ 200Hz |
| 01 | 21 | 161 | FX2: Graphic-EQ 400Hz |
| 01 | 22 | 162 | FX2: Graphic-EQ 800Hz |
| 01 | 23 | 163 | FX2: Graphic-EQ 1.6kHz |
| 01 | 24 | 164 | FX2: Graphic-EQ 3.2kHz |
| 01 | 25 | 165 | FX2: Graphic-EQ 6.4kHz |
| 01 | 26 | 166 | FX2: Graphic-EQ Level |
| 01 | 27 | 167 | FX2: Para-EQ Low Gain |
| 01 | 28 | 168 | FX2: Para-EQ Low-Mid Freq |
| 01 | 29 | 169 | FX2: Para-EQ Low-Mid Q |
| 01 | 2A | 170 | FX2: Para-EQ Low-Mid Gain |
| 01 | 2B | 171 | FX2: Para-EQ Hi-Mid Freq |
| 01 | 2C | 172 | FX2: Para-EQ Hi-Mid Q |
| 01 | 2D | 173 | FX2: Para-EQ High-Mid Gain |
| 01 | 2E | 174 | FX2: Para-EQ High Gain |
| 01 | 2F | 175 | FX2: Para-EQ Level |
| 01 | 30 | 176 | FX2: Tone-Mod Type |
| 01 | 31 | 177 | FX2: Tone-Mod Resonance |
| 01 | 32 | 178 | FX2: Tone-Mod Low |
| 01 | 33 | 179 | FX2: Tone-Mod High |
| 01 | 34 | 180 | FX2: Tone-Mod Level |
| 01 | 35 | 181 | FX2: Guitar-Sim Type |
| 01 | 36 | 182 | FX2: Guitar-Sim Low |
| 01 | 37 | 183 | FX2: Guitar-Sim High |
| 01 | 38 | 184 | FX2: Guitar-Sim Body |
| 01 | 39 | 185 | FX2: Guitar-Sim Level |
| 01 | 3A | 186 | FX2: AC-Sim Body |
| 01 | 3B | 187 | FX2: AC-Sim Low |
| 01 | 3C | 188 | FX2: AC-Sim High |
| 01 | 3D | 189 | FX2: AC-Sim Level |
| 01 | 3E | 190 | FX2: Slow-Gear Sens |
| 01 | 3F | 191 | FX2: Slow-Gear RiseTime |
| 01 | 40 | 192 | FX2: Slow-Gear Level |
| 01 | 41 | 193 | FX2: Octaver -2 |
| 01 | 42 | 194 | FX2: Octaver -1 |
| 01 | 43 | 195 | FX2: Octaver Direct Level |
| 01 | 44 | 196 | FX2:  Pitch-S Pitch |
| 01 | 45 | 197 | FX2: Pitch-S Pitch Fine |
| 01 | 46 | 198 | FX2: Pitch-S Pitch Pre Dly |
| 01 | 47 | 199 | FX2: Pitch-S Pitch Level |
| 01 | 48 | 200 | FX2: Pitch-S Pitch Feedback |
| 01 | 49 | 201 | FX2: Pitch-S Direct Level |
| 01 | 4A | 202 | FX2: Harmonist Harmony |
| 01 | 4B | 203 | FX2: Harmonist PreDly |
| 01 | 4C | 204 | FX2: Harmonist Harmonist Level |
| 01 | 4D | 205 | FX2: Harmonist Feedback |
| 01 | 4E | 206 | FX2: Harmonist Direct Level |
| 01 | 4F | 207 | FX2: OverTone Lower Level |
| 01 | 50 | 208 | FX2: OverTone Upper Level |
| 01 | 51 | 209 | FX2: OverTone Direct Mix |
| 01 | 52 | 210 | FX2: OverTone Detune |
| 01 | 53 | 211 | FX2: OverTone Tone |
| 01 | 54 | 212 | FX2: Feedbacker Depth |
| 01 | 55 | 213 | FX2: Feedbacker Trigger |
| 01 | 56 | 214 | FX2: Acoustic-Pro Type |
| 01 | 57 | 215 | FX2: Acoustic-Pro Bass |
| 01 | 58 | 216 | FX2: Acoustic-Pro Middle |
| 01 | 59 | 217 | FX2: Acoustic-Pro Treble |
| 01 | 5A | 218 | FX2: Acoustic-Pro Presence |
| 01 | 5B | 219 | FX2: Acoustic-Pro Level |
| 01 | 5C | 220 | FX2: Phaser Type |
| 01 | 5D | 221 | FX2: Phaser Rate |
| 01 | 5E | 222 | FX2: Phaser Depth |
| 01 | 5F | 223 | FX2: Phaser Manual |
| 01 | 60 | 224 | FX2: Phaser Resonance |
| 01 | 61 | 225 | FX2: Phaser Effect Level |
| 01 | 62 | 226 | FX2: Flanger Rate |
| 01 | 63 | 227 | FX2: Flanger Depth |
| 01 | 64 | 228 | FX2: Flanger Manual |
| 01 | 65 | 229 | FX2: Flanger Resonance |
| 01 | 66 | 230 | FX2: Flanger Low Cut |
| 01 | 67 | 231 | FX2: Flanger Effect Level |
| 01 | 68 | 232 | FX2: Tremolo Wave Shape |
| 01 | 69 | 233 | FX2: Tremolo Rate |
| 01 | 6A | 234 | FX2: Tremolo Depth |
| 01 | 6B | 235 | FX2: Tremolo Level |
| 01 | 6C | 236 | FX2: Rotary Speed Select |
| 01 | 6D | 237 | FX2: Rotary Rate Slow |
| 01 | 6E | 238 | FX2: Rotary Rate Fast |
| 01 | 6F | 239 | FX2: Rotary Transition |
| 01 | 70 | 240 | FX2: Rotary Balance |
| 01 | 71 | 241 | FX2: Rotary Level |
| 01 | 72 | 242 | FX2: Uni-Vibe Rate |
| 01 | 73 | 243 | FX2: Uni-Vibe Depth |
| 01 | 74 | 244 | FX2: Uni-Vibe Level |
| 01 | 75 | 245 | FX2: Vibrato Rate |
| 01 | 76 | 246 | FX2: Vibrato Depth |
| 01 | 77 | 247 | FX2: Vibrato Trigger |
| 01 | 78 | 248 | FX2: Vibrato RiseTime |
| 01 | 79 | 249 | FX2: Vibrato Level |
| 01 | 7A | 250 | FX2: Chorus Rate |
| 01 | 7B | 251 | FX2: Chorus Depth |
| 01 | 7C | 252 | FX2: Chorus Level |
| 01 | 7D | 253 | FX2: Chorus Mode |
| 01 | 7E | 254 | FX2: Chorus Low Cut |
| 01 | 7F | 255 | FX2: Chorus High Cut |
| 02 | 00 | 256 | FX2: SDD Type |
| 02 | 01 | 257 | FX2: SDD Delay Time |
| 02 | 02 | 258 | FX2: SDD Feedback |
| 02 | 03 | 259 | FX2: SDD High Cut |
| 02 | 04 | 260 | FX2: SDD Effect Level |
| 02 | 05 | 261 | FX2: SDD Direct Mix |
| 02 | 06 | 262 | FX2: SDD Tap Time |
| 02 | 07 | 263 | DD: On/Off |
| 02 | 08 | 264 | DD: Type |
| 02 | 09 | 265 | DD: Delay Time |
| 02 | 0A | 266 | DD: Feedback |
| 02 | 0B | 267 | DD: High Cut |
| 02 | 0C | 268 | DD: Effect Level |
| 02 | 0D | 269 | DD: Pan Tap Time |
| 02 | 0E | 270 | DD: Modulate Rate |
| 02 | 0F | 271 | DD: Modulate Depth |
| 02 | 10 | 272 | DD: Tera Time |
| 02 | 11 | 273 | DD: Tera Feedback |
| 02 | 12 | 274 | DD: Tera Tone |
| 02 | 13 | 275 | DD: Tera Effect Level |
| 02 | 14 | 276 | DD: Tera Direct Level |
| 02 | 15 | 277 | DD: Tera Hold |
| 02 | 16 | 278 | Reverb: On/Off |
| 02 | 17 | 279 | Reverb: Type |
| 02 | 18 | 280 | Reverb: Reverb Time |
| 02 | 19 | 281 | Reverb: Low Cut |
| 02 | 1A | 282 | Reverb: High Cut |
| 02 | 1B | 283 | Reverb: Effect Level |
| 02 | 1C | 284 | Reverb: Spring Sens |
| 02 | 1D | 285 | Reverb: Delay Time |
| 02 | 1E | 286 | Reverb: Delay Feedback |
| 02 | 1F | 287 | Reverb: Delay High Cut |
| 02 | 20 | 288 | Reverb: Delay Effect Level |
| 02 | 21 | 289 | Reverb: Delay Direct Level |
| 02 | 22 | 290 | PDL: FV Level |
| 02 | 23 | 291 | PDL FX: On/Off |
| 02 | 24 | 292 | PDL: Type |
| 02 | 25 | 293 | PDL: WAH Effect Level |
| 02 | 26 | 294 | PDL: WAH Pedal Min |
| 02 | 27 | 295 | PDL: WAH Pedal Max |
| 02 | 28 | 296 | PDL: WAH Pdl Position |
| 02 | 29 | 297 | PDL: P-Bend Effect Level |
| 02 | 2A | 298 | PDL: P-Bend Pitch |
| 02 | 2B | 299 | PDL: P-Bend Pdl Position |
| 02 | 2C | 300 | MASTER: Patch Level |
| 02 | 2D | 301 | MASTER: Low Gain |
| 02 | 2E | 302 | MASTER: Mid freq |
| 02 | 2F | 303 | MASTER: Mid Q |
| 02 | 30 | 304 | MASTER: Mid Gain |
| 02 | 31 | 305 | MASTER: High Gain |
| 02 | 32 | 306 | BPM: Master BPM |
| 02 | 33 | 307 | KEY: Master Key |
| 02 | 34 | 308 | TUNER: Tuner Sw |
| 02 | 35 | 309 | - |
| 02 | 36 | 310 | - |
| 02 | 37 | 311 | - |
| 02 | 38 | 312 | - |
| 02 | 39 | 313 | PATCH: Level I + 10 |
| 02 | 3A | 314 | PATCH: Level + 20 |
| 02 | 3B | 315 | PATCH: Level - 10 |
| 02 | 3C | 316 | PATCH: Level - 20 |
