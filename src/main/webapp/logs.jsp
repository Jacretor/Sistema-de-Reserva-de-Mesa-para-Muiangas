<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.muiangas.model.Usuario" %>
<%@ page import="com.muiangas.model.Reserva" %>
<%@ page import="com.muiangas.dao.ReservaDAO" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%
    Usuario user = (Usuario) session.getAttribute("usuarioLogado");
    if (user == null || !"ADMIN".equals(user.getTipoUsuario())) {
        response.sendRedirect("login.jsp");
        return;
    }
    ReservaDAO reservaDAO = new ReservaDAO();
    List<Reserva> historico = reservaDAO.listarHistorico();
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM HH:mm");
%>
<!DOCTYPE html>
<html lang="pt-pt">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Logs de Atividade - Muiangas Bar</title>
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
                <a href="logs.jsp" class="active"><i class="fas fa-history"></i> Logs de Atividade</a>
                
                <a href="mesas_lista.jsp"><i class="fas fa-chair"></i> Mesas</a>
                <a href="funcionarios_lista.jsp"><i class="fas fa-users-cog"></i> Equipe</a>
                <a href="clientes_lista.jsp"><i class="fas fa-users"></i> Clientes</a>
                
                <a href="logout" class="logout-link"><i class="fas fa-sign-out-alt"></i> Sair</a>
            </nav>
        </aside>

        <main class="main-content">
            <header class="content-header">
                <div class="header-title">
                    <h1>Logs de Atividade</h1>
                    <p>Rastreamento completo de ações e fluxo de reservas</p>
                </div>
            </header>

            <div class="card">
                <h2 class="serif">Histórico de Processamento</h2>
                <p style="font-size: 0.85rem; color: var(--text-muted); margin-bottom: 1.5rem;">
                    Veja quem processou cada reserva e as mudanças de status em tempo real.
                </p>
                <div class="filters" style="display: flex; gap: 1rem; align-items: center; margin-bottom: 2rem;">
                    <div style="flex: 1;">
                        <input type="text" id="filtroTexto" onkeyup="filtrarLogs()" placeholder="Filtrar por cliente ou mesa..." style="width: 100%; padding: 0.7rem; border: 1px solid #F0E6D2; border-radius: 8px;">
                    </div>
                    <select id="filtroStatus" onchange="filtrarLogs()" style="padding: 0.7rem; border: 1px solid #F0E6D2; border-radius: 8px; background: white; min-width: 150px;">
                        <option value="">Todos os Status</option>
                        <option value="CONCLUIDA">Concluídas</option>
                        <option value="PRESENTE">Presentes (Check-in)</option>
                        <option value="CANCELADA">Canceladas</option>
                        <option value="CONFIRMADA">Confirmadas</option>
                        <option value="PENDENTE">Pendentes</option>
                    </select>
                </div>

                <div class="table-container">
                    <table id="tabelaLogs">
                        <thead>
                            <tr>
                                <th>ID Reserva</th>
                                <th>Cliente</th>
                                <th>Mesa</th>
                                <th>Saldo Cliente</th>
                                <th>Data/Hora Reserva</th>
                                <th>Status Final</th>
                                <th>Processado por</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% 
                                if (historico.isEmpty()) {
                            %>
                                <tr><td colspan="6" style="text-align: center; padding: 2rem; color: var(--text-muted);">Nenhum log encontrado.</td></tr>
                            <%  }
                                for(Reserva h : historico) {
                            %>
                                <tr>
                                    <td>#<%= h.getIdReserva() %></td>
                                    <td><strong><%= h.getNomeUsuario() %></strong></td>
                                    <td>Mesa <%= h.getNumeroMesa() %></td>
                                    <td style="text-align: center;">
                                        <span class="badge" style="background: #FFF9E6; color: #D4AF37; border: 1px solid #D4AF37; font-weight: 700;">
                                            <%= h.getPontosAtuaisCliente() %> pts
                                        </span>
                                    </td>
                                    <td><%= h.getDataHora().format(fmt) %></td>
                                    <td><span class="badge badge-<%= h.getStatusReserva().toLowerCase() %>"><%= h.getStatusReserva() %></span></td>
                                    <td>
                                        <div style="display: flex; align-items: center; gap: 0.5rem;">
                                            <div style="width: 24px; height: 24px; background: #F0E6D2; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 0.7rem;">
                                                <i class="fas fa-user-tie"></i>
                                            </div>
                                            <%= h.getNomeFuncionario() != null ? h.getNomeFuncionario() : "Sistema" %>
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

    <script>
    function filtrarLogs() {
        const texto = document.getElementById("filtroTexto").value.toUpperCase();
        const status = document.getElementById("filtroStatus").value.toUpperCase();
        const table = document.getElementById("tabelaLogs");
        const tr = table.getElementsByTagName("tr");

        for (let i = 1; i < tr.length; i++) {
            const tdCliente = tr[i].getElementsByTagName("td")[1];
            const tdMesa = tr[i].getElementsByTagName("td")[2];
            const tdStatus = tr[i].getElementsByTagName("td")[5];
            
            if (tdCliente && tdMesa && tdStatus) {
                const txtValue = (tdCliente.textContent || tdCliente.innerText).toUpperCase() + 
                                 (tdMesa.textContent || tdMesa.innerText).toUpperCase();
                const statusValue = (tdStatus.textContent || tdStatus.innerText).toUpperCase();
                
                const matchTexto = txtValue.indexOf(texto) > -1;
                const matchStatus = status === "" || statusValue.indexOf(status) > -1;

                if (matchTexto && matchStatus) {
                    tr[i].style.display = "";
                } else {
                    tr[i].style.display = "none";
                }
            }
        }
    }
    </script>
</body>
</html>
