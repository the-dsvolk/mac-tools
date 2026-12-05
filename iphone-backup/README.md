# iphone-backup: back up an iPhone to the Mac from the Terminal

Starts the same local backup as Finder's **Back Up Now**, over Wi-Fi, from one command:

```
iphone-backup           # the iPhone that already has a Finder backup on this Mac
iphone-backup <UDID>    # a specific iPhone (or set IPHONE_UDID=<UDID>)
```

It runs Apple's own backup engine, `AppleMobileBackup` (shipped inside macOS's MobileDevice
framework), and writes to the usual Finder folder,
`~/Library/Application Support/MobileSync/Backup/<UDID>`. Finder's "Last backup" date and
**Restore Backup…** keep working as if you had clicked the button yourself.

## You have to tap "Trust" on the iPhone every time

Since iOS 16, the iPhone shows **"Trust This Computer?"** at the start of **every** local backup,
even on a Mac it already trusts. This is Apple's rule, not something this tool adds, and there
is no setting to turn it off. Apple's page on it:
[About the 'Trust This Computer' alert message on your iPhone, iPad, or iPod touch](https://support.apple.com/en-us/109054)
("With iOS 16 and later, the alert message appears when you back up your device").

So each run needs you at the phone:

1. Run `iphone-backup`. It prints `Look at your iPhone now`.
2. On the iPhone, tap **Trust**, then confirm with Face ID (recent iOS) or your passcode.
3. Do it within about **5 minutes**. If you don't, the iPhone cancels the backup (logged as error
   code 208, "device locked") and the script tells you so. Run it again.

This is why the tool isn't scheduled with `launchd`/cron: an unattended run would just wait for
the prompt and time out.

## Before the first run

- **Back up once in Finder** (USB cable is fine): select the iPhone in Finder's sidebar, choose
  **Back up all of the data on your iPhone to this Mac**, click **Back Up Now**. This creates the
  backup folder, and the script finds your iPhone from it. With no earlier backup, the first run
  is a full backup (100+ GB is common, which can take hours over Wi-Fi).
- **Turn on Wi-Fi sync:** in the same Finder page, tick **Show this iPhone when on Wi-Fi**. After
  that the iPhone and the Mac only need to be on the same Wi-Fi network.
- **Several iPhones on one Mac?** The script lists them and asks for the UDID. To read it in Finder,
  click the grey line under the iPhone's name until it shows the UDID.

## Install

```bash
git clone https://github.com/the-dsvolk/mac-tools && cd mac-tools/iphone-backup
./install.sh              # links `iphone-backup` into ~/.local/bin (no sudo)
iphone-backup
```

`~/.local/bin` must be on your `PATH` (or run `./iphone-backup` from this folder).
`./install.sh --uninstall` removes the link.

## What you see

Every 10 s the script prints a progress line. It works out the phase from the backup process's
network traffic (`nettop`):

| Phase | What's happening |
|---|---|
| `[1/4] waiting for approval` | Waiting for you to tap Trust on the iPhone |
| `[2/4] sending backup index` | Mac sends the previous backup's index (`Manifest.db`, a few hundred MB) |
| `[3/4] iPhone preparing` | iPhone works out what changed; nothing to show, often 3–5 min |
| `[4/4] receiving data` | New data arrives, with MB/s; short pauses are normal |

When the backup finishes, the script checks that the engine marked it finished (`Status.plist`:
new `Date`, `SnapshotState = finished`). Then it copies the date into `Info.plist`'s
`Last Backup Date`, which only Finder normally writes, so that Finder shows the right "Last backup".
You also get a macOS notification. On failure it exits 1 and prints a `log show` command for the
details.

Only one backup can run at a time. If Finder (or another `iphone-backup`) is already backing up, the
script stops and tells you. Ctrl-C cancels the backup.

## Files

| File | Installed as |
|---|---|
| `iphone-backup` | symlink `~/.local/bin/iphone-backup` → this folder |
| `install.sh` | — |
