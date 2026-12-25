[← Robiya Mirakhmedova · Portfolio](../../README.md)

# Network Telemetry Validation: Syslog, AAA, and NetFlow

**Author:** Robiya Mirakhmedova  
**Environment:** Guided Cisco Packet Tracer lab  
**Lab completed:** December 18, 2026

## Goal

Generate and inspect three types of network evidence: device events, user access records, and traffic-flow visualization. Check what each source reveals and how to verify that it is collecting data.

## Tools and scope

Cisco Packet Tracer supplied a Syslog Server, R1, R2, a core switch, a firewall, clients, and a corporate web server. The devices' logging destinations, AAA infrastructure, and firewall NetFlow export were already configured in the activity.

My work was enabling and inspecting the collector views, generating EIGRP debugging messages and user sessions, and checking reachability and flow visualization. This was a telemetry validation exercise; centralized SIEM deployment is a future extension.

## What I configured and performed

1. Turned the server's SYSLOG service on.
2. Enabled EIGRP packet debugging on R1 with `debug eigrp packets` to generate the messages used by the simulator exercise.
3. Checked that the collector received entries from `192.168.11.2`, then turned SYSLOG off after collecting the example events.
4. Logged into R2 with the lab account and logged out, then inspected AAA Accounting Records for both events.
5. Opened the NetFlow Collector, kept it on, and generated traffic by pinging the corporate web server at `209.165.200.194` from PC1.1.

The debugging command generated evidence for this training exercise. In a new lab run I would also record disabling debugging after collection.

## How I tested it

| Source | Action | Observed evidence |
| --- | --- | --- |
| Syslog | Enable collection and generate EIGRP events | Collector rows from `192.168.11.2` and visible HELLO send/receive output on R1 |
| AAA accounting | Log into R2, then log out | Start and Stop entries for `analyst`, NAS IP `192.168.12.2`, port `con0` |
| Reachability | Repeat ping to the corporate web server | First attempt: 3/4 replies; repeat: 4/4 replies and 0% loss |
| NetFlow | Leave the collector on while generating traffic | Collector visualization displayed traffic categories |

The NetFlow chart includes background traffic. Its clipped legend in the screenshot does not support exact source-by-source traffic percentages.

## Problem encountered and result

The first ping lost one of four packets. I repeated it and received all four replies, confirming reachability at that point. I did not establish the cause of the first timeout, so I recorded the retest outcome without claiming a routing or firewall repair.

## What I learned about the evidence

Syslog helped describe device events. AAA accounting recorded the start and end of access sessions. NetFlow visualized traffic metadata. Looking at these views showed why a useful investigation needs more than one type of log.

The simulator screenshots show different historical clock values across views. They demonstrate collection separately; they do not establish a shared incident timeline. Consistent time settings would be a requirement for a future correlation exercise.

## Screenshots

All addresses and account names shown below belong to the training environment.

### 1. Device events collected

![Collected syslog rows beside R1 EIGRP debugging output](screenshots/01_syslog_events.png)

*Reminder for self. I enabled SYSLOG and generated EIGRP events on R1, then confirmed rows from 192.168.11.2 appeared. The screenshot shows SYSLOG switched off after I collected the examples.*

### 2. Access session accounted for

![AAA Start and Stop records for the R2 console session](screenshots/02_aaa_accounting.png)

*Reminder for self. I checked both Start and Stop entries for the analyst account on NAS 192.168.12.2, port con0. A login and logout record describe the session boundaries.*

### 3. Traffic and connectivity checked

![NetFlow collector visualization and repeated ping output](screenshots/03_netflow_and_ping.png)

*Reminder for self. I kept the NetFlow Collector on and repeated the ping from PC1.1. The second test returned four of four replies, while the chart displayed traffic that also included background flows.*

## Next improvements

- Add and configure a new log source independently, then preserve the configuration and a test event.
- Record consistent device clocks and time zones before attempting correlation.
- Export readable log records and build a small event timeline with source, timestamp, user, and action.
- Prove collector behavior when one source stops reporting, then verify recovery.
- Capture disabling EIGRP debugging after the exercise.

[Back to portfolio ↑](../../README.md)
