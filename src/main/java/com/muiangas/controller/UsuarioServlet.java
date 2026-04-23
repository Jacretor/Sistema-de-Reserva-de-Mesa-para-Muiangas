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

@WebServlet("/usuarios")
public class UsuarioServlet extends HttpServlet {
    private UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        String redirect = "dashboard.jsp";
        
        if ("excluir_conta".equals(action)) {
            usuarioDAO.excluir(usuario.getIdUser());
            session.invalidate();
            response.sendRedirect("index.jsp");
            return;
        }

        if (!"ADMIN".equals(usuario.getTipoUsuario())) {
            response.sendRedirect("dashboard.jsp");
            return;
        }

        if ("excluir".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            Usuario u = usuarioDAO.buscarPorId(id);
            if (u != null && "CLIENTE".equals(u.getTipoUsuario())) {
                redirect = "clientes_lista.jsp";
            } else {
                redirect = "funcionarios_lista.jsp";
            }
            usuarioDAO.excluir(id);
        } else if ("desativar".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            usuarioDAO.atualizarStatus(id, "DESATIVADO");
            redirect = "clientes_lista.jsp";
        } else if ("ativar".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            usuarioDAO.atualizarStatus(id, "ATIVO");
            redirect = "clientes_lista.jsp";
        } else if ("resetar_faltas".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            usuarioDAO.resetarNoShow(id);
            redirect = "clientes_lista.jsp";
        } else if ("resgatar_premio".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            String pinFornecido = request.getParameter("pin");
            Usuario u = usuarioDAO.buscarPorId(id);
            
            if (u != null) {
                // PIN padrão para quem ainda não tem um gerado
                String pinReal = u.getCodigoResgate();
                if (pinReal == null || pinReal.isEmpty()) pinReal = "1234";
                
                if (pinReal.equals(pinFornecido)) {
                    usuarioDAO.resgatarPremio(id);
                    session.setAttribute("mensagemSucesso", "🎁 Prêmio resgatado com sucesso para " + u.getNome() + "!");
                } else {
                    session.setAttribute("mensagemErro", "❌ Erro: PIN Inválido para o cliente " + u.getNome() + ".");
                }
            }
            redirect = "clientes_lista.jsp";
        }
        response.sendRedirect(redirect);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        Usuario usuarioLogado = (Usuario) session.getAttribute("usuarioLogado");
        
        if ("registrar".equals(action)) {
            String nome = request.getParameter("nome");
            String email = request.getParameter("email");
            String senha = request.getParameter("senha");
            
            // Validação de Nome: Apenas letras e espaços, 2 a 32 caracteres
            if (nome == null || !nome.matches("^[A-Za-zÀ-ÖØ-öø-ÿ\\s]{2,32}$")) {
                request.setAttribute("erro", "O nome deve conter apenas letras e ter entre 2 e 32 caracteres.");
                request.getRequestDispatcher("cadastro.jsp").forward(request, response);
                return;
            }
            
            // Validar senha (mínimo 8 caracteres)
            if (senha == null || senha.length() < 8) {
                request.setAttribute("erro", "Erro: A senha deve ter no mínimo 8 caracteres.");
                request.getRequestDispatcher("cadastro.jsp").forward(request, response);
                return;
            }
            
            Usuario u = new Usuario();
            u.setNome(nome);
            u.setEmail(email);
            u.setSenha(senha);
            u.setTipoUsuario("CLIENTE");
            
            int idGerado = usuarioDAO.cadastrarUsuarioComRetorno(u);
            if (idGerado > 0) {
                u.setIdUser(idGerado);
                u.setStatus("ATIVO");
                session.setAttribute("usuarioLogado", u);
                session.setAttribute("mensagemBoasVindas", "Bem-vindo, " + u.getNome() + "! Sua conta foi criada com sucesso.");
                response.sendRedirect("dashboard.jsp");
            } else {
                request.setAttribute("erro", "Erro ao criar conta. Email já pode estar em uso.");
                request.getRequestDispatcher("cadastro.jsp").forward(request, response);
            }
            return;
        }

        if (usuarioLogado == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        if ("gerar_pin".equals(action)) {
            String novoPin = usuarioDAO.gerarNovoPin(usuarioLogado.getIdUser());
            if (novoPin != null) {
                usuarioLogado.setCodigoResgate(novoPin);
                session.setAttribute("usuarioLogado", usuarioLogado);
                session.setAttribute("mensagem", "✅ Seu PIN Seguro de Resgate foi gerado com sucesso! Use-o no restaurante.");
            } else {
                session.setAttribute("erro", "❌ Erro ao gerar PIN. Tente novamente.");
            }
            response.sendRedirect("dashboard.jsp");
            return;
        }

        if ("editar_perfil".equals(action)) {
            String nome = request.getParameter("nome");
            String email = request.getParameter("email");
            String senha = request.getParameter("senha");
            
            // Validação de Nome
            if (nome == null || !nome.matches("^[A-Za-zÀ-ÖØ-öø-ÿ\\s]{2,32}$")) {
                request.setAttribute("erro", "O nome deve conter apenas letras e ter entre 2 e 32 caracteres.");
                request.getRequestDispatcher("perfil.jsp").forward(request, response);
                return;
            }
            
            usuarioLogado.setNome(nome);
            usuarioLogado.setEmail(email);
            if (senha != null && !senha.isEmpty()) {
                usuarioLogado.setSenha(senha);
            }
            
            if (usuarioDAO.atualizarPerfil(usuarioLogado)) {
                session.setAttribute("usuarioLogado", usuarioLogado);
                request.setAttribute("mensagem", "Perfil atualizado com sucesso!");
            } else {
                request.setAttribute("erro", "Erro ao atualizar perfil.");
            }
            request.getRequestDispatcher("perfil.jsp").forward(request, response);
            return;
        }

        if (!"ADMIN".equals(usuarioLogado.getTipoUsuario())) {
            response.sendRedirect("dashboard.jsp");
            return;
        }

        String nome = request.getParameter("nome");
        String email = request.getParameter("email");
        String tipo = request.getParameter("tipoUsuario");
        
        // Validação de Nome (Admin)
        if (nome == null || !nome.matches("^[A-Za-zÀ-ÖØ-öø-ÿ\\s]{2,32}$")) {
            session.setAttribute("mensagemErro", "Erro: O nome deve conter apenas letras e ter entre 2 e 32 caracteres.");
            response.sendRedirect("dashboard.jsp"); // Ou o redirecionamento apropriado para a lista
            return;
        }

        String redirect = "funcionarios_lista.jsp";
        if ("CLIENTE".equals(tipo)) {
            redirect = "clientes_lista.jsp";
        }

        if ("editar".equals(action)) {
            int id = Integer.parseInt(request.getParameter("idUser"));
            String senha = request.getParameter("senha");
            Usuario u = usuarioDAO.buscarPorId(id);
            u.setNome(nome);
            u.setEmail(email);
            u.setTipoUsuario(tipo);
            usuarioDAO.atualizar(u);
            
            if (senha != null && !senha.trim().isEmpty()) {
                usuarioDAO.atualizarSenha(id, senha);
            }
        } else if ("adicionar".equals(action)) {
            String senha = request.getParameter("senha");
            Usuario u = new Usuario();
            u.setNome(nome);
            u.setEmail(email);
            u.setSenha(senha);
            u.setTipoUsuario(tipo);
            u.setStatus("ATIVO");
            
            usuarioDAO.cadastrarUsuario(u);
        }
        response.sendRedirect(redirect);
    }
}
