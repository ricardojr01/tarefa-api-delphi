-- =========================================================
-- PROJETO: API de Gerenciamento de Tarefas (TarefaAPI)
-- SCRIPT: Criação de Banco de Dados, Tabelas, Índices e Dados
-- SGBD: SQL Server
-- =========================================================

-- 1. Criação do Banco de Dados (Opcional, caso não exista)
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'TarefaDB')
BEGIN
    CREATE DATABASE [TarefaDB];
END
GO

USE [TarefaDB];
GO

-- 2. Criação da Tabela Tarefa
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Tarefa' AND xtype='U')
BEGIN
    CREATE TABLE Tarefa (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        Titulo VARCHAR(100) NOT NULL,
        Descricao VARCHAR(500) NULL,
        Status SMALLINT NOT NULL DEFAULT 0, -- 0: Pendente, 1: Concluída, 2: Cancelada
        Prioridade SMALLINT NOT NULL CHECK (Prioridade >= 1 AND Prioridade <= 5), -- 1 a 5
        DataCriacao DATETIME NOT NULL DEFAULT GETDATE(),
        DataConclusao DATETIME NULL
    );
END
GO

-- 3. Criação do Índice Otimizado para otimizar os cálculos de SQL.
IF NOT EXISTS (SELECT name FROM sys.indexes WHERE name = N'IDX_Tarefa_Status_DataConclusao')
BEGIN
    CREATE NONCLUSTERED INDEX IDX_Tarefa_Status_DataConclusao
    ON Tarefa (Status, DataConclusao)
    INCLUDE (Prioridade); -- O INCLUDE otimiza a query de média de prioridade evitando acesso à tabela base.
END
GO

-- 4. Inserção de Dados de Exemplo (Massa de Teste)
-- Limpar tabela para testes limpos
TRUNCATE TABLE Tarefa;
GO

-- Tarefas Pendentes
INSERT INTO Tarefa (Titulo, Descricao, Status, Prioridade, DataCriacao)
VALUES 
('Estudar Delphi', 'Revisar Generics e Anonymous Methods', 0, 5, GETDATE()),
('Revisar SOLID', 'Criar resumos dos 5 princípios', 0, 4, GETDATE()),
('Setup do Banco de Dados', 'Criar scripts SQL no SQL Server', 0, 3, GETDATE());

-- Tarefas Concluídas (Algumas nos últimos 7 dias, outras mais antigas)
INSERT INTO Tarefa (Titulo, Descricao, Status, Prioridade, DataCriacao, DataConclusao)
VALUES 
('Configurar Boss', 'Instalar dependências do projeto', 1, 5, DATEADD(day, -5, GETDATE()), DATEADD(day, -4, GETDATE())),
('Entrevista Inicial', 'Participar da primeira fase', 1, 4, DATEADD(day, -10, GETDATE()), DATEADD(day, -9, GETDATE())),
('Teste Prático - Parte 1', 'Ler os requisitos', 1, 5, DATEADD(day, -2, GETDATE()), DATEADD(day, -1, GETDATE()));

-- Tarefa Cancelada
INSERT INTO Tarefa (Titulo, Descricao, Status, Prioridade, DataCriacao)
VALUES 
('Reunião de Alinhamento', 'Cancelada pelo cliente', 2, 2, GETDATE());
GO

-- Consultas de Teste do Desafio SQL:
-- 1. Total de tarefas
-- SELECT COUNT(1) AS Total FROM Tarefa;

-- 2. Média de prioridade das tarefas pendentes
-- SELECT ISNULL(AVG(CAST(Prioridade AS FLOAT)), 0) AS MediaPrioridade FROM Tarefa WHERE Status = 0;

-- 3. Concluídas nos últimos 7 dias
-- SELECT COUNT(1) AS Qtd FROM Tarefa WHERE Status = 1 AND DataConclusao >= DATEADD(day, -7, GETDATE());
