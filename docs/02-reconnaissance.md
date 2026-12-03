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


2. Enumeração de Usuários via SMB (Null Sessions)
Em serviços Samba/SMB configurados sem restrição de sessões anônimas (Null Sessions), é possível consultar informações do sistema operacional — incluindo a lista de contas locais e seus respectivos RIDs (Relative Identifiers) — sem fornecer usuário ou senha.
Ferramentas de Enumeração no Kali Linux

# Opção 1: Enumeração completa via enum4linux (opção -U lista usuários)
enum4linux -U 192.168.56.102

# Opção 2: Consulta direta via rpcclient com sessão nula (-N)
rpcclient -U "" -N 192.168.56.102 -c "enumdomusers"


Contas Identificadas no Ambiente de Teste
A partir da saída da enumeração, foram extraídos os nomes de usuários válidos existentes no sistema alvo para compor a lista direcionada de auditoria:
msfadmin
user
service
postgres
sys
klog
nobody

3. Construção das Wordlists Direcionadas
Em vez de utilizar dicionários massivos que geram ruído excessivo e latência na rede isolada, os usuários descobertos na etapa de enumeração foram salvos na wordlist customizada do projeto:
 **Arquivo de Usuários:** [wordlists/lab-users.txt](../wordlists/lab-users.txt)
Objetivo: Servir como entrada controlada tanto para os testes de força bruta quanto para o cenário de Password Spraying no protocolo SMB, reduzindo falsos negativos causados por contas inexistentes.
4. Validação da Aplicação Web (DVWA)
Paralelamente, verificou-se a disponibilidade da aplicação Damn Vulnerable Web Application (DVWA) via navegador no Kali Linux (http://192.168.56.102/dvwa):
Autenticação na interface inicial com as credenciais padrão de laboratório (admin / password).
Acesso à aba DVWA Security e ajuste do nível de segurança para Low.
Navegação até o módulo Brute Force, confirmando a estrutura da requisição HTTP (GET) e os parâmetros enviados no formulário (username, password e Login).

➡️ Próximo passo: 03 — Avaliação do Serviço FTP