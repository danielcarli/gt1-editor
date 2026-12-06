# GT-1: mapa de protocolo SysEx

Só entra aqui o que tiver **fonte**: captura própria (arquivo em `captures/`), FxFloorBoard (arquivo/linha)
ou documento oficial. Status: `CONFIRMADO` (testado na pedaleira), `FONTE` (documentado, ainda não testado),
`HIPÓTESE`.

## Identificação

| Item | Valor | Status | Fonte |
|---|---|---|---|
| Fabricante | `41` (Roland) | CONFIRMADO | padrão MIDI |
| Device ID | `00` (RQ1 com `10` não responde) | CONFIRMADO | captures/2026-12-06-fase0.md |
| Model ID | `00 00 00 30` | CONFIRMADO | captures/2026-12-06-fase0.md |
| Identity Reply | família `30 03`, membro `00 00`, versão `00 00 00 00` | CONFIRMADO | captures/2026-12-06-fase0.md |
| USB | `0582:01d6`, ALSA "GT-1 MIDI 1" | CONFIRMADO | captura própria |
| RQ1 / DT1 | `11` / `12` | CONFIRMADO (RQ1→DT1) | captures/2026-12-06-fase0.md |

## Áreas de memória

| Área | Endereço base | Tamanho | Status | Fonte |
|---|---|---|---|---|
| Patch temporário | `60 00 00 00` | até `60 00 11 19` (sem bytes em `10 00`–`10 0F`) | CONFIRMADO (leitura) | captures/2026-12-06-patch-memory.md; rascunho §1 |
| Patches de usuário U01–U99 | `10 nn 00 00`, n = 0…98 | igual ao temporário | CONFIRMADO (leitura dos 99) | captures/2026-12-06-patch-memory.md |
| Nome do patch | `+00 00`–`+00 0F` em cada área | 16 bytes ASCII | CONFIRMADO | captures/2026-12-06-fase0.md |
| Número do patch atual | `00 01 00 00` | 2 bytes `hi lo`, hi·128+lo (`00 00` = U01, `00 15` = U22) | CONFIRMADO (leitura e troca de patch em modo editor) | captures/2026-12-06-patch-memory.md; captures/2026-12-06-select-patch.md |
| Cadeia de sinal | `60 00 07 20` | 20 bytes, IDs da fonte S2 | CONFIRMADO (leitura) | PROGRESSO (v0.3); captures/2026-12-06-patch-memory.md |
| Parâmetros | ver `src/data/params.json` | 925 | FONTE; os 925 dentro da faixa num patch real | rascunho §6; captures/2026-12-06-patch-memory.md |
| Sistema | `00 00 xx xx` | — | FONTE | rascunho §7 |

Respostas: DT1 de até 241 bytes de dados (CONFIRMADO).

## Gravação

| Passo | Mensagem | Status | Fonte |
|---|---|---|---|
| Modo editor | DT1 `7F 00 00 01` = `01` (e `00` ao terminar) | FONTE | rascunho §3.1 (S2 "verified", S1) |
| Patch no temporário | DT1 em `60 00 …`, 24 chunks do BTS (último cortado em 26 bytes) | FONTE | rascunho §1.1 |
| Conferir o temporário | RQ1 `60 00 …` depois dos chunks: o que a GT-1 aceitou | implementado | `Gt1Device::writeUserPatch` |
| Gravar no slot | DT1 `7F 00 01 04` = `hi lo` (0 = U01) | **CONFIRMADO** (U01 gravado em 2026-12-06) | captures/2026-12-06-patch-memory.md |
| Conferência | RQ1 do slot e comparação com o temporário aceito (exceto `06 33`) | implementado | `Gt1Device::writeUserPatch` |

A GT-1 **não aceita qualquer valor** no temporário: na primeira gravação, 153 bytes ficaram com o valor anterior (captures/2026-12-06-patch-memory.md).

Regra: só depois de backup do slot (`.tsl` + `.bin`) e confirmação do dono. Patches P nunca são gravados.

### Endereços que respondem com um nome de patch (16 bytes ASCII)

`60 00 00 00` devolveu o nome que estava no visor (TWEED CLEAN): candidato a patch temporário, falta confirmar trocando de patch. `10 00 00 00` e `20 00 00 00` devem ser slots de patch (a confirmar).

| Endereço | Nome lido | Status | Fonte |
|---|---|---|---|
| `10 00 00 00` | `70s US HARD ROCK` | CONFIRMADO (leitura) | captures/2026-12-06-fase0.md |
| `20 00 00 00` | `Hi GAIN STACK` | CONFIRMADO (leitura) | captures/2026-12-06-fase0.md |
| `60 00 00 00` | `TWEED CLEAN` | CONFIRMADO (leitura) | captures/2026-12-06-fase0.md |

## Blocos de efeito

(preencher por bloco: offset, parâmetros, faixa, tipos de enum)
