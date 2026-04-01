#!/bin/bash
# =============================================
# Full Lab Verification Script
# Checks all services and lab integrations
# =============================================

echo "========================================="
echo "Verifying All Labs Integration"
echo "========================================="

PASS=0
FAIL=0

check() {
    if [ $1 -eq 0 ]; then
        echo "  ✅ $2"
        PASS=$((PASS + 1))
    else
        echo "  ❌ $2"
        FAIL=$((FAIL + 1))
    fi
}

# --- Lab 1: DVWA & Victim ---
echo -e "\n[Lab 1] Web Application Vulnerabilities"
echo "-------------------------------------------"

# Check victim SSH
timeout 3 bash -c "echo | nc -w2 victim 22" >/dev/null 2>&1
check $? "Victim SSH (port 22)"

# Check victim HTTP
curl -s -o /dev/null -w "%{http_code}" http://victim:80 | grep -q "200"
check $? "Victim HTTP (port 80) - Company Internal Portal"

# Check victim netcat
timeout 3 bash -c "echo whoami | nc -w2 victim 4444" >/dev/null 2>&1
check $? "Victim Netcat shell (port 4444)"

# Check DVWA
curl -s -o /dev/null -w "%{http_code}" http://dvwa:80 | grep -q "200\|302"
check $? "DVWA web interface (port 80)"

# --- Lab 2: Network Traffic Analysis ---
echo -e "\n[Lab 2] Network Traffic Analysis"
echo "-------------------------------------------"

# Check PCAP file
test -f /home/kali/lab2/pcaps/botnetcapture-20110812-rbot.pcap
check $? "Botnet PCAP file exists"

# Check analysis script
test -f /home/kali/lab2/analyze_traffic.py
check $? "Traffic analysis script exists"

# Check Wireshark
which wireshark >/dev/null 2>&1
check $? "Wireshark installed"

# Check tshark
which tshark >/dev/null 2>&1
check $? "tshark installed"

# --- Lab 4: Graylog Log Ingestion ---
echo -e "\n[Lab 4] Log Ingestion & Normalization (Graylog)"
echo "-------------------------------------------"

# Check Graylog
curl -s -u admin:admin http://graylog:9000/api/system/lbstatus 2>/dev/null | grep -q "ALIVE"
check $? "Graylog server running (port 9000)"

# Check Graylog MongoDB
timeout 3 bash -c "echo | nc -w2 graylog-mongo 27017" >/dev/null 2>&1
check $? "Graylog MongoDB running"

# Check Graylog Elasticsearch
curl -s http://graylog-es:9200/_cluster/health 2>/dev/null | grep -q "green\|yellow"
check $? "Graylog Elasticsearch running"

# Check Lab 4 directories
test -d /home/kali/lab4/extractors
check $? "Lab 4 extractors directory"

test -f /home/kali/lab4/extractors/ssh_extractor.json
check $? "SSH extractor config"

test -f /home/kali/lab4/pipelines/normalization_rule.json
check $? "Normalization pipeline rule"

test -f /home/kali/lab4/regex_tests/test_regex.py
check $? "Regex test script"

test -f /home/kali/lab4/regex_tests/broken_log_parser.py
check $? "Broken log parser script"

test -f /home/kali/lab4/logs/sample_logs.txt
check $? "Sample logs file"

# Test GELF input
echo "{\"version\":\"1.1\",\"host\":\"verify\",\"short_message\":\"verification test\"}" | nc -u -w1 graylog 12201
check $? "Graylog GELF UDP ingestion (port 12201)"

# --- Lab 5: SIEM Searching ---
echo -e "\n[Lab 5] SIEM Basic Searching (Graylog & Wazuh)"
echo "-------------------------------------------"

# Check Wazuh Manager
curl -s -k -u wazuh-wui:wazuh-wui https://wazuh-manager:55000/ 2>/dev/null | grep -q "title"
check $? "Wazuh Manager API (port 55000)"

# Check Wazuh Indexer
curl -s -k https://wazuh-indexer:9200/ 2>/dev/null | grep -q "wazuh-indexer\|opensearch"
check $? "Wazuh Indexer (port 9200)"

# Check Wazuh Dashboard
curl -s -k https://wazuh-dashboard:5601/ 2>/dev/null | grep -q "Wazuh\|OpenSearch\|loading"
check $? "Wazuh Dashboard (port 5601)"

# Check Lab 5 directories
test -f /home/kali/lab5/queries/graylog_queries.txt
check $? "Graylog query reference file"

test -f /home/kali/lab5/queries/wazuh_queries.txt
check $? "Wazuh query reference file"

test -f /home/kali/lab5/alerts/generate_alerts.sh
check $? "Alert generation script"

# --- Summary ---
echo -e "\n========================================="
echo "Verification Summary"
echo "========================================="
TOTAL=$((PASS + FAIL))
echo "  Passed: $PASS / $TOTAL"
echo "  Failed: $FAIL / $TOTAL"

if [ $FAIL -eq 0 ]; then
    echo -e "\n  🎉 ALL CHECKS PASSED!"
else
    echo -e "\n  ⚠️  Some checks failed. Services may still be starting."
    echo "  Wait 2-3 minutes and run again: /home/kali/verify_labs.sh"
fi

echo -e "\n========================================="
echo "Access Points"
echo "========================================="
echo "  Kali Desktop:    http://localhost:6080"
echo "  DVWA:            http://localhost:8080"
echo "  Victim HTTP:     http://localhost:80"
echo "  Graylog UI:      http://localhost:9000  (admin/admin)"
echo "  Wazuh Dashboard: http://localhost:5601  (admin/admin)"
echo "  Wazuh API:       https://localhost:55000 (wazuh-wui/wazuh-wui)"
echo "========================================="
