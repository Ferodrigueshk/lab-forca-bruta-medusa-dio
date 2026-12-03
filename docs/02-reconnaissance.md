# 02 — Reconhecimento e Enumeração de Serviços

Antes de realizar qualquer auditoria de autenticação, é fundamental mapear a superfície de ataque do alvo para identificar quais portas estão abertas, quais versões de serviços estão em execução e quais informações podem ser obtidas por meio de enumeração.

---

## 1. Descoberta de Portas e Serviços (Port Scanning)

A partir da máquina de auditoria (**Kali Linux**), realiza-se a varredura direcionada nas portas de interesse do **Metasploitable 2** (`192.168.56.102`) utilizando o **Nmap** para confirmar a disponibilidade dos serviços de autenticação estudados no laboratório:

```bash
# Varredura de versões nos serviços FTP (21), HTTP (80) e SMB (139, 445)
nmap -sV -p 21,80,139,445 192.168.56.102


## Serviços Identificados

| Porta / Protocolo | Estado | Serviço | Versão / Implementação | Vetor Associado no Laboratório |
|---|---|---|---|---|
| 21/TCP | open | FTP | vsftpd 2.3.4 | Força bruta em serviço de transferência de arquivos |
| 80/TCP | open | HTTP | Apache httpd 2.2.8 (DVWA) | Automação de tentativas em formulário de login web |
| 139/TCP | open | netbios-ssn | Samba smbd 3.X - 4.X | Enumeração NetBIOS / SMB |
| 445/TCP | open | microsoft-ds | Samba smbd 3.X - 4.X | Enumeração de usuários e Password Spraying |