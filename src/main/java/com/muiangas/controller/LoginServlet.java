package com.muiangas.controller;

import com.muiangas.dao.UsuarioDAO;
import com.muiangas.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Servlet para gerenciar o login de usuários.
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String email = request.getParameter("email");
        String senha = request.getParameter("senha");

        Usuario usuario = usuarioDAO.validarLogin(email, senha);

        if (usuario != null) {
            // Verifica se a conta está desativada
            if ("DESATIVADO".equals(usuario.getStatus())) {
                String motivo = "";
                if (usuario.getNoShowCount() >= 5) {
                    motivo = " devido ao excesso de faltas consecutivas (No-Show). Por favor, entre em contacto com a administração do Muiangas Bar.";
                } else {
                    motivo = ". Por favor, entre em contacto com a administração do Muiangas Bar.";
                }
                
                request.setAttribute("erro", "Sua conta foi desativada" + motivo);
                request.getRequestDispatcher("login.jsp").forward(request, response);
                return;
            }

            // Login bem-sucedido: Cria a sessão
            HttpSession session = request.getSession();
            session.setAttribute("usuarioLogado", usuario);
            
            // Redireciona para o dashboard
            response.sendRedirect("dashboard.jsp");
        } else {
            // Falha no login: Volta para a página de login com erro
            request.setAttribute("erro", "Email ou senha inválidos!");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}
