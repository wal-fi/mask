# Fase 9 W1 — validação do host H e prova do job vazio

## Estado e escopo

Na primeira revisão de 2026-11-30, a lógica de H foi aceita com portas falsas. Fonte e teste foram publicados juntos em `c0125ef`. Seguiram-se a compilação do C#, a conferência de layout e a prova do vínculo sobre um job vazio. A aceitação de produto segue pendente e o Gateway ainda está indisponível.

A consulta Microsoft foi autorizada separadamente pelo usuário e concluída antes da fonte. O pacote primário71440b67 separa fatos de API, escolhas e prova física. Aceite documental ef1d sob HD-R6 precedeu o código. As precisões SR3 da revisão do fonte resolvem abreviações de categoria/ordem/último erro sem mudar portas, contenção ou permissão nativa.

Claude2 foi o único programador: sessão51ea0d85-05bb-4d24-ba9a-c9627c3f832f,claude-opus-5-5,effort medium. Root leu/revisou/rodou QA falsa e registrou evidências. Chamadas7516/15114/29721/27248/50812 terminaram exit0/success/is_errorFalse,sem denials/stderr,recuperadas. Não reabrir. Zero processos da sessão autorizada confirmado após a última chamada; interativos do usuário não foram usados. Nenhuma quota nova,agendamento ou reset geral inferido de sucesso.

## Artefatos exatos

| Artefato | SHA-256 | Bytes | Linhas |
|---|---|---:|---:|
| docs/poc/oracle9_w1_external_job_host.ps1 | b6382d4979bf399e76735a37070da33df4767e9f9c097c0b7ef218aa4faacd94 | 80407 | 1843 |
| tests/test_oracle9_w1_external_job_host_fake.ps1 | 7b3be650d4df4d7c2c003140eb587ef75bc8fa87294f7b2a6b60ec4bd13ecfb1 | 138240 | 2860 |

UTF-8 estrito,LF,sem whitespace final,LF no fim. Fonte INALTERADA durante todos os reparos do harness. O testeb4dd anterior ficou preservado como snapshot local; as sanidades motivaram reaberturas explícitas, não ajustes da fonte para satisfazer oráculo defeituoso.

## Revisão e limites da execução

Root leu TODAS1843linhas,13funções de lógica+entrada canônica e31corpos reais, incluindo todo C#. Verificou manualmente assinaturas BOOL4/DWORD/ponteiros,SetLastError e GetCurrentProcess,classes1/3/9,tamanhos64/144/48/24 e offsets,flags/limite2 cumulativo,QUERY/TERMINATE/ASSIGN,derivação sem herança/options0,sem SAME_ACCESS/CLOSE_SOURCE/PIDreopen,JobRef selada sem finalizador,mesmo PS/handle emprestado,C no destino e fronteira de custódia antes da próxima observação SDK.

Esta foi revisão TEXTUAL: não houve compilação dos tipos,medição de ABI,carregamento/execução de PInvoke ou execução dos31corpos. A QA capturou os bytes da fonte uma vez,validou e extraiu SOMENTE as13definições de lógica dos MESMOS bytes em escopo privado. Não avaliou param/defaults/entrada/callfinal,Add-Type/C#/SDK/Process ou park. Os fakes CONTROL são carriers explícitos, não parada física do engine.

## Histórico medido, preservado

| Rodada | Total | Pass | Fail | Sanidades pass | Tempo | stderr |
|---|---:|---:|---:|---:|---:|---:|
| RED anterior sem fonte (22/11) | 241 | 102 | 139 SOURCE_ABSENT | 102 | 13840ms | 0 |
| Primeira fonte b638 / testeb4dd | 241 | 240 | 1 | 102 | 314258ms | 0 |
| HT-R8 após13oráculos novos,antesreparo | 254 | 252 | 2 | 113 | 333594ms | 0 |
| HT-R9 novos2oráculos,focado,antesguarda | 2 | 0 | 2 | 0 | não cronometrado | 0 |
| FINAL fonteb638/teste7b3b | **256** | **256** | **0** | **116** | **325666ms** | **0** |

Sem skips/xfail/deseleção na matriz final; todos os241nomes antigos preservados e aprovados. Gate isolado do host/harness; nenhuma suíte funcional Python/PostgreSQL/frontend/pacote repetida ou alterada.106/2620/380PASS do main S permanecem HISTÓRICOS com SDK falso.

### HT-R8: tentativa não é emissão confirmada

A única falha da primeira fonte foi flow_control_at_EmitRecord_0: o cenário precisava chamar EmitRecord para receber CONTROL e retornar RETAIN, mas Assert-Common exigia zero tentativas para TODO RETAIN. Root leu o caminho e C2 acrescentou13oráculos/probe SEM mudar qualquer byte antigo. Root reconstruiu b4dd exato,leu TODAS96linhas novas e mediu RED254 com2falhas. O probe independente da lógica real/fake passou: uma tentativa CONTROL,mesma FirstControl,sem porta posterior,zero emissão confirmada no fake.

Só depois C2 reparou SOMENTE Assert-Common. Root provou prefixo/sufixo iguais e leu TODO delta. A exceção exige uma única tentativa,carrier CONTROL fechado,mesma identidade,nenhum efeito posterior e nenhuma emissão confirmada modelada. Todos os caminhos de emissão OK/RAISED/falha ordinária,identidade errada,forma inválida,retry/efeito posterior permanecem rejeitados. Não há promessa de zero bytes físicos quando uma escrita real é interrompida.

