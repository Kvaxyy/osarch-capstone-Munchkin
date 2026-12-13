# Decisions

## Decision 1: Lab network and addressing

**Date:** 13.12.2026

**Considered:**
- *Host-only*: keeps VM traffic between the host and guests, but may require a second
  adapter for updates.
- *NAT Network*: lets VMs communicate and access outside resources through NAT, but
  requires care with exposure and addressing.
- *Bridged*: joins the physical network and depends on its DHCP and access rules.

**Chose for Milestone 1:** VirtualBox NAT Network for both VMs, as confirmed by the team.
The Windows node at `10.0.2.4` and the Linux node at `10.0.2.5` can reach each other. This is supported by
[evidence/ping-windows-linux.txt](../evidence/ping-windows-linux.txt), which shows
successful ping in both directions.

**Why:** Both required nodes communicate on one virtual network for the milestone
demonstration. NAT Network can also provide outbound connectivity for updates without
placing the VMs directly on the physical campus or home network.

**Cost / limitation:** NAT Network may allow outbound Internet access on both nodes,
which needs an explicit clinic policy. Access from the host may require port forwarding.
The ping output does not establish the subnet mask, DHCP configuration, host access, or
Internet access. Verify these on the VMs with `ipconfig`, `ip a`, and adapter settings.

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
folder is open only to the medical groups; reception has its own folder; the intended design logs file access, allowed or
denied, to an audit log; implementation remains to be verified.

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

