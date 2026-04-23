<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.muiangas.model.Usuario" %>
<%@ page import="com.muiangas.dao.UsuarioDAO" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
    if (usuario == null || !"ADMIN".equals(usuario.getTipoUsuario())) {
        response.sendRedirect("login.jsp");
        return;
    }
    UsuarioDAO usuarioDAO = new UsuarioDAO();
%>
<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <title>Gerenciar Clientes - Muiangas Bar & Restaurante</title>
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
                <a href="funcionarios_lista.jsp"><i class="fas fa-users-cog"></i> Equipe</a>
                <a href="clientes_lista.jsp" class="active"><i class="fas fa-users"></i> Clientes</a>
                
                <a href="logout" class="logout-link"><i class="fas fa-sign-out-alt"></i> Sair</a>
            </nav>
        </aside>

        <main class="main-content">
            <header class="content-header">
                <div class="header-title">
                    <h1>Gerenciar Clientes</h1>
                    <p>Base de dados e controle de fidelidade</p>
                </div>
            </header>

            <%-- Feedback de Ações --%>
            <% if (session.getAttribute("mensagemSucesso") != null) { %>
                <div class="alert card" style="background: #D4EFDF; color: #1D8348; border: none; padding: 1rem; margin-bottom: 1rem; display: flex; align-items: center; gap: 10px;">
                    <i class="fas fa-check-circle"></i> <%= session.getAttribute("mensagemSucesso") %>
                    <% session.removeAttribute("mensagemSucesso"); %>
                </div>
            <% } %>
            <% if (session.getAttribute("mensagemErro") != null) { %>
                <div class="alert card" style="background: #FADBD8; color: #943126; border: none; padding: 1rem; margin-bottom: 1rem; display: flex; align-items: center; gap: 10px;">
                    <i class="fas fa-exclamation-circle"></i> <%= session.getAttribute("mensagemErro") %>
                    <% session.removeAttribute("mensagemErro"); %>
                </div>
            <% } %>

            <div class="card">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem; flex-wrap: wrap; gap: 1rem;">
                    <h2 class="serif" style="margin: 0;">Clientes Cadastrados</h2>
                    <div class="filters">
                        <input type="text" id="filtroCliente" onkeyup="filtrarClientes()" placeholder="Buscar por nome ou email..." style="width: 300px; padding: 0.8rem; border: 1px solid #F0E6D2; border-radius: 8px;">
                    </div>
                </div>

                <div class="table-container">
                    <table id="tabelaClientes">
                        <thead>
                            <tr>
                                <th>Nome</th>
                                <th>Email</th>
                                <th>Pontos</th>
                                <th>Faltas</th>
                                <th>Status</th>
                                <th>Ações</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                                List<Usuario> clientes = usuarioDAO.listarPorTipo("CLIENTE");
                                if(clientes.isEmpty()) {
                            %>
                                <tr><td colspan="6" style="text-align: center; color: var(--text-muted);">Nenhum cliente cadastrado.</td></tr>
                            <%
                                }
                                for(Usuario c : clientes) { 
                                    boolean ativo = "ATIVO".equals(c.getStatus());
                            %>
                                <tr>
                                    <td><strong><%= c.getNome() %></strong></td>
                                    <td><%= c.getEmail() %></td>
                                    <td style="text-align: center;">
                                        <div style="display: flex; flex-direction: column; align-items: center;">
                                            <% 
                                                int pTotal = c.getPontosFidelidade();
                                                int pResgatados = c.getRecompensasResgatadas();
                                                int pDisponiveis = (pTotal / 100) - pResgatados;
                                            %>
                                            <span class="badge" style="background: #FFF9E6; color: #D4AF37; border: 1px solid #D4AF37; font-weight: 700; width: 60px;">
                                                <%= pTotal %>
                                            </span>
                                            <% if (pDisponiveis > 0) { %>
                                                <div style="margin-top: 5px;">
                                                    <button onclick="validarResgate(<%= c.getIdUser() %>, '<%= c.getNome() %>')" class="btn pulse-gold" style="padding: 0.3rem 0.6rem; font-size: 0.65rem; background: #FFD700; color: #2D1B0F; border: none; font-weight: 700;" title="Resgatar Prêmio">
                                                        <i class="fas fa-gift"></i> <%= pDisponiveis %> <%= pDisponiveis == 1 ? "PRÊMIO" : "PRÊMIOS" %>
                                                    </button>
                                                </div>
                                            <% } else { %>
                                                <small style="font-size: 0.65rem; color: var(--text-muted); margin-top: 2px;">pontos acumulados</small>
                                            <% } %>
                                        </div>
                                    </td>
                                    <td style="text-align: center;">
                                        <span style="font-weight: 700; color: <%= c.getNoShowCount() >= 5 ? "var(--danger)" : "inherit" %>">
                                            <%= c.getNoShowCount() %>/5
                                        </span>
                                    </td>
                                    <td>
                                        <span class="badge badge-<%= ativo ? "confirmada" : "cancelada" %>">
                                            <%= c.getStatus() %>
                                        </span>
                                    </td>
                                    <td>
                                        <div style="display: flex; gap: 0.3rem;">
                                            <button onclick="abrirModalEdicao(<%= c.getIdUser() %>, '<%= c.getNome() %>', '<%= c.getEmail() %>')" class="btn" style="width: 32px; height: 32px; padding: 0; display: inline-flex; align-items: center; justify-content: center; background-color: var(--secondary); color: white;" title="Editar"><i class="fas fa-edit" style="font-size: 0.8rem;"></i></button>
                                            
                                            <% if (ativo) { %>
                                                <a href="usuarios?action=desativar&id=<%= c.getIdUser() %>" class="btn" style="width: 32px; height: 32px; padding: 0; display: inline-flex; align-items: center; justify-content: center; background-color: var(--accent); color: white;" title="Desativar"><i class="fas fa-user-slash" style="font-size: 0.8rem;"></i></a>
                                            <% } else { %>
                                                <a href="usuarios?action=ativar&id=<%= c.getIdUser() %>" class="btn" style="width: 32px; height: 32px; padding: 0; display: inline-flex; align-items: center; justify-content: center; background-color: #27AE60; color: white;" title="Ativar"><i class="fas fa-user-check" style="font-size: 0.8rem;"></i></a>
                                            <% } %>

                                            <% if (c.getNoShowCount() > 0) { %>
                                                <a href="usuarios?action=resetar_faltas&id=<%= c.getIdUser() %>" class="btn" style="width: 32px; height: 32px; padding: 0; display: inline-flex; align-items: center; justify-content: center; background-color: var(--primary); color: white;" onclick="return confirm('Resetar faltas?')" title="Resetar Faltas"><i class="fas fa-undo" style="font-size: 0.8rem;"></i></a>
                                            <% } %>
                                            
                                            <a href="usuarios?action=excluir&id=<%= c.getIdUser() %>" class="btn" style="width: 32px; height: 32px; padding: 0; display: inline-flex; align-items: center; justify-content: center; background-color: #E74C3C; color: white;" onclick="return confirm('Excluir cliente?')" title="Excluir"><i class="fas fa-trash-alt" style="font-size: 0.8rem;"></i></a>
                                        </div>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>

    <!-- Modal de Edição -->
    <div id="modalEdicao" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 1000; align-items: center; justify-content: center;">
        <div class="card" style="width: 90%; max-width: 500px;">
            <h2 class="serif">Editar Cliente</h2>
            <form action="usuarios" method="post">
                <input type="hidden" name="action" value="editar">
                <input type="hidden" name="tipoUsuario" value="CLIENTE">
                <input type="hidden" name="idUser" id="editId">
                <div class="form-group">
                    <label>Nome</label>
                    <input type="text" name="nome" id="editNome" required>
                </div>
                <div class="form-group">
                    <label>Email</label>
                    <input type="email" name="email" id="editEmail" required>
                </div>
                <div class="form-group">
                    <label>Nova Senha (deixe em branco para não alterar)</label>
                    <input type="password" name="senha" placeholder="••••••••">
                </div>
                <div style="display: flex; gap: 1rem; margin-top: 2rem;">
                    <button type="button" onclick="fecharModal()" class="btn btn-outline" style="flex: 1; justify-content: center;">Cancelar</button>
                    <button type="submit" class="btn" style="flex: 1; justify-content: center;">Salvar</button>
                </div>
            </form>
        </div>
    </div>

    <style>
        @keyframes pulse {
            0% { transform: scale(1); box-shadow: 0 0 0 0 rgba(255, 215, 0, 0.7); }
            70% { transform: scale(1.05); box-shadow: 0 0 0 10px rgba(255, 215, 0, 0); }
            100% { transform: scale(1); box-shadow: 0 0 0 0 rgba(255, 215, 0, 0); }
        }
    </style>
    <script>
    function validarResgate(id, nome) {
        let pin = prompt("🔐 Resgate de Prêmio para " + nome + "\n\nSolicite ao cliente o seu 'PIN SEGURO' (disponível no perfil dele) para validar o resgate:");
        if (pin) {
            window.location.href = "usuarios?action=resgatar_premio&id=" + id + "&pin=" + pin;
        }
    }
    
    function filtrarClientes() {
        var input, filter, table, tr, td, i, txtValue;
        input = document.getElementById("filtroCliente");
        filter = input.value.toUpperCase();
        table = document.getElementById("tabelaClientes");
        tr = table.getElementsByTagName("tr");

        for (i = 1; i < tr.length; i++) {
            let found = false;
            let tds = tr[i].getElementsByTagName("td");
            for(let j=0; j<2; j++) { // Nome e Email
                if (tds[j]) {
                    txtValue = tds[j].textContent || tds[j].innerText;
                    if (txtValue.toUpperCase().indexOf(filter) > -1) {
                        found = true;
                        break;
                    }
                }
            }
            tr[i].style.display = found ? "" : "none";
        }
    }

    function abrirModalEdicao(id, nome, email) {
        document.getElementById('editId').value = id;
        document.getElementById('editNome').value = nome;
        document.getElementById('editEmail').value = email;
        document.getElementById('modalEdicao').style.display = 'flex';
    }

    function fecharModal() {
        document.getElementById('modalEdicao').style.display = 'none';
    }
    </script>
</body>
</html>
