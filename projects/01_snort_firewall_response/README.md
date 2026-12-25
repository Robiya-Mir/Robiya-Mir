[← Robiya Mirakhmedova · Portfolio](../../README.md)

# Snort Alert Investigation and Firewall Response

**Author:** Robiya Mirakhmedova  
**Environment:** Guided Cisco lab using a Linux Security Workstation VM and Mininet  
**Lab completed:** December 19, 2026

## Goal

Investigate an IDS alert associated with a lab-provided HTTP file transfer, preserve network evidence, and block repeat connections to the flagged server through the routing firewall.

## Tools and roles

- Oracle VirtualBox hosted the Security Workstation VM.
- Mininet provided the existing routed network and named hosts.
- R1 ran Snort and iptables; H5 was the client at `209.165.200.235`; H10 hosted the lab service at `209.165.202.133:6666`.
- Snort produced alerts, `tail -f` displayed them, tcpdump captured traffic, and wget generated the test transfers.
- nginx provided the existing lab HTTP service. I checked its listening socket with `netstat -tunpa`.

The network topology, helper scripts, and Snort signature were provided by the lab. My work was launching and checking those components, observing the traffic, collecting the capture, and configuring the blocking rule.

## What I configured and performed

1. Prepared the VM's DHCP networking and checked external connectivity. All 14 ping requests received replies.
2. Started the supplied Mininet topology, Snort on R1, and the test HTTP service on H10.
3. Monitored `/var/log/snort/alert` and generated a transfer from H5 to H10 on TCP port 6666.
4. Matched the alert's client/server addresses and ports to the transfer. The first alert showed source port `59210` and destination port `6666`.
5. Captured a repeat transfer on `H5-eth0`, stopped tcpdump, and checked that the capture file existed with a nonzero size.
6. Inserted a destination-and-port-specific DROP rule on R1 and repeated the transfer test.

The main change recorded in the screenshot was:

```text
iptables -I FORWARD -p tcp -d 209.165.202.133 --dport 6666 -j DROP
iptables -L -v
```

This is a record of a lab change. The addresses refer to the lab topology. R1 was forwarding the client traffic, which is why I used the FORWARD chain. See the [Netfilter iptables manual](https://ipset.netfilter.org/iptables.man.html) for chain and rule syntax.

## How I tested it

| Check | Observed result | Evidence |
| --- | --- | --- |
| Original transfer | HTTP 200; all 475,448 bytes saved | Screenshot 1 |
| IDS detection | “Malicious Server Hit!” for the client/server connection | Screenshot 1 |
| Repeat capture | 70 packets captured; 0 dropped by the kernel; file size 481,551 bytes | Screenshot 2 |
| Firewall configuration | DROP rule displayed in R1's FORWARD chain | Screenshot 3 |
| Transfer after the change | Repeated connection timeouts | Screenshot 3 |

The repeat transfer used client source port `42422`, so it was a different connection from the first one. The 70-packet capture also contains background traffic; the count represents the entire capture.

## Problem addressed

The first transfer completed even though Snort raised an alert. Detection alone had left the connection available. I added a firewall rule for that server and TCP port, then observed that later connection attempts timed out.

This demonstrates a small detection-to-response workflow: identify the connection, preserve evidence, change the forwarding policy, and retest the same destination.

## Screenshots

All addresses and account names shown below belong to the training environment.

### 1. Alert and completed transfer

![Snort alert, completed transfer, and listening service](screenshots/01_alert_and_transfer.png)

*Reminder for self. I matched 209.165.200.235:59210 to 209.165.202.133:6666 in the alert and transfer output. The download completed, so this screenshot demonstrates detection while the connection was still allowed.*

### 2. Capture preserved

![tcpdump capture summary and capture file listing](screenshots/02_packet_capture.png)

*Reminder for self. I captured the repeat transfer on H5-eth0, stopped tcpdump, and checked the saved file. The output shows 70 packets, zero kernel drops, and a 481,551-byte capture.*

### 3. Rule and blocked retries

![iptables DROP rule and subsequent connection timeouts](screenshots/03_firewall_and_retry.png)

*Reminder for self. I inserted the DROP rule for the lab server's TCP port 6666 and retested the transfer. The later attempts timed out; the rule counters shown in this screenshot were listed before those attempts.*

## Evidence limits and next improvements

The screenshots support the alert, capture creation, rule insertion, and later timeouts. The public evidence includes screenshots only. The rule counters pictured were recorded before the retry. The exercise provided the IDS signature. I verified capture creation without analyzing the payload.

Planned improvements:

- Record the matching rule's counters before and after a blocked test.
- Keep an unrelated permitted connection working as a control test.
- Repeat the exercise using a harmless local test file, then analyze the HTTP request and TCP flow in Wireshark.
- Record a rollback and successful retest in a disposable lab.

[Back to portfolio ↑](../../README.md)
