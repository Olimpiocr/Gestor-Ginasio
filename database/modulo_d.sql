-- =====================================================================
-- Módulo D: PT, avaliação física, medidas, plano de treino e alimentar
-- Responsável: Pessoa D
--
-- Depende das tabelas staff e socios (database/schema.sql, Pessoa B).
-- Importar SEMPRE o schema.sql primeiro e só depois este ficheiro.
--
-- Regras verificadas no PHP (não na base de dados):
--   - pt_id tem de ser um staff com perfil 'treinador' e tipo_treinador 'pt'
--   - um PT não pode ter horários sobrepostos (regra 8)
--   - o sócio tem plano ativo e pagamentos em dia (regras 1 e 2)
--   - o sócio tem no máximo uma avaliação 'marcada' de cada vez (regra 7)
--   - os planos só são criados com a avaliação 'realizada' (regra 9)
-- =====================================================================

-- Horários livres que cada PT define para avaliações.
-- 'livre': pode ser escolhido; 'reservado': já tem uma avaliação marcada.
-- Ao cancelar a avaliação, o horário volta a 'livre' (regra 6).
CREATE TABLE horarios_pt (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pt_id INT NOT NULL,
    data_hora_inicio DATETIME NOT NULL,
    data_hora_fim DATETIME NOT NULL,
    estado ENUM('livre', 'reservado') NOT NULL DEFAULT 'livre',
    data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (pt_id, data_hora_inicio),
    FOREIGN KEY (pt_id) REFERENCES staff(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Avaliações físicas marcadas pelos sócios num horário livre do PT.
-- Estados: 'marcada' -> 'realizada' (pelo PT) ou 'cancelada' (pelo rececionista ou admin).
CREATE TABLE avaliacoes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    socio_id INT NOT NULL,
    pt_id INT NOT NULL,
    horario_id INT NOT NULL,
    estado ENUM('marcada', 'realizada', 'cancelada') NOT NULL DEFAULT 'marcada',
    data_marcacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    cancelada_por INT NULL,
    data_cancelamento DATETIME NULL,
    FOREIGN KEY (socio_id) REFERENCES socios(id),
    FOREIGN KEY (pt_id) REFERENCES staff(id),
    FOREIGN KEY (horario_id) REFERENCES horarios_pt(id),
    FOREIGN KEY (cancelada_por) REFERENCES staff(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Medidas registadas pelo PT numa avaliação realizada (uma por avaliação).
CREATE TABLE medidas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    avaliacao_id INT NOT NULL UNIQUE,
    peso_kg DECIMAL(5,2) NOT NULL,
    altura_cm DECIMAL(5,1) NOT NULL,
    percentagem_gordura DECIMAL(4,1) NULL,
    massa_muscular_kg DECIMAL(5,2) NULL,
    perimetro_cintura_cm DECIMAL(5,1) NULL,
    perimetro_anca_cm DECIMAL(5,1) NULL,
    observacoes TEXT NULL,
    data_registo DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (avaliacao_id) REFERENCES avaliacoes(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Plano de treino criado pelo PT depois da avaliação (um por avaliação).
-- O sócio e o PT obtêm-se através da avaliação.
CREATE TABLE planos_treino (
    id INT AUTO_INCREMENT PRIMARY KEY,
    avaliacao_id INT NOT NULL UNIQUE,
    descricao TEXT NOT NULL,
    data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (avaliacao_id) REFERENCES avaliacoes(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Plano alimentar: texto por refeição, sem calorias nem macros (MVP).
CREATE TABLE planos_alimentares (
    id INT AUTO_INCREMENT PRIMARY KEY,
    avaliacao_id INT NOT NULL UNIQUE,
    pequeno_almoco TEXT NULL,
    lanche_manha TEXT NULL,
    almoco TEXT NULL,
    lanche_tarde TEXT NULL,
    jantar TEXT NULL,
    ceia TEXT NULL,
    observacoes TEXT NULL,
    data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (avaliacao_id) REFERENCES avaliacoes(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
