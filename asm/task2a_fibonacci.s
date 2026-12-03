# ==============================================================================
# Course Project Task 2a & 2b: Fibonacci on Single-Cycle RISC-V Processor
# ==============================================================================
# Demonstrates:
#   1. Stack usage       : fib() saves/restores ra, s2, s3 on the stack (sp = 508)
#   2. New Instr 1 (andi): masks switches SW[15:0] down to SW[3:0] (n = 0..15)
#   3. New Instr 2 (lui) : loads 0x8000 to light up LED15 as a "running/valid" bit
#   4. New Instr 3 (blt) : signed loop condition (while i < n) inside fib()
#
# Memory Map (Lab 8 Address Decoder):
#   0   - 511 (0x000 - 0x1FF) : Data Memory (stack starts at 508, grows down)
#   512       (0x200)         : LEDs (write with sw)
#   768       (0x300)         : Switches (read with lw)
#
# Expected Hardware Behavior on Basys 3:
#   Set SW[3:0] = n (0..15). LED[9:0] shows fib(n), LED15 stays ON (from lui).
#   Examples: n=0 -> 0, n=1 -> 1, n=5 -> 5, n=7 -> 13, n=10 -> 55, n=15 -> 610.
# ==============================================================================

_start:
    addi sp, x0, 508         # 0x00: stack pointer = top of DataMemory
    addi s0, x0, 512         # 0x04: s0 (x8) = LED address (0x200)
    addi s1, x0, 768         # 0x08: s1 (x9) = switch address (0x300)

main_loop:
    lw   a0, 0(s1)           # 0x0C: read 16 switches into a0 (x10)
    andi a0, a0, 15          # 0x10: [NEW: andi] keep only lower 4 bits (n = 0..15)
    jal  ra, fib             # 0x14: call fib(n), result returned in a0
    lui  t2, 8               # 0x18: [NEW: lui] t2 (x7) = 8 << 12 = 0x00008000 (LED15)
    or   a0, a0, t2          # 0x1C: set bit 15 so LED15 lights up alongside fib(n)
    sw   a0, 0(s0)           # 0x20: write result to LEDs
    jal  x0, main_loop       # 0x24: repeat continuously

# ------------------------------------------------------------------------------
# Procedure: fib(a0 = n) -> returns fib(n) in a0
# Uses stack to preserve ra (x1), s2 (x18), s3 (x19)
# ------------------------------------------------------------------------------
fib:
    addi sp, sp, -12         # 0x28: allocate 3 words on stack
    sw   ra, 8(sp)           # 0x2C: save return address
    sw   s2, 4(sp)           # 0x30: save s2
    sw   s3, 0(sp)           # 0x34: save s3

    addi s2, x0, 0           # 0x38: a = 0  (fib(0))
    addi s3, x0, 1           # 0x3C: b = 1  (fib(1))
    addi t0, x0, 0           # 0x40: i = 0  (loop counter)
    beq  a0, x0, fib_done    # 0x44: if n == 0, return a = 0

fib_loop:
    add  t1, s2, s3          # 0x48: t = a + b
    addi s2, s3, 0           # 0x4C: a = b
    addi s3, t1, 0           # 0x50: b = t
    addi t0, t0, 1           # 0x54: i = i + 1
    blt  t0, a0, fib_loop    # 0x58: [NEW: blt] keep looping while i < n

fib_done:
    addi a0, s2, 0           # 0x5C: return value = a
    lw   s3, 0(sp)           # 0x60: restore s3
    lw   s2, 4(sp)           # 0x64: restore s2
    lw   ra, 8(sp)           # 0x68: restore ra
    addi sp, sp, 12          # 0x6C: free stack frame
    jalr x0, ra, 0           # 0x70: return to caller
