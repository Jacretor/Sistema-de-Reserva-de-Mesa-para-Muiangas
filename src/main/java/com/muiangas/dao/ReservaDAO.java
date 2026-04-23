package com.muiangas.dao;

import com.muiangas.model.Reserva;
import com.muiangas.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Classe DAO para gerenciar as operações de banco de dados da entidade Reserva.
 */
public class ReservaDAO {

    /**
     * Salva uma nova reserva no banco de dados.
     */
    public boolean fazerReserva(Reserva r) {
        String sql = "INSERT INTO reservas (id_user, id_mesa, data_hora, status_reserva, observacoes) VALUES (?, ?, ?, 'PENDENTE', ?)";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, r.getIdUser());
            ps.setInt(2, r.getIdMesa());
            ps.setTimestamp(3, Timestamp.valueOf(r.getDataHora()));
            ps.setString(4, r.getObservacoes());
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Erro ao realizar reserva: " + e.getMessage());
            return false;
        }
    }

    /**
     * Lista as reservas de um cliente específico.
     */
    public List<Reserva> listarPorUsuario(int idUser) {
        List<Reserva> reservas = new ArrayList<>();
        String sql = "SELECT r.*, m.numero as numero_mesa FROM reservas r " +
                     "JOIN mesas m ON r.id_mesa = m.id_mesa " +
                     "WHERE r.id_user = ? ORDER BY r.data_hora DESC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, idUser);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Reserva r = new Reserva();
                    r.setIdReserva(rs.getInt("id_reserva"));
                    r.setIdMesa(rs.getInt("id_mesa"));
                    r.setDataHora(rs.getTimestamp("data_hora").toLocalDateTime());
                    r.setStatusReserva(rs.getString("status_reserva"));
                    r.setNumeroMesa(rs.getInt("numero_mesa"));
                    r.setPontosGanhos(rs.getInt("pontos_ganhos"));
                    reservas.add(r);
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar reservas do usuário: " + e.getMessage());
        }
        return reservas;
    }

    /**
     * Lista as reservas ativas para o dia de hoje (Visão do Funcionário/Admin).
     */
    public List<Reserva> listarAtivasParaOperacao() {
        List<Reserva> reservas = new ArrayList<>();
        String sql = "SELECT r.*, u.nome as nome_usuario, u.pontos_fidelidade as pontos_atuais, " +
                     "u.recompensas_resgatadas as resgatadas_atuais, m.numero as numero_mesa FROM reservas r " +
                     "JOIN usuarios u ON r.id_user = u.id_user " +
                     "JOIN mesas m ON r.id_mesa = m.id_mesa " +
                     "WHERE r.status_reserva NOT IN ('CONCLUIDA', 'CANCELADA') " +
                     "ORDER BY r.data_hora ASC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Reserva r = new Reserva();
                r.setIdReserva(rs.getInt("id_reserva"));
                r.setNomeUsuario(rs.getString("nome_usuario"));
                r.setNumeroMesa(rs.getInt("numero_mesa"));
                r.setDataHora(rs.getTimestamp("data_hora").toLocalDateTime());
                r.setStatusReserva(rs.getString("status_reserva"));
                r.setPontosGanhos(rs.getInt("pontos_ganhos"));
                r.setPontosAtuaisCliente(rs.getInt("pontos_atuais"));
                r.setRecompensasResgatadasCliente(rs.getInt("resgatadas_atuais"));
                reservas.add(r);
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar reservas para operação: " + e.getMessage());
        }
        return reservas;
    }

    /**
     * Lista todas as reservas futuras (Visão do Funcionário/Admin).
     */
    public List<Reserva> listarAtivas() {
        List<Reserva> reservas = new ArrayList<>();
        String sql = "SELECT r.*, u.nome as nome_usuario, m.numero as numero_mesa FROM reservas r " +
                     "JOIN usuarios u ON r.id_user = u.id_user " +
                     "JOIN mesas m ON r.id_mesa = m.id_mesa " +
                     "WHERE (r.data_hora >= NOW() OR r.status_reserva = 'PRESENTE') " +
                     "AND r.status_reserva NOT IN ('CONCLUIDA', 'CANCELADA') " +
                     "ORDER BY r.data_hora ASC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Reserva r = new Reserva();
                r.setIdReserva(rs.getInt("id_reserva"));
                r.setNomeUsuario(rs.getString("nome_usuario"));
                r.setNumeroMesa(rs.getInt("numero_mesa"));
                r.setDataHora(rs.getTimestamp("data_hora").toLocalDateTime());
                r.setStatusReserva(rs.getString("status_reserva"));
                r.setPontosGanhos(rs.getInt("pontos_ganhos"));
                reservas.add(r);
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar reservas ativas: " + e.getMessage());
        }
        return reservas;
    }

    /**
     * Lista todas as reservas (Visão do Funcionário/Admin).
     */
    public List<Reserva> listarTodas() {
        List<Reserva> reservas = new ArrayList<>();
        String sql = "SELECT r.*, u.nome as nome_usuario, m.numero as numero_mesa FROM reservas r " +
                     "JOIN usuarios u ON r.id_user = u.id_user " +
                     "JOIN mesas m ON r.id_mesa = m.id_mesa " +
                     "ORDER BY r.data_hora ASC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Reserva r = new Reserva();
                r.setIdReserva(rs.getInt("id_reserva"));
                r.setNomeUsuario(rs.getString("nome_usuario"));
                r.setNumeroMesa(rs.getInt("numero_mesa"));
                r.setDataHora(rs.getTimestamp("data_hora").toLocalDateTime());
                r.setStatusReserva(rs.getString("status_reserva"));
                r.setPontosGanhos(rs.getInt("pontos_ganhos"));
                reservas.add(r);
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar todas as reservas: " + e.getMessage());
        }
        return reservas;
    }

    /**
     * Busca uma reserva pelo ID.
     */
    public Reserva buscarPorId(int idReserva) {
        String sql = "SELECT r.*, u.nome as nome_usuario, m.numero as numero_mesa FROM reservas r " +
                     "JOIN usuarios u ON r.id_user = u.id_user " +
                     "JOIN mesas m ON r.id_mesa = m.id_mesa " +
                     "WHERE r.id_reserva = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idReserva);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Reserva r = new Reserva();
                    r.setIdReserva(rs.getInt("id_reserva"));
                    r.setIdUser(rs.getInt("id_user"));
                    r.setIdMesa(rs.getInt("id_mesa"));
                    r.setNomeUsuario(rs.getString("nome_usuario"));
                    r.setNumeroMesa(rs.getInt("numero_mesa"));
                    r.setDataHora(rs.getTimestamp("data_hora").toLocalDateTime());
                    r.setStatusReserva(rs.getString("status_reserva"));
                    r.setPontosGanhos(rs.getInt("pontos_ganhos"));
                    return r;
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao buscar reserva por ID: " + e.getMessage());
        }
        return null;
    }

    /**
     * Atualiza o status de uma reserva e registra o funcionário que processou.
     */
    public boolean atualizarStatus(int idReserva, String novoStatus, int idFuncionario) {
        String sql = "UPDATE reservas SET status_reserva = ?, id_funcionario = ? WHERE id_reserva = ?";
        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false); // Iniciar transação
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, novoStatus);
                ps.setInt(2, idFuncionario);
                ps.setInt(3, idReserva);
                
                int rows = ps.executeUpdate();
                if (rows == 0) {
                    conn.rollback();
                    return false;
                }
                
                // Se a reserva foi concluída, dar pontos ao usuário
                if ("CONCLUIDA".equals(novoStatus)) {
                    int idUser = -1;
                    String sqlGetUserId = "SELECT id_user FROM reservas WHERE id_reserva = ?";
                    try (PreparedStatement psGet = conn.prepareStatement(sqlGetUserId)) {
                        psGet.setInt(1, idReserva);
                        try (ResultSet rs = psGet.executeQuery()) {
                            if (rs.next()) idUser = rs.getInt("id_user");
                        }
                    }
                    
                    if (idUser > 0) {
                        // Dar 10 pontos por reserva concluída (Usando COALESCE para evitar erro com campos nulos)
                        String sqlUser = "UPDATE usuarios SET pontos_fidelidade = COALESCE(pontos_fidelidade, 0) + 10 WHERE id_user = ?";
                        try (PreparedStatement psU = conn.prepareStatement(sqlUser)) {
                            psU.setInt(1, idUser);
                            psU.executeUpdate();
                        }
                        
                        // Registrar pontos ganhos na reserva
                        String sqlPontos = "UPDATE reservas SET pontos_ganhos = 10 WHERE id_reserva = ?";
                        try (PreparedStatement psP = conn.prepareStatement(sqlPontos)) {
                            psP.setInt(1, idReserva);
                            psP.executeUpdate();
                        }
                    }
                }
                
                conn.commit();
                return true;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            System.err.println("Erro ao atualizar status da reserva: " + e.getMessage());
            return false;
        }
    }

    /**
     * Atualiza o status de uma reserva (Legado).
     */
    public boolean atualizarStatus(int idReserva, String novoStatus) {
        return atualizarStatus(idReserva, novoStatus, 0);
    }

    /**
     * Lista o histórico de reservas concluídas ou canceladas (Visão do Admin).
     */
    public List<Reserva> listarHistorico() {
        List<Reserva> reservas = new ArrayList<>();
        String sql = "SELECT r.*, u.nome as nome_usuario, u.pontos_fidelidade as pontos_atuais, " +
                     "u.recompensas_resgatadas as resgatadas_atuais, m.numero as numero_mesa, f.nome as nome_funcionario " +
                     "FROM reservas r " +
                     "JOIN usuarios u ON r.id_user = u.id_user " +
                     "JOIN mesas m ON r.id_mesa = m.id_mesa " +
                     "LEFT JOIN usuarios f ON r.id_funcionario = f.id_user " +
                     "ORDER BY r.data_hora DESC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Reserva r = new Reserva();
                r.setIdReserva(rs.getInt("id_reserva"));
                r.setNomeUsuario(rs.getString("nome_usuario"));
                r.setNumeroMesa(rs.getInt("numero_mesa"));
                r.setDataHora(rs.getTimestamp("data_hora").toLocalDateTime());
                r.setStatusReserva(rs.getString("status_reserva"));
                r.setNomeFuncionario(rs.getString("nome_funcionario"));
                r.setPontosGanhos(rs.getInt("pontos_ganhos"));
                r.setPontosAtuaisCliente(rs.getInt("pontos_atuais"));
                r.setRecompensasResgatadasCliente(rs.getInt("resgatadas_atuais"));
                reservas.add(r);
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar histórico: " + e.getMessage());
        }
        return reservas;
    }

    /**
     * Lista reservas em um intervalo de datas.
     */
    public List<Reserva> listarPorIntervalo(String dataInicio, String dataFim) {
        List<Reserva> reservas = new ArrayList<>();
        String sql = "SELECT r.*, u.nome as nome_usuario, u.pontos_fidelidade as pontos_atuais, " +
                     "u.recompensas_resgatadas as resgatadas_atuais, m.numero as numero_mesa, f.nome as nome_funcionario " +
                     "FROM reservas r " +
                     "JOIN usuarios u ON r.id_user = u.id_user " +
                     "JOIN mesas m ON r.id_mesa = m.id_mesa " +
                     "LEFT JOIN usuarios f ON r.id_funcionario = f.id_user " +
                     "WHERE DATE(r.data_hora) BETWEEN ? AND ? " +
                     "ORDER BY r.data_hora ASC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, dataInicio);
            ps.setString(2, dataFim);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Reserva r = new Reserva();
                    r.setIdReserva(rs.getInt("id_reserva"));
                    r.setNomeUsuario(rs.getString("nome_usuario"));
                    r.setNumeroMesa(rs.getInt("numero_mesa"));
                    r.setDataHora(rs.getTimestamp("data_hora").toLocalDateTime());
                    r.setStatusReserva(rs.getString("status_reserva"));
                    r.setPontosGanhos(rs.getInt("pontos_ganhos"));
                    r.setNomeFuncionario(rs.getString("nome_funcionario"));
                    r.setPontosAtuaisCliente(rs.getInt("pontos_atuais"));
                    r.setRecompensasResgatadasCliente(rs.getInt("resgatadas_atuais"));
                    reservas.add(r);
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar reservas por intervalo: " + e.getMessage());
        }
        return reservas;
    }

    /**
     * Obtém dados para o gráfico de ocupação (Reservas por hora).
     */
    public List<String[]> getDadosOcupacao() {
        List<String[]> dados = new ArrayList<>();
        String sql = "SELECT HOUR(data_hora) as hora, COUNT(*) as total FROM reservas " +
                     "GROUP BY HOUR(data_hora) ORDER BY hora ASC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                dados.add(new String[]{rs.getString("hora"), rs.getString("total")});
            }
        } catch (SQLException e) {
            System.err.println("Erro ao obter dados de ocupação: " + e.getMessage());
        }
        return dados;
    }
}
