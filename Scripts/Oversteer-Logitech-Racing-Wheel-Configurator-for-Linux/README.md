# Oversteer + new-lg4ff Installer (Ubuntu/Kubuntu 24.04 LTS)

Beginner‑friendly guide for the `oversteer-lg4ff-installer.sh` script. This script sets up Logitech (and other supported) racing wheels on Linux by:

- Installing the `new-lg4ff` kernel module (for enhanced Logitech wheel support) via DKMS
- Installing the Oversteer app (wheel configuration GUI) using Flatpak
- Adding the Flathub repo if needed
- Offering to install udev permission rules for your wheel brand (Logitech, Fanatec, Thrustmaster)
- Updating your initramfs and reloading udev rules

Once complete, you’ll reboot and then run Oversteer to configure and test your wheel.

---

## Requirements
- A Debian/Ubuntu based system tested on Ubuntu/Kubuntu 24.04 LTS
- Internet connection
- An admin account (you will run the script with `sudo`)
- Optional: your steering wheel connected (you can also connect it after the reboot)

> Note: The script installs packages like `dkms`, `git`, `linux-headers-$(uname -r)`, and `flatpak`, adds Flathub if missing, and writes udev rule files under `/usr/lib/udev/rules.d/`.

---

## What gets installed
- Kernel module: `new-lg4ff` (via DKMS from https://github.com/berarma/new-lg4ff)
- App: Oversteer (via Flatpak from Flathub: `io.github.berarma.Oversteer`)
- Optional udev permission rules for:
  - Logitech
  - Fanatec
  - Thrustmaster

These udev rules allow Oversteer to access your wheel without running as root.

---

## Quick start (the short version)
1) Download or copy the script to your machine.

2) Open a terminal in the folder containing the script and run:

```bash
sudo bash oversteer-lg4ff-installer.sh
```

3) When prompted, pick your wheel brand to install the matching udev permissions.

4) Reboot when the script finishes.

5) After reboot, run Oversteer:

```bash
flatpak run io.github.berarma.Oversteer
```

Or launch “Oversteer” from your desktop application menu.

---

## Step‑by‑step (for beginners)
1. Save the script to a folder you can find easily, for example your Downloads:
   - File name: `oversteer-lg4ff-installer.sh`

2. Open a Terminal:
   - On Ubuntu/Kubuntu, you can press `Ctrl+Alt+T`.

3. In the Terminal, go to the folder where you saved the script. For example, if it’s in Downloads:

   ```bash
   cd ~/Downloads
   ```

4. Run the installer with admin rights (this will ask for your password):

   ```bash
   sudo bash oversteer-lg4ff-installer.sh
   ```

5. Follow the on‑screen prompts:
   - The script updates packages and installs required tools.
   - It adds Flathub if needed.
   - It installs the `new-lg4ff` kernel module with DKMS.
   - It installs Oversteer via Flatpak.
   - It asks you to choose your wheel brand and automatically installs matching udev rules.
   - It reloads udev rules.

6. When the script says it’s done, reboot your computer.

7. After the reboot, start Oversteer:

   ```bash
   flatpak run io.github.berarma.Oversteer
   ```

   Or search for “Oversteer” in your apps menu.

---

## Verify installation
- Check that the kernel module logged messages for Logitech wheels:

```bash
dmesg | grep logitech
```

You should see something like:

```
Force feedback support for Logitech Gaming Wheels
```

- In Oversteer, your wheel should appear with full permissions. If it doesn’t, try unplugging and reconnecting the USB cable, or reboot again.

---

## Uninstall (optional)
If you want to undo the changes:

- Remove the `new-lg4ff` DKMS module:

```bash
sudo dkms remove new-lg4ff/$(grep '^PACKAGE_VERSION=' /usr/src/new-lg4ff/dkms.conf | cut -d= -f2 | tr -d '"') --all && sudo rm -rf /usr/src/new-lg4ff
```

- Remove Oversteer (Flatpak):

```bash
flatpak uninstall io.github.berarma.Oversteer
```

- Remove any installed udev wheel permission rules:

```bash
sudo rm /usr/lib/udev/rules.d/99-*-wheel-perms.rules
```

You may want to reboot after uninstalling.

---

## Troubleshooting
- Oversteer can’t see my wheel or shows limited permissions:
  - Ensure you chose the correct brand when running the script.
  - Reconnect the wheel’s USB cable after udev rules are installed, or reboot.
  - Run `sudo udevadm control --reload-rules && sudo udevadm trigger` and reconnect the wheel.

- Flatpak/Flathub not found:
  - The script adds Flathub automatically. If it failed, run:
    ```bash
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    ```

- Kernel headers error during DKMS install:
  - Make sure your system is up to date and the correct headers for your running kernel are installed:
    ```bash
    sudo apt update && sudo apt install linux-headers-$(uname -r)
    ```

---

## Notes
- This script is designed for Ubuntu/Kubuntu 24.04 LTS. It may work on similar Debian/Ubuntu systems, but hasn’t been fully tested elsewhere.
- You can re‑run the script; it will replace `new-lg4ff` source under `/usr/src/new-lg4ff` for a clean install and reinstall DKMS.
- Always keep a backup of important data before making system changes.
