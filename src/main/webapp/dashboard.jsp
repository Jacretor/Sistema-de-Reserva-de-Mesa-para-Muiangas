<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.muiangas.model.Usuario" %>
<%@ page import="com.muiangas.model.Reserva" %>
<%@ page import="com.muiangas.dao.ReservaDAO" %>
<%@ page import="com.muiangas.dao.MesaDAO" %>
<%@ page import="com.muiangas.model.Mesa" %>
<%@ page import="java.util.List" %>
<%@ page import="com.muiangas.dao.NotificacaoDAO" %>
<%@ page import="com.muiangas.model.Notificacao" %>
<%@ page import="com.muiangas.dao.PratoDiaDAO" %>
<%@ page import="com.muiangas.model.PratoDia" %>
<%@ page import="com.muiangas.dao.UsuarioDAO" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    // Atualizar dados do usuário do banco para garantir que pontos e status estejam frescos
    UsuarioDAO usuarioDAO = new UsuarioDAO();
    Usuario usuarioFrescor = usuarioDAO.buscarPorId(usuario.getIdUser());
    if (usuarioFrescor != null) {
        usuario = usuarioFrescor;
        session.setAttribute("usuarioLogado", usuario);
    }
    
    ReservaDAO reservaDAO = new ReservaDAO();
    MesaDAO mesaDAO = new MesaDAO();
    NotificacaoDAO notificacaoDAO = new NotificacaoDAO();
    PratoDiaDAO pratoDAO = new PratoDiaDAO();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Muiangas Bar & Restaurante</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate">
    <meta http-equiv="Pragma" content="no-cache">
    <meta http-equiv="Expires" content="0">
