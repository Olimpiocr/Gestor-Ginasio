-- =====================================================================
-- Gestor de Ginásio - Schema da base de dados (Sprint 1, T3 + D1)
-- MySQL / MariaDB (XAMPP) | InnoDB | utf8mb4 | utf8mb4_unicode_ci
--
-- Pode ser importado várias vezes: apaga as tabelas (ordem inversa das
-- dependências) e volta a criá-las. ATENÇÃO: apaga todos os dados.
-- Depois de importar este ficheiro, importar database/seed.sql.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS gestor_ginasio
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE gestor_ginasio;

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- DROP pela ordem inversa das dependências
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS planos_alimentares;
DROP TABLE IF EXISTS planos_treino;
DROP TABLE IF EXISTS medidas;
DROP TABLE IF EXISTS avaliacoes;
DROP TABLE IF EXISTS horarios_pt;
DROP TABLE IF EXISTS reservas_aulas;
DROP TABLE IF EXISTS aulas;
DROP TABLE IF EXISTS pagamentos;
DROP TABLE IF EXISTS socios;
DROP TABLE IF EXISTS planos_adesao;
DROP TABLE IF EXISTS utilizadores;

-- ---------------------------------------------------------------------
-- 1. utilizadores
-- Contas de acesso (admin, rececionista, treinador, socio).
-- ---------------------------------------------------------------------
CREATE TABLE utilizadores (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    nome            VARCHAR(100) NOT NULL,
    email           VARCHAR(150) NOT NULL,
    password_hash   VARCHAR(255) NOT NULL,
    perfil          ENUM('admin', 'rececionista', 'treinador', 'socio') NOT NULL,
    tipo_treinador  ENUM('pt', 'instrutor') NULL DEFAULT NULL,
    ativo           TINYINT(1) NOT NULL DEFAULT 1,
    criado_em       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_utilizadores_email (email),
    KEY idx_utilizadores_perfil (perfil, tipo_treinador),
    -- tipo_treinador obrigatório para treinador e NULL para os outros perfis
    CONSTRAINT ck_utilizadores_tipo_treinador CHECK (
        (perfil = 'treinador' AND tipo_treinador IS NOT NULL)
        OR (perfil <> 'treinador' AND tipo_treinador IS NULL)
    )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 2. planos_adesao
-- ---------------------------------------------------------------------
CREATE TABLE planos_adesao (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    nome            VARCHAR(50) NOT NULL,
    duracao_meses   INT NOT NULL,
    preco           DECIMAL(8,2) NOT NULL,
    ativo           TINYINT(1) NOT NULL DEFAULT 1,
    UNIQUE KEY uq_planos_adesao_nome (nome),
    CONSTRAINT ck_planos_adesao_duracao CHECK (duracao_meses > 0),
    CONSTRAINT ck_planos_adesao_preco CHECK (preco >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 3. socios
-- utilizador_id fica NULL até o sócio criar conta (e é único).
-- pt_id: treinador do tipo pt (o tipo é validado no PHP).
-- ---------------------------------------------------------------------
CREATE TABLE socios (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    utilizador_id       INT NULL DEFAULT NULL,
    nome                VARCHAR(100) NOT NULL,
    email               VARCHAR(150) NOT NULL,
    telefone            VARCHAR(20) NULL DEFAULT NULL,
    data_nascimento     DATE NULL DEFAULT NULL,
    plano_adesao_id     INT NOT NULL,
    data_inicio         DATE NOT NULL,
    data_validade       DATE NOT NULL,
    estado_pagamento    ENUM('pago', 'pendente', 'em_atraso') NOT NULL DEFAULT 'pendente',
    pt_id               INT NULL DEFAULT NULL,
    ativo               TINYINT(1) NOT NULL DEFAULT 1,
    criado_em           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_socios_utilizador (utilizador_id),
    UNIQUE KEY uq_socios_email (email),
    KEY idx_socios_nome (nome),
    KEY idx_socios_plano (plano_adesao_id),
    KEY idx_socios_pt (pt_id),
    KEY idx_socios_estado_validade (estado_pagamento, data_validade),
    CONSTRAINT ck_socios_datas CHECK (data_validade >= data_inicio),
    CONSTRAINT fk_socios_utilizador FOREIGN KEY (utilizador_id)
        REFERENCES utilizadores (id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_socios_plano FOREIGN KEY (plano_adesao_id)
        REFERENCES planos_adesao (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_socios_pt FOREIGN KEY (pt_id)
        REFERENCES utilizadores (id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 4. pagamentos (sempre simulados; nunca apagados em cascata)
-- ---------------------------------------------------------------------
CREATE TABLE pagamentos (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    socio_id            INT NOT NULL,
    plano_adesao_id     INT NOT NULL,
    valor               DECIMAL(8,2) NOT NULL,
    data_pagamento      DATE NULL DEFAULT NULL,
    estado              ENUM('pago', 'pendente', 'em_atraso') NOT NULL DEFAULT 'pago',
    registado_por       INT NOT NULL,
    criado_em           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_pagamentos_socio (socio_id, data_pagamento),
    KEY idx_pagamentos_plano (plano_adesao_id),
    KEY idx_pagamentos_registado_por (registado_por),
    KEY idx_pagamentos_estado (estado),
    CONSTRAINT ck_pagamentos_valor CHECK (valor >= 0),
    CONSTRAINT fk_pagamentos_socio FOREIGN KEY (socio_id)
        REFERENCES socios (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pagamentos_plano FOREIGN KEY (plano_adesao_id)
        REFERENCES planos_adesao (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pagamentos_registado_por FOREIGN KEY (registado_por)
        REFERENCES utilizadores (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 5. aulas
-- Um instrutor não pode ter duas aulas com o mesmo início (UNIQUE).
-- Sobreposições parciais são verificadas no PHP.
-- ---------------------------------------------------------------------
CREATE TABLE aulas (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    nome            VARCHAR(100) NOT NULL,
    descricao       TEXT NULL,
    instrutor_id    INT NOT NULL,
    data            DATE NOT NULL,
    hora_inicio     TIME NOT NULL,
    hora_fim        TIME NOT NULL,
    vagas           INT NOT NULL,
    estado          ENUM('ativa', 'cancelada') NOT NULL DEFAULT 'ativa',
    criado_em       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_aulas_instrutor_horario (instrutor_id, data, hora_inicio),
    KEY idx_aulas_data (data, hora_inicio),
    CONSTRAINT ck_aulas_horas CHECK (hora_fim > hora_inicio),
    CONSTRAINT ck_aulas_vagas CHECK (vagas > 0),
    CONSTRAINT fk_aulas_instrutor FOREIGN KEY (instrutor_id)
        REFERENCES utilizadores (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 6. reservas_aulas
-- aula_ativa_id é uma coluna gerada: só tem valor quando a reserva está
-- ativa. O UNIQUE (socio_id, aula_ativa_id) impede duas reservas ativas
-- do mesmo sócio na mesma aula, mas permite várias canceladas (histórico).
-- ---------------------------------------------------------------------
CREATE TABLE reservas_aulas (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    aula_id         INT NOT NULL,
    socio_id        INT NOT NULL,
    estado          ENUM('ativa', 'cancelada') NOT NULL DEFAULT 'ativa',
    reservado_por   INT NOT NULL,
    criado_em       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    aula_ativa_id   INT GENERATED ALWAYS AS (CASE WHEN estado = 'ativa' THEN aula_id ELSE NULL END) VIRTUAL,
    UNIQUE KEY uq_reservas_socio_aula_ativa (socio_id, aula_ativa_id),
    KEY idx_reservas_aula (aula_id, estado),
    KEY idx_reservas_reservado_por (reservado_por),
    CONSTRAINT fk_reservas_aula FOREIGN KEY (aula_id)
        REFERENCES aulas (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_reservas_socio FOREIGN KEY (socio_id)
        REFERENCES socios (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_reservas_reservado_por FOREIGN KEY (reservado_por)
        REFERENCES utilizadores (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 7. horarios_pt
-- UNIQUE (id, pt_id) existe para a FK composta de avaliacoes, que garante
-- que o horário escolhido pertence mesmo ao PT da avaliação.
-- ---------------------------------------------------------------------
CREATE TABLE horarios_pt (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    pt_id           INT NOT NULL,
    data            DATE NOT NULL,
    hora_inicio     TIME NOT NULL,
    hora_fim        TIME NOT NULL,
    ocupado         TINYINT(1) NOT NULL DEFAULT 0,
    criado_em       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_horarios_pt_inicio (pt_id, data, hora_inicio),
    UNIQUE KEY uq_horarios_id_pt (id, pt_id),
    KEY idx_horarios_data (data, ocupado),
    CONSTRAINT ck_horarios_pt_horas CHECK (hora_fim > hora_inicio),
    CONSTRAINT fk_horarios_pt_pt FOREIGN KEY (pt_id)
        REFERENCES utilizadores (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 8. avaliacoes
-- Colunas geradas (só têm valor quando a avaliação está "viva"):
--   horario_ativo_id  -> um horário só pode ter uma avaliação marcada/realizada
--                        (ao cancelar, o horário volta a poder ser escolhido)
--   socio_marcada_id  -> um sócio só pode ter uma avaliação marcada de cada vez
-- UNIQUE (id, socio_id, pt_id) serve a FK composta dos planos.
-- ---------------------------------------------------------------------
CREATE TABLE avaliacoes (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    socio_id            INT NOT NULL,
    pt_id               INT NOT NULL,
    horario_pt_id       INT NOT NULL,
    estado              ENUM('marcada', 'realizada', 'cancelada') NOT NULL DEFAULT 'marcada',
    cancelado_por       INT NULL DEFAULT NULL,
    criado_em           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    horario_ativo_id    INT GENERATED ALWAYS AS (CASE WHEN estado IN ('marcada', 'realizada') THEN horario_pt_id ELSE NULL END) VIRTUAL,
    socio_marcada_id    INT GENERATED ALWAYS AS (CASE WHEN estado = 'marcada' THEN socio_id ELSE NULL END) VIRTUAL,
    UNIQUE KEY uq_avaliacoes_horario_ativo (horario_ativo_id),
    UNIQUE KEY uq_avaliacoes_socio_marcada (socio_marcada_id),
    UNIQUE KEY uq_avaliacoes_id_socio_pt (id, socio_id, pt_id),
    KEY idx_avaliacoes_socio (socio_id, estado),
    KEY idx_avaliacoes_pt (pt_id, estado),
    KEY idx_avaliacoes_horario (horario_pt_id, pt_id),
    KEY idx_avaliacoes_cancelado_por (cancelado_por),
    -- só avaliações canceladas podem ter "cancelado_por"
    CONSTRAINT ck_avaliacoes_cancelado_por CHECK (estado = 'cancelada' OR cancelado_por IS NULL),
    CONSTRAINT fk_avaliacoes_socio FOREIGN KEY (socio_id)
        REFERENCES socios (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_avaliacoes_pt FOREIGN KEY (pt_id)
        REFERENCES utilizadores (id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_avaliacoes_horario_pt FOREIGN KEY (horario_pt_id, pt_id)
        REFERENCES horarios_pt (id, pt_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    -- RESTRICT (e não SET NULL) porque a coluna é usada no CHECK acima
    CONSTRAINT fk_avaliacoes_cancelado_por FOREIGN KEY (cancelado_por)
        REFERENCES utilizadores (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 9. medidas (uma por avaliação)
-- Unidades: peso em kg, altura em cm, perímetro da cintura em cm.
-- ---------------------------------------------------------------------
CREATE TABLE medidas (
    id                      INT AUTO_INCREMENT PRIMARY KEY,
    avaliacao_id            INT NOT NULL,
    peso                    DECIMAL(5,2) NULL DEFAULT NULL,
    altura                  DECIMAL(5,2) NULL DEFAULT NULL,
    percentagem_gordura     DECIMAL(4,1) NULL DEFAULT NULL,
    perimetro_cintura       DECIMAL(5,1) NULL DEFAULT NULL,
    observacoes             TEXT NULL,
    criado_em               DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_medidas_avaliacao (avaliacao_id),
    CONSTRAINT ck_medidas_valores CHECK (
        (peso IS NULL OR peso > 0)
        AND (altura IS NULL OR altura > 0)
        AND (percentagem_gordura IS NULL OR percentagem_gordura BETWEEN 0 AND 100)
        AND (perimetro_cintura IS NULL OR perimetro_cintura > 0)
    ),
    CONSTRAINT fk_medidas_avaliacao FOREIGN KEY (avaliacao_id)
        REFERENCES avaliacoes (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 10. planos_treino
-- FK composta: o sócio e o PT do plano têm de ser os da avaliação.
-- "Avaliação realizada" é verificado no PHP.
-- ---------------------------------------------------------------------
CREATE TABLE planos_treino (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    socio_id        INT NOT NULL,
    pt_id           INT NOT NULL,
    avaliacao_id    INT NOT NULL,
    titulo          VARCHAR(150) NOT NULL,
    conteudo        TEXT NOT NULL,
    criado_em       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_planos_treino_socio (socio_id),
    KEY idx_planos_treino_pt (pt_id),
    KEY idx_planos_treino_avaliacao (avaliacao_id, socio_id, pt_id),
    CONSTRAINT fk_planos_treino_avaliacao FOREIGN KEY (avaliacao_id, socio_id, pt_id)
        REFERENCES avaliacoes (id, socio_id, pt_id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 11. planos_alimentares
-- ---------------------------------------------------------------------
CREATE TABLE planos_alimentares (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    socio_id        INT NOT NULL,
    pt_id           INT NOT NULL,
    avaliacao_id    INT NOT NULL,
    pequeno_almoco  TEXT NULL,
    almoco          TEXT NULL,
    lanche          TEXT NULL,
    jantar          TEXT NULL,
    observacoes     TEXT NULL,
    criado_em       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_planos_alimentares_socio (socio_id),
    KEY idx_planos_alimentares_pt (pt_id),
    KEY idx_planos_alimentares_avaliacao (avaliacao_id, socio_id, pt_id),
    CONSTRAINT fk_planos_alimentares_avaliacao FOREIGN KEY (avaliacao_id, socio_id, pt_id)
        REFERENCES avaliacoes (id, socio_id, pt_id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;