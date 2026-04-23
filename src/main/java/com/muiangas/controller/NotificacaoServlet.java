package com.muiangas.controller;

import com.muiangas.dao.NotificacaoDAO;
import com.muiangas.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/notificacoes")
public class NotificacaoServlet extends HttpServlet {
    private NotificacaoDAO notificacaoDAO = new NotificacaoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if ("excluir".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            notificacaoDAO.excluir(id);
        }

        response.sendRedirect("dashboard.jsp");
    }
}
