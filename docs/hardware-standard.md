# Hardware standard - Densaulyq Family Clinic

What the clinic buys, for which role, and why. Prices are in KZT, taken from the shop pages linked
below on **22.12.2026**, VAT as shown by the shop. Prices and stock change: check again before ordering.

## What to buy

| Item | Model | For whom | Qty | Price, KZT | Total, KZT | Stock on 22.12 |
|------|-------|----------|----:|-----------:|-----------:|----------------|
| Staff PC | [Dell OptiPlex Tower 7020, i3-12100, 8 GB, 256 GB SSD, Windows 11 Pro, keyboard and mouse](https://itmag.kz/p/142819-kompyuter-dell-optiplex-tower-7020-xcto-21/) (itmag.kz) | 8 doctors, 6 nurses, 2 lab, 1 reception, 1 administrator | 18 | 371 025 | 6 678 450 | in stock |
| Monitor | [Dell SE2426H 23.8" IPS](https://itmag.kz/p/139748-dell-24-monitor-se2426h-24-60-47c/) (itmag.kz) | one per PC | 18 | 53 319 | 959 742 | in stock |
| Server | [Dell PowerEdge T160, Xeon 6315P, 16 GB, 1x 2 TB HDD, iDRAC9, 3 years](https://itmag.kz/p/126817-dell-pe-t160-3x3-5-and-2x2-5-1x/) (itmag.kz) | `srv-dens01` | 1 | 639 500 | 639 500 | **not in stock**, order |
| Backup disk | [Seagate Exos 7E10 2 TB SATA (ST2000NM000B)](https://itmag.kz/p/83018-korporativnyj-zhestkij-disk-2tb-seagate-enter/) (itmag.kz) | second disk in the server | 1 | 143 777 | 143 777 | in stock |
| Switch | [TP-Link TL-SG1024D, 24 ports 1 Gbit/s](https://itmag.kz/p/2515-tp-link-tl-sg1024d-24-portovyj-gigabitnyj-nas/) (itmag.kz) | office network | 1 | 49 689 | 49 689 | in stock |
| Router | [MikroTik hEX S (RB760iGS)](https://itmag.kz/p/99340-marshrutizator-mikrotik-hex-s-rb760igs-5-gbe/) (itmag.kz) | Internet connection, firewall | 1 | 38 693 | 38 693 | in stock |
| UPS | [CyberPower UT1100EG, 1100 VA](https://itmag.kz/p/29927-istochnik-besperebojnogo-pitaniya-cyberpower-u/) (itmag.kz) | server, switch, router | 1 | 75 990 | 75 990 | in stock |
| **Total** | | | | | **8 585 841** | |

Operating systems: Windows 11 Pro comes with the staff PC. Ubuntu Server 24.04 LTS on the server costs
0 KZT.

## Why these

- **One model for all 18 desks.** One set of spare parts, one setup procedure, and a broken PC can be
  swapped with any other. The patient records are on the server, so a desk PC only needs to run office
  programs and a browser. 8 GB can be extended later.
- **Windows 11 Pro, not Home.** Pro has the management features a company needs (BitLocker, Group
  Policy, kiosk mode).
- **A real server, not one more desk PC.** ECC memory, a remote management port (iDRAC) and a
  3-year warranty. It stores the only live copy of the medical records.
- **A second disk for backup**, so that one failed disk does not take both copies. It does not protect
  against fire or theft: a copy outside the building is still an open question.
- **24 ports:** 18 PCs, the server and the router use 20, four stay free.
- **UPS only for the server and the network**, so a short power cut does not stop the file server or
  damage its disks.

## Compared and not chosen

| Alternative | Price seen on 22.12.2026, KZT | Why not |
|-------------|------------------------------:|---------|
| [HP ProDesk 2 Tower G1i, i5-14400, 16 GB, 512 GB, Windows 11 Pro](https://forcecom.kz/catalog/desktops/model/555680/) (forcecom.kz) | 643 290 per PC | 272 265 more per PC, 4 900 770 more for 18, and no role in the clinic needs that power |
| [HPE ProLiant MicroServer Gen11](https://www.apltech.kz/spravochniki/hpe/hpe-proliant-microserver/hpe-proliant-microserver-gen11) (apltech.kz, P68819-421) | 551 403 | cheaper, but the page does not show how much memory and disk the price includes |
| [Refurbished Dell PowerEdge T150](https://servermall.kz/catalog/servers/dell-poweredge-t150-ref21/) (servermall.kz) | from 1 077 904, no disks | dearer and used |
| [TP-Link TL-SG1024D at Bely Veter](https://shop.kz/offer/switch-24-ports-tp-link-tl-sg1024d/) (shop.kz) | 59 990 (55 990 online) | the same switch, dearer |

## Not priced yet

Cables and cabinet, printers, an office suite, installation work.

## To confirm before ordering

1. Does the laboratory equipment need special software or ports on the lab PCs?
2. Does the server come with the bracket and cable for a second 3.5" disk?
3. Delivery time for the server, because it was not in stock.
