package com.muiangas.controller;

import com.muiangas.dao.MesaDAO;
import com.muiangas.model.Mesa;
import com.muiangas.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/mesas")
public class MesaServlet extends HttpServlet {
    private MesaDAO mesaDAO = new MesaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
        if (usuario == null || ("CLIENTE".equals(usuario.getTipoUsuario()))) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if ("excluir".equals(action) && "ADMIN".equals(usuario.getTipoUsuario())) {
            int id = Integer.parseInt(request.getParameter("id"));
            mesaDAO.excluir(id);
            response.sendRedirect("mesas_lista.jsp");
            return;
        } else if ("status".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            String status = request.getParameter("status");
            mesaDAO.atualizarStatus(id, status);
            response.sendRedirect("dashboard.jsp");
            return;
        }
        response.sendRedirect("mesas_lista.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
        if (usuario == null || !"ADMIN".equals(usuario.getTipoUsuario())) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if ("editar".equals(action)) {
            int id = Integer.parseInt(request.getParameter("idMesa"));
            Mesa m = mesaDAO.buscarPorId(id);
            m.setNumero(Integer.parseInt(request.getParameter("numero")));
            m.setCapacidade(Integer.parseInt(request.getParameter("capacidade")));
            m.setDescricao(request.getParameter("descricao"));
            m.setStatus(request.getParameter("status"));
            mesaDAO.atualizar(m);
        } else {
            int numero = Integer.parseInt(request.getParameter("numero"));
            int capacidade = Integer.parseInt(request.getParameter("capacidade"));
            String descricao = request.getParameter("descricao");
            String status = request.getParameter("status");

            Mesa m = new Mesa();
            m.setNumero(numero);
            m.setCapacidade(capacidade);
            m.setDescricao(descricao);
            m.setStatus(status);

            mesaDAO.inserir(m);
        }
        response.sendRedirect("mesas_lista.jsp");
    }
}
