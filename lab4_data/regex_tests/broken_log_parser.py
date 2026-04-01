#!/usr/bin/env python3
"""
Lab 4 - Task 4: Broken Log Parser
Parses non-standard log formats into structured fields.
"""

import re
import json

def parse_broken_log(log):
    """Parse the broken log format: User=admin Action=login Status=fail IP:192.168.1.5"""
    
    pattern = r"User=(\w+)\s+Action=(\w+)\s+Status=(\w+)\s+IP:(\d+\.\d+\.\d+\.\d+)"
    match = re.search(pattern, log)
    
    if match:
        result = {
            "username": match.group(1),
            "action": match.group(2),
            "status": match.group(3).upper(),
            "source_ip": match.group(4),
            "login_success": match.group(3).lower() == "success"
        }
        return result
    return None


def parse_mixed_formats():
    """Parse multiple broken log formats"""
    
    broken_logs = [
        "User=admin Action=login Status=fail IP:192.168.1.5",
        "User=root Action=sudo Status=success IP:10.0.0.1",
        "User=john Action=ssh Status=fail IP:172.16.0.100",
        "User=svc_account Action=api_call Status=success IP:192.168.1.200",
        "User=attacker Action=bruteforce Status=fail IP:10.10.10.10",
    ]
    
    print("=" * 60)
    print("Lab 4 - Task 4: Broken Log Parser")
    print("=" * 60)
    
    results = []
    for log in broken_logs:
        parsed = parse_broken_log(log)
        if parsed:
            results.append(parsed)
            status_icon = "✅" if parsed["login_success"] else "❌"
            print(f"\n  {status_icon} {log}")
            print(f"     → username: {parsed['username']}, action: {parsed['action']}, "
                  f"status: {parsed['status']}, ip: {parsed['source_ip']}")
        else:
            print(f"\n  ⚠️  Could not parse: {log}")
    
    # Output as JSON
    print(f"\n{'=' * 60}")
    print("Structured JSON Output:")
    print("=" * 60)
    print(json.dumps(results, indent=2))
    
    # Summary statistics
    failed = sum(1 for r in results if not r["login_success"])
    success = sum(1 for r in results if r["login_success"])
    unique_ips = len(set(r["source_ip"] for r in results))
    
    print(f"\n{'=' * 60}")
    print("Summary:")
    print(f"  Total logs parsed: {len(results)}")
    print(f"  Successful logins: {success}")
    print(f"  Failed logins:     {failed}")
    print(f"  Unique source IPs: {unique_ips}")
    print("=" * 60)


if __name__ == "__main__":
    parse_mixed_formats()
