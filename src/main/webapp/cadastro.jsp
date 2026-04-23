<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Criar Conta - Muiangas Bar & Restaurante</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container" style="max-width: 500px; margin: 60px auto;">
        <div class="card login-card" style="padding: 3rem;">
            <div style="text-align: center; margin-bottom: 2rem;">
                <h2 class="serif" style="font-size: 2rem;">Criar Nova Conta</h2>
                <p style="color: var(--text-muted);">Junte-se a nós e faça suas reservas com facilidade</p>
            </div>
            
            <% if (request.getAttribute("erro") != null) { %>
                <div class="alert alert-error" style="background: #FDEDEC; color: #E74C3C; padding: 1rem; border-radius: 8px; margin-bottom: 1.5rem; text-align: center; font-size: 0.9rem;">
                    <%= request.getAttribute("erro") %>
                </div>
            <% } %>

            <form action="usuarios" method="post">
                <input type="hidden" name="action" value="registrar">
                <div class="form-group">
                    <label>Nome Completo</label>
                    <input type="text" name="nome" required 
                           minlength="2" maxlength="32" 
                           pattern="^[A-Za-zÀ-ÖØ-öø-ÿ\s]+$" 
                           title="O nome deve ter entre 2 e 32 caracteres e conter apenas letras."
                           placeholder="ex: João Silva">
                </div>
                <div class="form-group">
                    <label>Endereço de Email</label>
                    <input type="email" name="email" required placeholder="ex: joao@gmail.com">
                </div>
                <div class="form-group">
                    <label>Senha de Acesso</label>
                    <input type="password" name="senha" required 
                           minlength="8" 
                           placeholder="Mínimo 8 caracteres">
                </div>
                <button type="submit" class="btn" style="width: 100%; justify-content: center; padding: 1rem; margin-top: 1rem;">Criar Minha Conta</button>
            </form>
            
            <div style="text-align: center; margin-top: 2rem; border-top: 1px solid #F0E6D2; padding-top: 1.5rem;">
                <p style="font-size: 0.9rem; color: var(--text-muted);">
                    Já possui uma conta? <a href="login.jsp" style="color: var(--primary); font-weight: 600; text-decoration: none;">Faça login aqui</a>
                </p>
                <a href="index.jsp" style="font-size: 0.85rem; color: var(--text-muted); text-decoration: none;">← Voltar para a página inicial</a>
            </div>
        </div>
    </div>
</body>
</html>
