# Maximize Window, move to center monitor. 
#!/bin/bash

wmctrl -r :ACTIVE: -b remove,maximized_vert,maximized_horz
sleep 0.1
wmctrl -r :ACTIVE: -e 0,1920,1080,1900,1060
sleep 0.1
wmctrl -r :ACTIVE: -b add,maximized_vert,maximized_horz