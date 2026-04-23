package com.muiangas.dao;

import com.muiangas.model.Avaliacao;
import com.muiangas.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AvaliacaoDAO {

    public boolean inserir(Avaliacao a) {
        String sql = "INSERT INTO avaliacoes (id_reserva, id_user, nota, comentario) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection()) {
            if (conn == null) return false;
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, a.getIdReserva());
                ps.setInt(2, a.getIdUser());
                ps.setInt(3, a.getNota());
                ps.setString(4, a.getComentario());
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("Erro ao inserir avaliação: " + e.getMessage());
            return false;
        }
    }

    public List<Avaliacao> listarTodas() {
        List<Avaliacao> lista = new ArrayList<>();
        String sql = "SELECT a.*, u.nome as nome_usuario FROM avaliacoes a " +
                     "JOIN usuarios u ON a.id_user = u.id_user ORDER BY a.data_avaliacao DESC";
        try (Connection conn = DBUtil.getConnection()) {
            if (conn == null) return lista;
            try (PreparedStatement ps = conn.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Avaliacao a = new Avaliacao();
                    a.setIdAvaliacao(rs.getInt("id_avaliacao"));
                    a.setIdReserva(rs.getInt("id_reserva"));
                    a.setIdUser(rs.getInt("id_user"));
                    a.setNota(rs.getInt("nota"));
                    a.setComentario(rs.getString("comentario"));
                    a.setDataAvaliacao(rs.getTimestamp("data_avaliacao"));
                    a.setNomeUsuario(rs.getString("nome_usuario"));
                    lista.add(a);
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar avaliações: " + e.getMessage());
        }
        return lista;
    }

    public double getMediaNotas() {
        String sql = "SELECT AVG(nota) FROM avaliacoes";
        try (Connection conn = DBUtil.getConnection()) {
            if (conn == null) return 0;
            try (PreparedStatement ps = conn.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("Erro ao calcular média de notas: " + e.getMessage());
        }
        return 0;
    }
}
