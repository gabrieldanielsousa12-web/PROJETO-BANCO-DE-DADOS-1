-- ISA-DBD | Esquema de preparação MySQL 8.0.16+
-- Cria estrutura de staging e modelo relacional. NÃO importa registros.
-- Execute em ambiente local/de desenvolvimento após instalar MySQL 8.0.16+.

CREATE DATABASE IF NOT EXISTS isa_dbd
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE isa_dbd;

-- Camada temporária: recebe somente um CSV já corrigido e aprovado.
-- Não usar o arquivo original com linhas malformadas diretamente nesta tabela.
CREATE TABLE IF NOT EXISTS staging_questoes (
    id_staging BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    arquivo_origem VARCHAR(255) NOT NULL,
    linha_origem INT UNSIGNED NOT NULL,
    disciplina VARCHAR(100) NULL,
    dificuldade VARCHAR(30) NULL,
    pergunta LONGTEXT NULL,
    opcao_a TEXT NULL,
    opcao_b TEXT NULL,
    opcao_c TEXT NULL,
    opcao_d TEXT NULL,
    opcao_e TEXT NULL,
    resposta VARCHAR(10) NULL,
    status_revisao ENUM('PENDENTE','APROVADO','REJEITADO') NOT NULL DEFAULT 'PENDENTE',
    observacao_revisao TEXT NULL,
    PRIMARY KEY (id_staging),
    UNIQUE KEY uq_staging_origem (arquivo_origem, linha_origem)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS disciplinas (
    id_disciplina INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_disciplina),
    UNIQUE KEY uq_disciplinas_nome (nome)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS questoes (
    id_questao BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    id_disciplina INT UNSIGNED NOT NULL,
    dificuldade ENUM('Fácil','Médio','Difícil') NOT NULL,
    enunciado LONGTEXT NOT NULL,
    resposta_correta CHAR(1) NOT NULL,
    arquivo_origem VARCHAR(255) NOT NULL,
    linha_origem INT UNSIGNED NOT NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_questao),
    UNIQUE KEY uq_questao_origem (arquivo_origem, linha_origem),
    KEY ix_questoes_disciplina_dificuldade (id_disciplina, dificuldade),
    CONSTRAINT fk_questoes_disciplina FOREIGN KEY (id_disciplina)
      REFERENCES disciplinas (id_disciplina),
    CONSTRAINT chk_questoes_resposta CHECK (resposta_correta IN ('A','B','C','D','E'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS alternativas (
    id_questao BIGINT UNSIGNED NOT NULL,
    letra CHAR(1) NOT NULL,
    texto TEXT NOT NULL,
    PRIMARY KEY (id_questao, letra),
    CONSTRAINT fk_alternativas_questao FOREIGN KEY (id_questao)
      REFERENCES questoes (id_questao) ON DELETE CASCADE,
    CONSTRAINT chk_alternativas_letra CHECK (letra IN ('A','B','C','D','E'))
) ENGINE=InnoDB;

-- A regra de exatamente cinco alternativas é validada por consulta/processo,
-- pois CHECK não consegue contar linhas relacionadas em outra tabela.
