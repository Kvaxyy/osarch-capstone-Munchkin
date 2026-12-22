# Deployment walkthrough (draft, up to Milestone 2)

From two empty VMs to a working onboarding and inventory. Each step ends with a check.

## Part 1: VMs and network

1. In VirtualBox create a **NAT Network** and attach both VMs to it: Windows 11 and Ubuntu Server 24.04
   (with a sudo user).
   **Check:** `ip a` on Ubuntu and `ipconfig` on Windows show addresses in the same network. In our lab:
   Linux `10.0.2.5`, Windows `10.0.2.4`. If yours differ, use yours in the commands below.
2. Ping in both directions.
   **Check:** 0% loss, as in [ping-windows-linux.txt](ping-windows-linux.txt).

## Part 2: Linux node

3. Get the repository:

   ```bash
   sudo apt-get update && sudo apt-get install -y git
   git clone https://github.com/Kvaxyy/osarch-capstone-Munchkin
   cd osarch-capstone-Munchkin
   ```

4. Prepare the server (installs SSH, Samba and ACL tools, creates groups and folders):

   ```bash
   sudo bash scripts/bash/setup-server.sh
   ```

   **Check:** the last line is `Server is ready.` Then `hostname` prints `srv-dens01`, and
   `sudo getfacl /srv/clinic/records` shows `clin-doctors:rwx` and `clin-nurses:r-x` and no other groups.

## Part 3: Windows node

5. Open **PowerShell as Administrator** and rename the PC (it restarts):

   ```powershell
   Rename-Computer -NewName WIN-RECEPT01 -Restart
   ```

   **Check:** after the restart `hostname` prints `WIN-RECEPT01`.
6. Download the repository (GitHub: Code, Download ZIP), unpack it, open PowerShell as Administrator in
   the folder `scripts\powershell` and allow scripts in this window only:

   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   ```

7. Test SSH (replace `<linux-user>` with your sudo user on Ubuntu; answer `yes` to the fingerprint):

   ```powershell
   ssh <linux-user>@10.0.2.5 hostname
   ```

   **Check:** prints `srv-dens01`.

## Part 4: Onboarding

8. One command for both nodes:

   ```powershell
   .\New-Employee.ps1 -UserName aigerim -Role nurse -FullName "Aigerim S" -LinuxAdmin <linux-user>
   ```

   It asks, in this order: the new Windows password, the SSH password, the sudo password, the new Samba
   password twice.
   **Check:** last line `Done: aigerim (nurse) exists on both nodes.`
   On Windows: `Get-LocalGroupMember clin-nurses`. On Ubuntu: `id aigerim` and
   `sudo pdbedit -u aigerim`.
9. Run the same command again.
   **Check:** every account line says `already exists`, no error.
10. Try to give the same user another role (`-Role doctor`).
    **Check:** the script stops and says nothing was changed.

## Part 5: Inventory

11. ```powershell
    .\Get-Inventory.ps1 -LinuxAdmin <linux-user>
    ```

    **Check:** `inventory.csv` has one line for `WIN-RECEPT01` and one for `srv-dens01`.

## Evidence to save

- screenshots of steps 8, 9, 10 and 11 in [screenshots/](screenshots/);
- the CSV file as `evidence/inventory.csv`.

## Still to be written (Milestone 3)

Samba shares, the audit log, the scheduled job and the reception PC reset.
