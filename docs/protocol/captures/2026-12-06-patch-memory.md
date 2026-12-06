# Captura 2026-12-06: memória de patch (só leitura)

GT-1 em `hw:0,0,0`, firmware `00 00 00 00`. Leituras com `amidi` (RQ1), sem nenhum DT1.
O app foi fechado durante a captura, porque ele ocupa a porta.

## Nomes dos 99 patches de usuário

RQ1 `10 nn 00 00`, tamanho `00 00 00 10`, n = 0…98. **Os 99 responderam** com 16 bytes ASCII, de
U01 "70s US HARD ROCK" a U99 "RETRO TREMOLO" (U02 "ROUND & ROUND", U03 "Like a Stone 1", U05 "Dan MS1"…).

## Patch inteiro

| RQ1 | Tamanho pedido | Resposta |
|---|---|---|
| `60 00 00 00` | `00 00 08 00` (1024) | 5 DT1: 241, 241, 241, 241, 60 bytes = 1024 |
| `60 00 08 00` | `00 00 08 00` (1024) | 5 DT1: 241, 241, 241, 241, 60 bytes = 1024 |
| `60 00 10 00` | `00 00 08 00` (1024) | 1 DT1 em **`60 00 10 10`**, 138 bytes (até `60 00 11 19`) |
| `60 00 11 00` | `00 00 08 00` (1024) | 1 DT1 em `60 00 11 00`, 26 bytes (até `60 00 11 19`) |

Conclusões:
- O patch vai de `60 00 00 00` a `60 00 11 19`. Não há bytes em `60 00 10 00`–`10 0F`. Isso bate com o S2 ("offsets up to `11 19`").
- A GT-1 divide as respostas em DT1 de até **241 bytes** de dados. Isso resolve a dúvida do rascunho (§1.1): os offsets do S1 estavam certos.
- O último chunk de escrita do BTS (`11 00`, 64 bytes) passa do fim do patch; o editor manda só os 26 bytes que existem.

## Temporário × slot

Com U01 selecionado (`00 01 00 00` = `00 00`), o temporário e o U01 diferem em **1 byte** (`60 00 06 33`).
Os 925 parâmetros de `src/data/params.json` decodificados do temporário estão **todos dentro da faixa**.
Valores lidos: preamp Stack Crunch (gain 75, bass 60, middle 55, treble 60), OD/DS Crunch (drive 50),
reverb Plate, delay desligado (500 ms), NS ligado, cadeia `[0,1,4,8,10,14,17,5,11,15,2,13,12,6,7,9,18,3,19,16]`.

O U01 completo está em `tests/data/u01-70s-us-hard-rock.bin` (2202 bytes; `60 00 10 00`–`10 0F` em zero).
Os testes usam esse arquivo para conferir que ler e reescrever o patch não muda nenhum byte.

## Ainda não testado na pedaleira

Gravação (DT1 no temporário, modo editor `7F 00 00 01`, `patch_write` `7F 00 01 04`). Fonte: S2, marcado "verified" pelo autor.
O editor confere cada gravação relendo o slot.

## Primeira gravação real (11:23): U01

O editor gravou um "NEW PATCH" no U01 (backup: `~/.local/share/gt1-editor/backups/20261206-112341-U01-*`).
Leitura do U01 depois, pelo sequenciador ALSA (`aseqsend`/`aseqdump`, com o app aberto):
- **`patch_write` funciona:** o U01 passou a se chamar "NEW PATCH", e a cadeia e a maior parte dos parâmetros foram gravados. Os 24 chunks chegaram.
- **153 bytes ficaram com o valor antigo do slot**, espalhados: microfone e caixa custom do preamp, direct mix do preamp, frequências e Q do EQ, parâmetros de tipos de FX que não estavam em uso.
- Por isso a conferência (slot × enviado) falhou.
- HIPÓTESE: a GT-1 recusa no temporário valores que não aceita. O patch novo da época era montado com os padrões da tabela, muitas vezes o mínimo de cada parâmetro, e não com valores reais.
- O byte `60 00 06 33` (FV level) valia 98 no temporário e 100 no slot: parece seguir a posição do pedal de expressão (HIPÓTESE).

Correções (v0.3):
- O patch novo parte de um patch real.
- A gravação relê o temporário antes de `patch_write` e confere o slot contra o que a GT-1 aceitou.
- O que a GT-1 ajustou aparece na tela.
- O backup pode ser restaurado pelo editor.
