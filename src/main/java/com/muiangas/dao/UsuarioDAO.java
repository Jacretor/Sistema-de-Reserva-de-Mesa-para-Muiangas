package com.muiangas.dao;

import com.muiangas.model.Usuario;
import com.muiangas.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Classe DAO para gerenciar as operações de banco de dados da entidade Usuario.
 */
public class UsuarioDAO {

    /**
     * Valida as credenciais de login de um usuário.
     */
    public Usuario validarLogin(String email, String senha) {
        Usuario usuario = null;
        String sql = "SELECT * FROM usuarios WHERE email = ? AND senha = ?";
        
        try (Connection conn = DBUtil.getConnection()) {
            if (conn == null) return null;
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, email);
                ps.setString(2, senha);
                
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        usuario = new Usuario();
                        usuario.setIdUser(rs.getInt("id_user"));
                        usuario.setNome(rs.getString("nome"));
                        usuario.setEmail(rs.getString("email"));
                        usuario.setTipoUsuario(rs.getString("tipo_usuario"));
                        usuario.setStatus(rs.getString("status"));
                        usuario.setNoShowCount(rs.getInt("no_show_count"));
                        usuario.setPontosFidelidade(rs.getInt("pontos_fidelidade"));
                        usuario.setRecompensasResgatadas(rs.getInt("recompensas_resgatadas"));
                        usuario.setCodigoResgate(rs.getString("codigo_resgate"));
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao validar login: " + e.getMessage());
        }
        return usuario;
    }

    /**
     * Atualiza os dados de um usuário (CRUD - Update).
     */
    public boolean atualizar(Usuario u) {
        String sql = "UPDATE usuarios SET nome = ?, email = ?, tipo_usuario = ? WHERE id_user = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, u.getNome());
            ps.setString(2, u.getEmail());
            ps.setString(3, u.getTipoUsuario());
            ps.setInt(4, u.getIdUser());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Atualiza o perfil do próprio usuário.
     */
    public boolean atualizarPerfil(Usuario u) {
        String sql = "UPDATE usuarios SET nome = ?, email = ?, senha = ? WHERE id_user = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, u.getNome());
            ps.setString(2, u.getEmail());
            ps.setString(3, u.getSenha());
            ps.setInt(4, u.getIdUser());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Atualiza o status de um usuário.
     */
    public boolean atualizarStatus(int idUser, String status) {
        String sql = "UPDATE usuarios SET status = ?, data_desativacao = ? WHERE id_user = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            if ("DESATIVADO".equals(status)) {
                ps.setTimestamp(2, new Timestamp(System.currentTimeMillis()));
            } else {
                ps.setNull(2, Types.TIMESTAMP);
            }
            ps.setInt(3, idUser);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Busca um usuário pelo ID.
     */
    public Usuario buscarPorId(int idUser) {
        String sql = "SELECT * FROM usuarios WHERE id_user = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUser);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Usuario u = new Usuario();
                    u.setIdUser(rs.getInt("id_user"));
                    u.setNome(rs.getString("nome"));
                    u.setEmail(rs.getString("email"));
                    u.setSenha(rs.getString("senha"));
                    u.setTipoUsuario(rs.getString("tipo_usuario"));
                    u.setStatus(rs.getString("status"));
                    u.setDataDesativacao(rs.getTimestamp("data_desativacao"));
                    u.setDataCadastro(rs.getTimestamp("data_cadastro"));
                    u.setNoShowCount(rs.getInt("no_show_count"));
                    u.setPontosFidelidade(rs.getInt("pontos_fidelidade"));
                    u.setRecompensasResgatadas(rs.getInt("recompensas_resgatadas"));
                    u.setCodigoResgate(rs.getString("codigo_resgate"));
                    return u;
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao buscar usuário por ID: " + e.getMessage());
        }
        return null;
    }

    /**
     * Lista usuários por tipo (Para o Admin gerenciar funcionários).
     */
    public List<Usuario> listarPorTipo(String tipo) {
        List<Usuario> lista = new ArrayList<>();
        String sql = "SELECT * FROM usuarios WHERE tipo_usuario = ? ORDER BY nome ASC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tipo);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Usuario u = new Usuario();
                    u.setIdUser(rs.getInt("id_user"));
                    u.setNome(rs.getString("nome"));
                    u.setEmail(rs.getString("email"));
                    u.setTipoUsuario(rs.getString("tipo_usuario"));
                    u.setStatus(rs.getString("status"));
                    u.setPontosFidelidade(rs.getInt("pontos_fidelidade"));
                    u.setRecompensasResgatadas(rs.getInt("recompensas_resgatadas"));
                    u.setNoShowCount(rs.getInt("no_show_count"));
                    u.setCodigoResgate(rs.getString("codigo_resgate"));
                    lista.add(u);
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar usuários por tipo: " + e.getMessage());
        }
        return lista;
    }

    /**
     * Gera um novo PIN de resgate aleatório de 4 dígitos para o usuário.
     */
    public String gerarNovoPin(int idUser) {
        String novoPin = String.format("%04d", (int)(Math.random() * 10000));
        String sql = "UPDATE usuarios SET codigo_resgate = ? WHERE id_user = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, novoPin);
            ps.setInt(2, idUser);
            if (ps.executeUpdate() > 0) {
                return novoPin;
            }
        } catch (SQLException e) {
            System.err.println("Erro ao gerar novo PIN: " + e.getMessage());
        }
        return null;
    }

    /**
     * Incrementa o contador de recompensas resgatadas.
     */
    public boolean resgatarPremio(int idUser) {
        String sql = "UPDATE usuarios SET recompensas_resgatadas = COALESCE(recompensas_resgatadas, 0) + 1 WHERE id_user = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUser);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Exclui um usuário (CRUD - Delete).
     */
    public boolean excluir(int idUser) {
        String sql = "DELETE FROM usuarios WHERE id_user = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUser);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Incrementa o contador de faltas (no-show) de um cliente.
     * Se chegar a 5, desativa a conta automaticamente.
     */
    public boolean incrementarNoShow(int idUser) {
        String sql = "UPDATE usuarios SET no_show_count = COALESCE(no_show_count, 0) + 1 WHERE id_user = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUser);
            ps.executeUpdate();
            
            // Verificar se atingiu o limite (5 faltas)
            Usuario u = buscarPorId(idUser);
            if (u != null && u.getNoShowCount() >= 5) {
                atualizarStatus(idUser, "DESATIVADO");
            }
            return true;
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Reseta o contador de faltas de um cliente (usado pelo Admin).
     */
    public boolean resetarNoShow(int idUser) {
        String sql = "UPDATE usuarios SET no_show_count = 0, status = 'ATIVO' WHERE id_user = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUser);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Atualiza a senha de um usuário (Ação do Admin).
     */
    public boolean atualizarSenha(int idUser, String novaSenha) {
        String sql = "UPDATE usuarios SET senha = ? WHERE id_user = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, novaSenha);
            ps.setInt(2, idUser);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Erro ao atualizar senha: " + e.getMessage());
            return false;
        }
    }

    /**
     * Adiciona pontos de fidelidade ao usuário.
     */
    public boolean adicionarPontos(int idUser, int pontos) {
        String sql = "UPDATE usuarios SET pontos_fidelidade = COALESCE(pontos_fidelidade, 0) + ? WHERE id_user = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, pontos);
            ps.setInt(2, idUser);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Erro ao adicionar pontos: " + e.getMessage());
            return false;
        }
    }

    /**
     * Cadastra um novo usuário (Cliente).
     * Retorna o ID gerado para facilitar o auto-login.
     */
    public int cadastrarUsuarioComRetorno(Usuario u) {
        String sql = "INSERT INTO usuarios (nome, email, senha, tipo_usuario) VALUES (?, ?, ?, 'CLIENTE')";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            ps.setString(1, u.getNome());
            ps.setString(2, u.getEmail());
            ps.setString(3, u.getSenha());
            
            if (ps.executeUpdate() > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao cadastrar usuário: " + e.getMessage());
        }
        return -1;
    }

    /**
     * Cadastra um novo usuário (Cliente).
     */
    public boolean cadastrarUsuario(Usuario u) {
        String sql = "INSERT INTO usuarios (nome, email, senha, tipo_usuario, status) VALUES (?, ?, ?, ?, 'ATIVO')";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, u.getNome());
            ps.setString(2, u.getEmail());
            ps.setString(3, u.getSenha());
            ps.setString(4, u.getTipoUsuario());
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Erro ao cadastrar usuário: " + e.getMessage());
            return false;
        }
    }
}
