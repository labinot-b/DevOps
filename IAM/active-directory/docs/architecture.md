# AD Architecture — Design Decisions


## 1. Forest & Domain
Single forest and a single domain `ad.company.com` is enough for a company with 200 employees and one IT team. Offices are handled via Sites.

## 2. DC Placement
One DC per office: `DC01` (HQ), `DC02` (Branch).


## 3. Hosting Model
Both DCs run as on-prem VMs on the org's own hypervisor (Hyper-V/VMware/Proxmox). 


## 4. DNS Strategy
Both DCs run AD-integrated DNS, authoritative for `ad.company.com`.
HQ clients → DC01 primary / DC02 secondary; Branch → DC02 primary / DC01 secondary.
Both forward external queries upstream.

## 5. Sites & Subnets
| Site        | Subnet        |Local DC |
|---          |---            |---      |
| HQ-Site     | 10.10.10.0/24 | DC01    |
| Branch-Site | 10.20.10.0/24 | DC02    |

Replication runs over a scheduled site link (WAN), not fast intra-site replication.
Lets clients always use their nearest DC.


## Target Architecture Diagram

```text
                         AD Forest
                             │
                       ad.company.com
                             │
              ┌──────────────┴──────────────┐
              │                              │
          HQ-Site                      Branch-Site
       10.10.10.0/24                 10.20.10.0/24
              │                              │
            DC01                           DC02
          AD + DNS                       AD + DNS
              │                              │
              └──────────────┬───────────────┘
                              │
                     AD Replication
                     (site link, WAN)
```

## Summary

| # | Decision            | Outcome                                         |
|---|----------------------|----------------------------------------------- |
| 1 | Forest/Domain        | Single forest, single domain (`ad.company.com`)|
| 2 | DC Placement         | One DC per office (DC01 @ HQ, DC02 @ Branch)   |
| 3 | Hosting Model        | On-prem VMs, self-managed virtualization       |
| 4 | DNS Strategy         | Both DCs AD-integrated DNS, local-first        |
| 5 | Sites & Subnets      | HQ-Site / Branch-Site mapped to IP subnets     |

