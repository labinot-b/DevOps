# DC01 (Base Server)

Baseline configuration applied to the first server before any AD role
is installed.

## Configuration

| Setting | Value                            |
|---          |---                           |
| OS          | Windows Server 2022 Standard |
| Hostname    | DC01                         |
| Static IP   | 10.10.10.10                  |
| Subnet mask | 255.255.255.0                |
| Gateway     | 10.10.10.1                   |
| Site        | HQ                           |
| Disk layout | Default C: drive (no separate AD volume) |

## Steps performed

1. Install Windows Server 2022 Standard.
2. Rename the server to `DC01`.
3. Assign the static IP configuration above (replacing DHCP).
4. Apply all available Windows Updates.
5. Configure time synchronization against an external NTP source.
   DC01 will later become the domain's authoritative time source once
   promoted, so accurate time here matters for Kerberos.
6. Reboot and verify hostname, IP, and time sync are correct.

## Verification

- `ipconfig /all` - confirms static IP, mask, gateway.
- `hostname` - confirms server name.
- `w32tm /query /status` - confirms time sync source.

See [`scripts/2-promote-dc01.ps1`](../scripts/2-promote-dc01.ps1).



## DC02 (Base Server)

Baseline configuration applied to the second server before joining
the domain or installing any AD role.


### Configuration

| Setting     | Value                                    |
|---          |---                                       |
| OS          | Windows Server 2022 Standard             |
| Hostname    | DC02                                     |
| Static IP   | 10.20.10.10                              |
| Subnet mask | 255.255.255.0                            |
| Gateway     | 10.20.10.1                               |
| Site        | Branch                                   |
| Disk layout | Default C: drive (no separate AD volume) |
| DNS server  | 10.10.10.10 (DC01)                       |


### Steps performed

1. Install Windows Server 2022 Standard.
2. Rename the server to `DC02`.
3. Assign the static IP configuration above (replacing DHCP).
4. Set DNS to point at DC01 (10.10.10.10).
5. Apply all available Windows Updates.
6. Configure time synchronization. DC02 will sync from the domain
   hierarchy once joined, but needs a valid time source beforehand.
7. Reboot and verify hostname, IP, and DNS settings are correct.

### Verification

- `ipconfig /all` - confirms static IP, mask, gateway, and DNS server.
- `hostname` - confirms server name.
- `nslookup ad.company.com` - should resolve successfully, since
  DC02 is querying DC01's DNS zone.

See [`scripts/4-configure-dc02-base.ps1`](../scripts/4-configure-dc02-base.ps1).

## DC02 - Join & Promoted steps
1. Join DC02 to the existing domain and install the AD DS role.
2. Promote DC02 as an additional Domain Controller in
   `ad.company.com` (not a new forest).
3. Assign DC02 to Branch-Site.
4. Configure DC02 as a Global Catalog server, alongside DC01, so
   Branch users can perform Universal group and forest-wide lookups
   locally instead of crossing the WAN to DC01.
5. AD-integrated DNS is installed and configured automatically.
6. Server reboots automatically to complete promotion.
7. Directory data begins replicating from DC01 to DC02.