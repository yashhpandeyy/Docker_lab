#!/usr/bin/env python3
"""
Lab 4 - Task 2: Regex Extractor Testing
Tests regex patterns against sample log formats before applying in Graylog.
"""

import re
import json

def test_ssh_extractor():
    """Test SSH failed login regex"""
    print("=" * 60)
    print("Task 2: SSH Log Extractor Test")
    print("=" * 60)
    
    logs = [
        "Feb 16 10:22:31 server1 sshd[1234]: Failed password for user john from 192.168.10.5 port 54421 ssh2",
        "Mar 01 08:15:42 webserver sshd[5678]: Failed password for user admin from 10.0.0.50 port 22345 ssh2",
        "Jan 20 23:59:59 db-server sshd[9999]: Failed password for user root from 172.16.0.1 port 12345 ssh2",
    ]
    
    pattern = r"Failed password for user (\S+) from (\d+\.\d+\.\d+\.\d+) port (\d+)"
    
    for log in logs:
        match = re.search(pattern, log)
        if match:
            print(f"\n  Log: {log[:60]}...")
            print(f"  Username:  {match.group(1)}")
            print(f"  Source IP: {match.group(2)}")
            print(f"  Port:      {match.group(3)}")
        else:
            print(f"\n  FAILED to parse: {log[:60]}...")


def test_apache_extractor():
    """Test Apache access log regex"""
    print("\n" + "=" * 60)
    print("Apache Access Log Extractor Test")
    print("=" * 60)
    
    logs = [
        '192.168.1.100 - admin [16/Feb/2024:10:22:31 +0000] "GET /admin HTTP/1.1" 403 1234',
        '10.0.0.5 - - [16/Feb/2024:10:23:15 +0000] "POST /login HTTP/1.1" 200 567',
        '172.16.0.50 - john [16/Feb/2024:10:24:01 +0000] "GET /api/users HTTP/1.1" 401 890',
    ]
    
    pattern = r'(\d+\.\d+\.\d+\.\d+) - (\S+) \[([^\]]+)\] "(\w+) (\S+) ([^"]+)" (\d+) (\d+)'
    
    for log in logs:
        match = re.search(pattern, log)
        if match:
            print(f"\n  Log: {log[:60]}...")
            print(f"  Source IP:      {match.group(1)}")
            print(f"  Username:       {match.group(2)}")
            print(f"  Timestamp:      {match.group(3)}")
            print(f"  Method:         {match.group(4)}")
            print(f"  URI:            {match.group(5)}")
            print(f"  Response Code:  {match.group(7)}")
            print(f"  Bytes:          {match.group(8)}")
        else:
            print(f"\n  FAILED to parse: {log[:60]}...")


def test_regex_flexibility():
    """Test regex edge cases"""
    print("\n" + "=" * 60)
    print("Regex Flexibility Challenges")
    print("=" * 60)
    
    edge_cases = [
        ("OpenSSH format", "Failed password for user john from 192.168.10.5 port 54421 ssh2"),
        ("Extra whitespace", "Failed password for user  john  from  192.168.10.5  port  54421  ssh2"),
        ("Invalid user", "Failed password for invalid user admin from 10.0.0.1 port 22 ssh2"),
        ("No port info", "Failed password for user bob from 172.16.0.1"),
    ]
    
    # Flexible pattern
    pattern = r"Failed password for (?:invalid )?user\s+(\S+)\s+from\s+(\d+\.\d+\.\d+\.\d+)(?:\s+port\s+(\d+))?"
    
    for name, log in edge_cases:
        match = re.search(pattern, log)
        if match:
            port = match.group(3) if match.group(3) else "N/A"
            print(f"\n  [{name}] ✅ Parsed")
            print(f"    Username: {match.group(1)}, IP: {match.group(2)}, Port: {port}")
        else:
            print(f"\n  [{name}] ❌ Failed to parse")


if __name__ == "__main__":
    test_ssh_extractor()
    test_apache_extractor()
    test_regex_flexibility()
    print("\n" + "=" * 60)
    print("All regex tests complete!")
    print("=" * 60)
