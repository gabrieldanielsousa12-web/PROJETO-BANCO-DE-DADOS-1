# PROJETO-BANCO-DE-DADOS-1
Projeto de banco de dados desenvolvido em MySQL para organização, armazenamento e gerenciamento de questões educacionais, com estrutura relacional, scripts SQL e consultas para validação e análise dos dados.

OBJETIVO DESTA ETAPA
Transformar a base de questões em um banco relacional MySQL, preservando rastreabilidade e qualidade. Esta etapa começa com a preparação e validação dos dados; não significa que o banco já foi executado ou que os registros estão aprovados.
Estado real antes de começar
- Arquivo recebido: perguntas.csv.xlsx.
- A planilha contém um cabeçalho CSV em uma única célula e registros majoritariamente em uma célula por linha.
- Existem 426 linhas de dados físicas.
- 423 linhas puderam ser interpretadas como nove campos.
- 3 linhas foram colocadas em quarentena (linhas Excel 76, 247 e 312).
- Entre os 423 registros interpretáveis: 36 Fácil, 361 Médio e 26 Difícil.
- Foram sinalizados registros com alternativas vazias, alternativas repetidas, marcadores de preenchimento e possíveis problemas de codificação.
- Nenhum registro foi importado para MySQL.
Os totais de outra planilha mencionada no histórico — 204 questões na aba Gabriel e 10 na aba João — pertencem à descrição do arquivo Floresta e não devem ser somados nem confundidos com os 423 registros interpretáveis de perguntas.csv.xlsx. A relação entre essas bases ainda precisa ser confirmada.
Fase 1 — Preservar os originais
1. Guardar perguntas.csv.xlsx sem alterações.
2. Criar uma cópia de trabalho.
3. Registrar nome, data de recebimento e versão do arquivo.
4. Não substituir o original ao corrigir caracteres, campos ou alternativas.
5. Não publicar questões completas antes de verificar direitos de reprodução e permissões.
Critério de saída: existe uma cópia de trabalho e o original está preservado.
Fase 2 — Conferir o formato da fonte
1. Abrir o arquivo no Excel ou LibreOffice.
2. Verificar se o cabeçalho está em uma única célula.
3. Confirmar os nove campos esperados: disciplina,dificuldade,pergunta,opcao_a,opcao_b,opcao_c,opcao_d,opcao_e,resposta.
4. Verificar se cada registro está em uma única célula ou se foi dividido em várias.
5. Comparar as linhas 76, 247 e 312 com a fonte original que gerou o arquivo.
6. Não tentar adivinhar separadores dentro de textos longos, citações ou alternativas.
Critério de saída: formato e linhas problemáticas documentados.
Fase 3 — Corrigir e validar os dados
Para cada registro:
1. Confirmar disciplina preenchida.
2. Padronizar o nome da disciplina com um dicionário aprovado, sem apagar a forma original antes de mapear equivalências.
3. Confirmar dificuldade permitida: Fácil, Médio ou Difícil para esta base geral.
4. Confirmar enunciado preenchido e íntegro.
5. Conferir as alternativas A, B, C, D e E.
6. Conferir se a resposta é uma única letra entre A e E.
7. Conferir se a alternativa indicada pela resposta realmente existe.
8. Revisar alternativas repetidas; algumas repetições podem ser legítimas no contexto, então não remover automaticamente.
9. Revisar marcadores como ADICIONAR ALTERNATIVA RESTANTE.
10. Corrigir caracteres corrompidos somente quando a fonte original confirmar a grafia.
11. Verificar duplicidades exatas e semânticas; comparação automática é triagem, não decisão final.
12. Registrar o motivo de aprovação, rejeição ou pendência.
Regra essencial: nunca inventar, completar ou reescrever enunciados e alternativas sem uma fonte de referência.

Critério de saída: cada registro tem status APROVADO, REJEITADO ou PENDENTE e os pendentes não seguem para a tabela definitiva.
Fase 4 — Definir o modelo relacional
O modelo proposto possui quatro partes:
- staging_questoes: recebe dados corrigidos para revisão antes da importação definitiva.
- disciplinas: guarda cada nome de disciplina uma única vez.
- questoes: guarda enunciado, dificuldade, resposta correta e origem.
- alternativas: guarda as alternativas A–E associadas à questão.
Relacionamentos:
- Uma disciplina pode ter muitas questões (1:N).
- Uma questão deve ter cinco alternativas (1:5, regra validada no processo de carga).
- Cada alternativa pertence a uma questão.
A tabela definitiva guarda arquivo_origem e linha_origem para rastrear de onde veio o registro.

