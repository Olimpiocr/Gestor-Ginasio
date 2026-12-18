-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Tempo de geração: 18-Dez-2026 às 11:22
-- Versão do servidor: 10.4.32-MariaDB
-- versão do PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `gestor_ginasio`
--

-- --------------------------------------------------------

--
-- Estrutura da tabela `aulas`
--

CREATE TABLE `aulas` (
  `id` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `descricao` text DEFAULT NULL,
  `instrutor_id` int(11) NOT NULL,
  `data` date NOT NULL,
  `hora_inicio` time NOT NULL,
  `hora_fim` time NOT NULL,
  `vagas` int(11) NOT NULL,
  `estado` enum('ativa','cancelada') NOT NULL DEFAULT 'ativa',
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Extraindo dados da tabela `aulas`
--

INSERT INTO `aulas` (`id`, `nome`, `descricao`, `instrutor_id`, `data`, `hora_inicio`, `hora_fim`, `vagas`, `estado`, `criado_em`) VALUES
(1, 'Yoga', 'Aula de yoga para todos os níveis.', 6, '2026-12-19', '10:00:00', '11:00:00', 10, 'ativa', '2026-12-18 10:21:39'),
(2, 'Spinning', 'Treino cardiovascular em bicicleta, grupo reduzido.', 5, '2026-12-19', '18:00:00', '19:00:00', 3, 'ativa', '2026-12-18 10:21:39'),
(3, 'Pilates', 'Fortalecimento do core e postura.', 6, '2026-12-20', '09:00:00', '10:00:00', 12, 'ativa', '2026-12-18 10:21:39'),
(4, 'Zumba', 'Dança fitness com música latina.', 5, '2026-12-21', '19:00:00', '20:00:00', 15, 'ativa', '2026-12-18 10:21:39'),
(5, 'HIIT', 'Treino intervalado de alta intensidade.', 5, '2026-12-22', '18:00:00', '19:00:00', 8, 'cancelada', '2026-12-18 10:21:39');

-- --------------------------------------------------------

--
-- Estrutura da tabela `avaliacoes`
--

CREATE TABLE `avaliacoes` (
  `id` int(11) NOT NULL,
  `socio_id` int(11) NOT NULL,
  `pt_id` int(11) NOT NULL,
  `horario_pt_id` int(11) NOT NULL,
  `estado` enum('marcada','realizada','cancelada') NOT NULL DEFAULT 'marcada',
  `cancelado_por` int(11) DEFAULT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  `horario_ativo_id` int(11) GENERATED ALWAYS AS (case when `estado` in ('marcada','realizada') then `horario_pt_id` else NULL end) VIRTUAL,
  `socio_marcada_id` int(11) GENERATED ALWAYS AS (case when `estado` = 'marcada' then `socio_id` else NULL end) VIRTUAL
) ;

--
-- Extraindo dados da tabela `avaliacoes`
--

INSERT INTO `avaliacoes` (`id`, `socio_id`, `pt_id`, `horario_pt_id`, `estado`, `cancelado_por`, `criado_em`) VALUES
(1, 1, 3, 1, 'realizada', NULL, '2026-12-18 10:21:39'),
(2, 2, 4, 2, 'marcada', NULL, '2026-12-18 10:21:39'),
(3, 4, 3, 3, 'cancelada', 10, '2026-12-18 10:21:39');

-- --------------------------------------------------------

--
-- Estrutura da tabela `horarios_pt`
--

CREATE TABLE `horarios_pt` (
  `id` int(11) NOT NULL,
  `pt_id` int(11) NOT NULL,
  `data` date NOT NULL,
  `hora_inicio` time NOT NULL,
  `hora_fim` time NOT NULL,
  `ocupado` tinyint(1) NOT NULL DEFAULT 0,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Extraindo dados da tabela `horarios_pt`
--

INSERT INTO `horarios_pt` (`id`, `pt_id`, `data`, `hora_inicio`, `hora_fim`, `ocupado`, `criado_em`) VALUES
(1, 3, '2026-12-11', '10:00:00', '11:00:00', 1, '2026-12-18 10:21:39'),
(2, 4, '2026-12-20', '10:00:00', '11:00:00', 1, '2026-12-18 10:21:39'),
(3, 3, '2026-12-19', '09:00:00', '10:00:00', 0, '2026-12-18 10:21:39'),
(4, 3, '2026-12-19', '10:00:00', '11:00:00', 0, '2026-12-18 10:21:39'),
(5, 3, '2026-12-21', '16:00:00', '17:00:00', 0, '2026-12-18 10:21:39'),
(6, 4, '2026-12-20', '11:00:00', '12:00:00', 0, '2026-12-18 10:21:39'),
(7, 4, '2026-12-20', '15:00:00', '16:00:00', 0, '2026-12-18 10:21:39'),
(8, 4, '2026-12-22', '09:00:00', '10:00:00', 0, '2026-12-18 10:21:39');

-- --------------------------------------------------------

--
-- Estrutura da tabela `medidas`
--

CREATE TABLE `medidas` (
  `id` int(11) NOT NULL,
  `avaliacao_id` int(11) NOT NULL,
  `peso` decimal(5,2) DEFAULT NULL,
  `altura` decimal(5,2) DEFAULT NULL,
  `percentagem_gordura` decimal(4,1) DEFAULT NULL,
  `perimetro_cintura` decimal(5,1) DEFAULT NULL,
  `observacoes` text DEFAULT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Extraindo dados da tabela `medidas`
--

INSERT INTO `medidas` (`id`, `avaliacao_id`, `peso`, `altura`, `percentagem_gordura`, `perimetro_cintura`, `observacoes`, `criado_em`) VALUES
(1, 1, 82.50, 178.00, 21.5, 91.0, 'Objetivo: perder gordura e ganhar resistência. Sem lesões a registar.', '2026-12-18 10:21:39');

-- --------------------------------------------------------

--
-- Estrutura da tabela `pagamentos`
--

CREATE TABLE `pagamentos` (
  `id` int(11) NOT NULL,
  `socio_id` int(11) NOT NULL,
  `plano_adesao_id` int(11) NOT NULL,
  `valor` decimal(8,2) NOT NULL,
  `data_pagamento` date DEFAULT NULL,
  `estado` enum('pago','pendente','em_atraso') NOT NULL DEFAULT 'pago',
  `registado_por` int(11) NOT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Extraindo dados da tabela `pagamentos`
--

INSERT INTO `pagamentos` (`id`, `socio_id`, `plano_adesao_id`, `valor`, `data_pagamento`, `estado`, `registado_por`, `criado_em`) VALUES
(1, 1, 1, 30.00, '2026-12-08', 'pago', 2, '2026-12-18 10:21:39'),
(2, 2, 2, 80.00, '2026-11-18', 'pago', 2, '2026-12-18 10:21:39'),
(3, 3, 3, 280.00, '2026-07-06', 'pago', 2, '2026-12-18 10:21:39'),
(4, 4, 1, 30.00, NULL, 'pendente', 2, '2026-12-18 10:21:39'),
(5, 5, 2, 80.00, '2026-09-09', 'pago', 2, '2026-12-18 10:21:39'),
(6, 5, 2, 80.00, NULL, 'em_atraso', 2, '2026-12-18 10:21:39'),
(7, 6, 1, 30.00, '2026-12-13', 'pago', 2, '2026-12-18 10:21:39');

-- --------------------------------------------------------

--
-- Estrutura da tabela `planos_adesao`
--

CREATE TABLE `planos_adesao` (
  `id` int(11) NOT NULL,
  `nome` varchar(50) NOT NULL,
  `duracao_meses` int(11) NOT NULL,
  `preco` decimal(8,2) NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1
) ;

--
-- Extraindo dados da tabela `planos_adesao`
--

INSERT INTO `planos_adesao` (`id`, `nome`, `duracao_meses`, `preco`, `ativo`) VALUES
(1, 'mensal', 1, 30.00, 1),
(2, 'trimestral', 3, 80.00, 1),
(3, 'anual', 12, 280.00, 1);

-- --------------------------------------------------------

--
-- Estrutura da tabela `planos_alimentares`
--

CREATE TABLE `planos_alimentares` (
  `id` int(11) NOT NULL,
  `socio_id` int(11) NOT NULL,
  `pt_id` int(11) NOT NULL,
  `avaliacao_id` int(11) NOT NULL,
  `pequeno_almoco` text DEFAULT NULL,
  `almoco` text DEFAULT NULL,
  `lanche` text DEFAULT NULL,
  `jantar` text DEFAULT NULL,
  `observacoes` text DEFAULT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `planos_alimentares`
--

INSERT INTO `planos_alimentares` (`id`, `socio_id`, `pt_id`, `avaliacao_id`, `pequeno_almoco`, `almoco`, `lanche`, `jantar`, `observacoes`, `criado_em`) VALUES
(1, 1, 3, 1, 'Aveia com leite e fruta; 1 café sem açúcar.', 'Peito de frango grelhado, arroz integral e legumes.', 'Iogurte natural e um punhado de frutos secos.', 'Peixe assado com batata cozida e salada.', 'Beber pelo menos 1,5 L de água por dia. Evitar refrigerantes e doces.', '2026-12-18 10:21:39');

-- --------------------------------------------------------

--
-- Estrutura da tabela `planos_treino`
--

CREATE TABLE `planos_treino` (
  `id` int(11) NOT NULL,
  `socio_id` int(11) NOT NULL,
  `pt_id` int(11) NOT NULL,
  `avaliacao_id` int(11) NOT NULL,
  `titulo` varchar(150) NOT NULL,
  `conteudo` text NOT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `planos_treino`
--

INSERT INTO `planos_treino` (`id`, `socio_id`, `pt_id`, `avaliacao_id`, `titulo`, `conteudo`, `criado_em`) VALUES
(1, 1, 3, 1, 'Plano de treino - fase 1 (4 semanas)', 'Segunda: peito e tríceps (4x10).\nTerça: cardio 30 min.\nQuarta: costas e bíceps (4x10).\nQuinta: descanso ativo.\nSexta: pernas e glúteos (4x12).\nSábado: cardio 40 min.', '2026-12-18 10:21:39');

-- --------------------------------------------------------

--
-- Estrutura da tabela `reservas_aulas`
--

CREATE TABLE `reservas_aulas` (
  `id` int(11) NOT NULL,
  `aula_id` int(11) NOT NULL,
  `socio_id` int(11) NOT NULL,
  `estado` enum('ativa','cancelada') NOT NULL DEFAULT 'ativa',
  `reservado_por` int(11) NOT NULL,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp(),
  `aula_ativa_id` int(11) GENERATED ALWAYS AS (case when `estado` = 'ativa' then `aula_id` else NULL end) VIRTUAL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Extraindo dados da tabela `reservas_aulas`
--

INSERT INTO `reservas_aulas` (`id`, `aula_id`, `socio_id`, `estado`, `reservado_por`, `criado_em`) VALUES
(1, 2, 1, 'ativa', 7, '2026-12-18 10:21:39'),
(2, 2, 2, 'ativa', 8, '2026-12-18 10:21:39'),
(3, 2, 3, 'ativa', 9, '2026-12-18 10:21:39'),
(4, 2, 6, 'cancelada', 2, '2026-12-18 10:21:39'),
(5, 1, 2, 'ativa', 8, '2026-12-18 10:21:39'),
(6, 1, 3, 'ativa', 2, '2026-12-18 10:21:39'),
(7, 1, 1, 'cancelada', 7, '2026-12-18 10:21:39'),
(8, 3, 1, 'ativa', 7, '2026-12-18 10:21:39'),
(9, 3, 6, 'ativa', 2, '2026-12-18 10:21:39');

-- --------------------------------------------------------

--
-- Estrutura da tabela `socios`
--

CREATE TABLE `socios` (
  `id` int(11) NOT NULL,
  `utilizador_id` int(11) DEFAULT NULL,
  `nome` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `telefone` varchar(20) DEFAULT NULL,
  `data_nascimento` date DEFAULT NULL,
  `plano_adesao_id` int(11) NOT NULL,
  `data_inicio` date NOT NULL,
  `data_validade` date NOT NULL,
  `estado_pagamento` enum('pago','pendente','em_atraso') NOT NULL DEFAULT 'pendente',
  `pt_id` int(11) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Extraindo dados da tabela `socios`
--

INSERT INTO `socios` (`id`, `utilizador_id`, `nome`, `email`, `telefone`, `data_nascimento`, `plano_adesao_id`, `data_inicio`, `data_validade`, `estado_pagamento`, `pt_id`, `ativo`, `criado_em`) VALUES
(1, 7, 'João Pereira', 'joao@ginasio.test', '912000001', '1995-03-14', 1, '2026-12-08', '2027-01-07', 'pago', 3, 1, '2026-12-18 10:21:39'),
(2, 8, 'Sofia Rocha', 'sofia@ginasio.test', '912000002', '1998-07-02', 2, '2026-11-18', '2027-02-16', 'pago', 4, 1, '2026-12-18 10:21:39'),
(3, 9, 'Tiago Almeida', 'tiago@ginasio.test', '912000003', '1990-11-23', 3, '2026-07-06', '2027-07-06', 'pago', NULL, 1, '2026-12-18 10:21:39'),
(4, 10, 'Beatriz Nunes', 'beatriz@ginasio.test', '912000004', '2000-01-30', 1, '2026-11-23', '2026-12-23', 'pendente', 3, 1, '2026-12-18 10:21:39'),
(5, 11, 'Miguel Santos', 'miguel@ginasio.test', '912000005', '1988-09-09', 2, '2026-09-09', '2026-12-08', 'em_atraso', NULL, 1, '2026-12-18 10:21:39'),
(6, NULL, 'Rita Carvalho', 'rita@exemplo.test', '912000006', '1993-05-18', 1, '2026-12-13', '2027-01-12', 'pago', NULL, 1, '2026-12-18 10:21:39');

-- --------------------------------------------------------

--
-- Estrutura da tabela `utilizadores`
--

CREATE TABLE `utilizadores` (
  `id` int(11) NOT NULL,
  `nome` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `perfil` enum('admin','rececionista','treinador','socio') NOT NULL,
  `tipo_treinador` enum('pt','instrutor') DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT 1,
  `criado_em` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Extraindo dados da tabela `utilizadores`
--

INSERT INTO `utilizadores` (`id`, `nome`, `email`, `password_hash`, `perfil`, `tipo_treinador`, `ativo`, `criado_em`) VALUES
(1, 'Admin', 'admin@ginasio.test', '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC', 'admin', NULL, 1, '2026-12-18 10:21:39'),
(2, 'Carla Mendes', 'rececao@ginasio.test', '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC', 'rececionista', NULL, 1, '2026-12-18 10:21:39'),
(3, 'Bruno Costa', 'bruno.pt@ginasio.test', '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC', 'treinador', 'pt', 1, '2026-12-18 10:21:39'),
(4, 'Marta Silva', 'marta.pt@ginasio.test', '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC', 'treinador', 'pt', 1, '2026-12-18 10:21:39'),
(5, 'Ricardo Lopes', 'ricardo.aulas@ginasio.test', '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC', 'treinador', 'instrutor', 1, '2026-12-18 10:21:39'),
(6, 'Inês Pacheco', 'ines.aulas@ginasio.test', '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC', 'treinador', 'instrutor', 1, '2026-12-18 10:21:39'),
(7, 'João Pereira', 'joao@ginasio.test', '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC', 'socio', NULL, 1, '2026-12-18 10:21:39'),
(8, 'Sofia Rocha', 'sofia@ginasio.test', '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC', 'socio', NULL, 1, '2026-12-18 10:21:39'),
(9, 'Tiago Almeida', 'tiago@ginasio.test', '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC', 'socio', NULL, 1, '2026-12-18 10:21:39'),
(10, 'Beatriz Nunes', 'beatriz@ginasio.test', '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC', 'socio', NULL, 1, '2026-12-18 10:21:39'),
(11, 'Miguel Santos', 'miguel@ginasio.test', '$2y$10$VCyrIk6qlCHufRmzW7bLsO8rLFTShH8F7yvExOKGwE1XtkOsJiPXC', 'socio', NULL, 1, '2026-12-18 10:21:39');

--
-- Índices para tabelas despejadas
--

--
-- Índices para tabela `aulas`
--
ALTER TABLE `aulas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_aulas_instrutor_horario` (`instrutor_id`,`data`,`hora_inicio`),
  ADD KEY `idx_aulas_data` (`data`,`hora_inicio`);

--
-- Índices para tabela `avaliacoes`
--
ALTER TABLE `avaliacoes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_avaliacoes_id_socio_pt` (`id`,`socio_id`,`pt_id`),
  ADD UNIQUE KEY `uq_avaliacoes_horario_ativo` (`horario_ativo_id`),
  ADD UNIQUE KEY `uq_avaliacoes_socio_marcada` (`socio_marcada_id`),
  ADD KEY `idx_avaliacoes_socio` (`socio_id`,`estado`),
  ADD KEY `idx_avaliacoes_pt` (`pt_id`,`estado`),
  ADD KEY `idx_avaliacoes_horario` (`horario_pt_id`,`pt_id`),
  ADD KEY `idx_avaliacoes_cancelado_por` (`cancelado_por`);

--
-- Índices para tabela `horarios_pt`
--
ALTER TABLE `horarios_pt`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_horarios_pt_inicio` (`pt_id`,`data`,`hora_inicio`),
  ADD UNIQUE KEY `uq_horarios_id_pt` (`id`,`pt_id`),
  ADD KEY `idx_horarios_data` (`data`,`ocupado`);

--
-- Índices para tabela `medidas`
--
ALTER TABLE `medidas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_medidas_avaliacao` (`avaliacao_id`);

--
-- Índices para tabela `pagamentos`
--
ALTER TABLE `pagamentos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_pagamentos_socio` (`socio_id`,`data_pagamento`),
  ADD KEY `idx_pagamentos_plano` (`plano_adesao_id`),
  ADD KEY `idx_pagamentos_registado_por` (`registado_por`),
  ADD KEY `idx_pagamentos_estado` (`estado`);

--
-- Índices para tabela `planos_adesao`
--
ALTER TABLE `planos_adesao`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_planos_adesao_nome` (`nome`);

--
-- Índices para tabela `planos_alimentares`
--
ALTER TABLE `planos_alimentares`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_planos_alimentares_socio` (`socio_id`),
  ADD KEY `idx_planos_alimentares_pt` (`pt_id`),
  ADD KEY `idx_planos_alimentares_avaliacao` (`avaliacao_id`,`socio_id`,`pt_id`);

--
-- Índices para tabela `planos_treino`
--
ALTER TABLE `planos_treino`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_planos_treino_socio` (`socio_id`),
  ADD KEY `idx_planos_treino_pt` (`pt_id`),
  ADD KEY `idx_planos_treino_avaliacao` (`avaliacao_id`,`socio_id`,`pt_id`);

--
-- Índices para tabela `reservas_aulas`
--
ALTER TABLE `reservas_aulas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_reservas_socio_aula_ativa` (`socio_id`,`aula_ativa_id`),
  ADD KEY `idx_reservas_aula` (`aula_id`,`estado`),
  ADD KEY `idx_reservas_reservado_por` (`reservado_por`);

--
-- Índices para tabela `socios`
--
ALTER TABLE `socios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_socios_email` (`email`),
  ADD UNIQUE KEY `uq_socios_utilizador` (`utilizador_id`),
  ADD KEY `idx_socios_nome` (`nome`),
  ADD KEY `idx_socios_plano` (`plano_adesao_id`),
  ADD KEY `idx_socios_pt` (`pt_id`),
  ADD KEY `idx_socios_estado_validade` (`estado_pagamento`,`data_validade`);

--
-- Índices para tabela `utilizadores`
--
ALTER TABLE `utilizadores`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_utilizadores_email` (`email`),
  ADD KEY `idx_utilizadores_perfil` (`perfil`,`tipo_treinador`);

--
-- AUTO_INCREMENT de tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `aulas`
--
ALTER TABLE `aulas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `avaliacoes`
--
ALTER TABLE `avaliacoes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `horarios_pt`
--
ALTER TABLE `horarios_pt`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `medidas`
--
ALTER TABLE `medidas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `pagamentos`
--
ALTER TABLE `pagamentos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `planos_adesao`
--
ALTER TABLE `planos_adesao`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `planos_alimentares`
--
ALTER TABLE `planos_alimentares`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de tabela `planos_treino`
--
ALTER TABLE `planos_treino`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de tabela `reservas_aulas`
--
ALTER TABLE `reservas_aulas`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de tabela `socios`
--
ALTER TABLE `socios`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `utilizadores`
--
ALTER TABLE `utilizadores`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Restrições para despejos de tabelas
--

--
-- Limitadores para a tabela `aulas`
--
ALTER TABLE `aulas`
  ADD CONSTRAINT `fk_aulas_instrutor` FOREIGN KEY (`instrutor_id`) REFERENCES `utilizadores` (`id`) ON UPDATE CASCADE;

--
-- Limitadores para a tabela `avaliacoes`
--
ALTER TABLE `avaliacoes`
  ADD CONSTRAINT `fk_avaliacoes_cancelado_por` FOREIGN KEY (`cancelado_por`) REFERENCES `utilizadores` (`id`),
  ADD CONSTRAINT `fk_avaliacoes_horario_pt` FOREIGN KEY (`horario_pt_id`,`pt_id`) REFERENCES `horarios_pt` (`id`, `pt_id`),
  ADD CONSTRAINT `fk_avaliacoes_pt` FOREIGN KEY (`pt_id`) REFERENCES `utilizadores` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_avaliacoes_socio` FOREIGN KEY (`socio_id`) REFERENCES `socios` (`id`);

--
-- Limitadores para a tabela `horarios_pt`
--
ALTER TABLE `horarios_pt`
  ADD CONSTRAINT `fk_horarios_pt_pt` FOREIGN KEY (`pt_id`) REFERENCES `utilizadores` (`id`) ON UPDATE CASCADE;

--
-- Limitadores para a tabela `medidas`
--
ALTER TABLE `medidas`
  ADD CONSTRAINT `fk_medidas_avaliacao` FOREIGN KEY (`avaliacao_id`) REFERENCES `avaliacoes` (`id`) ON UPDATE CASCADE;

--
-- Limitadores para a tabela `pagamentos`
--
ALTER TABLE `pagamentos`
  ADD CONSTRAINT `fk_pagamentos_plano` FOREIGN KEY (`plano_adesao_id`) REFERENCES `planos_adesao` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pagamentos_registado_por` FOREIGN KEY (`registado_por`) REFERENCES `utilizadores` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pagamentos_socio` FOREIGN KEY (`socio_id`) REFERENCES `socios` (`id`) ON UPDATE CASCADE;

--
-- Limitadores para a tabela `planos_alimentares`
--
ALTER TABLE `planos_alimentares`
  ADD CONSTRAINT `fk_planos_alimentares_avaliacao` FOREIGN KEY (`avaliacao_id`,`socio_id`,`pt_id`) REFERENCES `avaliacoes` (`id`, `socio_id`, `pt_id`);

--
-- Limitadores para a tabela `planos_treino`
--
ALTER TABLE `planos_treino`
  ADD CONSTRAINT `fk_planos_treino_avaliacao` FOREIGN KEY (`avaliacao_id`,`socio_id`,`pt_id`) REFERENCES `avaliacoes` (`id`, `socio_id`, `pt_id`);

--
-- Limitadores para a tabela `reservas_aulas`
--
ALTER TABLE `reservas_aulas`
  ADD CONSTRAINT `fk_reservas_aula` FOREIGN KEY (`aula_id`) REFERENCES `aulas` (`id`),
  ADD CONSTRAINT `fk_reservas_reservado_por` FOREIGN KEY (`reservado_por`) REFERENCES `utilizadores` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_reservas_socio` FOREIGN KEY (`socio_id`) REFERENCES `socios` (`id`);

--
-- Limitadores para a tabela `socios`
--
ALTER TABLE `socios`
  ADD CONSTRAINT `fk_socios_plano` FOREIGN KEY (`plano_adesao_id`) REFERENCES `planos_adesao` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_socios_pt` FOREIGN KEY (`pt_id`) REFERENCES `utilizadores` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_socios_utilizador` FOREIGN KEY (`utilizador_id`) REFERENCES `utilizadores` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
