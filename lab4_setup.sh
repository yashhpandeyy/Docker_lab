#!/bin/bash
# =============================================
# Lab 4 Setup Script - Graylog Configuration
# Run inside Kali container after Graylog is up
# =============================================

echo "========================================="
echo "Setting up Lab 4: Log Ingestion & Parsing"
echo "========================================="

# Wait for Graylog to be ready
echo -e "\n[1] Waiting for Graylog to start..."
MAX_RETRIES=30
RETRY=0
while [ $RETRY -lt $MAX_RETRIES ]; do
    if curl -s -u admin:admin http://graylog:9000/api/system/lbstatus | grep -q "ALIVE"; then
        echo "  ✅ Graylog is ready!"
        break
    fi
    RETRY=$((RETRY + 1))
    echo "  Waiting... ($RETRY/$MAX_RETRIES)"
    sleep 10
done

if [ $RETRY -eq $MAX_RETRIES ]; then
    echo "  ❌ Graylog did not start in time. Check with: docker logs graylog"
    exit 1
fi

# Create GELF UDP Input
echo -e "\n[2] Creating GELF UDP Input..."
curl -s -u admin:admin \
    -H "Content-Type: application/json" \
    -H "X-Requested-By: lab4-setup" \
    -X POST "http://graylog:9000/api/system/inputs" \
    -d '{
        "title": "Lab GELF UDP",
        "type": "org.graylog2.inputs.gelf.udp.GELFUDPInput",
        "configuration": {
            "bind_address": "0.0.0.0",
            "port": 12201,
            "recv_buffer_size": 262144
        },
        "global": true
    }' | jq .

echo "  ✅ GELF UDP Input created on port 12201"

# Create Raw Syslog UDP Input
echo -e "\n[3] Creating Syslog UDP Input..."
curl -s -u admin:admin \
    -H "Content-Type: application/json" \
    -H "X-Requested-By: lab4-setup" \
    -X POST "http://graylog:9000/api/system/inputs" \
    -d '{
        "title": "Lab Syslog UDP",
        "type": "org.graylog2.inputs.syslog.udp.SyslogUDPInput",
        "configuration": {
            "bind_address": "0.0.0.0",
            "port": 1514,
            "recv_buffer_size": 262144
        },
        "global": true
    }' | jq .

echo "  ✅ Syslog UDP Input created on port 1514"

# Send sample logs for testing
echo -e "\n[4] Sending sample logs to Graylog..."

# Send SSH logs via GELF
while IFS= read -r line; do
    [[ "$line" =~ ^#.*$ ]] && continue
    [[ -z "$line" ]] && continue
    
    echo "{\"version\":\"1.1\",\"host\":\"lab4-test\",\"short_message\":\"$line\",\"level\":4}" | nc -u -w1 graylog 12201
done < /home/kali/lab4/logs/sample_logs.txt

echo "  ✅ Sample logs sent"

# Display extractor configs
echo -e "\n[5] Lab 4 Resources Ready:"
echo "  📁 Extractors:   /home/kali/lab4/extractors/"
echo "  📁 Pipelines:    /home/kali/lab4/pipelines/"
echo "  📁 Regex Tests:  /home/kali/lab4/regex_tests/"
echo "  📁 Sample Logs:  /home/kali/lab4/logs/"
echo "  📁 Screenshots:  /home/kali/lab4/screenshots/"

echo -e "\n========================================="
echo "Lab 4 Setup Complete!"
echo "========================================="
echo ""
echo "Next steps:"
echo "  1. Open Graylog: http://localhost:9000 (admin/admin)"
echo "  2. Go to System → Inputs to see your inputs"
echo "  3. Search for messages to verify log ingestion"
echo "  4. Start Task 1: Identify structured fields"
echo "  5. Test regex patterns: python3 /home/kali/lab4/regex_tests/test_regex.py"
