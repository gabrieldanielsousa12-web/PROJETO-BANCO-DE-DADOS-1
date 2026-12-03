-- ISA-DBD | Consultas de validação e utilização | MySQL 8.0.16+
USE isa_dbd;

-- A) AUDITORIA DA STAGING (executar antes de aprovar qualquer registro)
-- A1. Valores de dificuldade fora do domínio
SELECT id_staging, linha_origem, dificuldade
FROM staging_questoes
WHERE dificuldade NOT IN ('Fácil','Médio','Difícil') OR dificuldade IS NULL;

-- A2. Campos obrigatórios vazios
SELECT id_staging, linha_origem
FROM staging_questoes
WHERE disciplina IS NULL OR TRIM(disciplina) = ''
   OR pergunta IS NULL OR TRIM(pergunta) = ''
   OR resposta IS NULL OR UPPER(TRIM(resposta)) NOT IN ('A','B','C','D','E');

-- A3. Questões sem alguma das cinco alternativas
SELECT id_staging, linha_origem
FROM staging_questoes
WHERE opcao_a IS NULL OR TRIM(opcao_a) = ''
   OR opcao_b IS NULL OR TRIM(opcao_b) = ''
   OR opcao_c IS NULL OR TRIM(opcao_c) = ''
   OR opcao_d IS NULL OR TRIM(opcao_d) = ''
   OR opcao_e IS NULL OR TRIM(opcao_e) = '';

-- A4. Marcadores de conteúdo pendente
SELECT id_staging, linha_origem
FROM staging_questoes
WHERE CONCAT_WS(' ',opcao_a,opcao_b,opcao_c,opcao_d,opcao_e)
      LIKE '%ADICIONAR ALTERNATIVA RESTANTE%';

-- A5. Duplicidade exata de enunciado (primeira triagem; revisão humana necessária)
SELECT LOWER(TRIM(pergunta)) AS enunciado_normalizado, COUNT(*) AS quantidade
FROM staging_questoes
GROUP BY LOWER(TRIM(pergunta))
HAVING COUNT(*) > 1;

-- B) CONSULTAS DO BANCO NORMALIZADO
-- B1. Total por disciplina
SELECT d.nome, COUNT(q.id_questao) AS total
FROM disciplinas d LEFT JOIN questoes q ON q.id_disciplina=d.id_disciplina
GROUP BY d.id_disciplina,d.nome ORDER BY d.nome;

-- B2. Total por dificuldade
SELECT dificuldade, COUNT(*) AS total
FROM questoes GROUP BY dificuldade
ORDER BY FIELD(dificuldade,'Fácil','Médio','Difícil');

-- B3. Questões por disciplina e dificuldade
SELECT q.id_questao,d.nome,q.dificuldade,q.enunciado,q.resposta_correta
FROM questoes q JOIN disciplinas d ON d.id_disciplina=q.id_disciplina
WHERE d.nome='Matemática' AND q.dificuldade='Médio';

-- B4. Alternativas de uma questão
SELECT letra,texto FROM alternativas
WHERE id_questao=1 ORDER BY letra;

-- B5. Questões que não possuem exatamente cinco alternativas
SELECT q.id_questao,COUNT(a.letra) AS total_alternativas
FROM questoes q LEFT JOIN alternativas a ON a.id_questao=q.id_questao
GROUP BY q.id_questao HAVING COUNT(a.letra)<>5;

-- B6. Resposta correta sem alternativa correspondente
SELECT q.id_questao,q.resposta_correta
FROM questoes q LEFT JOIN alternativas a
 ON a.id_questao=q.id_questao AND a.letra=q.resposta_correta
WHERE a.id_questao IS NULL;
