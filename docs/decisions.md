# Decisions

## Decision 1: Lab network type

**Date:** 13.12.2026

**Considered:**
- *NAT Network*: a private subnet shared by the VMs, with Internet through NAT. Convenient, but the
  Windows reception PC also gets an Internet path we do not need, and reaching the VMs from the host
  needs port forwards.
- *Bridged*: the VMs join the real network of the laptop (dormitory, campus, home Wi-Fi). Addresses
  depend on that network's DHCP, campus Wi-Fi often refuses several MAC addresses per client, and a
  server that models patient records would be visible to strangers on that network.
- *Host-only*: a private network between the host and the VMs, with no connection to anything outside.
  Needs a second adapter on any VM that must download updates.

**Chose:** Host-only network `dens-lan`, 192.168.56.0/24, DHCP off. `srv-dens01` has adapter 1 on
`dens-lan` (static 192.168.56.10) and adapter 2 as NAT (DHCP, updates only). `WIN-RECEPT01` has only
adapter 1 (static 192.168.56.21).

**Why:**
1. It behaves the same on all three laptops. On Linux and macOS hosts VirtualBox only accepts host-only
   addresses inside 192.168.56.0/21, so we keep the default range instead of the 10.x range a real
   clinic would use.
2. It does not depend on the dormitory or campus network at all.
3. It matches what the clinic needs: the records server and the reception PC are reachable only from the
   clinic LAN. The only way out is one outbound NAT adapter on the server for apt updates; nothing from
   outside can connect in.
4. The host reaches the server directly at 192.168.56.10 over SSH; no port forwarding to document.

**Cost:** 0 KZT. The Windows node has no Internet unless we attach a NAT adapter temporarily. The nodes
cannot be reached from another physical machine, so the swap test needs the other team to rebuild the
lab on its own laptop. About one extra hour to set up and document the second adapter.

## Decision 2: Where the patient records live and how access is controlled

**Date:** 13.12.2026

**Considered:**
- *Leave the folder on a staff PC with a shared password* (today): no roles, no log, and if that PC is
  off or broken nobody can work.
- *Windows 11 PC as file server (NTFS rights + Windows auditing)*: no extra OS, but a workstation
  Windows accepts only 20 simultaneous incoming connections, restarts for updates during working hours,
  and the records would sit on a PC that someone uses every day.
- *Windows Server with Active Directory*: central accounts and one sign-in for everybody, strong
  auditing. But it needs a paid licence (price to check in KZT), more RAM and a lot more administration
  than a 20-person clinic has people for.
- *Ubuntu Server with Samba*: Linux groups and folder ACLs for roles, `vfs_full_audit` for the log.

**Chose:** Ubuntu Server 24.04 LTS with Samba on `srv-dens01`. One Linux group per role; the records
folder is open only to the medical groups; reception has its own folder; every file open, allowed or
denied, goes to an audit log.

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
