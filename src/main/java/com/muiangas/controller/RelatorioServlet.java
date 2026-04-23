package com.muiangas.controller;

import com.lowagie.text.*;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import com.muiangas.dao.ReservaDAO;
import com.muiangas.model.Reserva;
import com.muiangas.model.Usuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.awt.Color;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/RelatorioServlet")
public class RelatorioServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Usuario user = (Usuario) session.getAttribute("usuarioLogado");

        if (user == null || !"ADMIN".equals(user.getTipoUsuario())) {
            response.sendRedirect("login.jsp");
            return;
        }

        String acao = request.getParameter("acao");

        if (acao != null && acao.startsWith("exportar")) {
            String formato = request.getParameter("formato");
            if (formato == null) {
                if (acao.toUpperCase().contains("PDF")) formato = "PDF";
                else if (acao.toUpperCase().contains("CSV")) formato = "CSV";
            }
            
            String inicio = request.getParameter("inicio");
            String fim = request.getParameter("fim");
            
            if ("PDF".equalsIgnoreCase(formato)) {
                exportarPDF(response, inicio, fim);
            } else if ("CSV".equalsIgnoreCase(formato)) {
                exportarCSV(response, inicio, fim);
            }
            return; // Garante que não processe o resto se for exportação
        }
        
        // Se não for exportação, segue para a página de relatórios
        ReservaDAO dao = new ReservaDAO();
            List<String[]> dadosOcupacao = dao.getDadosOcupacao();
            request.setAttribute("dadosOcupacao", dadosOcupacao);
            request.getRequestDispatcher("relatorios.jsp").forward(request, response);
    }

    private void exportarPDF(HttpServletResponse response, String inicio, String fim) throws IOException {
        response.setContentType("application/pdf");
        response.setHeader("Content-Disposition", "attachment; filename=\"reservas_muiangas.pdf\"");

        ReservaDAO dao = new ReservaDAO();
        List<Reserva> reservas;
        if (inicio != null && !inicio.isEmpty() && fim != null && !fim.isEmpty()) {
            reservas = dao.listarPorIntervalo(inicio, fim);
        } else {
            reservas = dao.listarHistorico();
        }

        Document document = new Document(PageSize.A4);
        try {
            PdfWriter.getInstance(document, response.getOutputStream());
            document.open();

            // Título
            Font fontTitle = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 18, Color.DARK_GRAY);
            Paragraph title = new Paragraph("Relatório de Reservas - Muiangas Bar", fontTitle);
            title.setAlignment(Element.ALIGN_CENTER);
            title.setSpacingAfter(20);
            document.add(title);

            if (inicio != null && !inicio.isEmpty()) {
                Paragraph filterInfo = new Paragraph("Período: " + inicio + " até " + fim, 
                        FontFactory.getFont(FontFactory.HELVETICA, 10, Color.GRAY));
                filterInfo.setAlignment(Element.ALIGN_CENTER);
                filterInfo.setSpacingAfter(10);
                document.add(filterInfo);
            }

            // Tabela
            PdfPTable table = new PdfPTable(7);
            table.setWidthPercentage(100);
            table.setSpacingBefore(10);

            // Cabeçalho
            String[] headers = {"ID", "Cliente", "Mesa", "Data/Hora", "Status", "Ganhos", "Saldo Total"};
            Font fontHeader = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 9, Color.WHITE);
            for (String header : headers) {
                PdfPCell cell = new PdfPCell(new Phrase(header, fontHeader));
                cell.setBackgroundColor(new Color(139, 69, 19)); // Cor Muiangas
                cell.setHorizontalAlignment(Element.ALIGN_CENTER);
                cell.setPadding(5);
                table.addCell(cell);
            }

            // Dados
            Font fontData = FontFactory.getFont(FontFactory.HELVETICA, 9);
            if (reservas != null) {
                for (Reserva r : reservas) {
                    table.addCell(new PdfPCell(new Phrase(String.valueOf(r.getIdReserva()), fontData)));
                    table.addCell(new PdfPCell(new Phrase(r.getNomeUsuario(), fontData)));
                    table.addCell(new PdfPCell(new Phrase("Mesa " + r.getNumeroMesa(), fontData)));
                    
                    String dataFormatada = r.getDataHora().format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
                    table.addCell(new PdfPCell(new Phrase(dataFormatada, fontData)));
                    
                    table.addCell(new PdfPCell(new Phrase(r.getStatusReserva(), fontData)));
                    table.addCell(new PdfPCell(new Phrase(String.valueOf(r.getPontosGanhos()), fontData)));
                    table.addCell(new PdfPCell(new Phrase(String.valueOf(r.getPontosAtuaisCliente()), fontData)));
                }
            }

            document.add(table);
        } catch (Exception e) {
            System.err.println("Erro ao gerar PDF: " + e.getMessage());
            e.printStackTrace();
        } finally {
            if (document.isOpen()) {
                document.close();
            }
        }
    }

    private void exportarCSV(HttpServletResponse response, String inicio, String fim) throws IOException {
        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=\"reservas_muiangas.csv\"");

        ReservaDAO dao = new ReservaDAO();
        List<Reserva> reservas;
        if (inicio != null && !inicio.isEmpty() && fim != null && !fim.isEmpty()) {
            reservas = dao.listarPorIntervalo(inicio, fim);
        } else {
            reservas = dao.listarHistorico();
        }

        PrintWriter writer = response.getWriter();
        writer.println("ID;Cliente;Mesa;Data/Hora;Status;PontosGanhos;SaldoTotalCliente");

        for (Reserva r : reservas) {
            writer.println(r.getIdReserva() + ";" +
                           r.getNomeUsuario() + ";" +
                           r.getNumeroMesa() + ";" +
                           r.getDataHora() + ";" +
                           r.getStatusReserva() + ";" +
                           r.getPontosGanhos() + ";" +
                           r.getPontosAtuaisCliente());
        }
        writer.flush();
        writer.close();
    }
}
