# Decisions

## Decision 1: Lab network and addressing

**Date:** 13.12.2026

**Considered:**
- *Host-only*: keeps VM traffic between the host and guests, but may require a second
  adapter for updates.
- *NAT Network*: lets VMs communicate and access outside resources through NAT, but
  requires care with exposure and addressing.
- *Bridged*: joins the physical network and depends on its DHCP and access rules.

**Chose:** VirtualBox NAT Network for both VMs.
The Windows node at `10.0.2.4` and the Linux node at `10.0.2.5` can reach each other. This is supported by
[evidence/ping-windows-linux.txt](../evidence/ping-windows-linux.txt), which shows
successful ping in both directions.

**Why:** Both nodes are on one virtual network and reach each other with one adapter each.
NAT Network also gives outbound connectivity for updates without
placing the VMs directly on the physical campus or home network.

**Cost / limitation:** NAT Network may allow outbound Internet access on both nodes,
which needs an explicit clinic policy. Access from the host may require port forwarding.

## Decision 2: Where the patient records live and how access is controlled

**Date:** 13.12.2026

**Considered:**
- *Leave the folder on a staff PC with a shared password* (today): no roles, no log, and if that PC is
  off or broken nobody can work.
- *Windows 11 PC as file server (NTFS rights + Windows auditing)*: no extra OS, but a workstation
  Windows accepts only 20 simultaneous incoming connections, restarts for updates during working hours,
  and the records would sit on a PC that someone uses every day.
- *Windows Server with Active Directory*: central accounts and one sign-in for everybody, strong
  auditing. But it needs a paid licence ([Windows Server 2025 Standard, 16 cores, OEM: 529 655 KZT at
  itmag.kz](https://itmag.kz/p/121527-windows-svr-std-2025-64bit-russian-1pk-dsp/), seen 22.12.2026, plus
  client access licences), more RAM and a lot more administration than a 20-person clinic has people for.
- *Ubuntu Server with Samba*: Linux groups and folder ACLs for roles, `vfs_full_audit` for the log.

**Chose:** Ubuntu Server 24.04 LTS with Samba on `srv-dens01`. One Linux group per role; the records
folder is open only to the medical groups; reception has its own folder. Every access, allowed or denied,
is to be written to an audit log (not built yet, planned for Milestone 3).

**Why:**
1. Folder access by group is exactly the client's wording: "receptionists must not open medical records".
2. The audit log records who, from which IP, which file, allowed or denied. The denied attempts are the
   proof that reception cannot get in.
3. A separate always-on server is one place to protect, back up and log.
4. No licence cost, and the project needs a Linux node with a real job anyway.
5. Creating users and groups from a script is the same kind of work as the onboarding script we must write.

**Cost:** 0 KZT for licences. Every person exists twice (Linux account and Samba password), so the
onboarding script must keep both in step. No single sign-in as with Active Directory. The audit log grows
quickly and needs rotation. Someone at the clinic must be trained to run a Linux server (a runbook helps).

## Decision 3: One onboarding command for two nodes

**Date:** 22.12.2026

**Considered:**
- *Two scripts run by hand*, one on each node: simple, but it is two commands, and the two can drift
  apart (different user name or role).
- *One account in Active Directory*: nothing to keep in step, but we rejected the Windows Server in
  decision 2.
- *A bash script on Linux that also creates the Windows account*: needs an SSH server installed and kept
  open on every Windows PC.
- *A PowerShell script on Windows that runs a bash script on Linux over SSH.*

**Chose:** `New-Employee.ps1` on Windows does the Windows part and then calls `clinic-onboard` on
`srv-dens01` over SSH. Each role is one group with the same name on both nodes.

**Why:** the request is one command for both nodes. Windows 11 already has an SSH client, and the server
needs SSH for administration anyway. Each node is managed in its own shell. Both scripts check before they
create, so a second run changes nothing and a half-finished run is completed by running it again. Both
refuse to give an existing account a second role, so a receptionist cannot be added to the doctors by a
typing mistake.

**Cost:** 0 KZT. The person running it types several passwords (new Windows password, SSH, sudo, new
Samba password twice). The Windows and Samba passwords are separate. The script does not remove or move
employees. If SSH fails, the Windows account exists alone until the command is run again.

## Decision 4: How the inventory is collected

**Date:** 22.12.2026

**Considered:**
- *Each machine writes its own CSV and somebody merges them*: no connection needed, but a machine is
  easily forgotten.
- *An inventory system (for example GLPI)*: history and a web page, but one more service to install,
  update and protect for 19 machines.
- *One script that asks every machine and writes one CSV.*

**Chose:** `Get-Inventory.ps1` on Windows reads its own machine and asks each Linux node over SSH
(`clinic-inventory`).

**Why:** one command and one file, with nothing new to install. If a Linux node does not answer, the
script stops with an error, so a report never silently misses a machine.

**Cost:** 0 KZT. Today it reads only the Windows PC it runs on. For all 18 clinic PCs we would have to
turn on PowerShell remoting and add it to the script. SSH asks for the password on every run.

## Decision 5: One PC model for every desk

**Date:** 22.12.2026

**Considered:** keep the PCs the clinic has; a different PC for each role; one i5 model with 16 GB; one
i3 model with 8 GB.

**Chose:** one model for all 18 desks: Dell OptiPlex Tower 7020, i3-12100, 8 GB, 256 GB SSD, Windows 11
Pro. Prices and links: [hardware-standard.md](hardware-standard.md).

**Why:** records are on the server, so a desk PC runs office programs and a browser. One model means one
setup procedure and interchangeable PCs. The i5 alternative costs 4 900 770 KZT more for 18 desks.

**Cost:** 6 678 450 KZT for the PCs (without monitors). Less headroom: 8 GB may need an upgrade later.
Lab software requirements are not confirmed yet.

## Decision 6: A real server for the records

**Date:** 22.12.2026

**Considered:** one more desk PC used as a server; a refurbished Dell T150; an HPE ProLiant MicroServer
Gen11; a new Dell PowerEdge T160.

**Chose:** Dell PowerEdge T160 (16 GB, 2 TB) with a second 2 TB disk for backup.

**Why:** ECC memory, remote management and a 3-year warranty for the machine that holds the only live
copy of the medical records. The listed configuration already states memory, disk and warranty.

**Cost:** 639 500 KZT plus 143 777 KZT for the backup disk. It was not in stock on 22.12.2026. The backup
disk sits in the same case, so it does not protect against fire or theft.
