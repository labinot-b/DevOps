## DC01 Verification 

## Config verification
- `ipconfig /all` - confirms static IP, mask, gateway.
- `hostname` - confirms server name.
- `w32tm /query /status` - confirms time sync source.

## AD DS health

```powershell
dcdiag
```

Core AD DS functionality is healthy.

## DNS resolution

```powershell
nslookup ad.company.com
```

DC01's DNS zone resolves correctly.

## SRV records

```powershell
nslookup -type=srv _ldap._tcp.ad.company.com
```

Clients can locate the DC via DNS.

## Kerberos

Covered by `dcdiag`. Authentication service is working.

## Event logs

Event Viewer → Directory Service / DNS Server

No hidden errors from promotion.



## Replication Verification
Create a test object on DC01, confirm it replicates to DC02 (and vice versa, to confirm two-way replication)

repadmin /replsummary - quick health overview of replication status between both DCs

repadmin /showrepl - detailed replication partner status, last successful sync time, any errors

dcdiag /test:replications - replication-specific health test (this only becomes meaningful now that there are two DCs, unlike Step 7 where it was a no-op)
