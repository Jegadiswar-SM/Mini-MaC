# Mini-MaC demo

`minimac_demo.py` uses the TinyTapeout MicroPython board API. Select this
project in Commander, connect the project clock, and run the script on the
RP2040 after adapting the board API import to the installed
`tt-micropython-firmware` version. The script writes a sample matrix, starts
the accelerator, polls status, reads all sixteen 32-bit results, and prints
expected versus actual.
