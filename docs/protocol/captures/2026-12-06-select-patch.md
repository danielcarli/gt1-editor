# Troca de patch por SysEx (2026-12-06)

Teste na GT-1 do dono, pela USB, com um programa que usa `Gt1Device` (nada gravado na memória).

1. DT1 `7F 00 00 01` = `01` (modo editor), RQ1 `00 01 00 00` (2 bytes) → `00 15` = 21 = U22. Nome tocando: "FREE BIRD".
2. DT1 `00 01 00 00` = `00 01` → a GT-1 trocou para U02. RQ1 `00 01 00 00` → `00 01`; nome tocando "PARANOID", igual ao nome guardado em U02.
3. DT1 `00 01 00 00` = `00 15` → voltou para U22; RQ1 → `00 15`, nome "FREE BIRD".
4. DT1 `7F 00 00 01` = `00`.

Conclusão: a numeração da fonte S2 (0 = U01, hi·128+lo) está certa; a da S1 (começando em 1) não. `Gt1Device::selectUserPatch` usa esta sequência e confere número e nome.
