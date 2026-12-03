# 05 — Avaliação do Protocolo SMB e Password Spraying

Este documento detalha a análise do serviço **SMB (Server Message Block)** / **Samba** no ambiente isolado, destacando a combinação entre **enumeração de usuários** e a técnica de **Password Spraying** para validar credenciais sem acionar bloqueios tradicionais de conta.

---

## 1. Análise do Vetor e Vulnerabilidades

O protocolo **SMB** (portas `139/TCP` e `445/TCP`) é amplamente utilizado em redes corporativas para compartilhamento de arquivos, impressoras e comunicação entre processos. No **Metasploitable 2**, o serviço Samba apresenta duas fragilidades que favorecem a auditoria de autenticação:

1. **Permissão de Sessões Nulas (*Null Sessions*):** O servidor permite conexões anônimas via RPC/NetBIOS, expondo a lista de contas locais válidas do sistema operacional (etapa documentada em [02 — Reconhecimento e Enumeração](./02-reconnaissance.md)).
2. **Senhas Fracas ou Padrão:** Contas administrativas e de serviço configuradas com senhas previsíveis (ex: iguais ao nome do usuário ou padrões simples).

---

## 2. Mecânica: Força Bruta vs. Password Spraying

Em ambientes corporativos modernos (como domínios Active Directory ou servidores Samba endurecidos), políticas de **Account Lockout** bloqueiam uma conta após poucas tentativas falhas consecutivas (ex: 3 ou 5 erros).

| Característica | Força Bruta Tradicional | Password Spraying (Pulverização) |
| :--- | :--- | :--- |
| **Direcionamento** | Muitas senhas $\rightarrow$ **1 usuário** | **1 senha comum** $\rightarrow$ Muitos usuários |
| **Risco de Bloqueio (Lockout)** | Alto (bloqueia a conta alvo rapidamente) | Baixo (apenas 1 falha por conta a cada rodada) |
| **Pré-requisito Crítico** | Conhecer apenas 1 login válido | Enumerar previamente uma lista de usuários ativos |

---

## 3. Metodologia e Execução no Ambiente Isolado

Com a lista de usuários válidos extraída na fase de reconhecimento (`wordlists/lab-users.txt`), utilizou-se o módulo `smbnt` do **Medusa** para testar senhas comuns de forma horizontal (pulverizada) contra o host `192.168.56.102`.

### Parâmetros Utilizados na Auditoria

| Flag / Parâmetro | Função Técnica |
| :--- | :--- |
| `-h` | Define o endereço IP do servidor SMB alvo (`192.168.56.102`). |
| `-U` | Aponta para a lista de usuários enumerados (`wordlists/lab-users.txt`). |
| `-P` | Aponta para a lista reduzida de senhas comuns (`wordlists/lab-passwords.txt`). |
| `-M smbnt` | Seleciona o módulo de autenticação SMB/NTLM do Medusa. |
| `-t` | Define o número de *threads* simultâneas de forma conservadora para manter estabilidade. |

### Registro do Comando Executado

```bash
# Execução controlada de Password Spraying contra os usuários enumerados:
medusa -h 192.168.56.102 -U ../wordlists/lab-users.txt -P ../wordlists/lab-passwords.txt -M smbnt -t 2
```

(Dica: Para testar uma única senha específica em todos os usuários de uma só vez, substitui-se -P por -p <senha_comum>, caracterizando a rodada pura de Password Spraying).
4. Validação de Acesso e Evidência
Após a identificação de credenciais válidas, realizou-se a validação manual utilizando o utilitário smbclient no Kali Linux para listar os compartilhamentos disponíveis e confirmar o acesso autenticado:

# Listagem de compartilhamentos autenticando com a credencial validada:
smbclient -L //192.168.56.102 -U msfadmin

Evidência Capturada
5. Impacto e Recomendações Imediatas
Impacto: O comprometimento de credenciais SMB pode conceder acesso direto a compartilhamentos de rede sensíveis, permitir movimentação lateral entre estações e servidores e expor hashes ou informações internas do sistema.
Mitigação Principal: Restringir sessões anônimas (restrict anonymous = 2 no smb.conf), desativar protocolos obsoletos (SMBv1), aplicar políticas rigorosas de complexidade de senhas, configurar Account Lockout e bloquear as portas 139/445 no firewall para redes não confiáveis.

➡️ Próximo passo: 06 — Engenharia de Defesa, Hardening e Monitoramento (Blue Team)