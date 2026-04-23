<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.muiangas.model.Usuario" %>
<%@ page import="com.muiangas.model.Mesa" %>
<%@ page import="com.muiangas.dao.MesaDAO" %>
<%@ page import="java.util.List" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
    if (usuario == null || !"ADMIN".equals(usuario.getTipoUsuario())) {
        response.sendRedirect("login.jsp");
        return;
    }
    MesaDAO mesaDAO = new MesaDAO();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Gerenciar Mesas - Muiangas Bar & Restaurante</title>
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
                
                <a href="mesas_lista.jsp" class="active"><i class="fas fa-chair"></i> Mesas</a>
                <a href="funcionarios_lista.jsp"><i class="fas fa-users-cog"></i> Equipe</a>
                <a href="clientes_lista.jsp"><i class="fas fa-users"></i> Clientes</a>
                
                <a href="logout" class="logout-link"><i class="fas fa-sign-out-alt"></i> Sair</a>
            </nav>
        </aside>

        <main class="main-content">
            <header class="content-header">
                <div class="header-title">
                    <h1>Gerenciar Mesas</h1>
                    <p>Controle de inventário e disponibilidade do salão</p>
                </div>
            </header>

            <div style="display: grid; grid-template-columns: 1fr 2fr; gap: 2rem;">
                <div class="card">
                    <% 
                        String idEdit = request.getParameter("editId");
                        Mesa mesaEdit = null;
                        if(idEdit != null) {
                            mesaEdit = mesaDAO.buscarPorId(Integer.parseInt(idEdit));
                        }
                    %>
                    <h2 class="serif"><%= mesaEdit != null ? "Editar Mesa " + mesaEdit.getNumero() : "Nova Mesa" %></h2>
                    <form action="mesas" method="post">
                        <% if(mesaEdit != null) { %>
                            <input type="hidden" name="idMesa" value="<%= mesaEdit.getIdMesa() %>">
                            <input type="hidden" name="action" value="editar">
                        <% } %>
                        <div class="form-group">
                            <label>Número da Mesa</label>
                            <input type="number" name="numero" required value="<%= mesaEdit != null ? mesaEdit.getNumero() : "" %>">
                        </div>
                        <div class="form-group">
                            <label>Capacidade (Pessoas)</label>
                            <input type="number" name="capacidade" required value="<%= mesaEdit != null ? mesaEdit.getCapacidade() : "" %>">
                        </div>
                        <div class="form-group">
                            <label>Localização / Descrição</label>
                            <input type="text" name="descricao" placeholder="Ex: Próximo à Janela" value="<%= mesaEdit != null ? mesaEdit.getDescricao() : "" %>">
                        </div>
                        <div class="form-group">
                            <label>Status Atual</label>
                            <select name="status">
                                <option value="DISPONIVEL" <%= mesaEdit != null && "DISPONIVEL".equals(mesaEdit.getStatus()) ? "selected" : "" %>>Disponível</option>
                                <option value="OCUPADA" <%= mesaEdit != null && "OCUPADA".equals(mesaEdit.getStatus()) ? "selected" : "" %>>Ocupada</option>
                                <option value="MANUTENCAO" <%= mesaEdit != null && "MANUTENCAO".equals(mesaEdit.getStatus()) ? "selected" : "" %>>Em Manutenção</option>
                            </select>
                        </div>
                        <div style="margin-top: 1.5rem; display: flex; gap: 1rem;">
                            <button type="submit" class="btn" style="flex: 1;"><%= mesaEdit != null ? "Salvar" : "Adicionar" %></button>
                            <% if(mesaEdit != null) { %>
                                <a href="mesas_lista.jsp" class="btn btn-outline">Cancelar</a>
                            <% } %>
                        </div>
                    </form>
                </div>

                <div class="card">
                    <h2 class="serif">Inventário de Mesas</h2>
                    <div class="table-container">
                        <table>
                            <thead>
                                <tr>
                                    <th>Mesa</th>
                                    <th>Capacidade</th>
                                    <th>Status</th>
                                    <th>Ações</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% 
                                    List<Mesa> todas = mesaDAO.listarTodas();
                                    for(Mesa m : todas) { 
                                %>
                                    <tr>
                                        <td>
                                            <strong>Mesa <%= m.getNumero() %></strong><br>
                                            <small style="color: var(--text-muted);"><%= m.getDescricao() %></small>
                                        </td>
                                        <td><%= m.getCapacidade() %> Lugares</td>
                                        <td>
                                            <span class="badge" style="background: <%= "DISPONIVEL".equals(m.getStatus()) ? "#E8F8F5" : "#FDEDEC" %>; color: <%= "DISPONIVEL".equals(m.getStatus()) ? "#1ABC9C" : "#E74C3C" %>;">
                                                <%= m.getStatus() %>
                                            </span>
                                        </td>
                                        <td>
                                            <a href="mesas_lista.jsp?editId=<%= m.getIdMesa() %>" class="btn" style="width: 32px; height: 32px; padding: 0; display: inline-flex; align-items: center; justify-content: center; background-color: var(--secondary); color: white;" title="Editar"><i class="fas fa-edit" style="font-size: 0.8rem;"></i></a>
                                            <a href="mesas?action=excluir&id=<%= m.getIdMesa() %>" class="btn" style="width: 32px; height: 32px; padding: 0; display: inline-flex; align-items: center; justify-content: center; background-color: #E74C3C; color: white; margin-left: 0.3rem;" onclick="return confirm('Excluir esta mesa?')" title="Excluir"><i class="fas fa-trash-alt" style="font-size: 0.8rem;"></i></a>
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
