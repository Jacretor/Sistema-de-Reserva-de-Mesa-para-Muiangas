package com.muiangas.model;

import java.sql.Timestamp;

/**
 * Classe que representa uma Avaliação de reserva.
 */
public class Avaliacao {
    private int idAvaliacao;
    private int idReserva;
    private int idUser;
    private int nota;
    private String comentario;
    private Timestamp dataAvaliacao;

    // Atributos auxiliares
    private String nomeUsuario;

    public Avaliacao() {}

    public int getIdAvaliacao() { return idAvaliacao; }
    public void setIdAvaliacao(int idAvaliacao) { this.idAvaliacao = idAvaliacao; }

    public int getIdReserva() { return idReserva; }
    public void setIdReserva(int idReserva) { this.idReserva = idReserva; }

    public int getIdUser() { return idUser; }
    public void setIdUser(int idUser) { this.idUser = idUser; }

    public int getNota() { return nota; }
    public void setNota(int nota) { this.nota = nota; }

    public String getComentario() { return comentario; }
    public void setComentario(String comentario) { this.comentario = comentario; }

    public Timestamp getDataAvaliacao() { return dataAvaliacao; }
    public void setDataAvaliacao(Timestamp dataAvaliacao) { this.dataAvaliacao = dataAvaliacao; }

    public String getNomeUsuario() { return nomeUsuario; }
    public void setNomeUsuario(String nomeUsuario) { this.nomeUsuario = nomeUsuario; }
}
