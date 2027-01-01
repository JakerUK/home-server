# Home server: your own Netflix and photos on an old PC

Follow the steps in order. No experience needed. At the end you have:

- **Jellyfin**: your films and shows, like Netflix.
- **Immich**: your photos, like Google Photos.
- **Kavita**: your books, like a Kindle.
- **Tailscale**: a private way to reach both when you're away from home.

## Before you start

**You need:** an old PC (8 GB memory or more), a USB stick (8 GB or more), a network cable from the old PC to your router, and your everyday computer.

**Warning:** this erases everything on the old PC.

**The two computers** are called **your computer** (the one you use every day) and **the server** (the old PC).

## Step 1: Make the USB stick (your computer)

1. Download [Ubuntu Server](https://ubuntu.com/download/server). Pick the version marked **LTS**.
2. Download and install [balenaEtcher](https://etcher.balena.io).
3. Plug in the USB stick. In balenaEtcher choose **Flash from file** (the Ubuntu download), **Select target** (your stick), then **Flash!**

## Step 2: Install Ubuntu (the server)

Plug the stick and the network cable into the old PC. Turn it on and tap **F12** again and again, then choose the USB stick.
(Nothing happens? Press **Delete** or **F2** at power-on and switch on the "F12 boot menu" setting.)

The installer has no mouse. **Arrow keys** move, **Space** ticks a box, **Enter** presses a button.

| When it asks about | Do this |
|---|---|
| Language, keyboard, type of install | Pick yours and keep what's selected. Choose **Done** |
| Network | Wait until an IP address appears (like `192.168.1.50`). Choose **Done** |
| Proxy | Leave it empty. **Done** |
| Mirror | Change nothing. **Done** |
| Storage | **Use an entire disk**. **Untick "Set up this disk as an LVM group"**. **Done**, then confirm with **Continue** |
| Profile (your name) | Make up a username and password and **write them down**. Server name: `server` |
| Ubuntu Pro | **Skip for now** |
| SSH | **Tick "Install OpenSSH server"** (this matters) |
| Featured server snaps | Tick **nothing**. **Done** |

When it finishes, choose **Reboot now**, pull out the stick when asked and press **Enter**.

Screen filling with `transmit queue 0 timed out`? See [Problems](#problems).

## Step 3: Get the server's address (the server, last time you touch it)

1. Type your username, press Enter, then your password. **Nothing shows while you type a password.** That's normal.
2. Type `hostname -I` (capital i) and press Enter.
3. Write down the first number. It looks like `192.168.1.50`.

The server can now sit by your router with no screen or keyboard.

**In the rest of this guide, replace `192.168.1.50` with your number and `yourname` with your username.**

## Step 4: Install everything (your computer)

1. Open **PowerShell** (Windows: Start, type `powershell`, Enter. Mac: open **Terminal**).
2. Type this and press Enter:

        ssh yourname@192.168.1.50

3. Type `yes`, then your password.

   The line now starts with `yourname@server`. That means **you are typing on the server**. `PS C:\` means you're back on your own computer.
4. Copy this, right-click in PowerShell to paste, press Enter:

        curl -fsSLO https://raw.githubusercontent.com/JakerUK/home-server/main/setup.sh && sudo bash setup.sh

5. It takes a few minutes and asks for two things:
   - **Your password** again.
   - **New SMB password**: make one up and type it twice. You'll use it to copy films across.
6. It shows a `https://login.tailscale.com/...` link. Open it in your browser and sign in (it's free).
7. When you see **Done**, keep that window: it lists all your addresses.

## Step 5: Set up Jellyfin (your web browser)

1. Go to `http://192.168.1.50:8096`
2. Pick your language, then make up a username and password.
3. **Add Media Library**: content type **Movies**, press **+** next to Folders, choose `/media/Films`. **OK**.
4. **Add Media Library** again: content type **Shows**, folder `/media/Shows`. **OK**.
5. Keep pressing **Next**, then **Finish**, and sign in.
6. Open the menu (top left) > **Dashboard** > **Playback** > **Transcoding**. Set **Hardware acceleration** to **Intel QuickSync (QSV)** and **Save** at the bottom. (Intel processors only.)

## Step 6: Set up Immich (your web browser)

1. Go to `http://192.168.1.50:2283`
2. Press **Getting Started** and make your account.
3. To back up your phone: install the **Immich** app and enter the same address.

## Step 7: Set up Kavita for books (your web browser)

1. Go to `http://192.168.1.50:5000` and make your account.
2. Open your name (top right) > **Settings** > **Libraries** > **Add Library**. Name it `Books`, type **Book**, **Next**. Press **Choose a folder**, type `/books`, **Select**, **Next**, **Save**.

## Step 8: Add films, shows and books (your computer)

1. Open File Explorer, click the address bar, type `\\192.168.1.50\media` and press Enter.
   (Mac: Finder > Go > Connect to Server > `smb://192.168.1.50/media`)
2. Sign in with your username and the **SMB password**.
3. Copy your files into **Films**, **Shows** or **Books**, named exactly like this so posters and descriptions appear. Each book needs its own folder:

        Films\Arrival (2016)\Arrival (2016).mkv
        Shows\Gossip Girl\Season 01\Gossip Girl S01E01.mkv
        Books\Dracula\Dracula.epub

4. In Jellyfin: **Dashboard** > **Scan All Libraries**. In Kavita, a new book shows up after **Scan** in the library's **...** menu.

Free books are on [Project Gutenberg](https://www.gutenberg.org) and [Standard Ebooks](https://standardebooks.org). Choose **EPUB** when you can: the text fits your screen. PDF also works, but its pages stay fixed and look small on a phone.

Open a book to read it. **Kavita remembers your page by itself**, on every device.

To turn pages like a Kindle (EPUB only, once): open a book, press the menu button (top left) > **Reader Settings**, switch **Tap Pagination** on, set **Layout Mode** to **1 Column**, then **Save to Default Profile**. Now tap the right side of the screen for the next page. PDFs have arrow buttons at the top.

To have it like an app, open the Kavita address on your phone and choose **Add to Home Screen**.

## Step 9: Watch and read away from home

**You:** install [Tailscale](https://tailscale.com/download) on your phone or laptop and sign in with the same account. Then use the **Away from home** address from step 4. It ends in `:8096` for films, `:2283` for photos and `:5000` for books.

**Someone else:**

1. On the [Tailscale machines page](https://login.tailscale.com/admin/machines), press **...** next to `server` > **Share** and send them the link.
2. On the same menu, choose **Disable key expiry** so the server never signs itself out.
3. They install Tailscale on their laptop, sign in with **their own** account and open your link.
4. In Jellyfin: **Dashboard** > **Users**, make them an account. For books, also add one in Kavita under **Settings** > **Users**.
5. They open the **Away from home** address in their browser.

Test it on your phone with Wi-Fi off before asking them. Away from home, your internet **upload** speed is the limit: about 10 Mbps suits one HD stream.

## Problems

**The server's screen fills with `transmit queue 0 timed out` or `rtl_rxtx_empty_cond`.**
A known fault with Realtek network chips. Press Enter, log in (keep typing through the messages) and run these one at a time:

    sudo sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT="/&pcie_aspm=off /' /etc/default/grub
    sudo update-grub
    sudo reboot

**The installer can't see the disk, or mentions "RST".** In the BIOS, change SATA mode to AHCI (on many Acer PCs, press Ctrl+S on the Main tab to show it).

**`ssh` says the host identification has changed.** On your computer run `ssh-keygen -R 192.168.1.50`, then connect again.

**`ssh` says connection refused.** On the server run `sudo apt install openssh-server`.

**A web page won't load.** Check the server is on, and that the address starts `http://`, not `https://`.

**You left the LVM box ticked** (only about 100 GB shows). Paste:

    sudo lvextend -l +100%FREE -r /dev/ubuntu-vg/ubuntu-lv

## Later

**Update everything:** connect as in step 4 and run the same `curl` line again.

**Back up your photos:** one drive is not a backup. Keep a second copy somewhere else.

**Add an SSD** (keep the old drive for films):

1. Unplug the hard drive, fit the SSD, and repeat steps 2 to 4.
2. Plug the hard drive back in, connect, and run `lsblk -f`. Copy the UUID of its large `ext4` entry.
3. Run these, pasting your UUID:

        sudo mkdir /mnt/hdd
        echo 'UUID=paste-it-here /mnt/hdd ext4 defaults,nofail 0 2' | sudo tee -a /etc/fstab
        sudo mount -a
        sudo DATA=/mnt/hdd/srv bash setup.sh

   Your films, photos and accounts come back. From now on, always update with that last line's `DATA=` part.

## Optional: record the install on your computer

At step 2, once the network screen shows an address, open **Help** (top right) > **Help on SSH access**. Run the `ssh` command it shows on your computer, enter the temporary password, and finish the install in that window while OBS records it. Hide the password in the video. After the reboot, run `ssh-keygen -R` with the server's address.
