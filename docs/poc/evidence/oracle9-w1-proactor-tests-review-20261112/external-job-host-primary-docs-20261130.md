# H — fatos primários Microsoft para revisão do vínculo

2026-11-30. O usuário respondeu **autorizado** ao pedido de leitura exclusiva da documentação pública oficial Microsoft. Escopo: fatos de API/interop/direitos/streams; nenhum comando de exemplo executado, binário baixado, ambiente inspecionado ou efeito nativo admitido. Consulta do Root pela ferramenta web, exclusivamente páginas Microsoft Learn. Sem conta/credencial, sem alterar os componentes pinados.

Este pacote distingue texto documental, inferência do projeto e prova física. As referências abaixo foram abertas/lidas ou consultadas na busca oficial; falhas de abertura específicas são registradas. Não copia artigos nem exemplos operacionais. Fonte do host ainda AUSENTE e teste RED241 congelado/intacto.

## Fatos com fonte primária

### S01 — [DuplicateHandle](https://learn.microsoft.com/en-us/windows/win32/api/handleapi/nf-handleapi-duplicatehandle)

BOOL com três HANDLEs de entrada, ponteiro de HANDLE de saída, DWORD de acesso, BOOL de herança e DWORD de opções. Ambos os processos exigem PROCESS_DUP_HANDLE. Sucesso refere o mesmo objeto; a saída pertence ao processo destino. bInheritHandle=false impede herança. SAME_ACCESS ignora a máscara; CLOSE_SOURCE fecha origem mesmo com erro. Retorno zero remete a último erro, sem garantia explícita aqui de ausência de efeito. Não generalizar atenuação para todos os tipos de objeto.

### S02 — [GetCurrentProcess](https://learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/nf-processthreadsapi-getcurrentprocess)

Sem argumentos, retorna HANDLE pseudo do processo atual. Usar a função, não a constante atualmente documentada. Não fechar esse pseudo-handle nem tratá-lo como referência de job. Uma cópia real é outra posse.

### S03 — [Job Object Security and Access Rights](https://learn.microsoft.com/en-us/windows/win32/procthread/job-object-security-and-access-rights)

CreateJobObject retorna ALL_ACCESS. QUERY=0x0004, TERMINATE=0x0008, ASSIGN_PROCESS=0x0001, SET_ATTRIBUTES=0x0002. A composição Q=0x000C e C=0x0005 abaixo é escolha/inferência do projeto a partir desses direitos, não observação física.

### S04 — [Process.Handle](https://learn.microsoft.com/en-us/dotnet/api/system.diagnostics.process.handle?view=netframework-4.7.2)

Propriedade readonly IntPtr do processo associado; documenta Start como origem e exceções para associação/permissão/remoto. Não certifica R1 no host real. As aberturas diretas nas views4.8/4.8.1 falharam na ferramenta; a view4.7.2 e o conteúdo agregado foram acessíveis. Não transportar implementação de .NET11 para Windows PowerShell5.1.

### S05 — [GetHandleInformation](https://learn.microsoft.com/en-us/windows/win32/api/handleapi/nf-handleapi-gethandleinformation)

BOOL recebe HANDLE e saída DWORD. As flags incluem INHERIT e PROTECT_FROM_CLOSE. Não é consulta da máscara de acesso nem prova de identidade de dois jobs. Capturar falha sem converter em flags0.

### S06 — [CreateJobObjectW](https://learn.microsoft.com/en-us/windows/win32/api/jobapi2/nf-jobapi2-createjobobjectw)

HANDLE com ponteiro opcional de segurança e nome wide opcional. Ambos nulos significam job sem nome e handle não herdável. Sucesso fornece ALL_ACCESS; falha retorna NULL. O último close tem semântica especial quando KILL_ON_JOB_CLOSE está configurado, mas documentação não mede causalidade deste experimento.

### S07 — [QueryInformationJobObject](https://learn.microsoft.com/en-us/windows/win32/api/jobapi2/nf-jobapi2-queryinformationjobobject)

BOOL recebe HANDLE, classe de informação, ponteiro de saída, DWORD de capacidade e ponteiro DWORD para comprimento escrito. Exige QUERY. Classes1/3/9 correspondem a accounting/lista/extended limit. Comprimento e domínio precisam ser validados; job nulo teria outro significado e não substitui Q conhecido.

### S08 — [SetInformationJobObject](https://learn.microsoft.com/en-us/windows/win32/api/jobapi2/nf-jobapi2-setinformationjobobject)

BOOL recebe HANDLE, classe, ponteiro de dados e DWORD de tamanho. Exige SET_ATTRIBUTES. Classe9 usa extended limits. Retorno zero é falha com último erro, não confirmação de configuração.

