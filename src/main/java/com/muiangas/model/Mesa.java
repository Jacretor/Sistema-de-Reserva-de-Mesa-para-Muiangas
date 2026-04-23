package com.muiangas.model;

/**
 * Classe que representa uma Mesa no restaurante.
 */
public class Mesa {
    private int idMesa;
    private int numero;
    private int capacidade;
    private String descricao;
    private String status; // DISPONIVEL, OCUPADA, MANUTENCAO

    // Construtor padrão
    public Mesa() {}

    // Construtor completo
    public Mesa(int idMesa, int numero, int capacidade, String descricao, String status) {
        this.idMesa = idMesa;
        this.numero = numero;
        this.capacidade = capacidade;
        this.descricao = descricao;
        this.status = status;
    }

    // Getters e Setters
    public int getIdMesa() { return idMesa; }
    public void setIdMesa(int idMesa) { this.idMesa = idMesa; }

    public int getNumero() { return numero; }
    public void setNumero(int numero) { this.numero = numero; }

    public int getCapacidade() { return capacidade; }
    public void setCapacidade(int capacidade) { this.capacidade = capacidade; }

    public String getDescricao() { return descricao; }
    public void setDescricao(String descricao) { this.descricao = descricao; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
