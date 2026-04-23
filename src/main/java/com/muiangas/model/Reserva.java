package com.muiangas.model;

import java.sql.Timestamp;
import java.time.LocalDateTime;

/**
 * Classe que representa uma Reserva de mesa.
 */
public class Reserva {
    private int idReserva;
    private int idUser;
    private int idMesa;
    private LocalDateTime dataHora;
    private String statusReserva; // PENDENTE, CONFIRMADA, PRESENTE, CANCELADA
    private String observacoes;
    private int pontosGanhos;
    private Timestamp dataCriacao;
    private int idFuncionario;

    // Atributos auxiliares para exibição (Join no banco)
    private String nomeUsuario;
    private int numeroMesa;
    private String nomeFuncionario;
    private int pontosAtuaisCliente;
    private int recompensasResgatadasCliente;

    // Construtor padrão
    public Reserva() {}

    // Getters e Setters
    public int getIdReserva() { return idReserva; }
    public void setIdReserva(int idReserva) { this.idReserva = idReserva; }
    
    public int getPontosAtuaisCliente() { return pontosAtuaisCliente; }
    public void setPontosAtuaisCliente(int pontosAtuaisCliente) { this.pontosAtuaisCliente = pontosAtuaisCliente; }

    public int getRecompensasResgatadasCliente() { return recompensasResgatadasCliente; }
    public void setRecompensasResgatadasCliente(int recompensasResgatadasCliente) { this.recompensasResgatadasCliente = recompensasResgatadasCliente; }

    public int getIdUser() { return idUser; }
    public void setIdUser(int idUser) { this.idUser = idUser; }

    public int getIdMesa() { return idMesa; }
    public void setIdMesa(int idMesa) { this.idMesa = idMesa; }

    public LocalDateTime getDataHora() { return dataHora; }
    public void setDataHora(LocalDateTime dataHora) { this.dataHora = dataHora; }

    public String getStatusReserva() { return statusReserva; }
    public void setStatusReserva(String statusReserva) { this.statusReserva = statusReserva; }

    public String getObservacoes() { return observacoes; }
    public void setObservacoes(String observacoes) { this.observacoes = observacoes; }

    public int getPontosGanhos() { return pontosGanhos; }
    public void setPontosGanhos(int pontosGanhos) { this.pontosGanhos = pontosGanhos; }

    public Timestamp getDataCriacao() { return dataCriacao; }
    public void setDataCriacao(Timestamp dataCriacao) { this.dataCriacao = dataCriacao; }

    public int getIdFuncionario() { return idFuncionario; }
    public void setIdFuncionario(int idFuncionario) { this.idFuncionario = idFuncionario; }

    public String getNomeUsuario() { return nomeUsuario; }
    public void setNomeUsuario(String nomeUsuario) { this.nomeUsuario = nomeUsuario; }

    public int getNumeroMesa() { return numeroMesa; }
    public void setNumeroMesa(int numeroMesa) { this.numeroMesa = numeroMesa; }

    public String getNomeFuncionario() { return nomeFuncionario; }
    public void setNomeFuncionario(String nomeFuncionario) { this.nomeFuncionario = nomeFuncionario; }
}
