package com.muiangas.controller;

import com.muiangas.dao.AvaliacaoDAO;
import com.muiangas.model.Avaliacao;
import com.muiangas.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/AvaliacaoServlet")
public class AvaliacaoServlet extends HttpServlet {

    /**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Usuario user = (Usuario) session.getAttribute("usuarioLogado");

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int idReserva = Integer.parseInt(request.getParameter("idReserva"));
        int nota = Integer.parseInt(request.getParameter("nota"));
        String comentario = request.getParameter("comentario");

        Avaliacao a = new Avaliacao();
        a.setIdReserva(idReserva);
        a.setIdUser(user.getIdUser());
        a.setNota(nota);
        a.setComentario(comentario);

        AvaliacaoDAO dao = new AvaliacaoDAO();
        if (dao.inserir(a)) {
            session.setAttribute("mensagem", "Obrigado pela sua avaliação!");
        } else {
            session.setAttribute("erro", "Erro ao enviar avaliação.");
        }

        response.sendRedirect("dashboard.jsp");
    }
}