### HT-R9: coerção do PowerShell no próprio helper

Antes de aceitar o reparo,Root mediu probe independente só de helpers: string CONTROL aceito corretamente,bool true e array CONTROL também aceitos indevidamente. C2 acrescentou APENAS2oráculos de tipo bruto (sem string-typed factory),Root provou TODOSbytes5bde anteriores exatos e leu TODAS25linhas novas. Execução focada dos MESMOS oráculos mediu2FAIL ASSERT NOT_REJECTED antes do reparo.

Só depois C2 acrescentou UMA guarda Test-ExactType string no predicado;Root verificou igualdade de TODOSoutros bytes. Probe independente após o reparo:3/3PASS. A matriz integral final256/256 inclui positivos e todas as negativas. Nenhuma função/byte da fonte foi reparado por esses defeitos DO TESTE.

## Evidência compacta publicável

No diretório docs/poc/evidence/oracle9-w1-proactor-tests-review-20261112/:

- external-job-host-source-review-20261130.md: SR1/HT-R8,HT-R9 e precisões SR3/SR4.
- external-job-host-first-source-root-qa-20261130.json: primeira fonte e241casos.
- external-job-host-ht-r8-frozen-red254-20261130.json: RED anterior ao reparo do assert.
- external-job-host-ht-r9-type-probe-20261130.json: contraprova de coerção antes dos novos oráculos.
- external-job-host-ht-r9-frozen-red2-20261130.json: RED focado antes da guarda string.
- external-job-host-final-fake256-reviewed-20261130.json: resultado integral final e nomes novos.

Raw CLI/logs/roteiros auxiliares/snapshots/pessoais permanecem LOCAIS e não entram no commit.13pins públicos antigos e prefixo D4 exatos; desenhoef1d e pacote primário71440b67 preservados. app124/state16/tentativa não foram lidos nem alterados.

## Compilação e layout gerenciado — 2026-11-30

O usuário autorizou o teste limitado de compilação e layout. Em uma sessão separada de Windows PowerShell, sem perfil, o teste conferiu o SHA-256 do host publicado e extraiu o literal C# de `BindNative` pela árvore sintática. O literal de 13.675 bytes compilou com `Add-Type` em 827 ms. A reflexão mediu o layout dos tipos gerenciados num processo com ponteiros de 8 bytes. O teste terminou com código 0.

| Estrutura | Tamanho em bytes | Offsets em bytes |
|---|---:|---|
| `BasicLimit` | 64 | `LimitFlags` 16, `ActiveProcessLimit` 40 |
| `IoCounters` | 48 | |
| `ExtendedLimit` | 144 | `IoInfo` 64, `ProcessMemoryLimit` 112 |
| `Accounting` | 48 | `TotalProcesses` 36, `ActiveProcesses` 40 |
| `ProcessIdList` | 24 | `ProcessId0` 8 |

Os cinco tamanhos e sete offsets coincidiram com o layout revisado. O recibo inclui os hashes e as medições. [Recibo de compilação e layout](poc/evidence/oracle9-w1-proactor-tests-review-20261112/external-job-host-managed-layout-20261130.json)

A etapa seguinte aplicou o vínculo a um único job vazio, seguindo XJ3 e a autorização registrada em NP8.

## Prova nativa sobre um job vazio — 2026-11-30

O Claude2 escreveu a sonda. O revisor leu as 278 linhas, conferiu o SHA-256 da sonda e da fonte de H e verificou o parse antes da execução. A sonda extraiu nove corpos do mesmo host publicado. O único job foi anônimo e local à sessão de teste. O inventário vazio exigiu contagens cumulativa e ativa iguais a zero, mais lista de membros vazia. [Contrato do ensaio](poc/evidence/oracle9-w1-proactor-tests-review-20261112/external-job-host-empty-job-contract-20261130.md)

| Execução | Resultado | Chamadas de porta | Saída |
|---|---|---:|---|
| Controle de digest | `REFUSED/DIGEST` antes da compilação | 0 | código 0, JSON ASCII de 149 bytes com LF, stderr vazio |
| Job vazio | `PASS/DONE`, inventários vazios e ambos os fechamentos confirmados | 19 | código 0, JSON ASCII de 315 bytes com LF, stderr vazio, 2,060 s |

Na execução positiva, F configurou e consultou o job. A derivação local retornou Q, que confirmou a configuração e a flag de não herança. O mesmo pedido de configuração devolveu `FAILED` por Q. Depois do fechamento positivo de F, Q ainda confirmou a configuração e o inventário vazio. O pedido de término por Q retornou, o job foi relido vazio e Q foi fechado. A recusa de configuração comprova o resultado daquela operação. A máscara completa de acesso não foi medida. [Recibo da execução](poc/evidence/oracle9-w1-proactor-tests-review-20261112/external-job-host-empty-job-20261130.json)

Esta prova cobre configuração, consulta e derivação local com F, consulta e término com Q sobre o job vazio e a passagem de custódia observada. A execução completa de H, a duplicação para S com C, o término direto por F, os streams em vida e a contenção com membros ainda precisam de provas próprias. A próxima revisão trata da duplicação para outro processo e dos limites do transporte, seguindo XJ3 e NP8. B-1, B-2, D-090 e a aceitação no Oracle Linux 9.8 seguem abertos.
