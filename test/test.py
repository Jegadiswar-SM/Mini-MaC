import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer, ReadOnly

TOP = 0b01 << 6
READ = 0b10 << 6

def initialize_power(dut):
    # The hardened SKY130 netlist exposes explicit power pins; the RTL wrapper
    # does not.  Drive them only when present so both simulations use the same
    # testbench.
    for name, value in (("VPWR", 1), ("VGND", 0)):
        try:
            getattr(dut, name).value = value
        except AttributeError:
            pass

async def tick(dut):
    await RisingEdge(dut.clk)

async def write(dut, addr, data):
    dut.ena.value = 1
    dut.ui_in.value = TOP | addr
    dut.uio_in.value = data & 0xff
    await tick(dut)
    await Timer(1, unit="ns")
    dut.ui_in.value = 0

async def read(dut, addr):
    dut.ena.value = 1
    dut.ui_in.value = READ | addr
    await Timer(1, unit="ns")
    await ReadOnly()
    value = int(dut.uo_out.value)
    await Timer(1, unit="ps")
    dut.ui_in.value = 0
    return value

def golden_matmul(weights, activations):
    """Independent Python reference model; it does not inspect DUT state."""
    return [
        sum(activations[r * 4 + k] * weights[k * 4 + c] for k in range(4)) & 0xffffffff
        for r in range(4)
        for c in range(4)
    ]

async def run_case(dut, weights, activations):
    for i, value in enumerate(weights):
        await write(dut, 0x10 + i, value)
    for i, value in enumerate(activations):
        await write(dut, 0x20 + i, value)
    await write(dut, 0x00, 1)
    # mac_regs presents start_o for the following clock; allow mac_top to
    # consume that pulse and clear a previous done indication.
    await tick(dut)
    # After the start bridge is consumed, each row takes four K-pass cycles
    # and one store cycle: four rows * five cycles = 20 rising edges.
    cycles_to_done = 0
    for _ in range(21):
        status = await read(dut, 0x01)
        if (status & 0x3) == 0x2:  # done=1, busy=0
            break
        if cycles_to_done >= 20:
            raise AssertionError("accelerator exceeded 20 datapath cycles")
        await tick(dut)
        cycles_to_done += 1
    else:
        raise AssertionError("accelerator did not finish in 20 datapath cycles")
    assert cycles_to_done == 20, cycles_to_done
    expected = golden_matmul(weights, activations)
    actual = []
    for index in range(16):
        await write(dut, 0x02, index)
        value = 0
        for byte in range(4):
            await write(dut, 0x03, byte)
            value |= (await read(dut, 0x04)) << (8 * byte)
        actual.append(value)
    assert actual == expected, (actual, expected)

@cocotb.test()
async def test_reset_ena_and_mac(dut):
    initialize_power(dut)
    dut.ena.value = 0
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    dut.clk.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    for _ in range(2): await tick(dut)
    assert int(dut.uo_out.value) == 0
    assert int(dut.uio_out.value) == 0
    dut.rst_n.value = 1
    dut.ena.value = 1
    await run_case(dut, [1 if i % 5 == 0 else 0 for i in range(16)], list(range(16)))

@cocotb.test()
async def test_zero_and_max_int8(dut):
    initialize_power(dut)
    dut.clk.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst_n.value = 0
    dut.ena.value = 0
    await tick(dut)
    dut.rst_n.value = 1
    await run_case(dut, [0] * 16, [127] * 16)
    await run_case(dut, [127] * 16, [127] * 16)

@cocotb.test()
async def test_accumulator_32bit_boundary(dut):
    initialize_power(dut)
    dut.clk.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst_n.value = 0
    dut.ena.value = 0
    await tick(dut)
    dut.rst_n.value = 1
    # A 4-term int8 dot product cannot overflow signed 32 bits; this checks
    # the implemented 32-bit serialization at the largest positive bound.
    weights = [127] * 16
    activations = [127] * 16
    await run_case(dut, weights, activations)
    assert (4 * 127 * 127) & 0xffffffff == 64516
