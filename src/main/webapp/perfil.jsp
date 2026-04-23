<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.muiangas.model.Usuario" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Meu Perfil - Muiangas Bar & Restaurante</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <header>
        <div class="logo">
            <h2 class="serif">Muiangas Bar & Restaurante</h2>
        </div>
        <nav>
            <a href="dashboard.jsp" class="btn btn-outline">Voltar ao Painel</a>
            <a href="logout" class="btn btn-danger">Sair</a>
        </nav>
    </header>

    <div class="container" style="max-width: 600px;">
        <% if (request.getAttribute("mensagem") != null) { %>
            <div class="alert alert-success card" style="background: #E8F8F5; color: #1ABC9C; border: none; padding: 1rem; margin-bottom: 2rem;">
                <%= request.getAttribute("mensagem") %>
            </div>
        <% } %>
        <% if (request.getAttribute("erro") != null) { %>
            <div class="alert alert-error card" style="background: #FDEDEC; color: #E74C3C; border: none; padding: 1rem; margin-bottom: 2rem;">
                <%= request.getAttribute("erro") %>
            </div>
        <% } %>

        <div class="card">
            <h2 class="serif">Editar Meus Dados</h2>
            <% 
                boolean podeEditar = "CLIENTE".equals(usuario.getTipoUsuario());
                if (!podeEditar) {
            %>
                <div class="alert alert-info" style="background: #EBF5FB; color: #2E86C1; padding: 0.8rem; border-radius: 8px; margin-bottom: 1.5rem; font-size: 0.85rem;">
                    <i class="fas fa-info-circle"></i> Funcionários e Administradores devem solicitar alterações de cadastro ao RH ou suporte técnico.
                </div>
            <% } %>

            <!-- NOVO: Cartão de Fidelidade -->
            <% if ("CLIENTE".equals(usuario.getTipoUsuario())) { 
                int pts = usuario.getPontosFidelidade();
                int resgatados = usuario.getRecompensasResgatadas();
                int disponiveis = (pts / 100) - resgatados;
                int progresso = pts % 100;
                
                // Garantir que o PIN existe (para demonstração, se for nulo, mostramos um padrão)
                String pin = usuario.getCodigoResgate();
                if (pin == null || pin.isEmpty()) pin = "1234"; 
            %>
            <div class="fidelity-card" style="background: linear-gradient(135deg, #2D1B0F 0%, #4A2C18 100%); color: white; padding: 1.5rem; border-radius: 20px; margin-bottom: 2rem; position: relative; overflow: hidden; box-shadow: 0 10px 20px rgba(0,0,0,0.1);">
                <div style="position: absolute; top: -20px; right: -20px; opacity: 0.1; transform: rotate(-20deg);">
                    <svg width="150" height="150" viewBox="0 0 24 24" fill="white"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/></svg>
                </div>
                <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 1rem;">
                    <div>
                        <span style="text-transform: uppercase; letter-spacing: 0.1em; font-size: 0.7rem; opacity: 0.8;">Programa de Fidelidade</span>
                        <h3 class="serif" style="margin: 0.2rem 0; color: #FFD700;">Club Muiangas</h3>
                    </div>
                    <div style="text-align: right;">
                        <span style="font-size: 1.5rem; font-weight: 700; color: #FFD700;"><%= pts %></span>
                        <span style="font-size: 0.8rem; opacity: 0.8;"> total pts</span>
                    </div>
                </div>
                
                <div style="background: rgba(255,255,255,0.1); height: 8px; border-radius: 4px; margin-bottom: 0.5rem;">
                    <div style="background: #FFD700; height: 100%; border-radius: 4px; width: <%= progresso %>% ; box-shadow: 0 0 10px rgba(255,215,0,0.5);"></div>
                </div>
                <div style="display: flex; justify-content: space-between; font-size: 0.7rem; margin-bottom: 1.5rem; opacity: 0.8;">
                    <span>Próximo nível: <%= progresso %>/100</span>
                    <span><%= disponiveis %> prêmios em espera</span>
                </div>
                
                <% if (disponiveis > 0) { %>
                    <div style="background: rgba(255,255,255,0.05); border: 1px dashed rgba(255,215,0,0.3); padding: 1rem; border-radius: 12px; text-align: center;">
                        <span style="display: block; font-size: 0.65rem; text-transform: uppercase; margin-bottom: 0.5rem; opacity: 0.7;">Seu PIN Seguro para Resgate</span>
                        <% if (usuario.getCodigoResgate() == null || usuario.getCodigoResgate().isEmpty() || "1234".equals(usuario.getCodigoResgate())) { %>
                            <form action="usuarios" method="post" style="display: inline;">
                                <input type="hidden" name="action" value="gerar_pin">
                                <button type="submit" class="btn" style="padding: 0.5rem 1rem; background: #FFD700; color: #2D1B0F;">Gerar PIN Agora</button>
                            </form>
                        <% } else { %>
                            <span style="font-size: 1.8rem; font-family: 'Courier New', Courier, monospace; letter-spacing: 0.3em; color: #FFD700; font-weight: 700;"><%= usuario.getCodigoResgate() %></span>
                        <% } %>
                    </div>
                <% } %>

                <p style="font-size: 0.75rem; margin-top: 1rem; opacity: 0.9; line-height: 1.4; text-align: center;">
                    <% if (disponiveis > 0) { %>
                        <strong>🎉 Você tem <%= disponiveis %> <%= disponiveis == 1 ? "prêmio" : "prêmios" %>!</strong> Mostre o PIN acima ao atendente para resgatar seu <strong>Prato do Dia Grátis</strong> agora mesmo.
                    <% } else { %>
                        Ganhe mais <strong><%= 100 - progresso %> pontos</strong> para liberar uma nova recompensa!
                    <% } %>
                </p>
            </div>
            <% } %>

            <form action="usuarios" method="post">
                <input type="hidden" name="action" value="editar_perfil">
                <div class="form-group">
                    <label>Nome Completo</label>
                    <input type="text" name="nome" value="<%= usuario.getNome() %>" required <%= !podeEditar ? "readonly style='background: #f9f9f9; cursor: not-allowed;'" : "" %>>
                </div>
                <div class="form-group">
                    <label>Endereço de Email</label>
                    <input type="email" name="email" value="<%= usuario.getEmail() %>" required <%= !podeEditar ? "readonly style='background: #f9f9f9; cursor: not-allowed;'" : "" %>>
                </div>
                <% if (podeEditar) { %>
                <div class="form-group">
                    <label>Nova Senha (deixe em branco para manter a atual)</label>
                    <input type="password" name="senha" placeholder="••••••••">
                </div>
                <button type="submit" class="btn" style="width: 100%; justify-content: center; padding: 1rem;">Salvar Alterações</button>
                <% } %>
            </form>
        </div>

        <% if ("CLIENTE".equals(usuario.getTipoUsuario())) { %>
        <div class="card" style="border-color: var(--danger);">
            <h3 class="serif" style="color: var(--danger);">Zona de Perigo</h3>
            <p style="font-size: 0.9rem; color: var(--text-muted);">Ao excluir sua conta, todos os seus dados e histórico de reservas serão removidos permanentemente.</p>
            <button onclick="confirmarExclusao()" class="btn btn-danger" style="width: 100%; justify-content: center;">Excluir Minha Conta Permanentemente</button>
        </div>
        <% } %>
    </div>

    <script>
    function confirmarExclusao() {
        if (confirm("Tem certeza absoluta que deseja excluir sua conta? Esta ação não pode ser desfeita.")) {
            window.location.href = "usuarios?action=excluir_conta";
        }
    }
    </script>
</body>
</html>
