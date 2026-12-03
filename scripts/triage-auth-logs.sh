#!/bin/bash
# ==============================================================================
# Script: triage-auth-logs.sh
# Descrição: Script de triagem rápida (Blue Team / SOC) para identificar
#            indícios de ataques de Força Bruta e Password Spraying nos logs
#            de autenticação Linux/FTP, Apache (DVWA) e Samba (SMB).
# Uso: sudo ./triage-auth-logs.sh
# ==============================================================================

echo "=================================================================="
echo "   TRIAGEM DE LOGS DE AUTENTICAÇÃO - LABORATÓRIO BLUE TEAM"
echo "=================================================================="
echo ""

# 1. Análise de falhas de autenticação no sistema e FTP (/var/log/auth.log)
echo "[1] Top IPs com falhas de autenticação (System / FTP - auth.log):"
if [ -f /var/log/auth.log ]; then
    grep "authentication failure" /var/log/auth.log | awk '{print $NF}' | sort | uniq -c | sort -nr | head -n 10
else
    echo "    -> Arquivo /var/log/auth.log não encontrado."
fi
echo ""

# 2. Análise de tentativas falhas no vsftpd (/var/log/vsftpd.log)
echo "[2] Tentativas de login falhas no serviço FTP (vsftpd.log):"
if [ -f /var/log/vsftpd.log ]; then
    grep "FAIL LOGIN" /var/log/vsftpd.log | tail -n 10
else
    echo "    -> Arquivo /var/log/vsftpd.log não encontrado."
fi
echo ""

# 3. Análise de picos de requisições na rota de login do DVWA (Apache)
echo "[3] Top IPs acessando a rota de Brute Force do DVWA (access.log):"
if [ -f /var/log/apache2/access.log ]; then
    grep "/dvwa/vulnerabilities/brute/" /var/log/apache2/access.log | awk '{print $1}' | sort | uniq -c | sort -nr | head -n 10
else
    echo "    -> Arquivo /var/log/apache2/access.log não encontrado."
fi
echo ""

# 4. Análise de falhas de logon SMB / Password Spraying (/var/log/samba/)
echo "[4] Registros de falha de autenticação SMB (NT_STATUS_LOGON_FAILURE):"
if [ -d /var/log/samba ]; then
    grep -rn "NT_STATUS_LOGON_FAILURE" /var/log/samba/ | tail -n 10
else
    echo "    -> Diretório /var/log/samba não encontrado."
fi
echo ""
echo "=================================================================="
echo "   Triagem concluída."
echo "=================================================================="
