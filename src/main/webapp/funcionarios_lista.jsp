<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.muiangas.model.Usuario" %>
<%@ page import="com.muiangas.dao.UsuarioDAO" %>
<%@ page import="java.util.List" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
    if (usuario == null || !"ADMIN".equals(usuario.getTipoUsuario())) {
        response.sendRedirect("login.jsp");
        return;
    }
    UsuarioDAO usuarioDAO = new UsuarioDAO();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Gerenciar Equipe - Muiangas Bar & Restaurante</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body class="dashboard-body">
    <div class="dashboard-container">
        <aside class="sidebar">
            <div class="sidebar-header">
                <div class="logo-circle">M</div>
                <span>Muiangas Bar</span>
            </div>
            <nav class="sidebar-nav">
                <a href="dashboard.jsp"><i class="fas fa-home"></i> Dashboard</a>
                <a href="RelatorioServlet"><i class="fas fa-chart-line"></i> Relatórios</a>
                <a href="logs.jsp"><i class="fas fa-history"></i> Logs de Atividade</a>
                
                <a href="mesas_lista.jsp"><i class="fas fa-chair"></i> Mesas</a>
                <a href="funcionarios_lista.jsp" class="active"><i class="fas fa-users-cog"></i> Equipe</a>
                <a href="clientes_lista.jsp"><i class="fas fa-users"></i> Clientes</a>
                
                <a href="logout" class="logout-link"><i class="fas fa-sign-out-alt"></i> Sair</a>
            </nav>
        </aside>

        <main class="main-content">
            <header class="content-header">
                <div class="header-title">
                    <h1>Gerenciar Equipe</h1>
                    <p>Controle de acessos e membros do restaurante</p>
                </div>
            </header>

            <div style="display: grid; grid-template-columns: 1fr 2fr; gap: 2rem;">
                <div class="card">
                    <% 
                        String idEdit = request.getParameter("editId");
                        Usuario userEdit = null;
                        if(idEdit != null) {
                            userEdit = usuarioDAO.buscarPorId(Integer.parseInt(idEdit));
                        }
                    %>
                    <h2 class="serif"><%= userEdit != null ? "Editar Membro" : "Novo Membro" %></h2>
                    <form action="usuarios" method="post">
                        <input type="hidden" name="action" value="<%= userEdit != null ? "editar" : "adicionar" %>">
                        <% if(userEdit != null) { %>
                            <input type="hidden" name="idUser" value="<%= userEdit.getIdUser() %>">
                        <% } %>
                        <div class="form-group">
                            <label>Nome Completo</label>
                            <input type="text" name="nome" required value="<%= userEdit != null ? userEdit.getNome() : "" %>">
                        </div>
                        <div class="form-group">
                            <label>Email Profissional</label>
                            <input type="email" name="email" required value="<%= userEdit != null ? userEdit.getEmail() : "" %>">
                        </div>
                        <div class="form-group">
                            <label><%= userEdit != null ? "Nova Senha (opcional)" : "Senha Inicial" %></label>
                            <input type="password" name="senha" <%= userEdit == null ? "required" : "" %> placeholder="••••••••">
                        </div>
                        <div class="form-group">
                            <label>Tipo de Acesso</label>
                            <select name="tipoUsuario">
                                <option value="FUNC" <%= userEdit != null && "FUNC".equals(userEdit.getTipoUsuario()) ? "selected" : "" %>>Funcionário (Atendente)</option>
                                <option value="ADMIN" <%= userEdit != null && "ADMIN".equals(userEdit.getTipoUsuario()) ? "selected" : "" %>>Administrador (Gestor)</option>
                            </select>
                        </div>
                        <div style="margin-top: 1.5rem; display: flex; gap: 1rem;">
                            <button type="submit" class="btn" style="flex: 1;"><%= userEdit != null ? "Salvar" : "Cadastrar" %></button>
                            <% if(userEdit != null) { %>
                                <a href="funcionarios_lista.jsp" class="btn btn-outline">Cancelar</a>
                            <% } %>
                        </div>
                    </form>
                </div>

                <div class="card">
                    <h2 class="serif">Membros Ativos</h2>
                    <div class="table-container">
                        <table>
                            <thead>
                                <tr>
                                    <th>Nome</th>
                                    <th>Cargo</th>
                                    <th>Ações</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% 
                                    List<Usuario> funcs = usuarioDAO.listarPorTipo("FUNC");
                                    List<Usuario> admins = usuarioDAO.listarPorTipo("ADMIN");
                                    funcs.addAll(admins);
                                    for(Usuario u : funcs) { 
                                %>
                                    <tr>
                                        <td>
                                            <strong><%= u.getNome() %></strong><br>
                                            <small style="color: var(--text-muted);"><%= u.getEmail() %></small>
                                        </td>
                                        <td>
                                            <span class="badge" style="background: <%= "ADMIN".equals(u.getTipoUsuario()) ? "#EBF5FB" : "#F9F6F0" %>; color: var(--primary);">
                                                <%= u.getTipoUsuario() %>
                                            </span>
                                        </td>
                                        <td>
                                            <a href="funcionarios_lista.jsp?editId=<%= u.getIdUser() %>" class="btn" style="width: 32px; height: 32px; padding: 0; display: inline-flex; align-items: center; justify-content: center; background-color: var(--secondary); color: white;" title="Editar"><i class="fas fa-edit" style="font-size: 0.8rem;"></i></a>
                                            <a href="usuarios?action=excluir&id=<%= u.getIdUser() %>" class="btn" style="width: 32px; height: 32px; padding: 0; display: inline-flex; align-items: center; justify-content: center; background-color: #E74C3C; color: white; margin-left: 0.3rem;" onclick="return confirm('Remover este membro?')" title="Excluir"><i class="fas fa-trash-alt" style="font-size: 0.8rem;"></i></a>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
