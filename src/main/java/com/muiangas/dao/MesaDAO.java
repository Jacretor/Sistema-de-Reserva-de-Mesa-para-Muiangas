package com.muiangas.dao;

import com.muiangas.model.Mesa;
import com.muiangas.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Classe DAO para gerenciar as operações de banco de dados da entidade Mesa.
 */
public class MesaDAO {

    /**
     * Lista todas as mesas disponíveis para reserva.
     */
    public List<Mesa> listarMesasDisponiveis() {
        List<Mesa> mesas = new ArrayList<>();
        String sql = "SELECT * FROM mesas WHERE status = 'DISPONIVEL'";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Mesa m = new Mesa();
                m.setIdMesa(rs.getInt("id_mesa"));
                m.setNumero(rs.getInt("numero"));
                m.setCapacidade(rs.getInt("capacidade"));
                m.setDescricao(rs.getString("descricao"));
                m.setStatus(rs.getString("status"));
                mesas.add(m);
            }
        } catch (SQLException e) {
            System.err.println("Erro ao listar mesas: " + e.getMessage());
        }
        return mesas;
    }

    /**
     * Atualiza os dados de uma mesa (CRUD - Update).
     */
    public boolean atualizar(Mesa m) {
        String sql = "UPDATE mesas SET numero = ?, capacidade = ?, descricao = ?, status = ? WHERE id_mesa = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, m.getNumero());
            ps.setInt(2, m.getCapacidade());
            ps.setString(3, m.getDescricao());
            ps.setString(4, m.getStatus());
            ps.setInt(5, m.getIdMesa());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Busca uma mesa pelo ID.
     */
    public Mesa buscarPorId(int idMesa) {
        String sql = "SELECT * FROM mesas WHERE id_mesa = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idMesa);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Mesa m = new Mesa();
                    m.setIdMesa(rs.getInt("id_mesa"));
                    m.setNumero(rs.getInt("numero"));
                    m.setCapacidade(rs.getInt("capacidade"));
                    m.setDescricao(rs.getString("descricao"));
                    m.setStatus(rs.getString("status"));
                    return m;
                }
            }
        } catch (SQLException e) { }
        return null;
    }

    /**
     * Insere uma nova mesa (CRUD - Create).
     */
    public boolean inserir(Mesa m) {
        String sql = "INSERT INTO mesas (numero, capacidade, descricao, status) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, m.getNumero());
            ps.setInt(2, m.getCapacidade());
            ps.setString(3, m.getDescricao());
            ps.setString(4, m.getStatus());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Exclui uma mesa (CRUD - Delete).
     */
    public boolean excluir(int idMesa) {
        String sql = "DELETE FROM mesas WHERE id_mesa = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idMesa);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Lista todas as mesas (Para o Admin gerenciar).
     */
    public List<Mesa> listarTodas() {
        List<Mesa> mesas = new ArrayList<>();
        String sql = "SELECT * FROM mesas ORDER BY numero ASC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Mesa m = new Mesa();
                m.setIdMesa(rs.getInt("id_mesa"));
                m.setNumero(rs.getInt("numero"));
                m.setCapacidade(rs.getInt("capacidade"));
                m.setDescricao(rs.getString("descricao"));
                m.setStatus(rs.getString("status"));
                mesas.add(m);
            }
        } catch (SQLException e) { }
        return mesas;
    }

    /**
     * Atualiza o status de uma mesa (ex: de DISPONIVEL para OCUPADA).
     */
    public boolean atualizarStatus(int idMesa, String novoStatus) {
        String sql = "UPDATE mesas SET status = ? WHERE id_mesa = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, novoStatus);
            ps.setInt(2, idMesa);
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Erro ao atualizar status da mesa: " + e.getMessage());
            return false;
        }
    }
}
