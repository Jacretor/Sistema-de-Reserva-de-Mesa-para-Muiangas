<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.muiangas.model.Usuario" %>
<%
    Usuario user = (Usuario) session.getAttribute("usuarioLogado");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String idReserva = request.getParameter("idReserva");
%>
<!DOCTYPE html>
<html lang="pt-pt">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Avaliar Reserva - Muiangas Bar</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body class="login-body">
    <div class="login-container">
        <div class="card" style="width: 100%; max-width: 500px; padding: 2.5rem; box-shadow: 0 15px 35px rgba(139, 69, 19, 0.1);">
            <div class="login-header" style="margin-bottom: 2rem;">
                <div class="logo-circle" style="width: 70px; height: 70px; font-size: 2rem; margin-bottom: 1.5rem;">M</div>
                <h1 class="serif" style="color: var(--primary); font-size: 2rem; margin-bottom: 0.5rem;">Como foi sua experiência?</h1>
                <p style="color: var(--text-muted);">Sua opinião é fundamental para melhorarmos nosso atendimento no Muiangas Bar.</p>
            </div>

            <form action="AvaliacaoServlet" method="POST">
                <input type="hidden" name="idReserva" value="<%= idReserva %>">
                
                <div class="form-group" style="text-align: center; margin-bottom: 2.5rem;">
                    <label style="display: block; margin-bottom: 1rem; font-weight: 600; text-transform: uppercase; letter-spacing: 1px; font-size: 0.8rem; color: var(--primary);">Avaliação Geral</label>
                    <div class="star-rating">
                        <input type="radio" name="nota" value="5" id="star5" required><label for="star5" title="Excelente"><i class="fas fa-star"></i></label>
                        <input type="radio" name="nota" value="4" id="star4"><label for="star4" title="Muito Bom"><i class="fas fa-star"></i></label>
                        <input type="radio" name="nota" value="3" id="star3"><label for="star3" title="Bom"><i class="fas fa-star"></i></label>
                        <input type="radio" name="nota" value="2" id="star2"><label for="star2" title="Regular"><i class="fas fa-star"></i></label>
                        <input type="radio" name="nota" value="1" id="star1"><label for="star1" title="Ruim"><i class="fas fa-star"></i></label>
                    </div>
                </div>

                <div class="form-group">
                    <label for="comentario" style="font-weight: 600;">O que podemos melhorar?</label>
                    <textarea name="comentario" id="comentario" rows="4" placeholder="Escreva aqui seu elogio ou sugestão..." style="padding: 1rem; border: 1px solid #F0E6D2; border-radius: 8px; width: 100%; resize: none;"></textarea>
                </div>

                <div style="margin-top: 2rem; display: flex; flex-direction: column; gap: 1rem;">
                    <button type="submit" class="btn" style="width: 100%; height: 50px; font-size: 1.1rem; justify-content: center;">Confirmar Avaliação</button>
                    <a href="dashboard.jsp" class="btn btn-outline" style="width: 100%; height: 50px; justify-content: center; text-decoration: none; display: flex; align-items: center;">Agora não, voltar</a>
                </div>
            </form>
        </div>
    </div>

    <style>
        .star-rating {
            display: flex;
            flex-direction: row-reverse;
            justify-content: center;
            gap: 1rem;
            font-size: 2.5rem;
        }
        .star-rating input { display: none; }
        .star-rating label { 
            color: #F0E6D2; 
            cursor: pointer; 
            transition: all 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275); 
        }
        .star-rating label:hover {
            transform: scale(1.2);
        }
        .star-rating input:checked ~ label,
        .star-rating label:hover,
        .star-rating label:hover ~ label { color: #f1c40f; text-shadow: 0 0 15px rgba(241, 196, 15, 0.3); }
    </style>
</body>
</html>
