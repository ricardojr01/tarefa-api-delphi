# TarefaAPI - API REST com Delphi 🚀

Este projeto é uma API RESTful desenvolvida em Delphi, criada para gerenciar tarefas e resolver um desafio de lógica SQL focado em alta performance. A arquitetura foi desenhada com forte embasamento em **Clean Code**, **Princípios SOLID** e **Padrões de Projeto (Design Patterns)**.

## 🛠️ Stack Tecnológica
*   **Linguagem:** Delphi (Testado na versão 12)
*   **Web Framework:** [Horse](https://github.com/HashLoad/horse)
*   **Gerenciador de Dependências:** [Boss](https://github.com/HashLoad/boss)
*   **Acesso a Dados:** ADO (dbGo) com `TADOConnection` (Compatibilidade universal com SQL Server no Windows)
*   **Banco de Dados:** Microsoft SQL Server
*   **Middlewares:** `horse-jhonson` (Serialização JSON), `horse-cors` (Acesso Cross-Origin), `horse-basic-auth` (Segurança).

## 🏗️ Arquitetura e Padrões de Projeto
Para garantir que a aplicação seja testável, altamente desacoplada e fácil de manter, adotamos os seguintes padrões:
*   **DAO Pattern (Data Access Object):** Acesso ao banco de dados e execução das queries encapsulados em repositórios (`TTarefaDAO`).
*   **Injeção de Dependências (DI):** O controlador desconhece detalhes do banco, operando apenas através da interface `ITarefaDAO`.
*   **Abstract Factory:** A classe `TDAOFactory` é responsável por fabricar e injetar conexões em tempo de execução.
*   **Tratamento de Memória Severo:** O ciclo de vida dos objetos usa blocos rígidos de `try..finally` e o projeto está sob cobertura do `ReportMemoryLeaksOnShutdown`.

## ⚡ Estatísticas
A API conta com endpoints analíticos que calculam estatísticas das tarefas diretamente via banco de dados:
*   Total de Tarefas.
*   Média de prioridade das tarefas pendentes.
*   Quantidade de tarefas concluídas nos últimos 7 dias.

**SQL Tuning:** O banco de dados (script em `docs/database.sql`) foi modelado com um Índice Não-Clusterizado composto por `(Status, DataConclusao) INCLUDE (Prioridade)`. Isso garante que as leituras analíticas ocorram através de *Index Seek* ultrarrápido, e não via varredura de tabela (*Table Scan*).

---

## ⚙️ Como Configurar e Executar

### 1. Banco de Dados
1. Execute o script `docs/database.sql` no seu Microsoft SQL Server.
2. O script cuidará da criação do banco `TarefaDB`, da tabela, do índice e fará a inserção de massa de testes automaticamente.

### 2. Configuração do Delphi
1. Clone este repositório.
2. Abra o terminal na raiz do projeto e restaure as dependências do Horse usando o Boss:
   ```bash
   boss install
   ```
3. No arquivo `src/infra/DBConnection.pas`, ajuste a `ConnectionString` se necessário (por padrão ele tenta conectar em `.\SQLEXPRESS` ou `localhost` com Windows Authentication).
4. Abra o `tarefaAPI.dproj` na IDE do Delphi.
5. Compile e execute (F9). O servidor iniciará em `http://localhost:9000`.

---

## 📖 Documentação dos Endpoints

> **Segurança:** Todas as rotas (exceto o `/ping`) requerem autenticação **Basic Auth**.
> *   **Usuário:** `admin`
> *   **Senha:** `admin123`

### 🟢 Status do Servidor
*   **GET** `/ping`
*   Retorno: `Service: OK!`

### 📋 Gerenciamento de Tarefas (CRUD)

*   **Listar Todas:**
    *   **GET** `/tarefas`
    *   *Retorna um Array JSON com todas as tarefas.*

*   **Criar Tarefa:**
    *   **POST** `/tarefas`
    *   **Body (JSON):**
        ```json
        {
          "titulo": "Implementar Cache",
          "descricao": "Adicionar Redis na arquitetura",
          "status": 0,
          "prioridade": 5
        }
        ```
    *   *Retorno: `201 Created`*

*   **Atualizar Status da Tarefa:**
    *   **PUT** `/tarefas/:id/status`
    *   **Body (JSON):**
        ```json
        {
          "status": 1
        }
        ```
    *   *Retorno: `204 No Content` (A DataConclusao é gerada automaticamente pelo DAO)*

*   **Excluir Tarefa:**
    *   **DELETE** `/tarefas/:id`
    *   *Retorno: `204 No Content`*

### 📊 Estatísticas (Desafio SQL)

*   **Total de Tarefas:**
    *   **GET** `/tarefas/estatisticas/total`
*   **Média de Prioridade (Pendentes):**
    *   **GET** `/tarefas/estatisticas/mediaprioridade`
*   **Tarefas Concluídas nos últimos 7 dias:**
    *   **GET** `/tarefas/estatisticas/concluidas`
