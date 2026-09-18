### Setting up Steam on Artix, dinit, Cinnamon DE

### Prerequisites
# First, you'll need to enable the lib32 repository in pacman.conf
sudo nano /etc/pacman.conf

# scroll and find [lib32], remove the # on these two lines
[lib32]
Include = /etc/pacman.d/mirrorlist

# Resync the repositories
sudo pacman -Sy

# Install steam, gamemoderun, gamescope
sudo pacman -S steam gamemoderun gamescope

Open Steam, log into it. 

### Gamescope
# Open a terminal, send this command
gamescope -w 1920 -h 1080 -W 1920 -H 1080 -r 60 -f --force-grab-cursor --display-index=0
# Launches gamescope
# with an internal resolution (w/h) of 1920x1080
# with a window resolution (W/H) of 1920x1080
# at 60hrz for 60 fps
# fullscreen
# And captures the cursor as long as the window is active. 

# Now, watch the terminal read out for this line
[gamescope] [Info]  wlserver: [xwayland/server.c:107] Starting Xwayland on :1
# Where, if you have a multi-monitor setup, that display index may differ.


### Steam
# Log into Steam, install a game. Go to its library page. Clear the gear on the right side of the page, click properties. 

DISPLAY=:1 gamemoderun %command%
# If you have WINEDLLOVERRIDES, slip that command between gamemodrun and %command

# Proton GE
Proton is what handles playing your Windows games on Linux. However, its development and fixes are slow to roll out. GE is an unaffiliated fork that merges many patches and fixes from other developers into a single Proton layer that can be applied instead of the ones Steam provides. 

The main reason this (might) be of interest to us is that it introduces a number of fixes, including to input. 

Download the .tar.gz file from here:
https://github.com/GloriousEggroll/proton-ge-custom/releases/tag/GE-Proton10-34

Unpack the whole folder into:
~/.steam/steam/compatibilitytools.d/

Restart Steam, and then it'll appear as an option in a game's properies under the Compatibility tab. Or, you can go to Steam preferences and set it there for all games. 

### Automatic, Persistent gamescope
# Optionally, we want this to be setup automatically, and we also want gamescope to persist. When windows inside gamescope exit unusually, they'll take gamescope with it. 
# We'll write a .sh script, then have it part of Cinnamon's startup applications. Save it to /usr/local/bin and call it persistent-gamescope.sh

#!/bin/sh
	while true; do
		gamescope -w 1920 -h 1080 -W 1920 -H 1080 -r 60 -f --force-grab-cursor --display-index=0
		echo "gamescope exited, restarting in 1 second..." >&2
		sleep 1
	done

chmod +x /usr/local/bin/persistent-gamescope.sh

# Go into Cinnamon's System Settings > Startup Applications, then add an application. Point to or merely write out persistent-gamescope.sh, since /usr/local/bin is part of the system $PATH.
# You could also drop the script, minus the .sh extension under /etc/dinit.d/boot.d. Keep the contents, including the shebang, the same. 


### Additionally
# You might run into situations where you need to have an up-to-date VC redistributable inside the Proton prefix. It's a bit much and largely relates to modding games, rather than directly running them. 
# Additionally-additionally, some of the tools we'll need here, Artix does not have in their repositories. They are in the Arch repositories - which is fine, but I don't want to open my system up to arch's instability when they update packages. 
# Instead, we'll use wget to pull them directly from the Arch package archive. 

sudo pacman -S wget
wget https://archive.archlinux.org/packages/p/python-vdf/python-vdf-4.0-5-any.pkg.tar.zst
sudo pacman -U python-vdf-4.0-5-any.pkg.tar.zst
wget https://archive.archlinux.org/packages/p/protontricks/protontricks-1.14.1-1-any.pkg.tar.zst
sudo pacman -U protontricks-1.14.1-1-any.pkg.tar.zst

# protontricks will not know your Steam directory, so you'll need to either pass it as a prefix to any protontricks command
STEAM_DIR="$HOME/.local/share/Steam" protontricks do thing

# Or, you can open ~/.bashsrc and add that line with an export.
export STEAM_DIR="$HOME/.local/share/Steam"

# Now to ACTUALLY ADD up to date VC redistributables to a steam install:
protontricks <appid> vcrun2022

# The appid will usually be found in steam_appid.txt in the game's installation. You can use the steam library as a shortcut - right click the game, Manage > Browse local files.

# If you run into a situation where your bluetooth gamepad gets suck:
	sudo nano /etc/environment
	# Add this line to the file:
	IBUS_ENABLE_SYNC_MODE=2
	# Save it, reboot. 

# If it keeps happening, try:
	sudo nano /etc/bluetooth/input.conf
	# Uncomment
	IdleTimeout=0
	
	sudo dinitctl restart bluetoothd

# If you have an Nvidia card, and you experience random frame drops, you need to set maximum performance in nvidia-settings.
	sudo pacman -S nvidia-settings
	# Go to PowerMizer, then towards the bottom, change Preferred Mode: to Prefer: Maximum Performance. Reboot.
	
# Another potential fix.
	sudo sysctl kernel.split_lock_mitigate=0
	# This is until shutdown. 
	
### Increase ulimits
```
sudo nano /etc/limits
# Fill out
username 524288

# Next
sudo vim /etc/security/limits.conf

# Scroll to the end of the file and make a couple new lines under the <domain> section
username    soft    nofile    524288
username    hard    nofile    524288
username    soft    nofile    524288
username    hard    nofile    524288
```

Reboot. 
```
ulimit -Hn
```
You should return 524288

### Saves


### Controller Profiles
Windows
```
C:Program Files (x86)/Steam/steamapps/common/Steam Controller Configs/steamid/config
```

Linux
```
/home/c/.steam/steam/steamapps/common/Steam Controller Configs/steamid/config
```