### S09 — [TerminateJobObject](https://learn.microsoft.com/en-us/windows/win32/api/jobapi2/nf-jobapi2-terminatejobobject)

BOOL recebe HANDLE de job e UINT de código. Exige direito TERMINATE; o texto inclui jobs filhos na hierarquia. O retorno não substitui a releitura do inventário exigida pelo projeto.

### S10 — [CloseHandle](https://learn.microsoft.com/en-us/windows/win32/api/handleapi/nf-handleapi-closehandle)

BOOL recebe HANDLE. Sucesso fecha a referência; falha usa último erro. Handle inválido/fechamento duplicado pode provocar exceção sob debugger. Fechar handle de processo não é terminar o processo. O contrato H proíbe retry de close incerto.

### S11 — [DllImportAttribute.SetLastError](https://learn.microsoft.com/en-us/dotnet/api/system.runtime.interopservices.dllimportattribute.setlasterror?view=netframework-4.8.1)

SetLastError=true faz o marshaler preservar o erro. Em .NET Framework o valor não é zerado antes de cada chamada, ao contrário do comportamento descrito para .NET moderno. Nunca usar erro antigo após sucesso como se fosse falha nova.

### S12 — [Marshal.GetLastWin32Error](https://learn.microsoft.com/en-us/dotnet/api/system.runtime.interopservices.marshal.getlastwin32error?view=netframework-4.8.1)

Ler o erro preservado pelo marshaler, com SetLastError=true. Não criar P/Invoke direto de GetLastError para obter esse valor. O projeto deve capturá-lo imediatamente no caminho de falha e não expor diagnóstico bruto.

### S13 — [Customizing structure marshalling](https://learn.microsoft.com/en-us/dotnet/standard/native-interop/customize-struct-marshalling)

Distingue BOOL Win32 de4bytes, bool nativo de1byte e VARIANT_BOOL de2bytes. Explicitar marshalling evita tratar BOOL como U1. Recursos modernos mostrados na mesma página não autorizam dependência de runtime novo.

### S14 — [Process.StandardInput](https://learn.microsoft.com/en-us/dotnet/api/system.diagnostics.process.standardinput?view=netframework-4.8)

A propriedade retorna StreamWriter. Requer RedirectStandardInput=true. Isso não documenta ausência de preâmbulo neste transporte nem mede EOF físico.

### S15 — [StreamWriter.BaseStream](https://learn.microsoft.com/en-us/dotnet/api/system.io.streamwriter.basestream?view=netframework-4.8)

Expõe o Stream subjacente. Suporta a escolha de operações de bytes no mesmo stream, sem usar APIs de texto para escrever o frame.

### S16 — [StreamWriter.Close](https://learn.microsoft.com/en-us/dotnet/api/system.io.streamwriter.close?view=net-10.0)

Fecha writer e stream e envolve Dispose/estado do encoder. Não confundir esse caminho com fechar somente o BaseStream. A viewFramework4.8 falhou na abertura direta; registrar a limitação, sem assumir implementação idêntica ao runtime moderno.

### S17 — [Stream.Close](https://learn.microsoft.com/en-us/dotnet/api/system.io.stream.close?view=netframework-4.8)

Fecha o stream e libera recursos através de Dispose. O documento distingue o estado do encoder de operações no stream. A escolha de fechar o BaseStream não prova por si o frame/EOF que S observará.

### S18 — [UpdateProcThreadAttribute](https://learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/nf-processthreadsapi-updateprocthreadattribute)

JOB_LIST recebe lista de jobs na ordem especificada; a memória do valor persiste até destruir a lista de atributos. Não fornece nesta leitura prova física de R1–R3 ou de aninhamento. Não alterar N-S/adapter pinados.

### S19 — [JOBOBJECT_BASIC_PROCESS_ID_LIST](https://learn.microsoft.com/en-us/windows/win32/api/winnt/ns-winnt-jobobject_basic_process_id_list)

Cabeçalho de dois DWORDs seguido de array variável ULONG_PTR. Assigned e InList são fatos distintos. Lista truncada não vira inventário completo; o projeto mantém a capacidade fixa2 e o intervalo de comprimento já revisto.

### S20 — [JOBOBJECT_BASIC_LIMIT_INFORMATION](https://learn.microsoft.com/en-us/windows/win32/api/winnt/ns-winnt-jobobject_basic_limit_information)

ACTIVE_PROCESS limita simultâneos; não é limite cumulativo. Flags de breakaway e KILL_ON_JOB_CLOSE têm semânticas distintas. O limite cumulativo2 continua checagem explícita de accounting do projeto. Layout usa LARGE_INTEGER/DWORD/SIZE_T/ULONG_PTR; preservar guardas x64 e constantes pinadas.

