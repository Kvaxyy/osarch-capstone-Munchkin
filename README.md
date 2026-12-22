# Densaulyq Family Clinic - standard IT environment (team Munchkin)

IFT 103 Operating System Architecture - capstone, Innotech University, Almaty. **Variant 3.**
Team **Munchkin**: Tair Katranov, Aruzhan Amirgali, Robert Mirdzhalilov.

Status: **Milestone 2** (due 27 Dec 2026) - onboarding in both shells, inventory, hardware standard. The scripts still
have to be run on our lab VMs.

## What this is

Densaulyq Family Clinic is a 20-person clinic: 8 doctors, 6 nurses, 3 receptionists, 2 lab staff and
1 administrator. Today every PC has the same shared password and patient files sit in a shared folder
that anyone can open. The head doctor's request: *receptionists must not open medical records, and the
reception PC is used by three people in shifts.*

This repository is the clinic's standard environment, built as a virtual lab. The special requirement of
our variant: **role-based access to the patient-records folder with a log of who opened it, and a shared
reception PC (kiosk-like account) that resets at the end of every shift.**

| Node | OS | Role | IP |
|------|----|------|----|
| `srv-dens01` | Ubuntu Server 24.04 LTS | Samba file server (patient records), audit log, backup | 10.0.2.5 |
| `WIN-RECEPT01` | Windows 11 Enterprise (evaluation) | reception PC, shared kiosk-like account | 10.0.2.4 |

Network: VirtualBox **NAT Network**. In the Milestone 1 ping test,
the Windows node `10.0.2.4` and Linux node `10.0.2.5` reach each other. See
[docs/decisions.md](docs/decisions.md#decision-1-lab-network-and-addressing).
Diagram and reasoning: [docs/architecture.md](docs/architecture.md).

```
README.md                 this file
BUILD-LOG.md              who did what, week by week
docs/                     architecture, hardware standard, decisions
scripts/powershell/       New-Employee.ps1, Get-Inventory.ps1
scripts/bash/             setup-server.sh, onboard.sh, inventory.sh
runbooks/                 the three most likely failures (Milestone 3)
evidence/                 deployment walkthrough, screenshots
```

## Deploy

Step by step: [evidence/deployment-walkthrough.md](evidence/deployment-walkthrough.md). In short:

On the Linux node, once:

```bash
sudo bash scripts/bash/setup-server.sh
```

On the Windows node, in PowerShell as Administrator, for every new employee
(`<linux-user>` is your sudo user on the server):

```powershell
.\scripts\powershell\New-Employee.ps1 -UserName aigerim -Role nurse -FullName "Aigerim S" -LinuxAdmin <linux-user>
```

Inventory:

```powershell
.\scripts\powershell\Get-Inventory.ps1 -LinuxAdmin <linux-user>
```

## Automation and why each shell

| Task | Script | Shell | Why this shell |
|------|--------|-------|----------------|
| Onboarding (entry point, Windows node) | `scripts/powershell/New-Employee.ps1` | PowerShell | Local users, groups and NTFS rights are native there, and it can call the server over SSH |
| Onboarding (Linux node) | `scripts/bash/onboard.sh` | bash | `useradd`, file rights and `smbpasswd` are Linux commands, nothing extra to install |
| Server preparation | `scripts/bash/setup-server.sh` | bash | `apt`, `groupadd`, `setfacl` run on the server itself |
| Inventory (collect and merge) | `scripts/powershell/Get-Inventory.ps1` | PowerShell | CIM gives the Windows data, and `Export-Csv` writes one table from objects |
| Inventory (Linux node) | `scripts/bash/inventory.sh` | bash | The data is in `/proc`, `/etc/os-release`, `lscpu` and `lsblk` |
| Scheduled job | Milestone 3 | | |
| Reception PC reset | Milestone 3 | | |

## Who did what

| Member | Main responsibility |
|--------|---------------------|
| Tair Katranov | Sets up the Linux VM and network, tests connectivity, and develops the Bash scripts and scheduled job. |
| Aruzhan Amirgali | Creates the network diagram, records technical decisions, collects evidence, and checks the GitHub repository. |
| Robert Mirdzhalilov | Sets up the Windows VM, tests network connectivity, and develops the PowerShell scripts. |

Week-by-week: [BUILD-LOG.md](BUILD-LOG.md).

## AI-use declaration

One line per file: which tool, for what, and what we did with it.

| File | Tool | Used for | What we did with it |
|------|------|----------|---------------------|
| `docs/architecture.md` | Claude | Draft (13.12, 22.12) | 13.12: replaced the drafted host-only design with the NAT Network we built and the addresses from our ping test. 22.12 update: not yet reviewed |
| `docs/decisions.md` | Claude | Drafts and wording | 13.12: changed decision 1 to NAT Network. 22.12 entries: not yet reviewed |
| `docs/hardware-standard.md` | Claude | Price search and draft (22.12) | not yet reviewed |
| `scripts/bash/*.sh` | Claude | Draft code | not yet run on our lab VM |
| `scripts/powershell/*.ps1` | Claude | Draft code | not yet run on our lab VM |
| `evidence/deployment-walkthrough.md` | Claude | Draft steps | not yet followed by us |
| `README.md`, `.gitattributes` | Claude | Draft text | not yet reviewed |
| `evidence/ping-windows-linux.txt` | none | - | our own output |

## Known limits (draft)

- One Windows VM plays the reception PC; doctor and nurse access is tested from the same VM with other accounts.
- No Active Directory and no internal DNS in the lab; accounts exist on each node (see decision 2).
- Samba shares and the audit log are not built yet.
- Onboarding creates accounts; it does not remove or move them.
