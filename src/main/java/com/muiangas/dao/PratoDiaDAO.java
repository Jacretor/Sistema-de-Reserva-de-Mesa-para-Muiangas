package com.muiangas.dao;

import com.muiangas.model.PratoDia;
import com.muiangas.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PratoDiaDAO {

    public boolean inserir(PratoDia p) {
        String sql = "INSERT INTO pratos_dia (nome, descricao, preco, imagem) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, p.getNome());
            ps.setString(2, p.getDescricao());
            ps.setDouble(3, p.getPreco());
            ps.setString(4, p.getImagem());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }

    public List<PratoDia> listarTodos() {
        List<PratoDia> lista = new ArrayList<>();
        String sql = "SELECT * FROM pratos_dia ORDER BY data_criacao DESC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                PratoDia p = new PratoDia();
                p.setIdPrato(rs.getInt("id_prato"));
                p.setNome(rs.getString("nome"));
                p.setDescricao(rs.getString("descricao"));
                p.setPreco(rs.getDouble("preco"));
                p.setImagem(rs.getString("imagem"));
                p.setDataCriacao(rs.getTimestamp("data_criacao"));
                lista.add(p);
            }
        } catch (SQLException e) { }
        return lista;
    }

    public boolean excluir(int idPrato) {
        String sql = "DELETE FROM pratos_dia WHERE id_prato = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idPrato);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }
}
