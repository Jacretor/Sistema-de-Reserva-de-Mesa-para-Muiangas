<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.muiangas.model.Usuario" %>
<%
    Usuario user = (Usuario) session.getAttribute("usuarioLogado");
    if (user == null || !"ADMIN".equals(user.getTipoUsuario())) {
        response.sendRedirect("login.jsp");
        return;
    }
    List<String[]> dadosOcupacao = (List<String[]>) request.getAttribute("dadosOcupacao");
%>
<!DOCTYPE html>
<html lang="pt-pt">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Relatórios - Muiangas Bar</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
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
                
                <a href="RelatorioServlet" class="active"><i class="fas fa-chart-line"></i> Relatórios</a>
                <a href="logs.jsp"><i class="fas fa-history"></i> Logs de Atividade</a>
                <a href="mesas_lista.jsp"><i class="fas fa-chair"></i> Mesas</a>
                <a href="funcionarios_lista.jsp"><i class="fas fa-users-cog"></i> Equipe</a>
                <a href="clientes_lista.jsp"><i class="fas fa-users"></i> Clientes</a>
                
                <a href="logout" class="logout-link"><i class="fas fa-sign-out-alt"></i> Sair</a>
            </nav>
        </aside>

        <main class="main-content">
            <header class="content-header">
                <div class="header-title">
                    <h1>Relatórios de Ocupação</h1>
                    <p>Análise de movimento e exportação total de dados</p>
                </div>
                <div style="display: flex; flex-direction: column; gap: 0.5rem; align-items: flex-end;">
                    <div style="display: flex; gap: 1rem;">
                        <a href="dashboard.jsp" class="btn btn-outline" style="font-size: 0.8rem; padding: 0.6rem 1.2rem; background: white;">
                            <i class="fas fa-calendar-check"></i> Ver Agenda de Hoje
                        </a>
                        <a href="RelatorioServlet?acao=exportar&formato=PDF" class="btn" style="background-color: #E74C3C; font-size: 0.8rem; padding: 0.6rem 1.2rem; text-decoration: none; color: white; display: flex; align-items: center; gap: 0.5rem;">
                            <i class="fas fa-file-pdf"></i> Exportar Tudo (PDF)
                        </a>
                        <a href="RelatorioServlet?acao=exportar&formato=CSV" class="btn btn-outline" style="font-size: 0.8rem; padding: 0.6rem 1.2rem; background: white; text-decoration: none; display: flex; align-items: center; gap: 0.5rem;">
                            <i class="fas fa-file-csv"></i> Exportar CSV
                        </a>
                    </div>
                </div>
            </header>

            <script>
                function exportar(formato) {
                    window.location.href = `RelatorioServlet?acao=exportar&formato=${formato}`;
                }
            </script>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 2rem; margin-bottom: 2rem;">
                <div class="card">
                    <h3 class="serif" style="margin-top: 0;"><i class="fas fa-clock"></i> Reservas por Horário</h3>
                    <p style="font-size: 0.85rem; color: var(--text-muted); margin-bottom: 1.5rem;">Identifique os períodos de maior movimento.</p>
                    <div class="chart-container" style="height: 300px; position: relative;">
                        <canvas id="occupancyChart"></canvas>
                    </div>
                </div>

                <div class="card">
                    <h3 class="serif" style="margin-top: 0;"><i class="fas fa-info-circle"></i> Resumo Rápido</h3>
                    <div style="margin-top: 2rem;">
                        <div style="display: flex; justify-content: space-between; padding: 1rem 0; border-bottom: 1px solid #F0E6D2;">
                            <span style="font-weight: 600;">Total de Reservas</span>
                            <span id="totalReservas" style="color: var(--primary); font-weight: 700;">0</span>
                        </div>
                        <div style="display: flex; justify-content: space-between; padding: 1rem 0; border-bottom: 1px solid #F0E6D2;">
                            <span style="font-weight: 600;">Horário de Pico</span>
                            <span id="horarioPico" style="color: var(--primary); font-weight: 700;">-</span>
                        </div>
                        <div style="display: flex; justify-content: space-between; padding: 1rem 0;">
                            <span style="font-weight: 600;">Média de Reservas/Hora</span>
                            <span id="mediaReservas" style="color: var(--primary); font-weight: 700;">0</span>
                        </div>
                    </div>
                </div>
            </div>

            <div class="card" style="margin-top: 2rem; border: 1px dashed var(--primary); background: #FFFCF7; text-align: center; padding: 3rem;">
                <i class="fas fa-file-invoice" style="font-size: 3rem; color: var(--primary); margin-bottom: 1.5rem; opacity: 0.5;"></i>
                <h2 class="serif">Relatórios Detalhados</h2>
                <p style="color: var(--text-muted); max-width: 600px; margin: 0 auto 2rem;">
                    Para visualizar a listagem completa de reservas passadas com todos os detalhes de clientes e pontos, 
                    utilize os botões de exportação acima ou acesse a página de <strong>Logs de Atividade</strong>.
                </p>
                <div style="display: flex; gap: 1rem; justify-content: center;">
                    <a href="logs.jsp" class="btn btn-outline">Ir para Logs</a>
                </div>
            </div>
        </main>
    </div>

    <script>
        const ctx = document.getElementById('occupancyChart').getContext('2d');
        const labels = [];
        const data = [];
        let total = 0;
        let maxVal = 0;
        let pico = "-";

        <% if (dadosOcupacao != null) { 
            for (String[] d : dadosOcupacao) { %>
                labels.push('<%= d[0] %>:00');
                data.push(<%= d[1] %>);
                total += <%= d[1] %>;
                if (<%= d[1] %> > maxVal) {
                    maxVal = <%= d[1] %>;
                    pico = '<%= d[0] %>:00';
                }
        <%  } 
        } %>

        document.getElementById('totalReservas').innerText = total;
        document.getElementById('horarioPico').innerText = pico;
        document.getElementById('mediaReservas').innerText = labels.length > 0 ? (total/labels.length).toFixed(1) : "0";

        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: labels,
                datasets: [{
                    label: 'Número de Reservas',
                    data: data,
                    backgroundColor: 'rgba(139, 69, 19, 0.6)',
                    borderColor: 'rgba(139, 69, 19, 1)',
                    borderWidth: 2,
                    borderRadius: 8,
                    barThickness: 30
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: false }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: { stepSize: 1, color: '#7F8C8D' },
                        grid: { color: '#F0E6D2' }
                    },
                    x: {
                        ticks: { color: '#7F8C8D' },
                        grid: { display: false }
                    }
                }
            }
        });
    </script>
</body>
</html>
