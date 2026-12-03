# 03 — Avaliação do Serviço FTP (File Transfer Protocol)

Este documento detalha a análise arquitetural, a metodologia de auditoria controlada e a validação de acesso realizadas contra o serviço **FTP** no ambiente isolado.

---

## 1. Análise do Vetor e Vulnerabilidades

O protocolo **FTP** (porta `21/TCP`) foi projetado originalmente sem mecanismos nativos de proteção de integridade, confidencialidade ou controle contra automação de tentativas de login. No ambiente **Metasploitable 2** (`vsftpd`), observam-se três fragilidades críticas:

1. **Transmissão em Texto Claro:** Credenciais (`USER` e `PASS`) e dados trafegam sem criptografia na rede, ficando expostos a interceptação (*sniffing*).
2. **Ausência de Bloqueio por Falhas:** O servidor aceita requisições sucessivas de autenticação sem impor atrasos progressivos (*throttling*) ou banimento temporário do IP de origem.
3. **Credenciais Previsíveis:** Contas padrão de laboratório configuradas com senhas fracas ou idênticas ao nome de usuário.

---

## 2. Metodologia e Execução no Ambiente Isolado

Para validar a exposição do serviço, utilizou-se o módulo `ftp` da ferramenta **Medusa** a partir do Kali Linux (`192.168.56.101`) contra o alvo (`192.168.56.102`), empregando as *wordlists* enxutas criadas especificamente para este laboratório.

### Parâmetros Utilizados na Auditoria

| Flag / Parâmetro | Função Técnica |
| :--- | :--- |
| `-h` | Define o endereço IP do host alvo (`192.168.56.102`). |
| `-U` | Especifica o caminho para a lista de usuários (`wordlists/lab-users.txt`). |
| `-P` | Especifica o caminho para a lista de senhas de teste. |
| `-M ftp` | Seleciona o módulo responsável pela comunicação com o protocolo FTP. |
| `-t` | Controla o número de *threads* simultâneas para evitar sobrecarga no serviço alvo. |
| `-f` | Interrompe a execução assim que a primeira combinação válida for encontrada. |

### Registro do Comando Executado

```bash
# Sintaxe aplicada conforme demonstrado nas aulas do laboratório:
medusa -h 192.168.56.102 -U ../wordlists/lab-users.txt -P ../wordlists/lab-passwords.txt -M ftp -t 4 -f

