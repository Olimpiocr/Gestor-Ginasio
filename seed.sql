-- =====================================================================
-- Gestor de Ginásio - Dados de teste (Sprint 1)
-- Importar DEPOIS de database/schema.sql.
--
-- Todos os utilizadores têm a password de teste: teste123
-- (hash bcrypt gerado com password_hash('teste123', PASSWORD_DEFAULT),
--  compatível com password_verify() do PHP). NÃO usar passwords reais.
--
-- As datas de aulas, horários e validades são relativas a CURDATE(), para
-- os dados de teste continuarem a fazer sentido quando forem importados.
-- Pode ser reimportado: limpa as tabelas antes de inserir.
-- =====================================================================

USE gestor_ginasio;

SET NAMES utf8mb4;
-- Limpa as tabelas pela ordem inversa das dependências (DELETE em vez de
-- TRUNCATE, que o MySQL/MariaDB não deixa usar em tabelas referenciadas por FK)
DELETE FROM planos_alimentares;
DELETE FROM planos_treino;
DELETE FROM medidas;
DELETE FROM avaliacoes;
DELETE FROM horarios_pt;
DELETE FROM reservas_aulas;
DELETE FROM aulas;
DELETE FROM pagamentos;
DELETE FROM socios;
DELETE FROM planos_adesao;
DELETE FROM utilizadores;

ALTER TABLE planos_alimentares AUTO_INCREMENT = 1;
ALTER TABLE planos_treino AUTO_INCREMENT = 1;
ALTER TABLE medidas AUTO_INCREMENT = 1;
ALTER TABLE avaliacoes AUTO_INCREMENT = 1;
ALTER TABLE horarios_pt AUTO_INCREMENT = 1;
ALTER TABLE reservas_aulas AUTO_INCREMENT = 1;
ALTER TABLE aulas AUTO_INCREMENT = 1;
ALTER TABLE pagamentos AUTO_INCREMENT = 1;
ALTER TABLE socios AUTO_INCREMENT = 1;
ALTER TABLE planos_adesao AUTO_INCREMENT = 1;
ALTER TABLE utilizadores AUTO_INCREMENT = 1;

SET @hash = '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC';

-- ---------------------------------------------------------------------
-- utilizadores (11): 1 admin, 1 rececionista, 2 PT, 2 instrutores, 5 sócios
-- ---------------------------------------------------------------------
INSERT INTO utilizadores (id, nome, email, password_hash, perfil, tipo_treinador, ativo) VALUES
(1,  'Admin',   'admin@ginasio.test',          @hash, 'admin',        NULL,        1),
(2,  'Carla Mendes',   'rececao@ginasio.test',        @hash, 'rececionista', NULL,        1),
(3,  'Bruno Costa',    'bruno.pt@ginasio.test',       @hash, 'treinador',    'pt',        1),
(4,  'Marta Silva',    'marta.pt@ginasio.test',       @hash, 'treinador',    'pt',        1),
(5,  'Ricardo Lopes',  'ricardo.aulas@ginasio.test',  @hash, 'treinador',    'instrutor', 1),
(6,  'Inês Pacheco',   'ines.aulas@ginasio.test',     @hash, 'treinador',    'instrutor', 1),
(7,  'João Pereira',   'joao@ginasio.test',           @hash, 'socio',        NULL,        1),
(8,  'Sofia Rocha',    'sofia@ginasio.test',          @hash, 'socio',        NULL,        1),
(9,  'Tiago Almeida',  'tiago@ginasio.test',          @hash, 'socio',        NULL,        1),
(10, 'Beatriz Nunes',  'beatriz@ginasio.test',        @hash, 'socio',        NULL,        1),
(11, 'Miguel Santos',  'miguel@ginasio.test',         @hash, 'socio',        NULL,        1);

-- ---------------------------------------------------------------------
-- planos_adesao
-- ---------------------------------------------------------------------
INSERT INTO planos_adesao (id, nome, duracao_meses, preco, ativo) VALUES
(1, 'mensal',     1,  30.00, 1),
(2, 'trimestral', 3,  80.00, 1),
(3, 'anual',      12, 280.00, 1);

