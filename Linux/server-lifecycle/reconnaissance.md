# Server reconnaissance

The goal is to be able to answer "what breaks if this machine goes down?" on a box you didn't build and find out what's in it, who has access and what is exposed.

Root access is required for the following  

## Identity and baseline

```bash
hostnamectl                    # hostname, OS, kernel, virtualization
uname -a                       #the running kernel and system architecture
uptime                         # how long since last reboot, load
cat /etc/os-release
```

A very long uptime means unapplied kernel patches and an untested boot path. Every change made since the last reboot— fstab edits, manually loaded modules, services started by hand but never enabled, network config applied live , is unverified against a restart.

## What's actually running

```bash
systemctl list-units --type=service --state=running
systemctl list-units --failed          # services that failed to load
systemctl list-unit-files --state=enabled
ps auxf                                # process tree, shows parentage
systemd-analyze blame              # what's slowing boot
```


### Non-systemd systems

```bash
service --status-all                       # SysV
ls /etc/init.d/
```

## What's listening

```bash
ss -tulpn                              # show listening network sockets
ss -tnp state established              # current outbound connections

ip -br a                         # network interfaces and their IP addresses
nft list ruleset                 # what the firewall actually permits

#alternatively

lsof -iPn           # sockets as files 
lsof -i :8080           # what's on this specific port
```

Anything listening that you can't explain is either an undocumented
service or a problem. Both need answering before you touch the firewall.

## Storage

```bash
df -h
df -i
lsblk -f             # List block devices with fs info
findmnt
cat /etc/fstab
```

Check whether anything is near full *now*, and whether fstab matches
what's actually mounted


## Access 

```bash
grep -E '^(UID_MIN|UID_MAX|SYS_UID_MAX)' /etc/login.defs #  useradd UID range
getent passwd | awk -F: '$3 >= 1000 {print $1}'   # human accounts
getent passwd | awk -F: '$7 !~ /nologin|false/ {print $1, $7}'  # accounts with valid shell
getent passwd | awk -F: '$3 == 0 {print $1}'      # any UID 0 besides root

sshd -T | grep -Ei 'permitrootlogin|passwordauth|pubkeyauth|allow|deny' 

cat /etc/sudoers /etc/sudoers.d/* 2>/dev/null   
lastlog | grep -v 'Never logged in'       # users that logged in at least once
last -20                                  # 20 most recent login
```



## Scheduled work

```bash
systemctl list-timers --all            # scheduled systemd tasks
crontab -l                             # root's 
for u in $(cut -d: -f1 /etc/passwd); do crontab -l -u "$u" 2>/dev/null; done
ls -la /etc/cron.*/                    # all users scheduled jobs
```


## Is it managed, or hand-built?

Before I change this server, can I determine whether something else is going to change it back?


```bash

ls /etc/ansible /etc/puppet /etc/salt /etc/chef /etc/cloud /var/lib/cloud  2>/dev/null
command -v puppet salt-minion chef-client ansible-pull cf-agent 2>/dev/null
ls -la /etc/.git 2>/dev/null           # etckeeper

#check docs if there is any source of truth.
```


## Logs — recent history

```bash
journalctl -p err -b                    # anything broken since boot
journalctl --list-boots                 # unexpected reboots
journalctl -b -1 -p err                 # errors from the previous boot
journalctl -b -1 -e                     # last log lines before the reboot
journalctl -k | grep -i 'out of memory'   # OOM kills
```

## Patch state

```bash
ls /var/run/reboot-required 2>/dev/null    # kernel patched but not applied
uptime                                     # long uptime = unrebooted, untested boot path
```

## Output

Write down, somewhere durable:
- What this box is for, and who depends on it
- Services that must stay up
- Anything unexplained (unknown listeners, failed units, mystery cron)
- Whether it's config-managed
- Immediate risks (disk near full, unpatched, stale accounts)