### S21 — [JOBOBJECT_EXTENDED_LIMIT_INFORMATION](https://learn.microsoft.com/en-us/windows/win32/api/winnt/ns-winnt-jobobject_extended_limit_information)

Contém BasicLimitInformation, IoInfo e quatro SIZE_T de memória. Conferir layout/offsets contra o backend pinado; não derivar sizeof do mero tamanho do texto nem compilar/carregar agora.

### S22 — [JOBOBJECT_BASIC_ACCOUNTING_INFORMATION](https://learn.microsoft.com/en-us/windows/win32/api/winnt/ns-winnt-jobobject_basic_accounting_information)

TotalProcesses inclui toda a vida e processos encerrados, inclusive certas associações que falharam por limite. ActiveProcesses é atual e pode ter transiente. Contagem e lista lidas separadamente não são snapshot atômico.

### S23 — [Add-Type Windows PowerShell5.1](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/add-type?view=powershell-5.1)

Compila C# em memória quando não há OutputAssembly; não retorna tipos por padrão sem PassThru. Nomes de tipo/namespace precisam ser únicos na sessão. Isto não prova silêncio dos fluxos de aviso/erro nem autoriza executar Add-Type agora.

### S24 — [PipelineStoppedException](https://learn.microsoft.com/en-us/dotnet/api/system.management.automation.pipelinestoppedexception?view=powershellsdk-7.6.0)

A página inclui pacote de referência PowerShell5.1 e descreve pipeline já parado, Ctrl-C/Stop e propagação ao engine. Não garante que catch/park rode ou retenha recursos. Não equiparar controle falso ao engine nem classificar toda RuntimeException como controle.

## Direção mínima para fechar no desenho, sem código ou efeito agora

Estas são **escolhas/inferências do projeto**, não garantias extras da Microsoft ou medição do host:

1. Manter as31portas/14funções/mesmo arquivo,sem Owner/framework/launcher adicional. Interop estreita específica em C# embarcado pode ser descrita; nenhum compilador/binding é executado neste lote.
2. Q pede QUERY|TERMINATE; C pede ASSIGN|QUERY. Ambos duplicam F com herança falsa e opções zero. Obter o pseudo-handle pela API e o alvo pela MESMA instância PS já associada,sem OpenProcess/PID. Nenhum close do pseudo-handle ou do Handle emprestado de Process.
3. DeriveC REFUSED_NO_EFFECT somente por recusa anterior à chamada com ausência de duplicação demonstrável. Retorno nativo zero/exceção/saída inválida fica UNKNOWN; sem retry,sem fechar origem ou tentar fechar remotamente C. A documentação consultada não fornece prova universal de zero efeito em falha.
4. Ref de job opaca sem finalizador que feche recursos. Posse/custódia imediata e resíduos incertos seguem XJ3/D4; não acrescentar ledger paralelo. Fechar não herança por argumentos documentados e/ou verificação dentro de portas existentes,sem novo efeito antes da retenção positiva.
5. Copiar fielmente apenas layouts/constantes públicos pinados: Basic64/Extended144/Accounting48/ProcessList24 e offsets guardados em x64. BOOL4,DWORD/UINT32,HANDLE/ponteiro com largura nativa; último erro preservado pelo marshaler. São obrigações estáticas, não sizeof medido nesta consulta.
6. CaptureIn usa o BaseStream retido pela mesma instância Process; Write/Flush/Close só sobre esse stream,sem escrita/flush/close do writer textual. Isso é escolha para evitar misturar caminhos; EOF,preâmbulo,Dispose e bloqueio reais ainda exigem prova futura. Preservar frame23/ack24+sentinela25 e limite512comLF.
7. Classe de controle específica e primeiro objeto retido; outras falhas ordinárias preservadas sem diagnóstico. Sem promessa de que o engine parado permita executar catch/park. Silêncio dos31corpos precisa revisão própria; Add-Type sem PassThru não basta para garanti-lo.
8. Recusar ABI/processo incompatível antes de qualquer chamada nativa; nunca reutilizar silenciosamente tipo homônimo pré-carregado. R1–R3,não herança real,framing/EOF,causalidade LAST_CLOSE,direitos/ambiente e gates de produto continuam OPEN.

## Próximo lote documental proposto

Mesma sessão Claude2/modelo/medium: acrescentar somente um apêndice mínimo ao HOST-DESIGN existente,com os vínculos exatos e tratamento de incerteza acima. Preservar TODO D4 anterior e RED241. Root lê TODO delta antes de decidir fonte. Sem scripts operacionais,argv/perfis,alocação,import/carregamento,SDK,SO/Docker/PG/SQL/rede operacional/estado16/tentativa/deploy. A autorização de consulta não é admissão nativa.
