# Active Directory Deployment Lab

A real-world inspired Active Directory deployment built step by step in a lab environment.

This repository demonstrates how an organization could design, deploy, configure, secure, and operate an Active Directory environment — from the initial architecture through day-to-day administration and recovery.

## Scenario

To give the lab a realistic use case, we will model a fictional organization with:

- 200 employees
- 2 offices
- Approximately 200 Windows computers
- Several Windows servers
- 1 Active Directory forest
- 1 Active Directory domain
- 2 Domain Controllers

The environment will use the following naming:

```text
Forest:
ad.company.com

Domain:
ad.company.com

Domain Controllers:
DC01.ad.company.com
DC02.ad.company.com
```

## How to build this


### 1. Plan the architecture
Read **[docs/architecture.md](docs/architecture.md)** first. It covers
the forest/domain model, DC placement, hosting model, DNS strategy, and
AD Sites — with the reasoning behind each choice. Nothing is deployed
in this step; it sets the design you'll implement below.

### 2. Plan the network
Read **[docs/network.md](docs/network.md)**. It defines the IP
addressing scheme, the static IPs for DC01 and DC02, and the firewall
rules required between sites. Set up your network (subnets, gateway,
firewall rules) to match this before building any servers.

### 3. Build and promote DC01
Follow **[docs/servers.md](docs/servers.md)**, starting with the DC01
sections:
- Base server configuration - install Windows Server, set the
  hostname and static IP, configure time sync.
  Run [`scripts/1-configure-dc01-base.ps1`](scripts/1-configure-dc01-base.ps1).
- Install AD DS and promote DC01 — creates the forest.
  Run [`scripts/2-promote-dc01.ps1`](scripts/2-promote-dc01.ps1).
- Point DC01's DNS at itself once promotion completes.
  Run [`scripts/3-dc01-dns.ps1`](scripts/3-dc01-dns.ps1).
- Verify DC01 is healthy -  see [docs/verifications.md](docs/verifications.md#dc01-verification) .
  

### 4. Build and promote DC02
Follow **[docs/servers.md](docs/servers.md)**, DC02 sections:
- Base server configuration — install Windows Server, set the
  hostname and static IP, point DNS at DC01 so it can locate the
  existing domain.
  Run [`scripts/4-configure-dc02-base.ps1`](scripts/4-configure-dc02-base.ps1).
- Join, install AD DS, and promote DC02 as a second Domain Controller
  and Global Catalog server.
  Run [`scripts/5-join-promote-dc02.ps1`](scripts/5-join-promote-dc02.ps1)

- Verify replication between DC01 and DC02 before continuing — create
  a test object on one DC and confirm it appears on the other.
  See [docs/verifications.md](docs/verifications.md#replication-verification).

### 5. Configure AD Sites and Subnets
Run [`scripts/6-configure-sites.ps1`](scripts/6-configure-sites.ps1) —
renames the default site to `HQ-Site`, creates `Branch-Site`, maps
each office's subnet to its site, and moves DC02 into `Branch-Site`.

### 6. Design and create OUs
Run [`scripts/7-create-ous.ps1`](scripts/7-create-ous.ps1) — creates
the organizational unit structure: Users (with IT, HR, Finance, Sales
sub-OUs), Workstations, Servers (with Windows and Application sub-OUs),
and Groups.

### 7. Create security groups
Run [`scripts/8-create-groups.ps1`](scripts/8-create-groups.ps1) —
creates baseline security groups (IT-Users, IT-Admins, HR-Users,
Finance-Users, Sales-Users, VPN-Users) in the Groups OU.

### 8. Create users
Run [`scripts/9-create-users.ps1`](scripts/9-create-users.ps1) —
creates 12 example users across IT, HR, Finance, and Sales, assigns
each to their department OU and appropriate security group(s),
including a separate `admin.jsmith` account for privileged IT tasks.

### 9. Configure Group Policy
Run [`scripts/10-configure-gpos.ps1`](scripts/10-configure-gpos.ps1) —
creates three GPOs: `Baseline-Security-Policy` (password policy,
screen lock, firewall, Defender — linked at the domain root),
`IT-Admin-Restrictions` (stricter policy for the IT OU), and
`Audit-Policy` (logon, account management, and privilege-use auditing
linked at the domain root; audit settings require manual
configuration via Advanced Audit Policy, noted in the script).

### 10. Join client computers
Run [`scripts/11-join-clients.ps1`](scripts/11-join-clients.ps1) on
each client machine (e.g., `PC-HQ-01` at HQ, `PC-BR-01` at Branch) -
joins the domain and lands the computer object directly in the
`Workstations` OU.

### 11. Test domain authentication
Log in as a domain user (e.g., `john.smith`) from a joined client
(`PC-HQ-01` or `PC-BR-01`). Confirm the login succeeds, run `klist`
to verify a Kerberos ticket was issued, and check `%LOGONSERVER%`
to see which DC handled authentication.

### 12. Test authorization
Group membership (e.g., `Finance-Users`) is intended to map to
permissions on shared resources. Testing has been skipped on this lab.

### 13. Configure backup
Run [`scripts/12-configure-backup.ps1`](scripts/12-configure-backup.ps1)
on DC01 and DC02 — schedules a daily System State backup via Windows
Server Backup

## Repository layout

```text
docs/       Design decisions and how-to instructions, by topic
scripts/    PowerShell scripts, numbered in execution order
```