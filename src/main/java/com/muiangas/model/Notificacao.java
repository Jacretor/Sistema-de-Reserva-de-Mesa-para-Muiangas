package com.muiangas.model;

import java.sql.Timestamp;

public class Notificacao {
    private int idNotificacao;
    private int idUser;
    private String mensagem;
    private boolean lida;
    private Timestamp dataCriacao;

    public Notificacao() {}

    public int getIdNotificacao() { return idNotificacao; }
    public void setIdNotificacao(int idNotificacao) { this.idNotificacao = idNotificacao; }

    public int getIdUser() { return idUser; }
    public void setIdUser(int idUser) { this.idUser = idUser; }

    public String getMensagem() { return mensagem; }
    public void setMensagem(String mensagem) { this.mensagem = mensagem; }

    public boolean isLida() { return lida; }
    public void setLida(boolean lida) { this.lida = lida; }

    public Timestamp getDataCriacao() { return dataCriacao; }
    public void setDataCriacao(Timestamp dataCriacao) { this.dataCriacao = dataCriacao; }
}