-- ---------------------------------------------------------------------
-- socios (6): 5 com conta + 1 registado pela receção ainda sem conta
--  1 João    mensal,     pago,      com PT (Bruno)
--  2 Sofia   trimestral, pago,      com PT (Marta), avaliação marcada
--  3 Tiago   anual,      pago,      sem PT
--  4 Beatriz mensal,     pendente,  com PT (Bruno)
--  5 Miguel  trimestral, em atraso, plano EXPIRADO, sem PT
--  6 Rita    mensal,     pago,      sem PT, sem conta (utilizador_id NULL)
-- ---------------------------------------------------------------------
INSERT INTO socios (id, utilizador_id, nome, email, telefone, data_nascimento, plano_adesao_id, data_inicio, data_validade, estado_pagamento, pt_id, ativo) VALUES
(1, 7,    'João Pereira',  'joao@ginasio.test',    '912000001', '1995-03-14', 1, DATE_SUB(CURDATE(), INTERVAL 10 DAY),  DATE_ADD(CURDATE(), INTERVAL 20 DAY),  'pago',      3,    1),
(2, 8,    'Sofia Rocha',   'sofia@ginasio.test',   '912000002', '1998-07-02', 2, DATE_SUB(CURDATE(), INTERVAL 30 DAY),  DATE_ADD(CURDATE(), INTERVAL 60 DAY),  'pago',      4,    1),
(3, 9,    'Tiago Almeida', 'tiago@ginasio.test',   '912000003', '1990-11-23', 3, DATE_SUB(CURDATE(), INTERVAL 165 DAY), DATE_ADD(CURDATE(), INTERVAL 200 DAY), 'pago',      NULL, 1),
(4, 10,   'Beatriz Nunes', 'beatriz@ginasio.test', '912000004', '2000-01-30', 1, DATE_SUB(CURDATE(), INTERVAL 25 DAY),  DATE_ADD(CURDATE(), INTERVAL 5 DAY),   'pendente',  3,    1),
(5, 11,   'Miguel Santos', 'miguel@ginasio.test',  '912000005', '1988-09-09', 2, DATE_SUB(CURDATE(), INTERVAL 100 DAY), DATE_SUB(CURDATE(), INTERVAL 10 DAY),  'em_atraso', NULL, 1),
(6, NULL, 'Rita Carvalho', 'rita@exemplo.test',    '912000006', '1993-05-18', 1, DATE_SUB(CURDATE(), INTERVAL 5 DAY),   DATE_ADD(CURDATE(), INTERVAL 25 DAY),  'pago',      NULL, 1);

-- ---------------------------------------------------------------------
-- pagamentos (simulados), registados pela rececionista (id 2)
-- ---------------------------------------------------------------------
INSERT INTO pagamentos (id, socio_id, plano_adesao_id, valor, data_pagamento, estado, registado_por) VALUES
(1, 1, 1,  30.00, DATE_SUB(CURDATE(), INTERVAL 10 DAY),  'pago',      2),
(2, 2, 2,  80.00, DATE_SUB(CURDATE(), INTERVAL 30 DAY),  'pago',      2),
(3, 3, 3, 280.00, DATE_SUB(CURDATE(), INTERVAL 165 DAY), 'pago',      2),
(4, 4, 1,  30.00, NULL,                                   'pendente',  2),
(5, 5, 2,  80.00, DATE_SUB(CURDATE(), INTERVAL 100 DAY), 'pago',      2),
(6, 5, 2,  80.00, NULL,                                   'em_atraso', 2),
(7, 6, 1,  30.00, DATE_SUB(CURDATE(), INTERVAL 5 DAY),   'pago',      2);

-- ---------------------------------------------------------------------
-- aulas (instrutores: Ricardo = 5, Inês = 6)
--  2 Spinning: 3 vagas, 3 reservas ativas -> CHEIA
--  5 HIIT: cancelada
-- ---------------------------------------------------------------------
INSERT INTO aulas (id, nome, descricao, instrutor_id, data, hora_inicio, hora_fim, vagas, estado) VALUES
(1, 'Yoga',     'Aula de yoga para todos os níveis.',                 6, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '10:00:00', '11:00:00', 10, 'ativa'),
(2, 'Spinning', 'Treino cardiovascular em bicicleta, grupo reduzido.', 5, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '18:00:00', '19:00:00', 3,  'ativa'),
(3, 'Pilates',  'Fortalecimento do core e postura.',                  6, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '09:00:00', '10:00:00', 12, 'ativa'),
(4, 'Zumba',    'Dança fitness com música latina.',                   5, DATE_ADD(CURDATE(), INTERVAL 3 DAY), '19:00:00', '20:00:00', 15, 'ativa'),
(5, 'HIIT',     'Treino intervalado de alta intensidade.',            5, DATE_ADD(CURDATE(), INTERVAL 4 DAY), '18:00:00', '19:00:00', 8,  'cancelada');

