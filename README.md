# CCNP Lab 1 – Enterprise (v1.0)

This is my 20-node enterprise network I built in Cisco Modeling Labs 2.10. It features a routed-access campus, a datacenter services block, a DMVPN Phase 3 WAN with two remote sites, and a dual-homed Internet Edge peering with a simulated ISP. EIGRP runs internally, multi-area OSPFv2/v3 at the partner site, and eBGP/iBGP at the edge, with dual-stack IPv4/IPv6 in the campus and Internet Edge.

Every design requirement below has been verified with show output and six failure tests. The full write-up, with all screenshots, is in the [report PDF](ccnp-lab-01-enterprise/CCNP-Lab-01-Enterprise-v1.0.pdf). Although I do recommend looking at the report (it is quite thorough and I spent a ton of time on it), this page summarizes it to the best of my ability.

Feel free to reach out if you have any questions/comments!

**Samuel J. Smith** · December, 2026 · CCNP Enterprise ([Credly](https://www.credly.com/users/samueljacobsmith/badges/credly))

---

![Lab topology](ccnp-lab-01-enterprise/topology/topology.jpg)

## Design requirements and how each is met

| Requirement | Solution |
| --- | --- |
| Redundant, load-shared access uplinks with no Spanning Tree dependency | Routed access; EIGRP unequal-cost multipath (variance 2 and 3); stub routing and summarization at the access layer |
| Fast failure detection toward the datacenter | BFD echo on R7's core links: up to 1.5 s detection (500 ms × 3) instead of a 15 s hold timer |
| Secure hub-and-spoke WAN with direct spoke-to-spoke traffic | DMVPN Phase 3 over IKEv2/IPsec (AES-256, ESP-GCM-256), WAN transport isolated in a front-door VRF |
| Branch and partner sites connected without exposing the full enterprise routing table | Site A: EIGRP stub with a two-way leak-map. Site B: multi-area OSPFv2/v3 redistributed into EIGRP. The hub advertises only a default route |
| Deterministic internet egress, with each edge router able to take over for the other | BGP Local Preference and inbound filtering; default-only route into EIGRP; per-router NAT pools advertised through BGP; MED steers inbound IPv6 |
| Hardened control and management planes | HMAC-SHA-256 EIGRP authentication; BGP MD5 with GTSM; CoPP; SSH-only VTY access through AAA (RADIUS with local fallback) |

## Failure testing results

| # | Failure | Result |
| --- | --- | --- |
| 1 | SW1 primary uplink down | Reconverged on the unequal-cost path via R4 (494/500 pings) |
| 2 | R7–R3 core link down | R3's BFD detected the failure (DETECT TIMER EXPIRED); traffic moved to R4 with 1 lost ping (499/500) |
| 3 | Edge router R14 down | R13's own eBGP default took over (491/500) |
| 4 | Edge router R13 down | /25 prefixes fell back to R14's default route (493/500) |
| 5 | DMVPN hub R8 down | Spoke-to-spoke traffic stopped within the 15 s EIGRP hold time: the single hub is a control-plane single point of failure (hypothesis disproved and documented) |
| 6 | RADIUS server C16 down | SSH fell back to local credentials as designed |

## Domains

**Domain A – Campus (access + collapsed distribution/core).** Routed-access switches SW1/SW2 load-share over unequal-cost uplinks to R3/R4, run as EIGRP stubs and advertise one summary each.

![Domain A](ccnp-lab-01-enterprise/report/domain-a-campus.jpg)

**Domain B – Datacenter.** R7 (EIGRP stub, BFD to the core) fronts three servers: C15 (DHCP/SCP), C16 (FreeRADIUS) and C17 (NetFlow collector).

![Domain B](ccnp-lab-01-enterprise/report/domain-b-datacenter.jpg)

**Domain C – WAN.** DMVPN Phase 3 hub R8 with spokes R9 (branch, stub with leak-map) and R11 (partner extranet running OSPFv2/v3 to R12), over IKEv2/IPsec in a front-door VRF.

![Domain C](ccnp-lab-01-enterprise/report/domain-c-wan.jpg)

**Domain D – Internet Edge.** R13/R14 run iBGP between them and eBGP to the ISP (R20), inject only a default into EIGRP, translate with per-router NAT pools, and protect their control plane with CoPP.

![Domain D](ccnp-lab-01-enterprise/report/domain-d-edge.jpg)

## Troubleshooting highlights

- **Spokes lost internet access** after the hub summarized to 0.0.0.0/0. Root cause: the summary's local discard route (AD 5) overrode R8's real default (AD 170). Fixed with `summary-metric 0.0.0.0/0 distance 250`.
- **IPv6 EIGRP flapping every ~120 s** between edge and core. Root cause: a new CoPP class-default silently dropped unmatched IPv6 EIGRP. Fixed with a dedicated routing class.
- **IPv6 iBGP stuck in Active.** Root cause: /64 instead of /128 on both loopbacks.
- **DMVPN down after applying IKEv2.** Root cause: the IKEv2 policy and profile weren't VRF-aware (`match fvrf`).

## Run it yourself

1. Import `topology/ENARSI-Enterprise-v1.0.2.yaml` into CML 2.10. It needs the IOSv, IOSvL2, radius and ubuntu node definitions.
2. Start all nodes, then run `crypto key generate rsa modulus 2048` on each IOS device. RSA keys are not stored in the lab file, so SSH won't work until you do.
3. RADIUS test user: `testuser` / `testpassword`. Check any device with `test aaa group AAA_RADIUS_SERVERS testuser testpassword new-code`.
4. C17 (NetFlow collector) setup: see `servers/c17-netflow/`.

## Repository contents

| Path | Contents |
| --- | --- |
| `CCNP-Lab-01-Enterprise-v1.0.pdf` | Full report with all verification screenshots |
| `topology/` | CML lab file and topology diagram |
| `configs/` | Running config of every device, plus C16's FreeRADIUS files |
| `servers/c17-netflow/` | C17 network and collector setup |
| `report/` | Domain diagrams used on this page |

## Note on credentials

All passwords and keys in this repository are lab-only and are not used anywhere else.

## Roadmap

ASAv active/standby firewall pair at the edge, IPv6 over DMVPN, redundant DMVPN hub, NTP/syslog/SNMPv3.

---

Samuel J. Smith · CCNP Enterprise · [Credly](https://www.credly.com/users/samueljacobsmith/badges/credly)
