package com.muiangas.model;

import java.sql.Timestamp;

public class PratoDia {
    private int idPrato;
    private String nome;
    private String descricao;
    private double preco;
    private String imagem;
    private Timestamp dataCriacao;

    public PratoDia() {}

    public int getIdPrato() { return idPrato; }
    public void setIdPrato(int idPrato) { this.idPrato = idPrato; }

    public String getNome() { return nome; }
    public void setNome(String nome) { this.nome = nome; }

    public String getDescricao() { return descricao; }
    public void setDescricao(String descricao) { this.descricao = descricao; }

    public double getPreco() { return preco; }
    public void setPreco(double preco) { this.preco = preco; }

    public String getImagem() { return imagem; }
    public void setImagem(String imagem) { this.imagem = imagem; }

    public Timestamp getDataCriacao() { return dataCriacao; }
    public void setDataCriacao(Timestamp dataCriacao) { this.dataCriacao = dataCriacao; }
}