-- ---------------------------------------------------------------------
-- reservas_aulas (reservado_por: o próprio sócio ou a rececionista)
-- ---------------------------------------------------------------------
INSERT INTO reservas_aulas (id, aula_id, socio_id, estado, reservado_por) VALUES
(1, 2, 1, 'ativa',     7),
(2, 2, 2, 'ativa',     8),
(3, 2, 3, 'ativa',     9),
(4, 2, 6, 'cancelada', 2),
(5, 1, 2, 'ativa',     8),
(6, 1, 3, 'ativa',     2),
(7, 1, 1, 'cancelada', 7),
(8, 3, 1, 'ativa',     7),
(9, 3, 6, 'ativa',     2);

-- ---------------------------------------------------------------------
-- horarios_pt (PT: Bruno = 3, Marta = 4)
--  1 e 2 ocupados (avaliações realizada e marcada); 3 libertado por cancelamento
--  4 a 8 livres
-- ---------------------------------------------------------------------
INSERT INTO horarios_pt (id, pt_id, data, hora_inicio, hora_fim, ocupado) VALUES
(1, 3, DATE_SUB(CURDATE(), INTERVAL 7 DAY), '10:00:00', '11:00:00', 1),
(2, 4, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '10:00:00', '11:00:00', 1),
(3, 3, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '09:00:00', '10:00:00', 0),
(4, 3, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '10:00:00', '11:00:00', 0),
(5, 3, DATE_ADD(CURDATE(), INTERVAL 3 DAY), '16:00:00', '17:00:00', 0),
(6, 4, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '11:00:00', '12:00:00', 0),
(7, 4, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '15:00:00', '16:00:00', 0),
(8, 4, DATE_ADD(CURDATE(), INTERVAL 4 DAY), '09:00:00', '10:00:00', 0);

-- ---------------------------------------------------------------------
-- avaliacoes
--  1 João:    realizada (Bruno, horário 1)
--  2 Sofia:   marcada   (Marta, horário 2)
--  3 Beatriz: cancelada por ela própria (Bruno, horário 3, que ficou livre)
-- ---------------------------------------------------------------------
INSERT INTO avaliacoes (id, socio_id, pt_id, horario_pt_id, estado, cancelado_por) VALUES
(1, 1, 3, 1, 'realizada', NULL),
(2, 2, 4, 2, 'marcada',   NULL),
(3, 4, 3, 3, 'cancelada', 10);

-- ---------------------------------------------------------------------
-- medidas, plano de treino e plano alimentar da avaliação realizada (1)
-- ---------------------------------------------------------------------
INSERT INTO medidas (id, avaliacao_id, peso, altura, percentagem_gordura, perimetro_cintura, observacoes) VALUES
(1, 1, 82.50, 178.00, 21.5, 91.0, 'Objetivo: perder gordura e ganhar resistência. Sem lesões a registar.');

INSERT INTO planos_treino (id, socio_id, pt_id, avaliacao_id, titulo, conteudo) VALUES
(1, 1, 3, 1, 'Plano de treino - fase 1 (4 semanas)',
 'Segunda: peito e tríceps (4x10).\nTerça: cardio 30 min.\nQuarta: costas e bíceps (4x10).\nQuinta: descanso ativo.\nSexta: pernas e glúteos (4x12).\nSábado: cardio 40 min.');

INSERT INTO planos_alimentares (id, socio_id, pt_id, avaliacao_id, pequeno_almoco, almoco, lanche, jantar, observacoes) VALUES
(1, 1, 3, 1,
 'Aveia com leite e fruta; 1 café sem açúcar.',
 'Peito de frango grelhado, arroz integral e legumes.',
 'Iogurte natural e um punhado de frutos secos.',
 'Peixe assado com batata cozida e salada.',
 'Beber pelo menos 1,5 L de água por dia. Evitar refrigerantes e doces.');