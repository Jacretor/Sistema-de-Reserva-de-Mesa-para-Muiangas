<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.muiangas.dao.PratoDiaDAO" %>
<%@ page import="com.muiangas.model.PratoDia" %>
<%@ page import="java.util.List" %>
<%
    PratoDiaDAO pratoDAO = new PratoDiaDAO();
    List<PratoDia> pratos = pratoDAO.listarTodos();
%>
<!DOCTYPE html>
<html lang="pt-pt">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Muiangas Bar & Restaurante - Bem-vindo</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <header>
        <div class="logo">
            <h2 class="serif">Muiangas</h2>
        </div>
        <nav class="desktop-nav">
            <a href="#menu" class="nav-link">Menu</a>
            <a href="#sobre" class="nav-link">Sobre Nós</a>
            <a href="#contacto" class="nav-link">Contacto</a>
            <a href="login.jsp" class="btn btn-outline" style="margin-left: 1rem;">Entrar</a>
            <a href="cadastro.jsp" class="btn" style="margin-left: 0.5rem;">Criar Conta</a>
        </nav>
        <div class="mobile-menu-btn" onclick="toggleMobileMenu()">
            <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="3" y1="12" x2="21" y2="12"></line><line x1="3" y1="6" x2="21" y2="6"></line><line x1="3" y1="18" x2="21" y2="18"></line></svg>
        </div>
    </header>

    <div class="mobile-nav" id="mobileNav">
        <div style="position: absolute; top: 1rem; right: 1rem; cursor: pointer;" onclick="toggleMobileMenu()">
            <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
        </div>
        <a href="#menu" onclick="toggleMobileMenu()">Menu</a>
        <a href="#sobre" onclick="toggleMobileMenu()">Sobre Nós</a>
        <a href="#contacto" onclick="toggleMobileMenu()">Contacto</a>
        <hr style="width: 50%; border: 0; border-top: 1px solid #eee; margin: 1rem 0;">
        <a href="login.jsp" class="btn btn-outline">Entrar</a>
        <a href="cadastro.jsp" class="btn">Criar Conta</a>
    </div>

    <style>
        .hero {
            position: relative;
            height: 70vh;
            min-height: 400px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            text-align: center;
            border-radius: 0 0 60px 60px;
            margin-bottom: 2rem;
            overflow: hidden;
            background: #2D1B0F;
        }
        .hero-bg {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(rgba(0,0,0,0.3), rgba(0,0,0,0.5)), url('imagens_site/fachada.jpeg?v=final');
            background-size: cover;
            background-position: center;
            z-index: 1;
            transition: filter 0.5s ease;
            filter: blur(0);
        }
        .hero:hover .hero-bg {
            filter: blur(8px);
        }
        .hero-content {
            position: relative;
            z-index: 2;
            padding: 0 1rem;
        }
        @media (min-width: 1024px) {
            .hero {
                height: 550px;
                border-radius: 0 0 100px 100px;
            }
            .hero-bg {
                background-position: center 25%; /* Foca no letreiro da fachada */
            }
        }
    </style>

    <section class="hero">
        <div class="hero-bg"></div>
        <div class="hero-content">
            <h1 class="serif" style="text-shadow: 0 4px 15px rgba(0,0,0,0.4);">Muiangas Bar & Restaurante</h1>
            <p style="text-shadow: 0 2px 8px rgba(0,0,0,0.4);">A verdadeira essência da gastronomia moçambicana no coração de Chimoio. Reserve sua mesa com elegância e praticidade.</p>
            <div style="display: flex; gap: 1rem; justify-content: center; margin-top: 2rem; flex-wrap: wrap;">
                <a href="login.jsp" class="btn hero-btn" style="pointer-events: auto;">Reservar Mesa</a>
                <a href="#menu" class="btn btn-outline hero-btn-outline" style="pointer-events: auto;">Ver Menu do Dia</a>
            </div>
        </div>
    </section>

    <div class="container">
        <section id="menu" style="margin-bottom: 5rem; scroll-margin-top: 100px; background: #FDFBF7; padding: 4rem 2rem; border-radius: 40px; border: 1px solid #F0E6D2;">
            <div style="text-align: center; margin-bottom: 4rem;">
                <span style="text-transform: uppercase; letter-spacing: 0.2em; font-size: 0.8rem; color: var(--primary); font-weight: 700;">Sugestões do Chef</span>
                <h2 class="serif" style="font-size: 3.5rem; margin-top: 0.5rem; margin-bottom: 1rem;">Pratos do Dia</h2>
                <div style="width: 60px; height: 3px; background: var(--primary); margin: 0 auto 1.5rem;"></div>
                <p style="color: var(--text-muted); font-size: 1.2rem; max-width: 600px; margin: 0 auto;">Uma seleção exclusiva de sabores autênticos preparados com ingredientes frescos da nossa região.</p>
            </div>
            
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 3rem;">
                <% if (pratos.isEmpty()) { %>
                    <div class="card" style="grid-column: 1/-1; text-align: center;">
                        <p>Nenhum prato especial cadastrado para hoje. Consulte nosso menu completo no local!</p>
                    </div>
                <% } else { 
                    for(PratoDia p : pratos) { %>
                    <div class="card prato-card" style="padding: 0; overflow: hidden; display: flex; flex-direction: column; height: 100%;">
                        <% if (p.getImagem() != null) { %>
                            <div style="width: 100%; height: 220px; overflow: hidden;">
                                <img src="<%= p.getImagem() %>" alt="<%= p.getNome() %>" class="hover-zoom" referrerPolicy="no-referrer">
                            </div>
                        <% } else { %>
                            <div style="width: 100%; height: 220px; background: #F9F6F0; display: flex; align-items: center; justify-content: center; color: var(--text-muted);">
                                <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="18" height="18" rx="2" ry="2"></rect><circle cx="8.5" cy="8.5" r="1.5"></circle><polyline points="21 15 16 10 5 21"></polyline></svg>
                            </div>
                        <% } %>
                        <div style="padding: 1.2rem; flex-grow: 1; display: flex; flex-direction: column;">
                            <h3 class="serif" style="margin-top: 0; font-size: 1.3rem; margin-bottom: 0.5rem;"><%= p.getNome() %></h3>
                            <p style="font-size: 0.9rem; color: var(--text-muted); margin-bottom: 1.2rem; flex-grow: 1; line-height: 1.4;"><%= p.getDescricao() %></p>
                            <div style="display: flex; justify-content: space-between; align-items: center; border-top: 1px solid #F0E6D2; padding-top: 0.8rem; margin-top: auto;">
                                <span style="font-weight: 700; color: var(--primary); font-size: 1.2rem;"><%= p.getPreco() %> MT</span>
                                <a href="login.jsp" class="btn btn-outline" style="padding: 0.4rem 1rem; font-size: 0.85rem;">Reservar</a>
                            </div>
                        </div>
                    </div>
                <% } } %>
            </div>
        </section>

        <section id="sobre" style="margin-bottom: 5rem; display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 3rem; align-items: center;">
            <div>
                <h2 class="serif" style="font-size: 2.5rem;">Sobre Nós</h2>
                <p>O <strong>Muiangas Bar & Restaurante</strong> é um marco de hospitalidade em Chimoio. Com anos de tradição, combinamos a culinária local autêntica com um ambiente moderno e acolhedor.</p>
                <p>Nossa missão é proporcionar momentos memoráveis através de pratos excepcionais e um serviço de reserva impecável, garantindo que sua mesa esteja sempre pronta para você.</p>
            </div>
            <div class="card" style="padding: 0; overflow: hidden; border-radius: 30px;">
                <!-- Dica: Para usar a sua foto, coloque o caminho como "imagens/nome_da_foto.jpg" -->
                <img src="imagens_site/fachada.jpeg" alt="Ambiente Muiangas" style="width: 100%; display: block;" referrerPolicy="no-referrer">
            </div>
        </section>

        <!-- NOVA SEÇÃO: Galeria do Restaurante -->
        <section id="galeria" style="margin-bottom: 5rem;">
            <div style="text-align: center; margin-bottom: 3rem;">
                <h2 class="serif" style="font-size: 2.5rem;">Nossa Casa</h2>
                <p style="color: var(--text-muted);">Confira alguns detalhes do nosso espaço e o que preparamos para você.</p>
            </div>
            
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 1.5rem;">
                <!-- 
                     COMO ADICIONAR SUAS FOTOS:
                     1. Substitua o link em 'src' pelo caminho da sua foto: "imagens/sua_foto.jpg"
                     2. Certifique-se de que o nome do arquivo seja exatamente igual ao que você salvou.
                -->
                <div class="card" style="padding: 0; overflow: hidden; border-radius: 20px; aspect-ratio: 4/3;">
                    <img src="imagens_site/mesa 1.jpeg" alt="Interior 1" style="width: 100%; height: 100%; object-fit: cover;" referrerPolicy="no-referrer">
                </div>
                <div class="card" style="padding: 0; overflow: hidden; border-radius: 20px; aspect-ratio: 4/3;">
                    <img src="imagens_site/interior2.webp" alt="Interior 2" style="width: 100%; height: 100%; object-fit: cover;" referrerPolicy="no-referrer">
                </div>
                <div class="card" style="padding: 0; overflow: hidden; border-radius: 20px; aspect-ratio: 4/3;">
                    <img src="imagens_site/mesas.jpg" alt="Interior 3" style="width: 100%; height: 100%; object-fit: cover;" referrerPolicy="no-referrer">
                </div>
            </div>
        </section>

        <section id="contacto" style="margin-bottom: 5rem;">
            <div class="card" style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 2rem;">
                <div>
                    <h2 class="serif">Contacto</h2>
                    <p>Estamos localizados no centro de Chimoio, prontos para atendê-lo.</p>
                    <ul style="list-style: none; padding: 0;">
                        <li style="margin-bottom: 1rem;"><strong>Endereço:</strong> Av. 25 de Setembro, Chimoio, Manica</li>
                        <li style="margin-bottom: 1rem;"><strong>Telefone:</strong> +258 87 316 3905</li>
                        <li style="margin-bottom: 1rem;"><strong>Email:</strong> info@muiangas.co.mz</li>
                    </ul>
                </div>
                <div>
                    <h3 class="serif">Horário de Funcionamento</h3>
                    <p>Segunda - Sexta: 08:00 - 22:00</p>
                    <p>Sábado - Domingo: 09:00 - 00:00</p>
                    <div style="margin-top: 2rem;">
                        <a href="https://www.google.com/maps/place/Saimon+arone+Roque/@-19.1131209,33.4790696,17z/data=!3m1!4b1!4m6!3m5!1s0x192b35165baed513:0xc130b32f6e35dfdb!8m2!3d-19.1131209!4d33.4816445!16s%2Fg%2F11j8gcfx5p?entry=ttu&g_ep=EgoyMDI2MDQxNS4wIKXMDSoASAFQAw%3D%3D" target="_blank" class="btn btn-outline" style="justify-content: center;">Ver no Mapa</a>
                    </div>
                </div>
            </div>
        </section>
    </div>

    <footer style="background: #F9F6F0; padding: 3rem 0; text-align: center; border-top: 1px solid #F0E6D2;">
        <p style="color: var(--text-muted);">&copy; 2026 Muiangas Bar & Restaurante. Todos os direitos reservados.</p>
    </footer>

    <script>
        function toggleMobileMenu() {
            const nav = document.getElementById('mobileNav');
            nav.classList.toggle('active');
        }
    </script>
</body>
</html>
