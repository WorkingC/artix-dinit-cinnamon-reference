# Useful 1-liners 
This is just an assortment of clever one-liners I have on hotkeys on my system. I'll list the prerequistes for them as needed.

With one-liners you can do things one of two ways, you can do simple commands with && between them, or more complex commands with variables, and separate each "line" with a semi-colon. When you get to if-else cases, switch to writing .sh scripts and attaching them to a hotkey with sxhkd.

## Turn screens off 
```
# Needs xorg-xset
sleep 0.5 && xset dpms force standby
```

## Make active window transparent
```
# Needs xprop
CURR=$(xdotool getactivewindow); xprop -id $CURR -f _NET_WM_WINDOW_OPACITY 32c -set _NET_WM_WINDOW_OPACITY 0xB3333332
```

