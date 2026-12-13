# Densaulyq Family Clinic - standard IT environment (team Munchkin)

IFT 103 Operating System Architecture - capstone, Innotech University, Almaty. **Variant 3.**
Team **Munchkin**: Tair Katranov, Aruzhan Amirgali, Robert Mirdzhalilov.

Status: **Milestone 1** (13 Dec 2026) - repository structure, architecture v1, two decisions, both nodes ping each other.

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

Network: VirtualBox **NAT Network** (confirmed by the team). In the Milestone 1 ping test,
the Windows node `10.0.2.4` and Linux node `10.0.2.5` reach each other. The subnet mask,
DHCP settings, Internet access, and host access have not yet been checked. See
[docs/decisions.md](docs/decisions.md#decision-1-lab-network-and-addressing).
Diagram and reasoning: [docs/architecture.md](docs/architecture.md).

```
README.md                 this file
BUILD-LOG.md              who did what, week by week
docs/                     architecture, hardware standard, decisions
scripts/powershell/       PowerShell scripts (Milestone 2-3)
scripts/bash/             bash scripts (Milestone 2-3)
runbooks/                 the three most likely failures (Milestone 3)
evidence/                 deployment walkthrough, screenshots
```

## Deploy

The numbered deployment walkthrough is still to be written for Milestone 3:
[evidence/deployment-walkthrough.md](evidence/deployment-walkthrough.md).
So far (Milestone 1): the two nodes respond to ping in both directions. See
[evidence/ping-windows-linux.txt](evidence/ping-windows-linux.txt).

## Automation and why each shell

| Task | Script | Shell | Why this shell |
|------|--------|-------|----------------|
| Onboarding (Windows node) | TODO | TODO | TODO |
| Onboarding (Linux node) | TODO | TODO | TODO |
| Inventory | TODO | TODO | TODO |
| Scheduled job | TODO | TODO | TODO |
| Reception PC reset | TODO | TODO | TODO |

## Who did what

| Member | Main responsibility | Also did |
|--------|--------------------|----------|
| Tair Katranov | Sets up the Linux VM and network, tests connectivity, and develops the Bash script and scheduled job. | Prompt engineering. |
| Aruzhan Amirgali | Creates the network diagram, records technical decisions, collects evidence, and checks the GitHub repository. | Prompt engineering. |
| Robert Mirdzhalilov | Sets up the Windows VM, tests network connectivity, and develops the PowerShell script. | Prompt engineering. |

Week-by-week: [BUILD-LOG.md](BUILD-LOG.md).

## AI-use declaration

One line per file: which tool, for what, and what we did with it.

| File | Tool | Used for | What we did with it |
|------|------|----------|---------------------|
| `docs/architecture.md` | Claude | First draft of the structure, diagram and tables | TODO: what we changed, checked, or rejected |
| `docs/decisions.md` | Claude | First draft of decisions 1 and 2 | TODO: what we changed, checked, or rejected |
| `evidence/deployment-walkthrough.md` | Claude | First draft of Part 1 | TODO: which steps we ran ourselves and corrected |
| `README.md`, `BUILD-LOG.md`, `docs/hardware-standard.md`, `evidence/screenshots/README.md` | Claude | Empty templates and headings | TODO |
| `README.md`, `docs/architecture.md`, `docs/decisions.md` | Codex | Compared the draft with the ping evidence and the team's NAT Network setting | Corrected the network description; the team must check IP configuration and remaining network settings |
| All other files | none | - | - |

## Known limits (draft)

- One Windows VM plays the reception PC; doctor and nurse access is tested from the same VM with other accounts.
- No Active Directory and no internal DNS in the lab; accounts exist on each node (see decision 2).
- NAT Network is confirmed by the team; Internet access and access from the host have not yet been tested.

