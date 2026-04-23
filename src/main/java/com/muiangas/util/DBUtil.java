package com.muiangas.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Classe utilitária para gerenciar a conexão com o banco de dados MySQL.
 */
public class DBUtil {

    // Configurações do Banco de Dados
    private static final String SERVER_URL = "jdbc:mysql://localhost:3307/?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String DB_NAME = "chimoio_db";
    private static final String URL = "jdbc:mysql://localhost:3307/" + DB_NAME + "?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String USER = "root"; 
    private static final String PASSWORD = "Thecreator"; 
    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";

    /**
     * Obtém uma conexão ativa com o banco de dados.
     * @return Connection objeto de conexão
     */
    public static Connection getConnection() {
        try {
            Class.forName(DRIVER);
            
            Connection conn = null;
            try {
                conn = DriverManager.getConnection(URL, USER, PASSWORD);
            } catch (SQLException e) {
                System.out.println("Banco de dados '" + DB_NAME + "' não encontrado ou erro de conexão. Tentando criar...");
                try (Connection serverConn = DriverManager.getConnection(SERVER_URL, USER, PASSWORD);
                     Statement st = serverConn.createStatement()) {
                    st.executeUpdate("CREATE DATABASE IF NOT EXISTS " + DB_NAME);
                    System.out.println("Banco de dados '" + DB_NAME + "' verificado/criado.");
                } catch (SQLException ex) {
                    System.err.println("Erro ao tentar criar o banco de dados: " + ex.getMessage());
                }
                // Tentar conectar novamente
                conn = DriverManager.getConnection(URL, USER, PASSWORD);
            }

            if (conn == null) {
                throw new SQLException("DriverManager.getConnection retornou null inesperadamente.");
            }
            
            // Migração automática simples
            try (Statement st = conn.createStatement()) {
                // Criar tabela pratos_dia se não existir
                st.executeUpdate("CREATE TABLE IF NOT EXISTS pratos_dia (" +
                    "id_prato INT AUTO_INCREMENT PRIMARY KEY," +
                    "nome VARCHAR(100) NOT NULL," +
                    "descricao TEXT," +
                    "preco DECIMAL(10, 2) NOT NULL," +
                    "imagem VARCHAR(255)," +
                    "data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");

                // Criar tabela usuarios se não existir
                st.executeUpdate("CREATE TABLE IF NOT EXISTS usuarios (" +
                    "id_user INT AUTO_INCREMENT PRIMARY KEY," +
                    "nome VARCHAR(100) NOT NULL," +
                    "email VARCHAR(100) NOT NULL UNIQUE," +
                    "senha VARCHAR(255) NOT NULL," +
                    "tipo_usuario VARCHAR(20) NOT NULL," +
                    "status VARCHAR(20) DEFAULT 'ATIVO'," +
                    "no_show_count INT DEFAULT 0," +
                    "data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");

                // Adicionar colunas extras se necessário (para tabelas existentes)
                String[] queries = {
                    "ALTER TABLE usuarios ADD COLUMN status VARCHAR(20) DEFAULT 'ATIVO'",
                    "ALTER TABLE usuarios ADD COLUMN data_desativacao TIMESTAMP NULL",
                    "ALTER TABLE usuarios ADD COLUMN data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP",
                    "ALTER TABLE usuarios ADD COLUMN no_show_count INT DEFAULT 0",
                    "ALTER TABLE usuarios ADD COLUMN pontos_fidelidade INT DEFAULT 0",
                    "ALTER TABLE usuarios ADD COLUMN recompensas_resgatadas INT DEFAULT 0",
                    "ALTER TABLE usuarios ADD COLUMN codigo_resgate VARCHAR(10) DEFAULT '1234'",
                    "ALTER TABLE pratos_dia ADD COLUMN imagem VARCHAR(255)",
                    "ALTER TABLE reservas ADD COLUMN pontos_ganhos INT DEFAULT 0",
                    "ALTER TABLE reservas ADD COLUMN id_funcionario INT NULL",
                    "ALTER TABLE reservas MODIFY COLUMN status_reserva VARCHAR(30) DEFAULT 'PENDENTE'",
                    "ALTER TABLE mesas MODIFY COLUMN status VARCHAR(30) DEFAULT 'DISPONIVEL'",
                    "UPDATE usuarios SET status = 'ATIVO' WHERE status IS NULL OR status = ''"
                };
                
                for (String q : queries) {
                    try { st.executeUpdate(q); } catch (SQLException e) { /* Ignorar se já existir */ }
                }

                // Criar tabela logs se não existir
                st.executeUpdate("CREATE TABLE IF NOT EXISTS logs (" +
                    "id_log INT AUTO_INCREMENT PRIMARY KEY," +
                    "id_user INT NOT NULL," +
                    "acao VARCHAR(255) NOT NULL," +
                    "detalhes TEXT," +
                    "data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP," +
                    "FOREIGN KEY (id_user) REFERENCES usuarios(id_user))");

                // Criar tabela avaliacoes se não existir
                st.executeUpdate("CREATE TABLE IF NOT EXISTS avaliacoes (" +
                    "id_avaliacao INT AUTO_INCREMENT PRIMARY KEY," +
                    "id_reserva INT NOT NULL," +
                    "id_user INT NOT NULL," +
                    "nota INT NOT NULL CHECK (nota BETWEEN 1 AND 5)," +
                    "comentario TEXT," +
                    "data_avaliacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP," +
                    "FOREIGN KEY (id_reserva) REFERENCES reservas(id_reserva)," +
                    "FOREIGN KEY (id_user) REFERENCES usuarios(id_user))");

                // Criar tabela mesas se não existir (caso falte)
                st.executeUpdate("CREATE TABLE IF NOT EXISTS mesas (" +
                    "id_mesa INT AUTO_INCREMENT PRIMARY KEY," +
                    "numero INT NOT NULL UNIQUE," +
                    "capacidade INT NOT NULL," +
                    "descricao VARCHAR(255)," +
                    "status VARCHAR(20) DEFAULT 'DISPONIVEL')");

                // Criar tabela reservas se não existir (caso falte)
                st.executeUpdate("CREATE TABLE IF NOT EXISTS reservas (" +
                    "id_reserva INT AUTO_INCREMENT PRIMARY KEY," +
                    "id_user INT NOT NULL," +
                    "id_mesa INT NOT NULL," +
                    "data_hora DATETIME NOT NULL," +
                    "status_reserva VARCHAR(20) DEFAULT 'PENDENTE'," +
                    "observacoes TEXT," +
                    "pontos_ganhos INT DEFAULT 0," +
                    "data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP," +
                    "FOREIGN KEY (id_user) REFERENCES usuarios(id_user)," +
                    "FOREIGN KEY (id_mesa) REFERENCES mesas(id_mesa))");
            } catch (SQLException e) {
                System.err.println("Aviso na migração automática: " + e.getMessage());
            }

            System.out.println("Conexão com o banco de dados '" + DB_NAME + "' estabelecida com sucesso!");
            return conn;
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("Erro: Driver JDBC não encontrado! Verifique as dependências no pom.xml.", e);
        } catch (SQLException e) {
            throw new RuntimeException("Erro fatal ao conectar ao banco de dados: " + e.getMessage() + 
                ". Verifique se o MySQL está rodando na porta 3306 e se as credenciais em DBUtil.java estão corretas.", e);
        }
    }

    /**
     * Fecha a conexão com o banco de dados de forma segura.
     * @param conn Conexão a ser fechada
     */
    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
                System.out.println("Conexão fechada com sucesso.");
            } catch (SQLException e) {
                System.err.println("Erro ao fechar a conexão: " + e.getMessage());
            }
        }
    }
}
