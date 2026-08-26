# Multi-Button Mouse, with per-application Mouse Profiles

## Prerequesites
```
sudo pacman -S libratbag piper xdotool sxhkd
sudo pacman -S xorg-xev

# create a dinit service
sudo nano /etc/dinit.d/ratbagd

#contents:
type = process
command = /usr/bin/ratbagd

# add yourself to the input group
sudo usermod -aG input $USER
```

## Piper and ratbagctl
First, run:
```
ratbagctl list
```

This will give you the system-name for your mouse. For me, my mouse is listed as screaming-acouchy. 

Now, you'll want to do is one of two things. Either go back into Windows and use your Logitech software to set a default, on-board profile, or you set it up using Piper. 

![piper](https://github.com/WorkingC/artix-dinit-cinnamon-reference/blob/main/images/piper.png)

When you set your mouse buttons up in the GUI, the name that sxhkd uses as trigger buttons will not match them. This is why we installed xorg-xev. 
```
xev -event button
```

Press your mouse buttons in the square and watch the terminal output. 
```
ButtonPress event, serial 25, synthetic NO, window 0x6600001,
    root 0x3fc, subw 0x0, time 4828083, (106,103), root:(2116,1305),
    state 0x10, button 1, same_screen YES
```
On the third line, where you see button 1, that is my left mouse button. But in that same output, button 12 correlates to Button 7 click in Piper's GUI. Yes, you're really going to have to manually map out each one of your mouse buttons to the event they send. Note that the button and number is not spaced. So here's mine, as an example. Once you've set your Piper profile up, keep the window up while you test your buttons in the xev window and make a reference in a text editor. 

```
# Piper Reference
# button12 > Button 7 click
# button6 > Wheel Left
# button7 > Wheel Right
# button8 > Backward
# button9 > Forward
# button10 > Button 5 click
# button11 > Button 6 click
# button15 > Button 10 click
```

## sxhdrc for a single set of buttons
I'm going to take this slow and guide you through setting up a basic profile of hotkeys in sxhkd before getting into the per-application setup. You saw my reference above from the keys in xev to what they are in Piper. Make another reference sheet, but this time it's what you want those event keys to reference:
```
# Browser Layout
# button12 > space 
# button6 > left
# button7 > right
# button8 > PgDn
# button9 > PgUp
# button10 > Screenshot
# button11 > DoubleClick
# button15 > kill sxhkd
```

Okay, now that I know what I want to do, I need to make a default sxhkd configuration.  
```
sudo nano /home/$user/.config/sxhkd/sxhkdrc
```
Fill it out with a preferred setup of keys. The following is the setup I use for Internet browsers. 

```
button12
	xdotool key space
button9
	xdotool key 0xff55
button8
	xdotool key 0xff56
button6
	xdotool key Left
button7
	xdotool key Right
button10
	xdotool keydown shift && sleep 0.1 && xdotool key Print && xdotool keyup shift
button11
	xdotool click -repeat 2 1
button15
	pkill sxhkd

# Page Up = 0xff55
# Page Down = 0xff56
```

Save it, then run a terminal.
```
sxhkd
```

Test your keys. Rather than what I use, set all of them to send numbers. Pop open a text editor and see what key does what, but most importantly, see that you're binding the right mouse buttons. 

## sxhkdrc and mouse-button.sh

```
/home/$user/.config/sxhkd/sxhkdrc
/usr/local/bin/mouse-button.sh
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

## Getting your Mouse Profiles on Startup
If you looked closely at the early Piper screenshot, you noticed that it said Profile 4. By default, the system returns Profile 0 when you log into your system. Make a simple .sh script - we'll use ratbagctl to set the mouse's active profile to 4, and then launch our sxhkd with the profile we setup. Note that I directly load the config with -c, this is a trick that comes up in game macros later. 
```
#!/bin/bash
#mouse-startup.sh

ratbagctl screaming-acouchy profile active set 4
notify-send -t 750 "Mouse Profile Set"
sxhkd -c /home/c/.config/sxhkd/sxhkdrc &
notify-send -t 750 "sxhkd: Per Application Mouse Hotkeys Set"
```

## Reference
https://linuxcommandlibrary.com/man/xdotool

https://gitlab.com/nokun/gestures/-/wikis/xdotool-list-of-key-codes
