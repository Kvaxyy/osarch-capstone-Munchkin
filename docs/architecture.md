# Architecture (v2 - Milestone 2)

## The clinic in one paragraph

20 staff: 8 doctors, 6 nurses, 3 receptionists, 2 lab staff, 1 administrator. The one thing that must be
true: **a receptionist cannot open a medical record, and we can prove who opened every record.** Everything
below follows from that. Patient records live on one server, access is given to roles (groups), not to
people, and every open of a file is logged.

## Lab diagram (Milestone 1)

```text
+---------------------------------------------------------+
| VirtualBox NAT Network                                  |
|                                                         |
| Windows node                     Linux node              |
| WIN-RECEPT01                     srv-dens01              |
| 10.0.2.4       <--- ping --->     10.0.2.5               |
+---------------------------------------------------------+
```

Both ping commands succeeded with 0% packet loss:
[evidence/ping-windows-linux.txt](../evidence/ping-windows-linux.txt).
Both VMs use VirtualBox NAT Network.

## Addresses and planned services

| Observed address | Node | Project role | Planned services |
|------------------|------|--------------|------------------|
| 10.0.2.4 | WIN-RECEPT01 (Windows VM) | reception workstation | SMB client |
| 10.0.2.5 | srv-dens01 (Linux VM) | patient-records server | Samba/SMB, SSH, audit logging |


## Who may open what (first proposal, to confirm with the client)

| Folder on srv-dens01 | Contents | Doctors (8) | Nurses (6) | Lab (2) | Reception (3, one PC) | Administrator (1) |
|----------------------|----------|-------------|-----------|---------|-----------------------|-------------------|
| `/srv/clinic/records` | medical records | read/write | read | no | **no** | no |
| `/srv/clinic/lab` | analysis results | read | read | read/write | no | no |
| `/srv/clinic/reception` | appointments, contact list, invoices | read | no | no | read/write | read/write |

Implementation idea: one Linux group per role (`clin-doctors`, `clin-nurses`, `clin-lab`,
`clin-reception`, `clin-admin`), folder rights by group, and Samba's `vfs_full_audit` module writing
every open (allowed and denied) with user name, client IP and file path to a log file.

Built so far: the five groups, the three folders with the rights in the table
([setup-server.sh](../scripts/bash/setup-server.sh)), and a personal folder
`/srv/clinic/home/<user>` for every employee. Not built yet: the Samba shares and the audit log.

```text
WIN-RECEPT01                                   srv-dens01
New-Employee.ps1   ------ SSH (port 22) -----> clinic-onboard    (account, group, folder, Samba)
Get-Inventory.ps1  ------ SSH (port 22) -----> clinic-inventory  (one CSV line back)
```

## Reasoning

- **One server holds the records.** Not a staff PC: it stays on, nobody works on it, and there is one
  place to protect, back up and log (decision 2).
- **Roles, not people.** 20 people join and leave; a new nurse is "add to group clin-nurses", not a
  new set of folder rights.
- **Reception gets its own folder.** Receptionists still need appointments and contact data. If we only
  say "no" they will ask a doctor for the password, and we are back to today.
- **NAT Network for the lab.** Both VMs reach each other and can download updates, without appearing on
  the campus or home network (decision 1).

## Lab vs. real clinic

| Lab | Real clinic |
|-----|-------------|
| VirtualBox NAT Network; VMs reachable at 10.0.2.4 and 10.0.2.5 | One private office subnet behind the clinic router, e.g. 10.30.0.0/24 |
| WIN-RECEPT01 plays the reception PC (and the test PC for other roles) | 1 reception PC + 8 doctor, 6 nurse, 2 lab and 1 administrator PCs |
| Planned: a VirtualBox snapshot or other reset method for the reception PC | Real reset at shift end (method not decided yet, Milestone 3) |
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

