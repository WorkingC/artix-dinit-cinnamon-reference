# Multi-Button Mouse, with per-application Mouse Profiles

## Prerequesites
```
sudo pacman -S libratbag piper xdotool sxhkd
sudo pacman -S xorg-xev
```

## Setup
```
# create a dinit service
sudo nano /etc/dinit.d/ratbagd

#contents:
type = process
command = /usr/bin/ratbagd

# add yourself to the input group
sudo usermod -aG input $USER
```
First thing you'll want to do is one of two things. Either go back into Windows and use your Logitech software to set a default, on-board profile, or you set it up using Piper. 

## sxhkdrc and mouse-button.sh
```
/home/$user/.config/sxhkd/sxhkdrc
/usr/local/bin/mouse-button.sh
```

```
# sxhkdrc
button2
	mouse-button.sh btn2
button12
	mouse-button.sh btn12
button9
	mouse-button.sh btn9
button8
	mouse-button.sh btn8
button6
	mouse-button.sh btn6
button7
	mouse-button.sh btn7
button10
	mouse-button.sh btn10
button11
	mouse-button.sh btn11
button15
	mouse-button.sh btn15
```

```
# mouse-button.sh
#!/bin/bash

# usage: mouse-button.sh <button-label>
button="$1"
class=$(xdotool getactivewindow getwindowclassname)

# ------------------------------------------------------------
# Global default button actions (used when no class matches,
# or when a class doesn't override a particular button)
# ------------------------------------------------------------
default_action() {
    case "$button" in
        btn8)   # Backward / Page Down
            xdotool key --clearmodifiers 0xff56
            ;;
        btn9)   # Forward / Page Up
            xdotool key --clearmodifiers 0xff55
            ;;
        btn12)  # Space
            xdotool key --clearmodifiers space
            ;;
        btn6)   # Wheel Left -> Left arrow
            xdotool key --clearmodifiers Left
            ;;
        btn7)   # Wheel Right -> Right arrow
            xdotool key --clearmodifiers Right
            ;;
        btn10)  # Screenshot (Shift+Print)
            xdotool keydown alt
            sleep 0.1
            xdotool key Print
            xdotool keyup alt
            ;;
        btn11)  # Double click
            xdotool click --repeat 2 1
            ;;
        btn15)  # Kill sxhkd
            pkill sxhkd
            ;;
        *)
            echo "Unknown button: $button" >&2
            ;;
    esac
}

# ------------------------------------------------------------
# Per‑application overrides
# ------------------------------------------------------------
case "$class" in
	"Brave-browser"|"librewolf"|"Tor Browser"|"foobar2000.exe")
 	case "$button" in
        btn8)   # Backward / Page Down
            xdotool key --clearmodifiers 0xff56
            ;;
        btn9)   # Forward / Page Up
            xdotool key --clearmodifiers 0xff55
            ;;
        btn12)  # Space
            xdotool key --clearmodifiers space
            ;;
        btn6)   # Wheel Left -> Left arrow
            xdotool key --clearmodifiers Left
            ;;
        btn7)   # Wheel Right -> Right arrow
            xdotool key --clearmodifiers Right
            ;;
        btn10)  # Screenshot (Shift+Print)
            xdotool keydown shift
            sleep 0.1
            xdotool key Print
            xdotool keyup shift
            ;;
        btn11)  # Double click
            xdotool click --repeat 2 1
            ;;
        btn15)  # Kill sxhkd
            pkill sxhkd
            ;;
        *)
        	;;
    esac
    ;;
 	"XnViewMP")
  	case "$button" in
        btn8)   # Backward / Page Down
            xdotool key --clearmodifiers 0xff56
            ;;
        btn9)   # Forward / Page Up
            xdotool key --clearmodifiers 0xff55
            ;;
        btn12)  # Numpad *
            xdotool key --clearmodifiers 0xffaa
            ;;
        btn6)   # Wheel Left -> Left arrow
            xdotool key --clearmodifiers Left
            ;;
        btn7)   # Wheel Right -> Right arrow
            xdotool key --clearmodifiers Right
            ;;
        btn10)  # Ctrl + /
            xdotool keydown ctrl
            sleep 0.1
            xdotool key 0x002f
            xdotool keyup ctrl
            ;;
        btn11)  # Ctrl + Shift + O
            xdotool keydown ctrl + shift
            sleep 0.1
            xdotool key o
            xdotool keyup ctrl + shift
            ;;
        btn15)  # Kill sxhkd
            pkill sxhkd
            ;;
        *)
        	;;
    esac
    ;;
    	*)
		# No specific class matched – use global defaults
        default_action
        ;;
esac
```

## Reference
https://linuxcommandlibrary.com/man/xdotool

https://gitlab.com/nokun/gestures/-/wikis/xdotool-list-of-key-codes
