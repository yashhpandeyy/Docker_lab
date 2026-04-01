#!/usr/bin/env python3
"""
Generate sample PCAP for testing
"""

from scapy.all import *

def generate_test_pcap():
    """Generate a small test PCAP"""
    packets = []
    
    # Normal traffic
    packets.append(IP(src="192.168.1.10", dst="8.8.8.8")/TCP(sport=12345, dport=80))
    
    # Suspicious traffic on IRC ports
    packets.append(IP(src="192.168.1.100", dst="10.0.0.50")/TCP(sport=54321, dport=6667))
    packets.append(IP(src="192.168.1.100", dst="10.0.0.50")/TCP(sport=54322, dport=6668))
    
    # Netcat shell
    packets.append(IP(src="192.168.1.100", dst="10.0.0.100")/TCP(sport=44444, dport=4444))
    
    # Save to file
    wrpcap("test_traffic.pcap", packets)
    print("Generated test_traffic.pcap")

if __name__ == "__main__":
    generate_test_pcap()
