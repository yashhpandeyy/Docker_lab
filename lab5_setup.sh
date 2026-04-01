#!/bin/bash
# =============================================
# Lab 5 Setup Script - SIEM Query Environment
# Run inside Kali container after Graylog+Wazuh are up
# =============================================

echo "========================================="
echo "Setting up Lab 5: SIEM Basic Searching"
echo "========================================="

# Check Graylog
echo -e "\n[1] Checking Graylog..."
MAX_RETRIES=30
RETRY=0
while [ $RETRY -lt $MAX_RETRIES ]; do
    if curl -s -u admin:admin http://graylog:9000/api/system/lbstatus | grep -q "ALIVE"; then
        echo "  ✅ Graylog is running"
        break
    fi
    RETRY=$((RETRY + 1))
    echo "  Waiting for Graylog... ($RETRY/$MAX_RETRIES)"
    sleep 10
done

# Check Wazuh
echo -e "\n[2] Checking Wazuh Manager..."
RETRY=0
while [ $RETRY -lt $MAX_RETRIES ]; do
    if curl -s -k -u wazuh-wui:wazuh-wui https://wazuh-manager:55000/ 2>/dev/null | grep -q "title"; then
        echo "  ✅ Wazuh Manager is running"
        break
    fi
    RETRY=$((RETRY + 1))
    echo "  Waiting for Wazuh... ($RETRY/$MAX_RETRIES)"
    sleep 10
done

# Check Wazuh Dashboard
echo -e "\n[3] Checking Wazuh Dashboard..."
RETRY=0
while [ $RETRY -lt $MAX_RETRIES ]; do
    if curl -s -k https://wazuh-dashboard:5601/ 2>/dev/null | grep -q "Wazuh\|OpenSearch"; then
        echo "  ✅ Wazuh Dashboard is running"
        break
    fi
    RETRY=$((RETRY + 1))
    echo "  Waiting for Dashboard... ($RETRY/$MAX_RETRIES)"
    sleep 10
done

# Generate test data
echo -e "\n[4] Generating test alerts..."
chmod +x /home/kali/lab5/alerts/generate_alerts.sh
/home/kali/lab5/alerts/generate_alerts.sh

# Display query references
echo -e "\n[5] Lab 5 Resources Ready:"
echo "  📁 Graylog Queries: /home/kali/lab5/queries/graylog_queries.txt"
echo "  📁 Wazuh Queries:   /home/kali/lab5/queries/wazuh_queries.txt"
echo "  📁 Alert Generator: /home/kali/lab5/alerts/generate_alerts.sh"
echo "  📁 Screenshots:     /home/kali/lab5/screenshots/"
echo "  📁 Reports:         /home/kali/lab5/reports/"

echo -e "\n========================================="
echo "Lab 5 Setup Complete!"
echo "========================================="
echo ""
echo "Access Points:"
echo "  Graylog UI:      http://localhost:9000  (admin / admin)"
echo "  Wazuh Dashboard: http://localhost:5601  (admin / admin)"
echo "  Wazuh API:       https://localhost:55000 (wazuh-wui / wazuh-wui)"
echo ""
echo "Next steps:"
echo "  1. Open Graylog and run Part 1 queries"
echo "  2. Open Wazuh Dashboard and run Part 2 queries"
echo "  3. Take screenshots for each task"
echo "  4. Re-generate alerts if needed: /home/kali/lab5/alerts/generate_alerts.sh"
