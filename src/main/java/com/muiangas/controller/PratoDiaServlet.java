package com.muiangas.controller;

import com.muiangas.dao.PratoDiaDAO;
import com.muiangas.model.PratoDia;
import com.muiangas.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.util.UUID;

@WebServlet("/pratos")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 1, // 1 MB
    maxFileSize = 1024 * 1024 * 10,      // 10 MB
    maxRequestSize = 1024 * 1024 * 15    // 15 MB
)
public class PratoDiaServlet extends HttpServlet {
    private PratoDiaDAO pratoDAO = new PratoDiaDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");

        if (usuario == null || (!"ADMIN".equals(usuario.getTipoUsuario()) && !"FUNC".equals(usuario.getTipoUsuario()))) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("adicionar".equals(action)) {
            String nome = request.getParameter("nome");
            String descricao = request.getParameter("descricao");
            double preco = Double.parseDouble(request.getParameter("preco"));
            
            // Lógica de Upload de Imagem
            String fileName = null;
            Part filePart = request.getPart("imagem");
            if (filePart != null && filePart.getSize() > 0) {
                String originalFileName = filePart.getSubmittedFileName();
                String extension = originalFileName.substring(originalFileName.lastIndexOf("."));
                fileName = UUID.randomUUID().toString() + extension;
                
                String uploadPath = getServletContext().getRealPath("") + File.separator + "uploads";
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) uploadDir.mkdir();
                
                filePart.write(uploadPath + File.separator + fileName);
            }

            PratoDia p = new PratoDia();
            p.setNome(nome);
            p.setDescricao(descricao);
            p.setPreco(preco);
            p.setImagem(fileName != null ? "uploads/" + fileName : null);

            pratoDAO.inserir(p);
        } else if ("excluir".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            pratoDAO.excluir(id);
        }

        response.sendRedirect("dashboard.jsp");
    }
}
