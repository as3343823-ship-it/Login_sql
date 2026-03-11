CREATE DATABASE;
USE sistema_tnt;

CREATE TABLE IF NOT EXISTS admin (
    id_admin     INT AUTO_INCREMENT PRIMARY KEY,
    nome_admin   VARCHAR(50) NOT NULL UNIQUE,
    senha        VARCHAR(100) NOT NULL COMMENT 'Em produção: usar hash (SHA2 ou bcrypt)',
    chave_acesso VARCHAR(50) NOT NULL COMMENT 'Chave secundária / token de recuperação',
    data_criacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    ativo        TINYINT DEFAULT 1 COMMENT '1 = ativo, 0 = bloqueado'
);

INSERT INTO admin (nome_admin, senha, chave_acesso) VALUES
('dr_paulo_tumba',   'vetTNT2026!',   'chave-dir-tec-001'),
('supervisor_tnt',   'adminClin2026', 'chave-sup-002'),
('ti_clinica',       'tntTI789',      'chave-ti-003');

DELIMITER //

CREATE PROCEDURE sp_login_admin_tnt(
    IN p_nome_admin VARCHAR(50),
    IN p_senha      VARCHAR(100)
)
BEGIN
    DECLARE v_autenticado TINYINT DEFAULT 0;

   
    IF EXISTS (
        SELECT 1 
        FROM admin 
        WHERE nome_admin = p_nome_admin 
          AND senha = p_senha 
          AND ativo = 1
    ) THEN
        SET v_autenticado = 1;
    END IF;

    SELECT 
        CASE 
            WHEN v_autenticado = 1 THEN 'LOGIN AUTORIZADO – Sistema TNT'
            ELSE 'ACESSO NEGADO – Credenciais inválidas ou conta inativa'
        END AS status_login,
        IF(v_autenticado = 1, 
           'Bem-vindo ao Painel Administrativo do Sistema TNT', 
           'Por favor, verifique o nome de usuário e senha') AS mensagem;

    -- 3. Se autenticado → apresenta apenas o MENU (sem executar as consultas)
    IF v_autenticado = 1 THEN
    
        SELECT 'PAINEL ADMINISTRATIVO – SISTEMA TNT' AS titulo_painel;
        SELECT 'Escolha uma das opções abaixo digitando o número correspondente:' AS instrucao;
        
        SELECT '1 → Listar todas as tabelas existentes no banco sistema_tnt' AS opcao_1;
        SELECT '2 → Listar todos os procedimentos armazenados no banco' AS opcao_2;
        SELECT '3 → Listar todas as views existentes no banco' AS opcao_3;
        
        SELECT 'Após ver este menu, execute manualmente uma das consultas abaixo conforme a opção escolhida.' AS orientacao;
        SELECT 'Exemplos de comandos a executar:' AS exemplos;
        SELECT '   CALL sp_mostrar_tabelas();     -- para opção 1' AS ROP_1;
        SELECT '   CALL sp_mostrar_procedures();  -- para opção 2' AS ROP_2;
        SELECT '   CALL sp_mostrar_views();       -- para opção 3' AS ROP_3;

    END IF;

END //

DELIMITER ;


DELIMITER //
CREATE PROCEDURE sp_mostrar_tabelas()
BEGIN
    SELECT 'LISTAGEM DE TABELAS – SISTEMA TNT' AS titulo;
    SHOW TABLES;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_mostrar_procedures()
BEGIN
    SELECT 'LISTAGEM DE PROCEDIMENTOS ARMAZENADOS – SISTEMA TNT' AS titulo;
    SHOW PROCEDURE STATUS WHERE Db = 'sistema_tnt';
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_mostrar_views()
BEGIN
    SELECT 'LISTAGEM DE VIEWS – SISTEMA TNT' AS titulo;
    SHOW FULL TABLES WHERE Table_type = 'VIEW';
END //
DELIMITER ;
