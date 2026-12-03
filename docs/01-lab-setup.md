# 01. Configuração e Isolamento do Laboratório
 
Este documento descreve a preparação da infraestrutura virtualizada utilizada para conduzir os testes de auditoria de autenticação de forma estritamente isolada e controlada.
 
---
 
## 1. Princípio de Isolamento de Rede
 
Em atividades de auditoria de segurança e simulação de ataques, o isolamento de rede é um requisito técnico e jurídico obrigatório. Para impedir que qualquer tráfego gerado pelas ferramentas de teste alcance a rede local física ou a internet, foi utilizada a topologia **Host-Only (Placa de Rede Exclusiva de Hospedeiro)** no **Oracle VirtualBox**.
 
Nessa configuração:
* As máquinas virtuais comunicam-se **apenas entre si** e com a interface virtual da máquina hospedeira.
* Não há roteamento para redes externas (adaptadores *NAT* e *Bridge* permanecem desabilitados).
 
---
 
## 2. Topologia e Endereçamento
 
```text
+-------------------------------------------------------------------+
|               REDE ISOLADA VIRTUALBOX (Host-Only)                 |
|                Interface: vboxnet0 (192.168.56.0/24)              |
|                                                                   |
|   +---------------------------+       +-----------------------+   |
|   |   Máquina de Auditoria    |       |     Alvo Controlado   |   |
|   |        Kali Linux         | ----> |    Metasploitable 2   |   |
|   |   IP: 192.168.56.101      |       |   IP: 192.168.56.102  |   |
|   +---------------------------+       +-----------------------+   |
+-------------------------------------------------------------------+
```
 
### Inventário das Máquinas Virtuais
 
| VM | Sistema Operacional | Papel | Adaptador de Rede | Endereço IP |
| :--- | :--- | :--- | :--- | :--- |
| **VM-01** | Kali Linux (64-bit) | Estação de Auditoria | Host-Only (`vboxnet0`) | `192.168.56.101` *(ajustar conforme DHCP)* |
| **VM-02** | Metasploitable 2 (Linux) | Servidor Alvo Vulnerável | Host-Only (`vboxnet0`) | `192.168.56.102` *(ajustar conforme DHCP)* |
 
---
 
## 3. Passo a Passo da Configuração no VirtualBox
 
1. **Criação/Verificação da Rede Host-Only:**
   * No VirtualBox, acesse **Arquivo > Ferramentas > Gerenciador de Rede Hospedeiro**.
   * Verifique se a interface `vboxnet0` está ativa com a máscara `255.255.255.0` (`192.168.56.0/24`) e o **Servidor DHCP** habilitado.
2. **Configuração das Interfaces das VMs:**
   * Nas configurações de rede tanto do **Kali Linux** quanto do **Metasploitable 2**, acesse a aba **Rede > Adaptador 1**.
   * Selecione **Conectado a: Placa de Rede Exclusiva de Hospedeiro (Host-Only)** e escolha o nome `vboxnet0`.
   * Certifique-se de que os adaptadores 2, 3 e 4 estejam desabilitados.
 
---
 
## 4. Validação de Conectividade e Isolamento
 
Após inicializar ambas as máquinas virtuais, foram executados os seguintes comandos para confirmar os endereços IP atribuídos e a comunicação exclusiva entre as VMs:
 
### Verificação de IP (Kali Linux e Metasploitable 2)
```bash
ip a
# ou em sistemas legados:
ifconfig
```
 
### Teste de Comunicação (Kali Linux -> Metasploitable 2)
```bash
ping -c 4 192.168.56.102
```
 
### Confirmação de Isolamento Externo
```bash
ping -c 2 8.8.8.8
# Resultado esperado: Network is unreachable / 100% packet loss
```
 
> 📸 **Evidência da Arquitetura e Conectividade:**
> ![Arquitetura do Laboratório](../images/lab-architecture.png)
 
---
 
[⬅️ Voltar ao README](../README.md) | [Próximo: 02. Reconhecimento e Enumeração ➡️](./02-reconnaissance.md)
```
 