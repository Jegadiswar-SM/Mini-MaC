#include <iostream>
#include <iomanip>
#include <cstdint>
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vsoc_top.h"

vluint64_t main_time = 0;
double sc_time_stamp() { return main_time; }

struct PipelinedMem {
    uint32_t ram[4096] = {};

    void init() {
        ram[0] = 0x00000001;
        ram[1] = 0x00000100;
        ram[2] = 0x00010000;
        ram[3] = 0x01000000;

        ram[0x10/4 + 0] = 0x04030201;
        ram[0x10/4 + 1] = 0x08070605;
        ram[0x10/4 + 2] = 0x0c0b0a09;
        ram[0x10/4 + 3] = 0x100f0e0d;
    }

    void write(uint32_t addr, uint32_t data) {
        uint32_t idx = (addr & 0x3FFF) >> 2;
        if (idx < 4096) ram[idx] = data;
    }

    uint32_t read(uint32_t addr) {
        uint32_t idx = (addr & 0x3FFF) >> 2;
        return (idx < 4096) ? ram[idx] : 0;
    }
};

void apb_write(Vsoc_top* top, uint32_t addr, uint32_t data) {
    top->paddr  = addr;
    top->pwdata = data;
    top->pwrite = 1;
    top->psel   = 1;
    top->penable = 0;
    top->eval(); main_time += 5;
    top->clk = 0; top->eval(); main_time += 5;
    top->clk = 1; top->penable = 1; top->eval(); main_time += 5;
    top->clk = 0; top->eval(); main_time += 5;
    top->clk = 1; top->psel = 0; top->penable = 0; top->eval(); main_time += 5;
}

uint32_t apb_read(Vsoc_top* top, uint32_t addr) {
    top->paddr  = addr;
    top->pwrite = 0;
    top->psel   = 1;
    top->penable = 0;
    top->eval(); main_time += 5;
    top->clk = 0; top->eval(); main_time += 5;
    top->clk = 1; top->penable = 1; top->eval(); main_time += 5;
    top->clk = 0; top->eval(); main_time += 5;
    uint32_t val = top->prdata;
    top->clk = 1; top->psel = 0; top->penable = 0; top->eval(); main_time += 5;
    return val;
}

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Vsoc_top* top = new Vsoc_top;
    Verilated::traceEverOn(true);
    VerilatedVcdC* tfp = new VerilatedVcdC;
    top->trace(tfp, 99);
    tfp->open("mac_waveform.vcd");

    PipelinedMem mem;
    mem.init();

    top->clk = 0;
    top->rst_n = 0;
    top->eval();

    for (int i = 0; i < 10; i++) {
        top->clk = 0; top->eval(); main_time += 5;
        top->clk = 1; top->eval(); main_time += 5;
    }
    top->rst_n = 1;

    std::cout << "[TB] Reset done. Waiting for boot..." << std::endl;

    for (int i = 0; i < 20; i++) {
        top->clk = 0; top->eval(); main_time += 5;
        top->clk = 1; top->eval(); main_time += 5;
    }

    std::cout << "[TB] Boot done. Reading MAC core status..." << std::endl;

    uint32_t status = apb_read(top, 0x40010004);
    std::cout << "[TB] MAC status: 0x" << std::hex << status << std::dec << std::endl;

    std::cout << "[TB] Test complete." << std::endl;

    tfp->close();
    delete top;
    return 0;
}
