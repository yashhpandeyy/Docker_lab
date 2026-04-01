#!/bin/bash
# =============================================
# Lab 5 - Alert Generation Script
# Generates test alerts for Graylog and Wazuh
# =============================================

echo "========================================="
echo "Generating Test Alerts for Lab 5"
echo "========================================="

# --- Send test logs to Graylog via GELF UDP ---
echo -e "\n[1] Sending test logs to Graylog..."

# Authentication failure logs
for i in $(seq 1 10); do
    echo "{\"version\":\"1.1\",\"host\":\"server1\",\"short_message\":\"Failed password for user admin from 192.168.1.15 port 22 ssh2\",\"level\":4,\"_event_type\":\"authentication_failure\",\"_source_ip\":\"192.168.1.15\",\"_username\":\"admin\",\"_process_name\":\"sshd\"}" | nc -u -w1 graylog 12201
done
echo "  ✅ Sent 10 authentication failure logs"

# HTTP error logs
for code in 401 403 404 500; do
    echo "{\"version\":\"1.1\",\"host\":\"webserver\",\"short_message\":\"HTTP $code error for /admin\",\"level\":4,\"_event_type\":\"http_error\",\"_source_ip\":\"192.168.1.100\",\"_response_code\":$code,\"_user\":\"admin\",\"_bytes_out\":15000}" | nc -u -w1 graylog 12201
done
echo "  ✅ Sent HTTP error logs (401, 403, 404, 500)"

# Port scan logs
for port in 22 80 443 3389 8080; do
    echo "{\"version\":\"1.1\",\"host\":\"firewall\",\"short_message\":\"Port scan detected from 192.168.1.15 to port $port\",\"level\":3,\"_event_type\":\"port_scan\",\"_source_ip\":\"192.168.1.15\",\"_destination_port\":$port}" | nc -u -w1 graylog 12201
done
echo "  ✅ Sent port scan detection logs"

# Login attempt logs
for user in admin root john; do
    echo "{\"version\":\"1.1\",\"host\":\"server1\",\"short_message\":\"Login attempt for $user from 192.168.1.15\",\"level\":4,\"_event_type\":\"login_attempt\",\"_source_ip\":\"192.168.1.15\",\"_username\":\"$user\"}" | nc -u -w1 graylog 12201
done
echo "  ✅ Sent login attempt logs"

# High outbound traffic (non-SSH)
echo "{\"version\":\"1.1\",\"host\":\"server2\",\"short_message\":\"High outbound traffic detected\",\"level\":3,\"_process_name\":\"httpd\",\"_bytes_out\":50000,\"_source_ip\":\"10.0.0.5\"}" | nc -u -w1 graylog 12201
echo "  ✅ Sent high outbound traffic log"

# --- Send test logs to Wazuh (via victim syslog) ---
echo -e "\n[2] Generating Wazuh test events..."

# Generate SSH failures on victim (triggers Wazuh rule 550x)
for i in $(seq 1 5); do
    ssh -o StrictHostKeyChecking=no -o ConnectTimeout=2 wronguser@victim 2>/dev/null &
done
echo "  ✅ Generated SSH failure events for Wazuh"

# Generate web attack patterns
for path in "/admin" "/etc/passwd" "/?id=1' OR 1=1" "/cmd.php?cmd=ls"; do
    curl -s -o /dev/null "http://victim:80$path" 2>/dev/null
done
echo "  ✅ Generated web attack events for Wazuh"

echo -e "\n========================================="
echo "Alert Generation Complete!"
echo "========================================="
echo ""
echo "Wait 1-2 minutes for logs to be indexed, then:"
echo "  Graylog: http://localhost:9000 → Search"
echo "  Wazuh:   http://localhost:5601 → Security Events"
