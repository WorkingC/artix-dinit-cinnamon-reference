# Maximize Window, move to center monitor. 
#!/bin/bash

wmctrl -r :ACTIVE: -b remove,maximized_vert,maximized_horz
sleep 0.1
wmctrl -r :ACTIVE: -e 0,1920,1080,1900,1060
sleep 0.1
wmctrl -r :ACTIVE: -b add,maximized_vert,maximized_horz

# A sanple script. 
# The monitor layout is an upside-down T shape of 1920x1080 monitors. 
# Cinnamon does not have a native shortcut that kicks a window to a specifc monitor.
# So what we do is un-maximize the active window, 
# then move it to that coordinate (the center monitor) 
# then maximize it again. 

# wmctrl -r :ACTIVE: -e 0,systemX,systemY,windowX,windowY
# wmctrl -r :ACTIVE: -e 0,1920,1080,1900,1060 - center
# wmctrl -r :ACTIVE: -e 0,0,1080,1900,1060 - left
# wmctrl -r :ACTIVE: -e 0,3840,1080,1900,1060 - right
# wmctrl -r :ACTIVE: -e 0,1920,0,1900,1060 - top
