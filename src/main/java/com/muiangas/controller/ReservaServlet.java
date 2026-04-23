package com.muiangas.controller;

import com.muiangas.dao.MesaDAO;
import com.muiangas.dao.ReservaDAO;
import com.muiangas.dao.NotificacaoDAO;
import com.muiangas.dao.UsuarioDAO;
import com.muiangas.model.Reserva;
import com.muiangas.model.Usuario;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDateTime;

/**
 * Servlet para gerenciar as operações de reserva.
 */
@WebServlet("/reserva")
public class ReservaServlet extends HttpServlet {

    private ReservaDAO reservaDAO = new ReservaDAO();
    private MesaDAO mesaDAO = new MesaDAO();
    private NotificacaoDAO notificacaoDAO = new NotificacaoDAO();
    private UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        String idStr = request.getParameter("id");
        
        if (idStr != null) {
            int id = Integer.parseInt(idStr);
            Reserva r = reservaDAO.buscarPorId(id);
            Usuario usuarioLogado = (Usuario) session.getAttribute("usuarioLogado");
            int idFunc = (usuarioLogado != null) ? usuarioLogado.getIdUser() : 0;
            
            if (r != null) {
                if ("checkin".equals(action)) {
                    reservaDAO.atualizarStatus(id, "PRESENTE", idFunc);
                    mesaDAO.atualizarStatus(r.getIdMesa(), "OCUPADA");
                    usuarioDAO.resetarNoShow(r.getIdUser());
                    notificacaoDAO.criar(r.getIdUser(), "Seu check-in na Mesa " + r.getNumeroMesa() + " foi realizado. Bom apetite!");
                } else if ("confirmar".equals(action)) {
                    reservaDAO.atualizarStatus(id, "CONFIRMADA", idFunc);
                    notificacaoDAO.criar(r.getIdUser(), "Sua reserva para a Mesa " + r.getNumeroMesa() + " foi CONFIRMADA!");
                } else if ("cancelar".equals(action)) {
                    reservaDAO.atualizarStatus(id, "CANCELADA", idFunc);
                    mesaDAO.atualizarStatus(r.getIdMesa(), "DISPONIVEL");
                    notificacaoDAO.criar(r.getIdUser(), "Sua reserva para a Mesa " + r.getNumeroMesa() + " foi cancelada.");
                } else if ("noshow".equals(action)) {
                    reservaDAO.atualizarStatus(id, "CANCELADA", idFunc);
                    mesaDAO.atualizarStatus(r.getIdMesa(), "DISPONIVEL");
                    usuarioDAO.incrementarNoShow(r.getIdUser());
                    notificacaoDAO.criar(r.getIdUser(), "Sua reserva foi marcada como não comparecimento. A mesa foi liberada.");
                } else if ("finalizar".equals(action)) {
                    if (reservaDAO.atualizarStatus(id, "CONCLUIDA", idFunc)) {
                        mesaDAO.atualizarStatus(r.getIdMesa(), "DISPONIVEL");
                        session.setAttribute("mensagem", "Mesa " + r.getNumeroMesa() + " liberada com sucesso e pontos atribuídos!");
                        notificacaoDAO.criar(r.getIdUser(), "Sua visita foi finalizada. Obrigado por escolher o Muiangas!");
                    } else {
                        session.setAttribute("erro", "Erro ao liberar mesa. Verifique a conexão.");
                    }
                }
            }
        }
        response.sendRedirect("dashboard.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Usuario usuario = (Usuario) session.getAttribute("usuarioLogado");

        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try {
            int idMesa = Integer.parseInt(request.getParameter("idMesa"));
            String dataStr = request.getParameter("dataHora"); // Formato: YYYY-MM-DDTHH:MM
            String observacoes = request.getParameter("observacoes");
            
            LocalDateTime dataReserva = LocalDateTime.parse(dataStr);
            LocalDateTime agora = LocalDateTime.now();
            LocalDateTime limiteMaximo = agora.plusDays(3);

            // 1. Validação de Janela de Tempo (Mínimo 20 min, Máximo 3 dias)
            if (dataReserva.isBefore(agora.plusMinutes(20))) {
                request.setAttribute("erro", "Erro: A reserva deve ter no mínimo 20 minutos de antecedência.");
                request.getRequestDispatcher("dashboard.jsp").forward(request, response);
                return;
            }
            
            if (dataReserva.isAfter(limiteMaximo)) {
                request.setAttribute("erro", "Erro: Reservas permitidas para no máximo 3 dias de antecedência.");
                request.getRequestDispatcher("dashboard.jsp").forward(request, response);
                return;
            }

            // 2. Validação de Horário de Funcionamento
            int hora = dataReserva.getHour();
            int diaSemana = dataReserva.getDayOfWeek().getValue(); // 1 (SEG) a 7 (DOM)
            boolean horarioValido = false;

            if (diaSemana <= 5) { // Segunda a Sexta: 08:00 - 22:00
                if (hora >= 8 && hora < 22) horarioValido = true;
                else request.setAttribute("erro", "Horário inválido! Segunda a Sexta funcionamos das 08:00 às 22:00.");
            } else { // Sábado e Domingo: 09:00 - 00:00
                if (hora >= 9 && hora < 24) horarioValido = true;
                else request.setAttribute("erro", "Horário inválido! Fins de semana funcionamos das 09:00 às 00:00.");
            }

            if (!horarioValido) {
                request.getRequestDispatcher("dashboard.jsp").forward(request, response);
                return;
            }

            Reserva reserva = new Reserva();
            reserva.setIdUser(usuario.getIdUser());
            reserva.setIdMesa(idMesa);
            reserva.setDataHora(dataReserva);
            reserva.setObservacoes(observacoes);

            if (reservaDAO.fazerReserva(reserva)) {
                notificacaoDAO.criar(usuario.getIdUser(), "Sua solicitação de reserva para a Mesa " + idMesa + " foi enviada com sucesso! Aguarde a confirmação.");
                request.setAttribute("mensagem", "Reserva solicitada com sucesso!");
            } else {
                request.setAttribute("erro", "Erro ao processar reserva. Tente novamente.");
            }
        } catch (Exception e) {
            request.setAttribute("erro", "Dados inválidos: " + e.getMessage());
        }

        request.getRequestDispatcher("dashboard.jsp").forward(request, response);
    }
}
