#!/usr/bin/env python3
"""
Traffic Analysis Script for Lab 2
"""

import sys
from scapy.all import *
import pandas as pd

def analyze_pcap(pcap_file):
    """Basic PCAP analysis"""
    print(f"\n[*] Analyzing: {pcap_file}")
    
    # Read packets
    packets = rdpcap(pcap_file)
    print(f"[*] Total packets: {len(packets)}")
    
    # Protocol statistics
    protocols = {}
    tcp_flows = {}
    
    for pkt in packets:
        if IP in pkt:
            proto = pkt[IP].proto
            protocols[proto] = protocols.get(proto, 0) + 1
            
            if TCP in pkt:
                flow_key = (pkt[IP].src, pkt[TCP].sport, pkt[IP].dst, pkt[TCP].dport)
                tcp_flows[flow_key] = tcp_flows.get(flow_key, 0) + 1
    
    print(f"\n[*] TCP Flows: {len(tcp_flows)}")
    
    # Find IRC traffic (botnet)
    irc_flows = []
    for flow in tcp_flows:
        if flow[3] in [6667, 6668, 6669]:
            irc_flows.append(flow)
    
    print(f"[*] Potential IRC (botnet) flows: {len(irc_flows)}")
    
    # Find netcat shells
    nc_flows = [flow for flow in tcp_flows if flow[3] == 4444]
    print(f"[*] Netcat shells on port 4444: {len(nc_flows)}")
    
    return packets

if __name__ == "__main__":
    pcap_path = "/home/kali/lab2/pcaps/botnetcapture-20110812-rbot.pcap"
    packets = analyze_pcap(pcap_path)
