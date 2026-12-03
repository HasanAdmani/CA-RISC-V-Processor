`timescale 1ns / 1ps
// Course Project Task 2a Testbench: Fibonacci on Single-Cycle RISC-V Processor
// Loads task2a_fibonacci.mem and checks:
//   - andi : upper switch bits (0xFFF0) are masked off, only SW[3:0] = n is used
//   - blt  : loop computes fib(n) for n = 0, 1, 5, 7, 10, 15
//   - lui  : LED15 (0x8000) is set ON alongside fib(n) on LED[9:0]
//   - stack: sp (x2) returns to 508 after every fib() call
module TopLevelProcessor_task2a_tb;

    reg         clk = 0;
    reg         rst = 1;
    reg  [15:0] switches = 16'd0;
    wire [15:0] leds;
    wire [31:0] pc;
    wire [31:0] instr;

    // Load Task 2a Fibonacci program directly via MEM_FILE parameter
    TopLevelProcessor #(.MEM_FILE("task2a_fibonacci.mem")) dut (
        .clk(clk), .rst(rst), .btn(1'b0),
        .switches(switches), .leds(leds),
        .pc_dbg(pc), .instr_dbg(instr)
    );

    // 10 ns simulation clock (logic does not depend on clock frequency)
    always #5 clk = ~clk;

    initial begin
        // Hold reset briefly, then release
        #30 rst = 0;

        // Test 1: n = 0 (upper bits 0xFFF0 set on purpose to prove 'andi' masks them)
        // Expected LEDs = 0x8000 | 0 = 0x8000 (LED15 ON from 'lui')
        switches = 16'hFFF0;
        wait (leds == 16'h8000);
        $display("PASS n=0  : LEDs = 0x%h (fib=0,  sp=%0d)", leds, dut.rf.regs[2]);

        // Test 2: n = 1 -> fib(1) = 1 -> LEDs = 0x8001
        switches = 16'hFFF1;
        wait (leds == 16'h8001);
        $display("PASS n=1  : LEDs = 0x%h (fib=1,  sp=%0d)", leds, dut.rf.regs[2]);

        // Test 3: n = 5 -> fib(5) = 5 -> LEDs = 0x8005
        switches = 16'hFFF5;
        wait (leds == 16'h8005);
        $display("PASS n=5  : LEDs = 0x%h (fib=5,  sp=%0d)", leds, dut.rf.regs[2]);

        // Test 4: n = 7 -> fib(7) = 13 (0x000D) -> LEDs = 0x800D
        switches = 16'hFFF7;
        wait (leds == 16'h800D);
        $display("PASS n=7  : LEDs = 0x%h (fib=13, sp=%0d)", leds, dut.rf.regs[2]);

        // Test 5: n = 10 -> fib(10) = 55 (0x0037) -> LEDs = 0x8037
        switches = 16'hFFFA;
        wait (leds == 16'h8037);
        $display("PASS n=10 : LEDs = 0x%h (fib=55, sp=%0d)", leds, dut.rf.regs[2]);

        // Test 6: n = 15 -> fib(15) = 610 (0x0262) -> LEDs = 0x8262
        switches = 16'hFFFF;
        wait (leds == 16'h8262);
        $display("PASS n=15 : LEDs = 0x%h (fib=610, sp=%0d)", leds, dut.rf.regs[2]);

        #50;
        if (dut.rf.regs[2] == 32'd508)
            $display("ALL TASK 2A TESTS PASSED (sp restored to 508)");
        else
            $display("FAIL: sp = %0d (expected 508)", dut.rf.regs[2]);

        $stop;
    end

    // Safety timeout so simulation cannot hang
    initial begin
        #50000;
        $display("TIMEOUT: LEDs = 0x%h, pc = 0x%h", leds, pc);
        $stop;
    end

endmodule
