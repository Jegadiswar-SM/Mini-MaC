"""TinyTapeout RP2040 demo; adapt `tt` import names to installed firmware."""
from time import sleep_ms
from ttboard.mode import RPMode
from ttboard.demoboard import DemoBoard

TOP_WRITE = 0x40
TOP_READ = 0x80
board = DemoBoard()
tt = board.chip
tt.mode = RPMode.ASIC_RP_CONTROL

def write(addr, value):
    tt.ui_in.value = TOP_WRITE | addr
    tt.uio_in.value = value & 0xff
    tt.clock_project_once()
    tt.ui_in.value = 0

def read(addr):
    tt.ui_in.value = TOP_READ | addr
    tt.clock_project_once()
    value = tt.uo_out.value
    tt.ui_in.value = 0
    return value

weights = [1 if i % 5 == 0 else 0 for i in range(16)]
activations = list(range(16))
for i, value in enumerate(weights): write(0x10 + i, value)
for i, value in enumerate(activations): write(0x20 + i, value)
write(0x00, 1)
clock_project_once = tt.clock_project_once
clock_project_once()  # let mac_top consume mac_regs' one-cycle start pulse
while (read(0x01) & 0x3) != 0x2:  # done=1 and busy=0
    sleep_ms(1)

actual = []
for index in range(16):
    write(0x02, index)
    value = 0
    for byte in range(4):
        write(0x03, byte)
        value |= read(0x04) << (8 * byte)
    actual.append(value)
expected = activations
print("expected:", expected)
print("actual:  ", actual)
if actual != expected:
    raise RuntimeError("Mini-MaC result mismatch")
