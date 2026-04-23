package com.muiangas.dao;

import com.muiangas.model.Notificacao;
import com.muiangas.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class NotificacaoDAO {

    public boolean criar(int idUser, String mensagem) {
        String sql = "INSERT INTO notificacoes (id_user, mensagem) VALUES (?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUser);
            ps.setString(2, mensagem);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Erro ao criar notificação: " + e.getMessage());
            return false;
        }
    }

    public List<Notificacao> listarPorUsuario(int idUser) {
        List<Notificacao> lista = new ArrayList<>();
        String sql = "SELECT * FROM notificacoes WHERE id_user = ? ORDER BY data_criacao DESC LIMIT 10";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUser);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Notificacao n = new Notificacao();
                    n.setIdNotificacao(rs.getInt("id_notificacao"));
                    n.setIdUser(rs.getInt("id_user"));
                    n.setMensagem(rs.getString("mensagem"));
                    n.setLida(rs.getBoolean("lida"));
                    n.setDataCriacao(rs.getTimestamp("data_criacao"));
                    lista.add(n);
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar notificações: " + e.getMessage());
        }
        return lista;
    }

    public boolean marcarComoLida(int idNotificacao) {
        String sql = "UPDATE notificacoes SET lida = TRUE WHERE id_notificacao = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idNotificacao);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }

    public boolean excluir(int idNotificacao) {
        String sql = "DELETE FROM notificacoes WHERE id_notificacao = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idNotificacao);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }
}
