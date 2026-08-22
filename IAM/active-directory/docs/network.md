# Network & IP Planning

Planning document for site addressing and connectivity. No implementation yet.

## IP Addressing Scheme

Applies to both subnets - HQ (`10.10.10.0/24`) and Branch (`10.20.10.0/24`):

| Range     | Purpose                         |
|---        |---                              |
| .1        | Gateway/router                  |
| .2–.9     | Reserved (network infra)        |
| .10–.49   | Static IPs - servers            |
| .50–.199  | DHCP pool - client workstations |
| .200–.254 | Reserved (future use)           |

## Domain Controller Static IPs

| DC   | IP            | Mask          | Gateway    | Site   |
|---   |---            |---            |---         |---     |
| DC01 | 10.10.10.10   | 255.255.255.0 | 10.10.10.1 | HQ     |
| DC02 | 10.20.10.10   | 255.255.255.0 | 10.20.10.1 | Branch |

## Firewall Rules Between Sites

The firewall between HQ and Branch must allow AD-related traffic so
DC01 and DC02 can replicate and authenticate users across sites.

| Port              | Protocol | Purpose                   |
|---                |---       |---                        |
| 53                | TCP/UDP  | DNS                       |
| 88                | TCP/UDP  | Kerberos authentication   |
| 389               | TCP/UDP  | LDAP                      |
| 445               | TCP      | SMB (replication, SYSVOL) |
| 135 + 49152–65535 | TCP      | RPC (AD replication)      |