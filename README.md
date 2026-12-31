# Home server: your own Netflix and photos on an old PC

Films and shows (Jellyfin), photos (Immich), and private access from anywhere (Tailscale).
No subscriptions, nothing opened to the internet.

**You need:** an old PC (64-bit, 8 GB RAM), a USB stick (8 GB or more), a network cable to the router, and your main computer.
**Warning:** installing Linux erases everything on the old PC. Copy off anything you want first.

## 1. Make the install stick (main computer)

1. Download [Ubuntu Server LTS](https://ubuntu.com/download/server).
2. Write it to the USB stick with [balenaEtcher](https://etcher.balena.io).

## 2. Install Ubuntu (old PC)

1. Plug in the stick and the network cable, turn on, and tap **F12** to pick the stick.
   If F12 does nothing, press **Delete** (or F2) at power-on and enable the F12 boot menu.
2. Accept the defaults, with these three changes:
   - Storage: use the whole disk, and **untick "Set up this disk as an LVM group"** (left on, only part of the disk is used).
   - Profile: pick a username and password you will remember. Server name: `server`.
   - SSH: **tick "Install OpenSSH server"**.
3. When it finishes, remove the stick and reboot. Note the IP address shown on screen (or in your router's device list).

If the installer says it cannot see the disk or mentions "RST", change the SATA mode to AHCI in the BIOS (on many Acer PCs, Ctrl+S on the Main tab reveals the option).

The old PC can now sit by the router with no screen or keyboard.

### Optional: record the install on your main computer

The installer can be driven over the network, so OBS records it from your main computer.

1. Start the old PC from the stick (network cable in) and continue until the screen shows an IP address.
2. On the old PC, open **Help** (top right) and choose **Help on SSH access**. It shows the command and a temporary password.
3. On the main computer, run that command in PowerShell or Terminal, for example `ssh installer@192.168.1.50`, and enter the password.
4. Start OBS and do the rest of the install in that window. Only the steps before this need a phone camera.
5. After the reboot, run `ssh-keygen -R 192.168.1.50` (your IP). The installed system has a new identity, and without this your computer refuses to connect.

Hide the temporary password in the recording.

## 3. Run the setup (main computer)

In PowerShell or Terminal, in the folder holding `setup.sh`, replacing `you` and the IP address:

    scp setup.sh you@192.168.1.50:
    ssh you@192.168.1.50
    sudo bash setup.sh

It asks you to choose a file-copying password and to sign in to Tailscale (free). It prints your addresses at the end.

## 4. Set up the two apps (web browser)

**Jellyfin** (port 8096): create your account, then add two libraries:

| Type | Folder |
|---|---|
| Movies | `/media/Films` |
| Shows | `/media/Shows` |

Then Dashboard > Playback > Transcoding: choose **Intel QuickSync (QSV)** and save.

**Immich** (port 2283): create your account. Install the Immich phone app to back up photos.

## 5. Add your films and shows

In File Explorer, open `\\192.168.1.50\media` (on a Mac, Finder > Go > Connect to Server, `smb://192.168.1.50/media`).
Name files like this so titles, posters and descriptions appear by themselves:

    Films/Arrival (2016)/Arrival (2016).mkv
    Shows/Gossip Girl/Season 01/Gossip Girl S01E01.mkv

Then in Jellyfin: Dashboard > Scan All Libraries.

## 6. Test, in this order

1. A laptop at home plays an episode.
2. Phone on mobile data, with the Tailscale app signed in, plays the same episode.
3. Then the other person (step 7).

## 7. Let someone far away watch

1. In the [Tailscale admin page](https://login.tailscale.com/admin/machines), open the menu next to `server`, choose **Share** and send them the link.
2. They install [Tailscale](https://tailscale.com/download) on their laptop, sign in with their own account and accept the link.
3. In Jellyfin, create a user for them (Dashboard > Users).
4. They open `http://<server's Tailscale IP>:8096` in their browser.
5. On the Tailscale admin page, choose **Disable key expiry** for `server`, so it never signs itself out.

Playback away from home is limited by your home **upload** speed: about 10 Mbps is comfortable for one 1080p stream.

## Later: adding an SSD

Keep the hard drive for films and put the system on the SSD.

1. Unplug the hard drive, fit the SSD, and repeat steps 2 and 3 on it.
2. Plug the hard drive back in. Run `lsblk -f` and copy the UUID of its large `ext4` partition.
3. Mount it, then point the setup at it:

        sudo mkdir /mnt/hdd
        echo 'UUID=paste-it-here /mnt/hdd ext4 defaults,nofail 0 2' | sudo tee -a /etc/fstab
        sudo mount -a
        sudo DATA=/mnt/hdd/srv bash setup.sh

Your films, photos and accounts come back as they were.

## Updates

Run `sudo bash setup.sh` again (with the same `DATA=` if you used one).

## Backups

One drive is not a backup. Keep a second copy of your photos somewhere else.
