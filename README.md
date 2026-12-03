# lab-forca-bruta-medusa-dio
Laboratório prático de auditoria de autenticação (FTP, Web/DVWA e SMB) com Kali Linux e Medusa em ambiente isolado, focado em análise de vetores e medidas de defesa (Blue Team) 🇧🇷
Hands-On Authentication Auditing Lab (FTP, Web/DVWA, and SMB) using Kali Linux and Medusa in an isolated environment, focused on attack vector analysis and defensive security measures (Blue Team). 🇺🇸


# 🛡️ Laboratório de Auditoria de Autenticação e Defesa: Força Bruta e Password Spraying

![Status](https://img.shields.io/badge/Status-Conclu%C3%ADdo-brightgreen)
![Ambiente](https://img.shields.io/badge/Ambiente-VirtualBox%20Host--Only-blue)
![Foco](https://img.shields.io/badge/Foco-Seguran%C3%A7a%20Ofensiva%20%26%20Blue%20Team-critical)
![Plataforma](https://img.shields.io/badge/Desafio-DIO-orange)

> ⚠️ **AVISO LEGAL E ÉTICO (DISCLAIMER)**
> Este projeto foi desenvolvido **exclusivamente para fins educacionais** como parte de um desafio prático da plataforma **DIO (Digital Innovation One)**. Todos os testes e validações descritos neste repositório foram realizados em um **ambiente virtual estritamente isolado** (rede *Host-Only*), sem qualquer conexão com redes externas ou sistemas de terceiros. A aplicação dessas técnicas sem autorização prévia e formal é ilegal e antiética.

---

## 📋 Sumário

1. [Visão Geral e Objetivos](#-visão-geral-e-objetivos)
2. [Arquitetura e Isolamento do Laboratório](#-arquitetura-e-isolamento-do-laboratório)
3. [Estrutura do Repositório](#-estrutura-do-repositório)
4. [Fundamentos: Força Bruta vs. Password Spraying](#-fundamentos-força-bruta-vs-password-spraying)
5. [Cenários Analisados](#-cenários-analisados)
   - [Cenário 1: Serviço FTP](#cenário-1-serviço-ftp)
   - [Cenário 2: Aplicação Web (DVWA)](#cenário-2-aplicação-web-dvwa)
   - [Cenário 3: Protocolo SMB e Enumeração](#cenário-3-protocolo-smb-e-enumeração)
6. [Engenharia de Defesa, Hardening e Monitoramento (Blue Team)](#-engenharia-de-defesa-hardening-e-monitoramento-blue-team)
7. [Lições Aprendidas](#-lições-aprendidas)

---

## 🎯 Visão Geral e Objetivos

O objetivo deste projeto é simular, documentar e analisar falhas comuns de controle de autenticação em serviços de rede e aplicações web, utilizando o **Kali Linux**, a ferramenta modular **Medusa** e ambientes propositalmente vulneráveis (**Metasploitable 2** e **DVWA**).

Além de compreender a mecânica dos vetores de ataque, este laboratório concentra-se na **análise de causa raiz**, na **detecção por meio de logs** e na **implementação de contramedidas de hardening**.

---

## 🏗️ Arquitetura e Isolamento do Laboratório

Para garantir a contenção total do tráfego gerado durante as auditorias, as máquinas virtuais foram configuradas no **Oracle VirtualBox** utilizando uma rede exclusiva de hospedeiro (*Host-Only* — `vboxnet0`), sem acesso à internet (NAT ou Bridge desativados).

```text
+-------------------------------------------------------------------+
|               REDE ISOLADA VIRTUALBOX (Host-Only)                 |
|                     Sub-rede: 192.168.56.0/24                     |
|                                                                   |
|   +---------------------------+       +-----------------------+   |
|   |   Máquina de Auditoria    |       |     Alvo Controlado   |   |
|   |        Kali Linux         | ----> |    Metasploitable 2   |   |
|   |   IP: 192.168.56.101      |       |   IP: 192.168.56.102  |   |
|   |   Ferramenta: Medusa      |       |   Serviços: FTP, SMB, |   |
|   +---------------------------+       |   HTTP (DVWA)         |   |
|                                       +-----------------------+   |
+-------------------------------------------------------------------+
