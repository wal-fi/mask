# W1 H — contrato da prova sobre um job vazio

O teste usa o vínculo publicado de H no Windows de desenvolvimento. Ele mede a criação e a configuração com a referência original F, a consulta sem herança e a redução de acesso da referência Q. A autorização de 2026-11-14 cobre testes nativos isolados após revisão de contrato e contenção, conforme NP8. O revisor lê o script inteiro e confirma a contenção antes de executá-lo.

## Origem e contenção

- Fixar a fonte `docs/poc/oracle9_w1_external_job_host.ps1` pelo SHA-256 `b6382d4979bf399e76735a37070da33df4767e9f9c097c0b7ef218aa4faacd94`. Capturar uma vez e analisar os mesmos bytes como UTF-8 estrito. Conferir AST sem erros, uma entrada, um mapa Ports e as portas literais.
- Extrair somente os corpos de `BindNative`, `CreateJob`, `ConfigureJob`, `QueryConfig`, `QueryCounts`, `QueryMembers`, `DeriveQ`, `TerminateJob` e `CloseRef` do mapa publicado. A entrada e as demais portas ficam fora da execução. O compilador e a guarda de layout vêm do próprio BindNative.
- A execução positiva usa uma sessão nova de PowerShell, um único job anônimo e as referências locais F e Q. O script não tem caminho para criar ou associar processos, obter referências externas ou duplicar C. A guarda de inventário `(0,0,0)` exige dois retornos positivos e inteiros exatos. Um resultado ausente, erro, controle ou contagem inesperada interrompe a sequência.
- Reter F e Q por identidade. Guardar cada aquisição confirmada antes do próximo porto. Nunca consultar ou fechar referência desconhecida ou já fechada. Cada fechamento vale somente pelo retorno positivo de CloseRef. Em saída incerta, a sonda encerra sem novo efeito e registra o ponto observado, sem declarar quitação. O processo descartável não compartilha referências nem tem membros no job. Nenhuma conclusão de limpeza global decorre do fim da sonda.
- Só entradas fixas e contadores sintéticos. Docker, PostgreSQL, SQL, rede operacional, segredos, configuração, estado16, tentativa anterior, backend antigo, S, P e deploy ficam fora do ensaio. O programador entrega só o script, com Read/Edit/Write, sem executar comandos ou portar a prova para outro arquivo.

## Oráculos declarados antes do script

1. **Controle negativo de digest.** Uma opção fixa seleciona digest deliberadamente diferente do pin. Com a fonte publicada presente, o resultado deve ser REFUSED/DIGEST antes de BindNative, com nenhum evento de efeito. A opção não recebe caminho ou digest do usuário.
2. **F.** BindNative retorna OK. CreateJob retorna OK com F, uma vez. ConfigureJob em F retorna OK. QueryConfig em F retorna MATCH, incluindo a checagem da flag de herança. QueryCounts e QueryMembers em F retornam `(0,0,0)`.
3. **Q.** DeriveQ retorna um Q conhecido, uma vez. QueryConfig em Q retorna MATCH e o inventário de Q é `(0,0,0)`. O controle negativo ConfigureJob em Q usa o mesmo objeto vazio e a mesma configuração e exige FAILED. Uma exceção, CONTROL ou outro retorno não vale como a recusa esperada.
4. **Custódia e liberação.** Fechar F positivamente enquanto Q permanece retido. Por Q, obter MATCH e novo inventário vazio. Só com esse inventário positivo fazer uma única tentativa TerminateJob em Q. Exigir RETURNED, inventário posterior `(0,0,0)` e CloseRef de Q positivamente concluído. Ausência de membros é condição para avançar. A chamada sobre o job vazio mede o direito de término, e o inventário posterior mede o estado observado.
5. **Evidência.** Exigir carriers de quatro chaves e tipos esperados por porta. A saída é uma linha ASCII de JSON com estado, etapa e fatos fechados na ordem observada, até 512 bytes com LF. Excluir handles, PIDs, caminhos e textos de exceção. Nenhum retry. A falha recebe código de saída diferente de zero, salvo o controle negativo esperado.

A documentação de direitos da Microsoft exige QUERY para leitura, SET_ATTRIBUTES para configurar e TERMINATE para encerrar membros. O resultado de configuração por Q mede apenas a recusa da operação exercitada, pois o vínculo não expõe o código de erro. [Direitos de acesso a jobs](https://learn.microsoft.com/en-us/windows/win32/procthread/job-object-security-and-access-rights)

R1, F com término direto, C, a máscara completa de acesso, associação de processo, LAST_CLOSE com membros, streams e contenção com descendentes continuam sem prova. XJ3 §4 e NP8 delimitam os próximos ensaios. O destino de produto é Oracle Linux 9.8 em Docker.
