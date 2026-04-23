<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Muiangas Bar & Restaurante</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container" style="max-width: 450px; margin: 80px auto;">
        <div class="card login-card" style="padding: 3.5rem;">
            <div style="text-align: center; margin-bottom: 2.5rem;">
                <h2 class="serif" style="font-size: 2.2rem; margin-bottom: 0.5rem;">Bem-vindo</h2>
                <p style="color: var(--text-muted);">Acesse sua conta para gerenciar suas reservas</p>
            </div>
            
            <% if (request.getAttribute("erro") != null) { %>
                <div class="alert alert-error" style="background: #FDEDEC; color: #E74C3C; padding: 1rem; border-radius: 8px; margin-bottom: 1.5rem; text-align: center; font-size: 0.9rem;">
                    <%= request.getAttribute("erro") %>
                </div>
            <% } %>

            <form action="login" method="post">
                <div class="form-group">
                    <label>Endereço de Email</label>
                    <input type="email" name="email" required placeholder="ex: joao@gmail.com">
                </div>
                <div class="form-group">
                    <label>Senha de Acesso</label>
                    <input type="password" name="senha" required placeholder="••••••••">
                </div>
                <button type="submit" class="btn" style="width: 100%; justify-content: center; padding: 1rem; margin-top: 1rem;">Entrar no Sistema</button>
            </form>
            
            <div style="text-align: center; margin-top: 2rem; border-top: 1px solid #F0E6D2; padding-top: 1.5rem;">
                <p style="font-size: 0.9rem; color: var(--text-muted);">
                    Ainda não tem uma conta? <a href="cadastro.jsp" style="color: var(--primary); font-weight: 600; text-decoration: none;">Cadastre-se aqui</a>
                </p>
                <a href="index.jsp" style="font-size: 0.85rem; color: var(--text-muted); text-decoration: none;">← Voltar para a página inicial</a>
            </div>
        </div>
    </div>
</body>
</html>
