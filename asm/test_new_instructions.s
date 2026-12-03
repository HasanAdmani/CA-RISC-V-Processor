# ==============================================================================
# Individual Assembly-Level Tests for the 3 Extra Instructions (lui, andi, blt)
# Run in VS Code (Venus / Ripes) to verify each instruction independently.
# ==============================================================================

_start:
    # --- Test 1: LUI (Load Upper Immediate) ---
    # Expected: x5 = 0x00008000 (32768), x6 = 0x12345000
    lui  x5, 8               # x5 = 8 << 12 = 0x00008000
    lui  x6, 0x12345         # x6 = 0x12345000

    # --- Test 2: ANDI (AND Immediate) ---
    # Expected: x7 = 0x0000000A (10), x8 = 0x00000002 (2)
    addi x7, x0, 0x7A        # x7 = 0b0111_1010 (122)
    andi x7, x7, 15          # x7 = 0x7A & 0x0F = 0x0A (10)
    andi x8, x7, 6           # x8 = 0b1010 & 0b0110 = 0b0010 (2)

    # --- Test 3: BLT (Branch if Less Than, signed) ---
    # 3a: -5 < 3 is TRUE  -> branch taken -> x10 stays 1 (skip error)
    # 3b:  3 < -5 is FALSE -> not taken   -> x11 becomes 1
    addi x9,  x0, -5         # x9  = -5 (signed)
    addi x12, x0, 3          # x12 = +3 (signed)
    addi x10, x0, 1          # assume PASS
    blt  x9,  x12, blt_ok    # -5 < 3 -> TAKEN
    addi x10, x0, 0          # skipped if blt works!

blt_ok:
    addi x11, x0, 1          # assume PASS
    blt  x12, x9, blt_fail   # 3 < -5 -> NOT TAKEN
    jal  x0, done            # jump to done (x10 = 1, x11 = 1 = ALL PASS)

blt_fail:
    addi x11, x0, 0          # only reached if blt wrongly treated signed as unsigned

done:
    jal  x0, done            # stop here: check x5=0x8000, x6=0x12345000, x7=10, x8=2, x10=1, x11=1
