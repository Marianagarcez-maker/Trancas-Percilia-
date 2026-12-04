-- Banco de dados do site Tranças Percilia
-- Rode este script uma vez no MySQL (Workbench ou linha de comando):
--   mysql -u root -p < banco/banco.sql

CREATE DATABASE IF NOT EXISTS trancas_percilia
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE trancas_percilia;

-- Cada envio do formulário de contato vira uma linha nesta tabela
CREATE TABLE IF NOT EXISTS interesses (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL,
    telefone    VARCHAR(15)  NOT NULL,   -- formato (11) 99999-9999
    modelo      VARCHAR(50)  NOT NULL,
    obs         VARCHAR(500),
    data_envio  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Para ver o que foi enviado:
--   SELECT * FROM interesses ORDER BY data_envio DESC;
