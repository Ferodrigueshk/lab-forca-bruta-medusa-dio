# 06 — Engenharia de Defesa, Hardening e Monitoramento (Blue Team)

A compreensão técnica de ataques de força bruta e *password spraying* tem como objetivo principal fortalecer a postura defensiva dos ambientes. Este documento consolida as medidas de **hardening**, **controles arquiteturais** e **estratégias de detecção (SOC)** recomendadas para mitigar os vetores explorados nos cenários anteriores.

---

## 1. Matriz de Mitigação por Serviço

| Serviço / Camada | Vulnerabilidade Explorada | Contramedidas Técnicas (Hardening e Arquitetura) |
| :--- | :--- | :--- |
| **FTP** (`vsftpd`) | Credenciais em texto claro e tentativas ilimitadas de autenticação. | • Substituir FTP por **SFTP** (sobre SSH) ou **FTPS** (FTP sobre TLS).<br>• Desabilitar acesso anônimo (`anonymous_enable=NO`).<br>• Implementar **Fail2Ban** para banimento automático de IPs ofensores.<br>• Restringir acesso por firewall apenas a faixas de IP autorizadas. |
| **Aplicação Web** (DVWA) | Automação de requisições HTTP e ausência de bloqueio adaptativo. | • Implementar **Rate Limiting** por IP, sessão e conta de usuário.<br>• Exigir **MFA (Autenticação Multifator)** em contas privilegiadas e externas.<br>• Aplicar **CAPTCHA** após $N$ falhas consecutivas de login.<br>• Utilizar **tokens anti-CSRF** únicos por requisição.<br>• Padronizar mensagens de erro (*"Usuário ou senha inválidos"*) para impedir enumeração de contas. |
| **SMB / Samba** | Enumeração anônima (*Null Sessions*) e senhas previsíveis. | • Bloquear sessões anônimas no `smb.conf` (`restrict anonymous = 2`).<br>• Desativar protocolos legados (**SMBv1**), exigindo no mínimo **SMBv2/SMBv3**.<br>• Configurar política de bloqueio de conta (*Account Lockout Policy*) e complexidade de senhas.<br>• Bloquear portas `139/TCP` e `445/TCP` na borda e segmentar a rede interna. |

---

## 2. Implementação Prática de Hardening

### 2.1. Bloqueio Automatizado com Fail2Ban (Proteção FTP / SSH)
O **Fail2Ban** monitora continuamente os arquivos de log do sistema e cria regras dinâmicas de firewall (`iptables`/`nftables`) quando detecta múltiplas falhas de autenticação originadas do mesmo endereço IP.

Exemplo de configuração em `/etc/fail2ban/jail.local`:

```ini
[DEFAULT]
# Tempo de banimento em segundos (1 hora)
bantime  = 3600
# Janela de tempo para contabilizar falhas (10 minutos)
findtime = 600
# Número máximo de falhas permitidas antes do bloqueio
maxretry = 3

[vsftpd]
enabled  = true
port     = ftp,ftp-data,ftps,ftps-data
logpath  = /var/log/vsftpd.log
maxretry = 3


2.2. Endurecimento do Serviço Samba (/etc/samba/smb.conf)
Para impedir que ferramentas como enum4linux ou rpcclient extraiam a lista de usuários válidos do sistema via Null Sessions, aplicam-se as seguintes diretivas na seção [global]:

[global]
   # Impede qualquer consulta anônima de usuários, grupos e compartilhamentos
   restrict anonymous = 2

   # Desativa SMBv1 e força uso de versões modernas do protocolo
   server min protocol = SMB2

   # Segrega os logs por máquina cliente para facilitar a investigação forense
   log file = /var/log/samba/log.%m
   max log size = 1000

3. Detecção e Caça a Ameaças (Visão SOC / Análise de Logs)
Em operações de monitoramento contínuo (SOC / SIEM), tanto a força bruta tradicional quanto o password spraying geram telemetria característica nos servidores alvo:

| Serviço | Caminho do Arquivo de Log | Padrão de Evidência / Indicador de Comprometimento (IoC) |
| :--- | :--- | :--- |
| **Autenticação / FTP** | `/var/log/auth.log` ou `/var/log/vsftpd.log` | Sequência rápida de eventos `authentication failure` ou `FAIL LOGIN` originados de um mesmo IP (`rhost=192.168.56.101`). |
| **Servidor Web (Apache)** | `/var/log/apache2/access.log` | Rajada de requisições HTTP (`GET` ou `POST`) para `/dvwa/vulnerabilities/brute/` em intervalos de milissegundos, geralmente com o mesmo *User-Agent*. |
| **Samba / SMB** | `/var/log/samba/log.<ip-origem>` | Múltiplos registros `NT_STATUS_LOGON_FAILURE` para diferentes nomes de usuário vindos de uma única estação em curto período (assinatura típica de *Password Spraying*). |

3.2. Comandos Rápidos de Triagem (Blue Team)

# 1. Identificar os IPs com maior número de falhas de autenticação no auth.log
grep "authentication failure" /var/log/auth.log | awk '{print $NF}' | sort | uniq -c | sort -nr

# 2. Verificar picos de requisições na rota de login do DVWA no Apache
grep "/dvwa/vulnerabilities/brute/" /var/log/apache2/access.log | awk '{print $1}' | sort | uniq -c | sort -nr

# 3. Buscar falhas de logon SMB registradas nos logs do Samba
grep -rn "NT_STATUS_LOGON_FAILURE" /var/log/samba/

4. Conclusão Defensiva
A segurança de mecanismos de autenticação depende da Defesa em Profundidade. Enquanto políticas de senhas fortes e MFA neutralizam o impacto de credenciais vazadas ou previsíveis, o hardening de protocolos (remoção de FTP/SMBv1 e bloqueio de Null Sessions), aliado ao bloqueio automatizado e à ingestão centralizada de logs em um SIEM, garante visibilidade e resposta rápida diante de tentativas de intrusão.