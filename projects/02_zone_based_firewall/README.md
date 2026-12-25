[← Robiya Mirakhmedova · Portfolio](../../README.md)

# Stateful Zone-Based Firewall and Traffic Validation

**Author:** Robiya Mirakhmedova  
**Environment:** Guided Cisco Packet Tracer lab — Configure a ZPF  
**Documented:** December 2026

## Goal

Configure R3 so an internal client can initiate connections to external resources and receive replies, while blocking new outside-initiated traffic toward that client. Verify both permitted and blocked behavior and collect packet evidence for the successful applications.

## Tools and environment

Cisco Packet Tracer provided the router CLI, browser, ping and SSH clients, stateful inspection session output, and Simulation mode packet details.

| Component | Role and lab address |
| --- | --- |
| PC-C | Internal client, `192.168.3.3` |
| R3 G0/1 | Internal interface, `192.168.3.1` |
| R3 S0/0/1 | External interface, `10.2.2.1` |
| R2 | Outside router and SSH test target, `10.2.2.2` |
| PC-A | External HTTP server and inbound test source, `192.168.1.3` |

The routed topology and test services were supplied by the activity. My contribution was the zone policy on R3, verification, and troubleshooting.

## What I configured

1. Created security zones named `internal` and `external`.
2. Defined ACL 101 to match traffic from `192.168.3.0/24`.
3. Referenced ACL 101 in `IN-NET-CLASS-MAP`.
4. Added the `inspect` action in `IN-2-OUT-PMAP`.
5. Attached that policy to zone pair `IN-2-OUT-ZPAIR`, from internal to external.
6. Assigned G0/1 to internal and S0/0/1 to external.

The [documented configuration excerpt](configuration/R3_documented_configuration.txt) collects those commands. It was transcribed from my completed walkthrough and is a partial configuration, rather than a fresh running-config export.

ACL 101 classifies traffic for this inspection policy. The lab's classifier broadly matches internal IP traffic to any destination. It demonstrates directional stateful inspection; restricting permitted applications is a planned extension.

## How I tested it

Before changing the firewall, I established that the routed path worked using ping, HTTP, and SSH. I recorded a repeated PC-A-to-PC-C ping with 0% loss and a successful PC-C-to-PC-A ping with 0% loss.

After the policy was active:

| Source and destination | Test | Observed result |
| --- | --- | --- |
| PC-C to R2 | SSH, TCP 22 | Established session: `192.168.3.3:1027` to `10.2.2.2:22` |
| PC-C to PC-A | HTTP, TCP 80 | Webpage loaded; captured request: `192.168.3.3:1030` to `192.168.1.3:80` |
| PC-A to PC-C | ICMP echo | 0 replies out of 4 after the change |
| R2 to PC-C | ICMP echo | 0 replies out of 5 after the change |

I inspected the established SSH session using:

```text
show policy-map type inspect zone-pair sessions
```

The HTTP and SSH client source ports are measured values from these tests; new connections may use different temporary ports. The blocked probes used ICMP, which has no TCP or UDP port numbers.

## Problems I investigated

**HTTP missing from the session list.** I could load the webpage, but the session output I checked only showed SSH. A short-lived HTTP session was a possible explanation. I switched to Simulation mode, generated a new request, and opened Outbound PDU Details to read the actual addresses and ports. I then returned to Realtime and confirmed the page loaded. This resolved the missing packet evidence without guessing an HTTP source port.

**Wrong direction for an initial web test.** I first browsed from PC-A toward PC-C and received “Server Reset Connection.” I checked which host actually provided HTTP, corrected the test to PC-C browsing to PC-A, and obtained the webpage. The error was a test setup issue.

## Screenshots

All addresses and account names shown below belong to the training environment.

### 1. Configuration in progress

![R3 ACL, class map, inspection policy, and zone-pair commands](screenshots/01_firewall_configuration.png)

*Reminder for self. I built the classifier and inspect policy, then created the internal-to-external zone pair. This screenshot is an intermediate stage; the established session below provides evidence of the applied policy later in the lab.*

### 2. Established SSH session

![R3 tracking the internal client's established SSH session](screenshots/02_established_ssh.png)

*Reminder for self. I checked R3's inspection sessions and found 192.168.3.3:1027 connected to 10.2.2.2:22. This shows that the firewall tracked an SSH connection started by the internal client.*

### 3. HTTP packet details

![Packet Tracer PDU details with HTTP request addresses and ports](screenshots/03_http_packet.png)

*Reminder for self. I used Simulation mode to read the HTTP request's actual fields: source 192.168.3.3:1030 and destination 192.168.1.3:80. The source port came from the packet I inspected.*

### 4. Application response

![Successful HTTP page from the external test web server](screenshots/04_http_response.png)

*Reminder for self. I returned to Realtime and confirmed the web page loaded on PC-C. I checked the application result as well as the packet fields.*

### 5. Outside PC probe blocked

![Baseline successful ping and post-policy blocked ping from PC-A](screenshots/05_external_pc_ping.png)

*Reminder for self. The earlier ping above succeeded before the policy change. The latest PC-A-to-PC-C test below it received zero of four replies, giving me a before-and-after comparison.*

### 6. Outside router probe blocked

![R2 ping to the internal client with zero of five replies](screenshots/06_external_router_ping.png)

*Reminder for self. I tested from a second external source, R2, and received zero of five replies from PC-C. This was an expected blocked ICMP test.*

## Evidence limits and next improvements

The saved tests cover two allowed TCP applications and blocked ICMP from two outside senders. More protocols, failure conditions, and policy changes remain to be tested. The configuration excerpt covers the firewall policy only.

Planned extensions include a protocol-specific policy, a separate DMZ with an explicit traffic matrix, blocked inbound TCP tests, and a configuration change and rollback record. Those extensions are outside the completed lab described here.

[Technical reference · Cisco zone-based firewall design](https://www.cisco.com/c/en/us/support/docs/security/ios-firewall/98628-zone-design-guide.html)

[Back to portfolio ↑](../../README.md)