</head>
<body class="dashboard-body">
    <div class="dashboard-container">
        <aside class="sidebar">
            <div class="sidebar-header">
                <div class="logo-circle">M</div>
                <span>Muiangas Bar</span>
            </div>
            <nav class="sidebar-nav">
                <a href="dashboard.jsp" class="active"><i class="fas fa-home"></i> Dashboard</a>
                
                <% if (usuario.getTipoUsuario().equals("ADMIN")) { %>
                    <a href="RelatorioServlet"><i class="fas fa-chart-line"></i> Relatórios</a>
                <% } %>
                
                <% if (usuario.getTipoUsuario().equals("ADMIN")) { %>
                    <a href="logs.jsp"><i class="fas fa-history"></i> Logs de Atividade</a>
                    <a href="mesas_lista.jsp"><i class="fas fa-chair"></i> Mesas</a>
                    <a href="funcionarios_lista.jsp"><i class="fas fa-users-cog"></i> Equipe</a>
                    <a href="clientes_lista.jsp"><i class="fas fa-users"></i> Clientes</a>
                <% } %>
                
                <% if (usuario.getTipoUsuario().equals("CLIENTE")) { %>
                    <a href="perfil.jsp"><i class="fas fa-user-circle"></i> Meu Perfil</a>
                <% } %>
                <a href="logout" class="logout-link"><i class="fas fa-sign-out-alt"></i> Sair</a>
            </nav>
        </aside>

        <main class="main-content">
            <header class="content-header">
                <div class="header-title">
                    <h1>Olá, <%= usuario.getNome() %></h1>
                    <p>Bem-vindo ao painel de gestão do Muiangas</p>
                </div>
                <% if (usuario.getTipoUsuario().equals("CLIENTE")) { %>
                    <div class="loyalty-badge" style="background: var(--primary); color: white; padding: 0.6rem 1.2rem; border-radius: 12px; font-size: 0.9rem; font-weight: 700; display: flex; align-items: center; gap: 0.6rem; box-shadow: 0 4px 12px rgba(139, 69, 19, 0.2);">
                        <i class="fas fa-crown" style="color: #f1c40f;"></i> <%= usuario.getPontosFidelidade() %> Pontos Muiangas
                    </div>
                <% } %>
            </header>

            <% if (session.getAttribute("mensagemBoasVindas") != null) { %>
                <div class="alert alert-success card" style="background: #E8F8F5; color: #1ABC9C; border: none; padding: 1.5rem; margin-bottom: 2rem; text-align: center;">
                    <h3 class="serif" style="margin: 0;"><%= session.getAttribute("mensagemBoasVindas") %></h3>
                    <% session.removeAttribute("mensagemBoasVindas"); %>
                </div>
            <% } %>

            <% 
                String msg = (String) request.getAttribute("mensagem");
                if (msg == null) msg = (String) session.getAttribute("mensagem");
                if (msg != null) { 
            %>
                <div class="alert alert-success card" style="background: #E8F8F5; color: #1ABC9C; border: none; padding: 1rem; margin-bottom: 2rem;">
                    <i class="fas fa-check-circle"></i> <%= msg %>
                    <% session.removeAttribute("mensagem"); %>
                </div>
            <% } %>

            <% if (usuario.getTipoUsuario().equals("CLIENTE")) { %>
                <!-- VISÃO DO CLIENTE -->
                <div style="display: grid; grid-template-columns: 1fr 350px; gap: 2rem; align-items: start;">
                    <div>
                        <!-- Programa de Fidelidade -->
                        <% 
                            int pts = usuario.getPontosFidelidade();
                            int resgatados = usuario.getRecompensasResgatadas();
                            int disponiveis = (pts / 100) - resgatados;
                            int progresso = pts % 100;
                            int meta = 100;
                        %>
                        <div class="card" style="background: linear-gradient(135deg, #8B4513 0%, #5D2E0C 100%); color: white; border: none; overflow: hidden; position: relative;">
                            <div style="position: absolute; top: -20px; right: -20px; font-size: 8rem; color: rgba(255,255,255,0.05); transform: rotate(-15deg); pointer-events: none;">
                                <i class="fas fa-crown"></i>
                            </div>
                            <div style="position: relative; z-index: 1;">
                                <div style="display: flex; justify-content: space-between; align-items: center;">
                                    <h2 class="serif" style="color: #F1C40F; margin-top: 0;">Insignia de Fidelidade</h2>
                                    <% if (disponiveis > 0) { %>
                                        <div class="pulse-gold" style="background: #F1C40F; color: #2D1B0F; padding: 0.3rem 0.8rem; border-radius: 20px; font-size: 0.75rem; font-weight: 800;">
                                            <i class="fas fa-gift"></i> <%= disponiveis %> RECOMPENSA DISPONÍVEL
                                        </div>
                                    <% } %>
                                </div>
                                <div style="display: flex; align-items: center; gap: 2rem;">
                                    <div style="text-align: center;">
                                        <div style="font-size: 3rem; font-weight: 800; line-height: 1;"><%= pts %></div>
                                        <div style="font-size: 0.8rem; text-transform: uppercase; letter-spacing: 1px; color: #F0E6D2;">Pontos Atuais</div>
                                    </div>
                                    <div style="flex: 1;">
                                        <div style="display: flex; justify-content: space-between; font-size: 0.85rem; margin-bottom: 0.5rem;">
                                            <span>Progresso para a Próxima Refeição Grátis</span>
                                            <span><%= progresso %>%</span>
                                        </div>
                                        <div style="height: 10px; background: rgba(255,255,255,0.2); border-radius: 10px; overflow: hidden;">
                                            <div style="height: 100%; width: <%= progresso %>%; background: #F1C40F; box-shadow: 0 0 10px rgba(241,196,15,0.5);"></div>
                                        </div>
                                        <p style="font-size: 0.75rem; color: #F0E6D2; margin-top: 0.5rem;">
                                            <% if (disponiveis > 0) { %>
                                                <strong>Você desbloqueou um prêmio!</strong> 
                                                <% if (usuario.getCodigoResgate() == null || usuario.getCodigoResgate().isEmpty() || "1234".equals(usuario.getCodigoResgate())) { %>
                                                    <form action="usuarios" method="post" style="display: inline;">
                                                        <input type="hidden" name="action" value="gerar_pin">
                                                        <button type="submit" class="btn" style="padding: 0.3rem 0.8rem; font-size: 0.7rem; background: #F1C40F; color: #2D1B0F; margin-left: 10px;">Gerar PIN de Resgate</button>
                                                    </form>
                                                <% } else { %>
                                                    Seu PIN Seguro é: <span style="font-family: monospace; font-size: 1.2rem; background: rgba(0,0,0,0.2); padding: 2px 8px; border-radius: 4px; color: #F1C40F; font-weight: 800; letter-spacing: 2px;"><%= usuario.getCodigoResgate() %></span>
                                                <% } %>
                                            <% } else { %>
                                                Faltam <%= (100 - progresso) %> pontos para você ganhar o seu próximo <strong>Prato do Dia</strong> grátis!
                                            <% } %>
                                        </p>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- FORMULÁRIO DE RESERVA -->
                        <div class="card animate-fade">
                            <div class="form-card-header">
                                <i class="fas fa-calendar-alt"></i>
                                <div>
                                    <h2 class="serif" style="margin: 0; font-size: 1.8rem;">Solicitar Nova Reserva</h2>
                                    <p style="margin: 0; font-size: 0.85rem; color: var(--text-muted);">Sua experiência gastronômica começa aqui.</p>
                                </div>
                            </div>

                            <form action="reserva" method="post" class="form-grid" onsubmit="return validarReserva()">
                                <div class="form-group">
                                    <label>Mesa & Localização</label>
                                    <div class="input-with-icon">
                                        <i class="fas fa-chair"></i>
                                        <select name="idMesa" required>
                                            <% 
                                                List<Mesa> mesas = mesaDAO.listarMesasDisponiveis();
                                                if (mesas.isEmpty()) {
                                            %>
                                                <option disabled>Nenhuma mesa disponível no momento</option>
                                            <%  }
                                                for(Mesa m : mesas) { 
                                            %>
                                                <option value="<%= m.getIdMesa() %>">Mesa <%= m.getNumero() %> (<%= m.getCapacidade() %> Lugares) - <%= m.getDescricao() %></option>
                                            <% } %>
                                        </select>
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label>Data e Horário</label>
                                    <div class="input-with-icon">
                                        <i class="fas fa-clock"></i>
                                        <input type="datetime-local" name="dataHora" id="dataHora" required>
                                    </div>
                                </div>
                                
                                <div class="form-group" style="grid-column: 1 / -1;">
                                    <div class="hours-badge">
                                        <div class="hours-item">
                                            <span class="day"><i class="fas fa-sun"></i> Segunda - Sexta</span>
                                            <span class="time">08h às 22h</span>
                                        </div>
                                        <div class="hours-item">
                                            <span class="day"><i class="fas fa-moon"></i> Sábado - Domingo</span>
                                            <span class="time">09h às 00h (Meia-noite)</span>
                                        </div>
                                    </div>
                                </div>

                                <div class="form-group" style="grid-column: span 2;">
                                    <label>Observações (Opcional)</label>
                                    <div class="input-with-icon">
                                        <i class="fas fa-comment-dots" style="top: 1.5rem;"></i>
                                        <textarea name="observacoes" rows="2" placeholder="Ex: Cadeira para bebê, aniversário..."></textarea>
                                    </div>
                                </div>
                                <div class="form-group" style="grid-column: span 2;">
                                    <button type="submit" class="btn" style="width: 100%; justify-content: center; padding: 1.2rem; font-size: 1.1rem; background: linear-gradient(135deg, var(--primary) 0%, var(--secondary) 100%);">
                                        <i class="fas fa-check-circle"></i> Confirmar Minha Reserva
                                    </button>
                                </div>
                            </form>
                        </div>

                        <div class="card">
                            <h2 class="serif">Minhas Reservas</h2>
                            <div class="table-container">
                                <table>
                                    <thead>
                                        <tr>
                                            <th>Mesa</th>
                                            <th>Data/Hora</th>
                                            <th>Status</th>
                                            <th>Ações</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                            <% 
                                                DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM HH:mm");
                                                List<Reserva> minhasReservas = reservaDAO.listarPorUsuario(usuario.getIdUser());
                                                
                                                // Filtrar para mostrar apenas agendadas/ativas por padrão
                                                List<Reserva> agendadas = minhasReservas.stream()
                                                    .filter(r -> "PENDENTE".equals(r.getStatusReserva()) || "CONFIRMADA".equals(r.getStatusReserva()) || "PRESENTE".equals(r.getStatusReserva()))
                                                    .collect(java.util.stream.Collectors.toList());

                                                if (agendadas.isEmpty()) {
                                            %>
                                                <tr><td colspan="4" style="text-align: center; color: var(--text-muted);">Você não tem reservas agendadas no momento.</td></tr>
                                            <%  }
                                                for(Reserva r : agendadas) { 
                                            %>
                                                <tr>
                                                    <td><strong>Mesa <%= r.getNumeroMesa() %></strong></td>
                                                    <td><%= r.getDataHora().format(fmt) %></td>
                                                    <td><span class="badge badge-<%= r.getStatusReserva().toLowerCase() %>"><%= r.getStatusReserva() %></span></td>
                                                <td>
                                                    <% if ("CONCLUIDA".equals(r.getStatusReserva())) { %>
                                                        <a href="avaliar.jsp?idReserva=<%= r.getIdReserva() %>" class="btn btn-outline" style="padding: 0.3rem 0.6rem; font-size: 0.7rem;">Avaliar</a>
                                                    <% } %>
                                                </td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <aside>
                        <div class="card" style="padding: 1.5rem;">
                            <h3 class="serif" style="margin-top: 0;">Notificações</h3>
                            <div style="max-height: 400px; overflow-y: auto;">
                                <% 
                                    List<Notificacao> notas = notificacaoDAO.listarPorUsuario(usuario.getIdUser());
                                    if (notas.isEmpty()) {
                                %>
                                    <p style="font-size: 0.85rem; color: var(--text-muted);">Nenhuma notificação recente.</p>
                                <%  }
                                    for(Notificacao n : notas) { 
                                %>
                                    <div style="padding: 0.8rem 0; border-bottom: 1px solid #F0E6D2; font-size: 0.85rem; position: relative;">
                                        <div style="color: var(--text); margin-bottom: 0.2rem; padding-right: 60px;"><%= n.getMensagem() %></div>
                                        <div style="color: var(--text-muted); font-size: 0.75rem;"><%= n.getDataCriacao() %></div>
                                        <a href="notificacoes?action=excluir&id=<%= n.getIdNotificacao() %>" style="position: absolute; top: 50%; right: 0; transform: translateY(-50%); color: var(--danger); text-decoration: none; font-size: 0.7rem; border: 1px solid var(--danger); padding: 4px 8px; border-radius: 6px; font-weight: 600; background: #FFF; transition: all 0.2s;">Excluir</a>
                                    </div>
                                <% } %>
                            </div>
                        </div>
                    </aside>
                </div>

                <script>
                function validarReserva() {
                    const input = document.getElementById('dataHora');
                    const dataSelecionada = new Date(input.value);
                    const agora = new Date();
                    
                    if (dataSelecionada < agora) {
                        alert("A data da reserva deve ser no futuro!");
                        return false;
                    }
                    return true;
                }
                </script>

            <% } else { %>
                <!-- VISÃO DO FUNCIONÁRIO / ADMIN -->
                <div class="stats-grid">
                    <div class="stat-card">
                        <span class="stat-value"><%= reservaDAO.listarAtivasParaOperacao().size() %></span>
                        <span class="stat-label">Reservas para Hoje</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-value"><%= mesaDAO.listarMesasDisponiveis().size() %></span>
                        <span class="stat-label">Mesas Livres</span>
                    </div>
                    <div class="stat-card" style="display: flex; flex-direction: column; justify-content: center; align-items: center; padding: 1.5rem; border: 1px dashed #F0E6D2; background: #FFFCF7;">
                        <div class="status-indicator">
                            <span class="status-dot"></span>
                            LIVE
                        </div>
                        <span class="stat-label" style="margin-top: 0.5rem; font-size: 0.7rem; font-weight: 600;">Servidor Ativo</span>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 400px; gap: 2rem; align-items: start;">
                    <div>
                        <div class="card">
                            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem;">
                                <div>
                                    <h2 class="serif" style="margin: 0;">Agenda de Hoje</h2>
                                    <p style="font-size: 0.8rem; color: var(--text-muted); margin-top: 0.3rem;">Mostrando apenas reservas confirmadas ou pendentes para hoje.</p>
                                </div>
                                <div class="filters" style="display: flex; gap: 1rem; align-items: center;">
                                    <input type="text" id="filtroNome" onkeyup="filtrarReservas()" placeholder="Filtrar por cliente..." style="width: 200px; padding: 0.6rem; border: 1px solid #F0E6D2; border-radius: 4px;">
                                    <% if ("ADMIN".equals(usuario.getTipoUsuario())) { %>
                                        <a href="RelatorioServlet" class="btn btn-outline" style="padding: 0.6rem; font-size: 0.8rem;"><i class="fas fa-history"></i> Ver Todas</a>
                                    <% } %>
                                </div>
                            </div>
                            
                            <div class="table-container">
                                <table id="tabelaReservas">
                                    <thead>
                                        <tr>
                                            <th>Cliente</th>
                                            <th>Mesa</th>
                                            <th>Horário</th>
                                            <th>Pontos</th>
                                            <th>Status</th>
                                            <th>Ações</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                            <% 
                                                DateTimeFormatter fmtStaff = DateTimeFormatter.ofPattern("dd/MM HH:mm");
                                                List<Reserva> ativas = reservaDAO.listarAtivasParaOperacao();
                                                boolean isAdmin = "ADMIN".equals(usuario.getTipoUsuario());
                                                
                                                java.time.LocalDate hojeDt = java.time.LocalDate.now();
                                                
                                                if (ativas.isEmpty()) {
                                            %>
                                                <tr><td colspan="6" style="text-align: center; color: var(--text-muted); padding: 3rem 0;">
                                                    <i class="fas fa-calendar-day" style="font-size: 2rem; display: block; margin-bottom: 1rem; opacity: 0.3;"></i>
                                                    Nenhuma reserva ativa encontrada.
                                                </td></tr>
                                            <%  }
                                                for(Reserva r : ativas) { 
                                                    boolean ehHoje = r.getDataHora().toLocalDate().equals(hojeDt);
                                            %>
                                                <tr class="reserva-row <%= ehHoje ? "is-today" : "is-other-day" %>" 
                                                    style="<%= ehHoje ? "" : "display: none;" %>">
                                                    <td><strong><%= r.getNomeUsuario() %></strong></td>
                                                    <td>Mesa <%= r.getNumeroMesa() %></td>
                                                    <td style="color: <%= ehHoje ? "inherit" : "var(--danger)" %>;">
                                                        <%= r.getDataHora().format(fmtStaff) %>
                                                        <% if (!ehHoje) { %>
                                                            <br><small style="font-size: 0.6rem; font-weight: bold;">(FORA DE HOJE)</small>
                                                        <% } %>
                                                    </td>
                                                    <td style="text-align: center;">
                                                    <span class="badge" style="background: #FFF9E6; color: #D4AF37; border: 1px solid #D4AF37;">
                                                        <%= r.getPontosAtuaisCliente() %> pts
                                                    </span>
                                                    <% 
                                                        int ptsCli = r.getPontosAtuaisCliente();
                                                        int resCli = r.getRecompensasResgatadasCliente();
                                                        boolean temPremio = (ptsCli / 100) > resCli;
                                                        if (temPremio) { 
                                                    %>
                                                        <div style="margin-top: 4px;">
                                                            <span class="badge pulse-gold" style="background: #F1C40F; color: white; border: none; font-size: 0.6rem;">RECOMPENSA</span>
                                                        </div>
                                                    <% } %>
                                                </td>
                                                <td><span class="badge badge-<%= r.getStatusReserva().toLowerCase() %>"><%= r.getStatusReserva() %></span></td>
                                                 <td id="acao-<%= r.getIdReserva() %>">
                                                    <% if (!isAdmin) { %>
                                                        <% if ("PENDENTE".equals(r.getStatusReserva())) { %>
                                                            <a href="reserva?action=confirmar&id=<%= r.getIdReserva() %>" class="btn" style="padding: 0.4rem 0.8rem; font-size: 0.8rem; background-color: #27AE60;">Confirmar Reserva</a>
                                                            <a href="reserva?action=cancelar&id=<%= r.getIdReserva() %>" class="btn btn-danger" style="padding: 0.4rem 0.8rem; font-size: 0.8rem;">Recusar Reserva</a>
                                                        <% } else if ("CONFIRMADA".equals(r.getStatusReserva())) { %>
                                                            <a href="reserva?action=checkin&id=<%= r.getIdReserva() %>" class="btn" style="padding: 0.4rem 0.8rem; font-size: 0.8rem; background-color: var(--accent);">Fazer Check-in</a>
                                                            <a href="reserva?action=noshow&id=<%= r.getIdReserva() %>" class="btn btn-outline" style="padding: 0.4rem 0.8rem; font-size: 0.8rem; border-color: var(--danger); color: var(--danger);">Marcar No-show</a>
                                                        <% } else if ("PRESENTE".equals(r.getStatusReserva())) { %>
                                                            <button onclick="liberarMesa(this, <%= r.getIdReserva() %>, 'acao-<%= r.getIdReserva() %>')" class="btn" style="padding: 0.4rem 0.8rem; font-size: 0.8rem; background-color: var(--primary); border: none;">Liberar Mesa & Pontos</button>
                                                        <% } else if ("CONCLUIDA".equals(r.getStatusReserva())) { %>
                                                            <span class="badge" style="background: #E8F8F5; color: #27AE60; font-weight: bold; border: 1px solid #27AE60;">
                                                                <i class="fas fa-check-double"></i> Atendimento Concluído
                                                            </span>
                                                        <% } %>
                                                    <% } else { %>
                                                        <span style="font-size: 0.8rem; color: var(--text-muted);">Visualização Administrativa</span>
                                                    <% } %>
                                                </td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>

                        <div class="card">
                            <h2 class="serif">Status das Mesas</h2>
                            <p style="font-size: 0.85rem; color: var(--text-muted); margin-bottom: 1.5rem;">Gerencie o status das mesas manualmente para clientes sem reserva.</p>
                            <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(140px, 1fr)); gap: 1rem; margin-top: 1rem;">
                                <% 
                                    List<Mesa> todasMesas = mesaDAO.listarTodas();
                                    for(Mesa m : todasMesas) {
                                        boolean disponivel = "DISPONIVEL".equals(m.getStatus());
                                        boolean ocupada = "OCUPADA".equals(m.getStatus());
                                %>
                                    <div style="padding: 1rem; border-radius: 12px; border: 1px solid #F0E6D2; text-align: center; background: <%= disponivel ? "#E8F8F5" : (ocupada ? "#FDEDEC" : "#FFF9E6") %>; transition: all 0.3s ease;">
                                        <div style="font-size: 1rem; font-weight: 700; margin-bottom: 0.5rem;">Mesa <%= m.getNumero() %></div>
                                        <select onchange="window.location.href='mesas?action=status&id=<%= m.getIdMesa() %>&status=' + this.value" style="padding: 0.3rem; font-size: 0.75rem; border-radius: 6px; border: 1px solid rgba(0,0,0,0.1); background: white;">
                                            <option value="DISPONIVEL" <%= disponivel ? "selected" : "" %>>Livre</option>
                                            <option value="OCUPADA" <%= ocupada ? "selected" : "" %>>Ocupada</option>
                                            <option value="RESERVADA" <%= "RESERVADA".equals(m.getStatus()) ? "selected" : "" %>>Reservada</option>
                                        </select>
                                    </div>
                                <% } %>
                            </div>
                        </div>
                    </div>

                    <aside>
                        <div class="card animate-fade">
                            <div class="form-card-header">
                                <i class="fas fa-utensils"></i>
                                <div>
                                    <h3 class="serif" style="margin: 0;">Pratos do Dia</h3>
                                    <p style="margin: 0; font-size: 0.8rem; color: var(--text-muted);">Sugestões exclusivas do Chef.</p>
                                </div>
                            </div>
                            
                            <form action="pratos" method="post" enctype="multipart/form-data" style="margin-bottom: 2rem;">
                                <input type="hidden" name="action" value="adicionar">
                                <div class="form-group">
                                    <label>Nome do Prato</label>
                                    <div class="input-with-icon">
                                        <i class="fas fa-signature"></i>
                                        <input type="text" name="nome" required placeholder="Ex: Galinha à Zambeziana">
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label>Preço (MT)</label>
                                    <div class="input-with-icon">
                                        <i class="fas fa-money-bill-wave"></i>
                                        <input type="number" name="preco" required placeholder="Ex: 450">
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label>Descrição</label>
                                    <textarea name="descricao" rows="2" placeholder="Breve descrição dos ingredientes..."></textarea>
                                </div>
                                <div class="form-group">
                                    <label>Imagem de Capa</label>
                                    <div class="file-upload-zone" onclick="this.querySelector('input').click()">
                                        <i class="fas fa-camera-retro upload-icon"></i>
                                        <span id="fileName">Clique para capturar ou selecionar foto</span>
                                        <input type="file" name="imagem" accept="image/*" style="display: none;" onchange="document.getElementById('fileName').innerText = this.files[0].name; document.getElementById('fileName').style.color = 'var(--primary)'; document.getElementById('fileName').style.fontWeight = '700';">
                                    </div>
                                </div>
                                <button type="submit" class="btn" style="width: 100%; justify-content: center; background: var(--secondary);">
                                    <i class="fas fa-plus-circle"></i> Publicar Prato do Dia
                                </button>
                            </form>

                            <div style="border-top: 1px solid #F0E6D2; padding-top: 1.5rem;">
                                <% 
                                    List<PratoDia> pratos = pratoDAO.listarTodos();
                                    for(PratoDia p : pratos) {
                                %>
                                    <div style="display: flex; justify-content: space-between; align-items: start; margin-bottom: 1rem; padding-bottom: 1rem; border-bottom: 1px dashed #F0E6D2;">
                                        <div>
                                            <div style="font-weight: 600;"><%= p.getNome() %></div>
                                            <div style="font-size: 0.8rem; color: var(--primary);"><%= p.getPreco() %> MT</div>
                                        </div>
                                        <form action="pratos" method="post">
                                            <input type="hidden" name="action" value="excluir">
                                            <input type="hidden" name="id" value="<%= p.getIdPrato() %>">
                                            <button type="submit" class="btn btn-outline" style="padding: 0.3rem 0.6rem; font-size: 0.7rem; color: var(--danger); border-color: var(--danger);">Eliminar Prato</button>
                                        </form>
                                    </div>
                                <% } %>
                            </div>
                        </div>
                    </aside>
                </div>

                <script>
                function liberarMesa(btn, id, containerId) {
                    if(confirm("Deseja realmente liberar esta mesa?")) {
                        const container = document.getElementById(containerId);
                        container.innerHTML = '<span style="color: var(--primary); font-size: 0.85rem; font-weight: 700; display: flex; align-items: center; gap: 0.5rem;"><i class="fas fa-spinner fa-spin"></i> Liberando...</span>';
                        
                        setTimeout(() => {
                            window.location.href = "reserva?action=finalizar&id=" + id;
                        }, 600);
                    }
                }

                function filtrarReservas() {
                    var input, filter, table, tr, td, i, txtValue;
                    input = document.getElementById("filtroNome");
                    filter = input.value.toUpperCase();
                    table = document.getElementById("tabelaReservas");
                    tr = table.getElementsByClassName("reserva-row");

                    for (i = 0; i < tr.length; i++) {
                        td = tr[i].getElementsByTagName("td")[0];
                        if (td) {
                            txtValue = td.textContent || td.innerText;
                            var match = txtValue.toUpperCase().indexOf(filter) > -1;
                            
                            if (filter === "") {
                                // Se busca vazia, mostra apenas o que é de hoje
                                tr[i].style.display = tr[i].classList.contains("is-today") ? "" : "none";
                            } else {
                                // Se pesquisando, mostra qualquer um que combine
                                tr[i].style.display = match ? "" : "none";
                            }
                        }
                    }
                }

                function validarReserva() {
                    const inputDt = document.getElementById('dataHora');
                    const value = inputDt.value;
                    if (!value) return false;

                    const dt = new Date(value);
                    const agora = new Date();
                    const limiteMaximo = new Date();
                    limiteMaximo.setDate(agora.getDate() + 3);
                    
                    const minAntecedencia = new Date(agora.getTime() + (20 * 60000));

                    if (dt < minAntecedencia) {
                        alert("⚠️ Erro na Antecedência!\nA reserva deve ter no mínimo 20 minutos de antecedência.");
                        return false;
                    }

                    if (dt > limiteMaximo) {
                        alert("⚠️ Erro no Prazo!\nReservas são permitidas para no máximo 3 dias de antecedência.");
                        return false;
                    }

                    const hora = dt.getHours();
                    const diaSemana = dt.getDay(); // 0 (DOM) a 6 (SAB)
                    
                    let valido = false;
                    let msg = "";

                    if (diaSemana >= 1 && diaSemana <= 5) { // Seg-Sex
                        if (hora >= 8 && hora < 22) valido = true;
                        else msg = "O Muiangas funciona das 08h às 22h nos dias de semana.";
                    } else { // Fim de semana (Sáb=6, Dom=0)
                        if (hora >= 9 && hora <= 23) valido = true;
                        else msg = "O Muiangas funciona das 09h às 00h nos fins de semana.";
                    }

                    if (!valido) {
                        alert("⚠️ Horário Inválido!\n" + msg);
                        return false;
                    }
                    return true;
                }

                // Configurar limites de data para reservas (Mín Hoje + 20 min, Máx Hoje + 3 dias)
                window.onload = function() {
                    const inputDt = document.getElementById('dataHora');
                    if (inputDt) {
                        const now = new Date();
                        const minDate = new Date(now.getTime() + (20 * 60000));
                        const maxDate = new Date(now.getTime() + (3 * 24 * 60 * 60 * 1000));
                        
                        const offset = now.getTimezoneOffset() * 60000;
                        
                        const minISO = (new Date(minDate.getTime() - offset)).toISOString().slice(0, 16);
                        const maxISO = (new Date(maxDate.getTime() - offset)).toISOString().slice(0, 16);
                        
                        inputDt.min = minISO;
                        inputDt.max = maxISO;
                    }
                }
                </script>
            <% } %>
        </main>
    </div>
</body>
</html>
