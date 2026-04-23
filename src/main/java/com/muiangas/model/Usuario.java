package com.muiangas.model;

import java.sql.Timestamp;

/**
 * Classe que representa um Usuário no sistema.
 */
public class Usuario {
    private int idUser;
    private String nome;
    private String email;
    private String senha;
    private String tipoUsuario; // ADMIN, FUNC, CLIENTE
    private String status; // ATIVO, DESATIVADO
    private Timestamp dataDesativacao;
    private Timestamp dataCadastro;
    private int noShowCount;
    private int pontosFidelidade;
    private int recompensasResgatadas;
    private String codigoResgate; // Senha única para resgate

    // Construtor padrão
    public Usuario() {}

    // Construtor completo
    public Usuario(int idUser, String nome, String email, String senha, String tipoUsuario, String status, Timestamp dataDesativacao, Timestamp dataCadastro, int noShowCount, int pontosFidelidade, int recompensasResgatadas, String codigoResgate) {
        this.idUser = idUser;
        this.nome = nome;
        this.email = email;
        this.senha = senha;
        this.tipoUsuario = tipoUsuario;
        this.status = status;
        this.dataDesativacao = dataDesativacao;
        this.dataCadastro = dataCadastro;
        this.noShowCount = noShowCount;
        this.pontosFidelidade = pontosFidelidade;
        this.recompensasResgatadas = recompensasResgatadas;
        this.codigoResgate = codigoResgate;
    }

    // Getters e Setters
    public int getIdUser() { return idUser; }
    public void setIdUser(int idUser) { this.idUser = idUser; }

    public String getNome() { return nome; }
    public void setNome(String nome) { this.nome = nome; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getSenha() { return senha; }
    public void setSenha(String senha) { this.senha = senha; }

    public String getTipoUsuario() { return tipoUsuario; }
    public void setTipoUsuario(String tipoUsuario) { this.tipoUsuario = tipoUsuario; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public int getPontosFidelidade() { return pontosFidelidade; }
    public void setPontosFidelidade(int pontosFidelidade) { this.pontosFidelidade = pontosFidelidade; }

    public int getRecompensasResgatadas() { return recompensasResgatadas; }
    public void setRecompensasResgatadas(int recompensasResgatadas) { this.recompensasResgatadas = recompensasResgatadas; }

    public String getCodigoResgate() { return codigoResgate; }
    public void setCodigoResgate(String codigoResgate) { this.codigoResgate = codigoResgate; }

    public Timestamp getDataDesativacao() { return dataDesativacao; }
    public void setDataDesativacao(Timestamp dataDesativacao) { this.dataDesativacao = dataDesativacao; }

    public Timestamp getDataCadastro() { return dataCadastro; }
    public void setDataCadastro(Timestamp dataCadastro) { this.dataCadastro = dataCadastro; }

    public int getNoShowCount() { return noShowCount; }
    public void setNoShowCount(int noShowCount) { this.noShowCount = noShowCount; }
}