O CSV atual não contém ano da prova nem número original da questão. Não preencher esses campos por inferência. Se esses dados forem necessários, devem ser recuperados de uma fonte verificável antes de ampliar o modelo.
Fase 5 — Preparar o ambiente MySQL
1. Instalar MySQL Server 8.0.16 ou superior.
2. Instalar MySQL Workbench (opcional, mas recomendado para interface gráfica).
3. Criar uma conexão local no Workbench usando o host e a porta configurados na instalação (normalmente localhost e 3306).
4. Conectar usando a conta administrativa criada durante a instalação.
5. Criar, preferencialmente, um usuário próprio para o projeto com permissões limitadas ao banco isa_dbd.
6. Não compartilhar senhas nem incluir credenciais em arquivos do GitHub.
Critério de saída: conexão local funciona e a versão do servidor foi confirmada.
Fase 6 — Criar a estrutura
1. Abrir schema.sql no MySQL Workbench.
2. Conferir o script antes de executar.
3. Executar em ambiente local/de desenvolvimento.
4. Confirmar que o banco isa_dbd foi criado.
5. Confirmar as tabelas staging_questoes, disciplinas, questoes e alternativas.
6. Confirmar que as tabelas usam utf8mb4 e InnoDB.
7. Confirmar que as restrições de chave estrangeira e resposta foram criadas.
O script cria a estrutura, mas não insere questões.
Fase 7 — Preparar o CSV aprovado
1. Criar um CSV limpo com nove colunas, uma por campo.
2. Usar UTF-8 (preferencialmente UTF-8 sem BOM, conforme ferramenta de importação).
3. Manter o cabeçalho exatamente documentado.
4. Garantir que campos com vírgulas, aspas ou quebras de linha estejam corretamente delimitados segundo o padrão CSV.
5. Não incluir linhas em quarentena nem registros pendentes.
6. Conferir contagem de linhas antes e depois da exportação.
7. Guardar um relatório de quais linhas foram aprovadas e quais foram excluídas.
Não usar perguntas_em_revisao_NAO_IMPORTAR.csv como arquivo final. Ele é um artefato de auditoria com colunas adicionais de status e observação.
Fase 8 — Importar para staging
Somente após a aprovação dos dados:
1. Abrir o MySQL Workbench.
2. Usar o assistente de importação de dados de tabela para importar o CSV aprovado para staging_questoes.
3. Mapear as nove colunas do CSV para disciplina, dificuldade, pergunta, opcao_a...opcao_e, resposta.
4. Preencher arquivo_origem com o nome do arquivo e linha_origem com o número original da linha, por meio de preparação prévia ou carga controlada.
5. Não marcar registros como aprovados automaticamente se a revisão ainda não foi concluída.
6. Comparar o número de linhas importadas com o número aprovado no relatório.
Fase 9 — Auditar staging
Executar as consultas da seção A de queries.sql:
- Dificuldade fora do domínio.
- Disciplina ou enunciado vazio.
- Resposta inválida.
- Alternativas ausentes.
- Marcadores de conteúdo pendente.
- Duplicidades exatas de enunciado.
Revisar manualmente todos os resultados. Uma consulta não substitui a conferência com a fonte original.
Fase 10 — Migrar para as tabelas definitivas
Somente registros aprovados devem ser migrados.

Ordem lógica:
1. Inserir nomes únicos em disciplinas.
2. Inserir questões em questoes, relacionando cada uma ao id_disciplina correto.
3. Inserir as cinco alternativas em alternativas.
4. Executar a migração dentro de uma transação quando viável.
5. Conferir quantidade de questões e alternativas.
6. Confirmar que toda resposta correta aponta para uma alternativa existente.
Não executar migração definitiva até que o CSV esteja aprovado. Não há um INSERT automático de produção nesta etapa porque os registros ainda possuem pendências.
Fase 11 — Testes finais
Executar as consultas da seção B de queries.sql:
- Total por disciplina.
- Total por dificuldade.
- Questões filtradas por disciplina e dificuldade.
- Alternativas de uma questão.
- Questões com quantidade diferente de cinco alternativas.
- Resposta correta sem alternativa correspondente.
Comparar os totais com o relatório aprovado. Investigar qualquer diferença.
Fase 12 — Backup e documentação
1. Fazer backup do banco com mysqldump ou ferramenta equivalente.
2. Guardar o arquivo de backup fora do repositório público se contiver conteúdo protegido.
3. Documentar versão do MySQL, data de criação e scripts executados.
4. Registrar quantidade efetivamente importada, sem confundir com a quantidade analisada.
5. Registrar problemas conhecidos e decisões de limpeza.
6. Atualizar o README somente depois de executar e testar os passos no ambiente real.
Estrutura dos arquivos desta etapa
- schema.sql: estrutura de staging e tabelas relacionais.
- queries.sql: auditoria da staging e consultas do banco.
- relatorio_validacao.md: resultados da inspeção do arquivo recebido.
- perguntas_em_revisao_NAO_IMPORTAR.csv: registros interpretáveis com marcações de revisão.
- linhas_em_quarentena.csv: linhas que não puderam ser lidas com nove campos.
- PASSO_A_PASSO_MYSQL.md: este procedimento.
- CONTEXTO_COMPLETO_PARA_CLAUDE.md: contexto consolidado e instruções para continuar o trabalho.
Status final desta etapa
- Análise do arquivo: realizada.
- Estrutura relacional: proposta e script preparado.
- Ambiente MySQL local: não verificado.
- Banco criado em servidor MySQL: não.
- Registros importados: nenhum.
- Dados aprovados para produção: ainda não.
A próxima ação é revisar as linhas pendentes com a fonte original, corrigir o CSV, aprovar os registros e só então executar a carga no MySQL.
