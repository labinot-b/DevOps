# 1 — Reconnaissance

The goal is to be able to answer "what breaks if this machine goes down?" on a box you didn't build and find out what's in it.

## Identity and baseline

```bash
hostnamectl                    # hostname, OS, kernel, virtualization
uname -a                       #the running kernel and system architecture
uptime                         # how long since last reboot, load
cat /etc/os-release
```

A very long uptime means unapplied kernel patches and an untested boot path. Every change made since the last reboot— fstab edits, manually loaded modules, services started by hand but never enabled, network config applied live — is unverified against a restart.

## What's actually running

```bash
systemctl list-units --type=service --state=running
systemctl list-units --failed          # start here — failures are clues
systemctl list-unit-files --state=enabled
ps auxf                                # process tree, shows parentage
systemd-analyze blame              # what's slowing boot
systemctl get-default              # graphical.target on a server = wrong
```

`--failed` first. Something that's been broken for months tells you what
the previous admin gave up on.

### Non-systemd systems

```bash
service --status-all                       # SysV
ls /etc/init.d/
```

## What's listening, and what it talks to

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
lsblk -f
findmnt
cat /etc/fstab
```

Check whether anything is near full *now*, and whether fstab matches
what's actually mounted (drift means someone mounted manually and it
won't survive reboot).

## Access — who can get in

```bash
getent passwd | awk -F: '$3 >= 1000 {print $1}'   # human accounts
grep -v ':\*\|:!' /etc/shadow | cut -d: -f1        # accounts with passwords
ls -la /home/*/.ssh/authorized_keys
cat /etc/sudoers /etc/sudoers.d/* 2>/dev/null
lastlog | grep -v 'Never logged in'
last -20
```

Ex-employees' keys are the most common thing found here.

## Scheduled work

```bash
systemctl list-timers --all
crontab -l                             # root's
for u in $(cut -d: -f1 /etc/passwd); do crontab -l -u "$u" 2>/dev/null; done
ls -la /etc/cron.*/
```

Cron jobs are where undocumented business logic hides.

## Is it managed, or hand-built?

```bash
ls /etc/ansible /etc/puppet /etc/salt 2>/dev/null
which ansible puppet salt-minion chef-client 2>/dev/null
ls -la /etc/.git 2>/dev/null           # etckeeper
```

If it's config-managed, change the source, not the box. If it isn't,
every change you make is invisible to the next person.

## Logs — recent history

```bash
journalctl -p err -b                   # errors this boot
journalctl --since "7 days ago" -p warning
grep -i 'fail\|denied' /var/log/auth.log | tail -50
dmesg -T | grep -i 'error\|oom\|fail'
```

`dmesg` for OOM kills — they explain "the app randomly restarts" tickets.

## Patch state

```bash
apt list --upgradable 2>/dev/null      # Debian/Ubuntu

```

## Output

Write down, somewhere durable:
- What this box is for, and who depends on it
- Services that must stay up
- Anything unexplained (unknown listeners, failed units, mystery cron)
- Whether it's config-managed
- Immediate risks (disk near full, unpatched, stale accounts)

That document is the deliverable. The commands are just how you get it.