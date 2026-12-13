# Architecture (v1 - Milestone 1)

## The clinic in one paragraph

20 staff: 8 doctors, 6 nurses, 3 receptionists, 2 lab staff, 1 administrator. The one thing that must be
true: **a receptionist cannot open a medical record, and we can prove who opened every record.** Everything
below follows from that. Patient records live on one server, access is given to roles (groups), not to
people, and every open of a file is logged.

## Lab diagram

```
                        Host laptop (VirtualBox)
                        host-only adapter 192.168.56.1
                                    |
 ===================================+=======================  dens-lan 192.168.56.0/24
        |                                          |          (host-only, no DHCP)
        | .21                                      | .10
 +--------------------------+            +--------------------------------+
 | WIN-RECEPT01             |    SMB     | srv-dens01                     |
 | Windows 11 Ent. eval     |  445/tcp   | Ubuntu Server 24.04 LTS        |
 | reception PC             | ---------> | Samba file server              |
 | shared kiosk-like account|            |  /srv/clinic/records           |
 | resets after every shift |            |  /srv/clinic/lab               |
 | 2 vCPU, 4 GB, 64 GB      |            |  /srv/clinic/reception         |
 +--------------------------+            | audit log: who opened what     |
   (no Internet in the lab)              | sshd                           |
                                         | 2 vCPU, 2 GB, 25 GB            |
                                         +----------------+---------------+
                                                          | adapter 2: NAT (DHCP 10.0.2.15)
                                                          v
                                                Internet - outbound only (apt updates)
```

Planned, not built yet: a second virtual disk on `srv-dens01` for backups, and a second Windows VM for
doctor/nurse tests if the laptops have enough RAM.

## Addresses and services

| Address | Node | Services, ports | Who may connect |
|---------|------|-----------------|-----------------|
| 192.168.56.1 | host laptop (host-only adapter) | - | SSH to the server for administration |
| 192.168.56.10 | srv-dens01 | SSH 22, SMB 445 | dens-lan only |
| 192.168.56.21 | WIN-RECEPT01 | none inbound except ping (ICMP echo) | dens-lan only |
| 192.168.56.22 - .29 | reserved for more Windows PCs | | |
| 10.0.2.15 | srv-dens01, adapter 2 (NAT) | outbound only | nobody from outside |

DHCP is off in `dens-lan`: with two to four machines, static addresses are easier to document and the
server address never changes.

## Who may open what (first proposal, to confirm with the client)

| Folder on srv-dens01 | Contents | Doctors (8) | Nurses (6) | Lab (2) | Reception (3, one PC) | Administrator (1) |
|----------------------|----------|-------------|-----------|---------|-----------------------|-------------------|
| `/srv/clinic/records` | medical records | read/write | read | no | **no** | no |
| `/srv/clinic/lab` | analysis results | read | read | read/write | no | no |
| `/srv/clinic/reception` | appointments, contact list, invoices | read | no | no | read/write | read/write |

Implementation idea: one Linux group per role (`clin-doctors`, `clin-nurses`, `clin-lab`,
`clin-reception`, `clin-admin`), folder rights by group, and Samba's `vfs_full_audit` module writing
every open (allowed and denied) with user name, client IP and file path to a log file. Details go into the
scripts and the walkthrough in Milestone 2.

## Reasoning

- **One server holds the records.** Not a staff PC: it stays on, nobody works on it, and there is one
  place to protect, back up and log (decision 2).
- **Roles, not people.** 20 people join and leave; a new nurse is "add to group clin-nurses", not a
  new set of folder rights.
- **Reception gets its own folder.** Receptionists still need appointments and contact data. If we only
  say "no" they will ask a doctor for the password, and we are back to today.
- **The records server and the reception PC sit on a private network** with no inbound path from outside
  (decision 1).

## Lab vs. real clinic

| Lab | Real clinic |
|-----|-------------|
| VirtualBox host-only network 192.168.56.0/24 | One private office subnet behind the clinic router, e.g. 10.30.0.0/24 |
| WIN-RECEPT01 plays the reception PC (and the test PC for other roles) | 1 reception PC + 8 doctor, 6 nurse, 2 lab and 1 administrator PCs |
| VirtualBox snapshot to "reset" the reception PC | Real reset at shift end (method decided in Milestone 2) |
| Second virtual disk for backup | Second physical disk in the server |

## Open questions and candidate gaps (to resolve in decisions.md before week 16)

1. **Backup of the records.** The client never mentioned it: one copy on one server. Candidate for our
   scheduled job. The backup also contains every record, so it needs the same protection as the original.
2. **Shared reception account.** The log will say "reception", not which of the three people. Do we
   accept this because reception has no access to records, or add a shift sign-in?
3. **The IT administrator can read everything.** Who administers the server, and are admin actions logged?
4. **The audit log itself.** Who can read or delete it, how long is it kept, what happens when the disk fills?
5. **Rules on medical and personal data in Kazakhstan** (retention, access logging): check which apply
   and cite the source in the decision where we use it.
