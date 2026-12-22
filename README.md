# Assignment 2: Register and Memory Operations Analyzer

**Course:** Computer Architecture / Assembly Language
**Language:** NASM x86-64
**IDE:** SASM
**Source file:** `src/register_analyzer.asm`

---

## Table of Contents

1. [Project Overview](#a-project-overview)
2. [Register Organization](#b-register-organization)
3. [Addressing Modes](#c-addressing-modes)
4. [Processor Flags](#d-processor-flags)
5. [Bitwise Operations](#e-bitwise-operations)
6. [Instructions to Compile and Run](#f-instructions-to-compile-and-run)
7. [Reflection](#g-reflection)

---

## A. Project Overview

### About the assignment

In this assignment I wrote one NASM program for the x86-64 processor. The program does not print anything. Instead, I run it step by step in the SASM debugger and look at the registers, the flags and the memory after each important instruction.

### Purpose of the analyzer

The **Register and Memory Operations Analyzer** helps to see what really happens inside the CPU. With it I can check:

- how big and small registers share the same bits;
- how the CPU finds data in memory;
- how arithmetic changes the flags;
- how logical (bitwise) instructions change single bits.

### What the program does

| Part | What is implemented | Label in the code |
|------|---------------------|-------------------|
| Registers | Loads variables into RAX, RBX, RCX, AL, DX | `register_assignment` |
| Registers | RAX / EAX / AX / AL experiment | `rax_experiment` |
| Registers | Same idea for RBX, RCX, RDX | `other_registers` |
| Addressing | Register and immediate operands | `register_immediate` |
| Addressing | Direct, indirect, based-indexed, displacement | `direct_addressing` … `displacement_indexed` |
| Flags | ZF, CF, SF, OF experiments | `zero_flag`, `carry_sign_flags`, `overflow_flag` |
| Bitwise | AND, OR, XOR, NOT | `bitwise_and` … `bitwise_not` |

Every part has its own label, so it is easy to find it in the code and to put a breakpoint there. All results are saved in variables in the `.bss` section.

### Repository structure

```
assignment2-register-analyzer/
├── src/
│   └── register_analyzer.asm
├── docs/
│   └── screenshots/
├── README.md
└── .gitignore
```

---

## B. Register Organization

### General-purpose registers

x86-64 has 16 general-purpose registers, each 64 bits wide: RAX, RBX, RCX, RDX, RSI, RDI, RBP, RSP and R8–R15. We can use them for normal calculations and for moving data. Some of them also have a "traditional" job:

| Register | Traditional role |
|----------|------------------|
| RAX | Accumulator, return value of a function |
| RBX | Base register (often keeps an address) |
| RCX | Counter (loops, shifts) |
| RDX | Data register (multiplication, division, I/O) |

### Register sizes and relationships

One 64-bit register can be used in smaller parts. The smaller parts are **not new registers** — they are just the lower bits of the same register.

```
 63                              31              15       7       0
 +-------------------------------+---------------+-------+-------+
 |                              RAX                              |
 +-------------------------------+---------------+-------+-------+
                                 |              EAX              |
                                 +---------------+-------+-------+
                                                 |      AX       |
                                                 +-------+-------+
                                                 |  AH   |  AL   |
                                                 +-------+-------+
```

| 64-bit | 32-bit | 16-bit | High 8-bit (bits 8–15) | Low 8-bit (bits 0–7) |
|--------|--------|--------|------------------------|----------------------|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

### Task 1: Register assignment

```nasm
mov edx, 0
mov rax, [value_a]      ; RAX = 100 (0x64)
mov rbx, [value_b]      ; RBX = 250 (0xFA)
mov rcx, [value_c]      ; RCX = 500 (0x1F4)
mov al,  [byte_data]    ; AL  = 0x3A
mov dx,  [word_data]    ; DX  = 0x1234 (4660)
```

The size of the register must match the size of the variable: `dq` → 64-bit register, `db` → 8-bit register, `dw` → 16-bit register.

Interesting detail: after `mov al, [byte_data]` RAX is not 100 any more. 100 is `0x64`, and its lowest byte is replaced by `0x3A`, so RAX becomes `0x3A`. Meanwhile, `rbx = 0xfa` (`250`), `rcx = 0x1f4` (`500`), and `rdx = 0x1234` (`4660`) stay in their registers and are directly visible in screenshot `01_rax_before.png` below.

### Task 2: RAX experiment

In SASM, the Registers panel (`Регистры`) displays full 64-bit registers (`rax`, `rbx`, `rcx`, `rdx`) rather than separate rows for sub-registers. Because `EAX`, `AX`, `AH`, and `AL` share the lower bits of `RAX`, we read all four sub-registers directly from the lower hexadecimal digits of `rax` at each step:

| Step | Instruction | RAX (64-bit) | EAX (bits 0–31) | AX (bits 0–15) | AH (bits 8–15) | AL (bits 0–7) | What happened |
|------|-------------|--------------|-----------------|----------------|----------------|---------------|---------------|
| 1–2 | `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` | `0x9ABCDEF0` | `0xDEF0` | `0xDE` | `0xF0` | Initial 64-bit value loaded |
| 3–4 | `mov al, 0x55` | `0x123456789ABCDE55` | `0x9ABCDE55` | `0xDE55` | `0xDE` | `0x55` | Only bits 0–7 (`AL`) changed; `AH` and upper bits stayed untouched |
| 5–6 | `mov ax, 0x1122` | `0x123456789ABC1122` | `0x9ABC1122` | `0x1122` | `0x11` | `0x22` | Only bits 0–15 (`AX`) changed; upper 48 bits (`0x123456789ABC`) stayed untouched |
| 7–8 | `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` | `0xAABBCCDD` | `0xCCDD` | `0xCC` | `0xDD` | Bits 0–31 updated and **upper 32 bits (bits 32–63) cleared to zero** |

**1. Registers before RAX modification (line 49: `rax = 0x123456789abcdef0`, so `EAX = 0x9abcdef0`, `AX = 0xdef0`, `AH = 0xde`, `AL = 0xf0`; also showing Task 1 values `rbx = 0xfa` [250], `rcx = 0x1f4` [500], `rdx = 0x1234` [4660], plus `rip`, `rsp`, and `eflags`):**

![RAX before modification](docs/screenshots/01_rax_before.png)

**2. Registers after 8-bit `AL` (`0x55` → `0x123456789abcde55`) and 16-bit `AX` (`0x1122` → `rax = 0x123456789abc1122`, line 51: upper 48 bits `0x123456789abc` stay unchanged):**

![RAX after AL and AX](docs/screenshots/02_rax_after_al_ax.png)

**3. Registers after modifying 32-bit EAX (line 54: `rax = 0xaabbccdd`, upper 32 bits of RAX are cleared to zero):**

![RAX after EAX](docs/screenshots/03_rax_after_eax.png)

### Same experiment with RBX, RCX and RDX

All four classic families (`RAX`, `RBX`, `RCX`, `RDX`) follow the exact same bit layout: writing to the low 8-bit register (`BL`, `CL`, `DL`), high 8-bit register (`BH`, `CH`, `DH`), or 16-bit register (`BX`, `CX`, `DX`) modifies only those specific bit ranges and keeps all higher bits, whereas writing to the 32-bit register (`EBX`, `ECX`, `EDX`) always clears bits 32–63. In `other_registers`, the program demonstrates each level across the three remaining families:

| Instruction | Result | Sub-register behavior demonstrated |
|-------------|--------|------------------------------------|
| `mov rbx, 0x1122334455667788` | `0x1122334455667788` | 64-bit load (`EBX = 0x55667788`, `BX = 0x7788`, `BH = 0x77`, `BL = 0x88`) |
| `mov bl, 0xAA` | `0x11223344556677AA` | 8-bit low (`BL`, bits 0–7) changes; `BH` and bits 16–63 stay unchanged |
| `mov bh, 0xBB` | `0x112233445566BBAA` | 8-bit high (`BH`, bits 8–15) changes; `BL` (`0xAA`) and bits 16–63 stay unchanged |
| `mov rcx, 0x1122334455667788` → `mov cx, 0xCCCC` | `0x112233445566CCCC` | 16-bit (`CX`, bits 0–15, covering `CH:CL`) changes; bits 16–63 stay unchanged |
| `mov rdx, 0x1122334455667788` → `mov edx, 0xDDDDDDDD` | `0x00000000DDDDDDDD` | 32-bit (`EDX`, bits 0–31, covering `DX`, `DH`, `DL`) clears bits 32–63 to zero |

### Why writing to EAX clears the upper 32 bits of RAX

This is a rule of the x86-64 architecture: **every write to a 32-bit register sets bits 32–63 of the full register to zero**. Writing to an 8-bit or 16-bit part does not do this.

AMD made this rule when they designed x86-64. The reason is speed. If the CPU had to keep the old upper bits, every 32-bit instruction would depend on the old value of the register. The CPU would have to wait for that old value and merge the new and old parts. With zero-extension, the new value does not depend on the old one, so the CPU can execute instructions in parallel more easily. The 8-bit and 16-bit registers keep the old behaviour only for compatibility with old programs.

A useful side effect: `mov eax, value` is a short way to put a small unsigned number into the whole RAX.

### Special-purpose registers

| Register | Name | Role |
|----------|------|------|
| **RIP** | Instruction Pointer | Keeps the address of the **next** instruction. We cannot write to it with `mov`; only jumps, calls and returns change it directly. |
| **RFLAGS** | Flags register | Each bit is a flag. Arithmetic and logic instructions set the flags (ZF, CF, SF, OF, …). Conditional jumps read them. |
| **RSP** | Stack Pointer | Points to the top of the stack. `push` makes it smaller by 8, `pop` makes it bigger by 8. |
| **RBP** | Base Pointer | Usually points to the start of the current function's stack frame, so local variables can be found at a fixed offset. |
| **CS** | Code Segment | Segment of the program code. In 64-bit mode it also defines the CPU mode and privilege level. |
| **DS** | Data Segment | Segment for normal data. In 64-bit mode its base is always 0 (flat memory). |
| **SS** | Stack Segment | Segment for the stack. Also base 0 in 64-bit mode. |
| **ES** | Extra Segment | Extra data segment, used by string instructions. Also base 0 in 64-bit mode. |

In 64-bit mode memory is "flat", so segment registers are almost not used any more. They are only shown here for understanding. The program does not change them.

**General-purpose vs special-purpose:**

- For calculations: RAX, RBX, RCX, RDX, RSI, RDI, R8–R15.
- Special purpose: RIP, RFLAGS, CS, DS, SS, ES.
- RSP and RBP are general-purpose by encoding, but in practice they have a dedicated stack role, so we do not use them for normal math. In SASM's x64 template, `main` starts with `mov rbp, rsp` so SASM's GDB frontend can locate the entry point (note: in general x86-64 functions, `RBP` is a callee-saved register that is preserved with `push rbp` / `pop rbp`), and my program saves and restores `RBX` with `push rbx` and `pop rbx`.

### Observing RIP, RSP and RFLAGS

In the three screenshots above (`01_rax_before.png` to `03_rax_after_eax.png`), we can directly observe `rip`, `rsp`, `rbp`, `eflags`, and the segment registers (`cs = 0x33`, `ss = 0x2b`, `ds = 0x0`, `es = 0x0`) in the SASM Registers table:

- In `01_rax_before.png`, `rbp = 0x60fe68` and `rsp = 0x60fe60` (an 8-byte difference after `push rbx`), while `rip = 0x401515` and `eflags = 0x202 [ IF ]`.
- In `02_rax_after_al_ax.png`, `rip` moves to `0x40151b` (+6 bytes: 2 bytes for `mov al, 0x55` and 4 bytes for `mov ax, 0x1122`).
- In `03_rax_after_eax.png`, `rip` moves to `0x401520` (+5 bytes for `mov eax, 0xAABBCCDD`).

**How RIP changes (two distinct mechanisms):**

1. **Sequential execution:** during normal line-by-line execution, the CPU fetches the instruction at `RIP` and automatically advances `RIP` to the next instruction by adding the **exact byte length of the current instruction** (`RIP = RIP + instruction_length`). Because x86-64 uses variable-length encoding, the increment depends on the instruction:
   - `mov al, 0x55` is 2 bytes → `RIP + 2`
   - `mov ax, 0x1122` is 4 bytes → `RIP + 4`
   - `mov eax, 0xAABBCCDD` is 5 bytes → `RIP + 5`
   - `mov rax, 0x123456789ABCDEF0` is 10 bytes → `RIP + 10`
2. **Control transfer:** control-flow instructions do not simply step to the next sequential address. Instead, they replace `RIP` with a new target address:
   - **Unconditional jumps (`jmp`)** always load the target address into `RIP`.
   - **Conditional jumps (`je`, `jne`, `jg`, `jl`, `jc`, `jo`, …)** check flags in `RFLAGS`; if the condition is true, `RIP` jumps to the target label, otherwise sequential execution continues.
   - **Function calls (`call`)** push the return address onto the stack and load the function's entry address into `RIP`.
   - **Function returns (`ret`)** pop the saved return address from the stack back into `RIP`.

**How RSP changes:** at the start `push rbx` decrements `RSP` by 8 bytes (`0x60fe68` → `0x60fe60`). At the end `pop rbx` increments `RSP` by 8 bytes back to `0x60fe68` so `ret` pops the correct caller return address.

---

## C. Addressing Modes

An addressing mode tells the CPU **where to find an operand**.

### Part A: Register and immediate addressing

```nasm
mov rax, rbx        ; register addressing
mov rcx, 100        ; immediate addressing
mov rdx, 0x1234     ; immediate addressing
```

| Instruction | Destination | Source | Source type |
|-------------|-------------|--------|-------------|
| `mov rax, rbx` | RAX | RBX | Register |
| `mov rcx, 100` | RCX | 100 | Immediate |
| `mov rdx, 0x1234` | RDX | 0x1234 | Immediate |

In NASM (Intel syntax) the **first operand is the destination** and the **second is the source**.

**Difference:**

- A **register operand** is a value that is inside a CPU register. It can change while the program runs.
- An **immediate operand** is a constant number written inside the instruction itself (it is part of the machine code). It cannot change, and it can only be a source, never a destination.

Both are very fast, because the CPU does not need to read memory.

### Part B: Memory addressing

The array:

```nasm
numbers dq 10, 20, 30, 40, 50
```

Each element is a `dq` (8 bytes), so the elements are 8 bytes apart:

| Element | numbers[0] | numbers[1] | numbers[2] | numbers[3] | numbers[4] |
|---------|-----------|-----------|-----------|-----------|-----------|
| Value | 10 | 20 | 30 | 40 | 50 |
| Offset (bytes) | 0 | 8 | 16 | 24 | 32 |

### Effective address

For memory operands the CPU calculates an **effective address (EA)**:

```
EA = base + index × scale + displacement
```

| Part | Meaning | Example |
|------|---------|---------|
| **Base** | A register with a start address | RBX = address of `numbers` |
| **Index** | A register with the element number | RCX = 2 |
| **Scale** | Element size: 1, 2, 4 or 8 | 8 (because `dq` = 8 bytes) |
| **Displacement** | A constant offset | +8, +16 |

All parts are optional, but at least one must be present.

### Task 1: Direct memory addressing

```nasm
mov rax, [numbers]
mov [direct_result], rax
```

The address comes directly from the label. EA = address of `numbers`. RAX = **10**.

Note: I use `default rel` at the top of the file. Because of this, NASM encodes `[numbers]` as an address relative to RIP. This is the normal way in 64-bit programs on Windows and Linux, and it works in SASM without linker errors.

### Task 2: Register indirect addressing

```nasm
lea rbx, [numbers]
mov rax, [rbx]
mov [indirect_result], rax
```

`lea` (Load Effective Address) puts the **address** of `numbers` into RBX, not the value. Then `[rbx]` reads the value at that address. EA = RBX. RAX = **10**.

### Task 3: Based-indexed addressing

```nasm
mov rcx, 2
mov rax, [rbx + rcx*8]
mov [indexed_result], rax
```

EA = RBX + 2 × 8 = numbers + 16 → **numbers[2] = 30**.

The index must be multiplied by 8. If I wrote `[rbx + rcx]`, the address would be numbers + 2, which is in the middle of the first element, and the result would be wrong.

### Task 4: Displacement and indexed addressing

| Element | Instruction | Effective address | Result |
|---------|-------------|-------------------|--------|
| numbers[1] | `mov rax, [rbx + 8]` | RBX + 8 | **20** |
| numbers[2] | `mov rcx, 1` / `mov rax, [rbx + rcx*8 + 8]` | RBX + 1×8 + 8 = RBX + 16 | **30** |
| numbers[4] | `mov rcx, 2` / `mov rax, [rbx + rcx*8 + 16]` | RBX + 2×8 + 16 = RBX + 32 | **50** |

The first one uses **base + displacement**. The other two use the full form **base + index × scale + displacement**.

### Results in memory

| Variable | Addressing mode | Value |
|----------|-----------------|-------|
| `direct_result` | Direct | 10 |
| `indirect_result` | Register indirect | 10 |
| `indexed_result` | Based-indexed | 30 |
| `second_element` | Base + displacement | 20 |
| `third_element` | Base + index×scale + displacement | 30 |
| `fifth_element` | Base + index×scale + displacement | 50 |

**SASM Memory view (`Память`) showing `numbers` (`{10}` at the base address `numbers[0]`), all six retrieved array elements (`10`, `10`, `30`, `20`, `30`, `50`), and the four bitwise results (`0xc`, `0x3f`, `0x33`, `0xc3`):**

![Memory addressing and results](docs/screenshots/08_memory_results.png)

---

## D. Processor Flags

### The four flags

| Flag | Name | When it is 1 |
|------|------|--------------|
| **ZF** | Zero Flag | The result is exactly zero. |
| **CF** | Carry Flag | Unsigned result does not fit: carry out of the top bit (addition) or borrow (subtraction). |
| **SF** | Sign Flag | The most significant bit of the result is 1 (negative number in signed view). |
| **OF** | Overflow Flag | Signed result does not fit in the destination register size. |

`mov` does not change any flags. That is why in my program the `mov [result], reg` line immediately after each arithmetic instruction is used as the breakpoint: when the debugger stops there, `eflags` still holds the exact flags produced by the arithmetic operation.

### Part A: Zero Flag

```nasm
mov rax, 25
sub rax, 25
```

RAX = **0**, `eflags = 0x246 [ PF ZF IF ]` → **ZF = 1** (while CF = 0, SF = 0, OF = 0).
The result has no 1 bits at all, so the CPU sets ZF = 1. CF = 0 because 25 ≥ 25 (no unsigned borrow). SF = 0 because bit 63 is 0. OF = 0 because subtracting two positive numbers (`+25 − +25 = 0`) stays well inside the signed 64-bit range.

![Zero flag](docs/screenshots/04_flag_zf.png)

### Part B: Carry Flag

```nasm
mov ax, 3
sub ax, 5
```

AX = **0xFFFE** (`65534` unsigned), `eflags = 0x293 [ CF AF SF IF ]` → **CF = 1**.
In unsigned arithmetic, 3 is smaller than 5, so subtracting 5 from 3 requires a borrow into bit 15 from beyond the 16-bit boundary. The CPU records this unsigned borrow by setting CF = 1, and the 16-bit value wraps modulo 65536: `3 − 5 + 65536 = 65534 = 0xFFFE`.

### Part C: Sign Flag

Same instruction (`3 − 5` in 16-bit `AX`). AX = `0xFFFE` = `1111 1111 1111 1110` in binary.

**SF = 1** (visible in `eflags = 0x293 [ CF AF SF IF ]`). SF is always a direct copy of the **most significant bit (MSB)** of the result — bit 15 for a 16-bit operation. Here bit 15 is `1`, so SF = 1. In two's complement signed representation, `0xFFFE` equals **−2**, which is the mathematically correct signed answer for `3 − 5`. Because both operands (`+3` and `+5`) had the same sign in subtraction, signed overflow did not occur, so **OF = 0**.

![Carry and sign flags](docs/screenshots/05_flag_cf_sf.png)

### Part D: Overflow Flag

```nasm
mov eax, 0
mov al, 127
add al, 1
```

AL = **0x80** (`128` unsigned / `−128` signed), `eflags = 0xa92 [ AF SF IF OF ]` → **OF = 1, SF = 1, CF = 0, ZF = 0**.

A signed 8-bit integer (`AL`) covers the range **−128 to +127**. `127` (`0111 1111`) is the maximum positive signed 8-bit number. Adding `1` (`0000 0001`) produces `1000 0000` (`0x80`). Because bit 7 (the sign bit) becomes `1`, SF = 1, and in two's complement `0x80` represents **−128** instead of `+128`. Adding two positive numbers produced a negative result because `+128` cannot be represented in 8 signed bits, so the CPU sets **OF = 1**.

In unsigned 8-bit arithmetic (range `0` to `255`), `127 + 1 = 128` (`0x80`) fits without any carry out of bit 7, so **CF = 0**.

![Overflow flag](docs/screenshots/06_flag_of.png)

### Signed overflow vs unsigned carry

The CPU does not know whether our program treats numbers as signed or unsigned. It performs the same binary addition or subtraction and updates both **CF** (for unsigned interpretation) and **OF** (for signed two's complement interpretation) at the same time.

Notice that the sign-change rule for **OF** depends on whether the instruction is **addition (`ADD`)** or **subtraction (`SUB`)**:

- **In addition (`A + B`):** signed overflow (`OF = 1`) happens when `A` and `B` have the **same sign**, and the sum has the **opposite sign** (`positive + positive → negative`, as in `127 + 1 → −128`, or `negative + negative → positive`). Adding two numbers with different signs can never overflow.
- **In subtraction (`A − B`):** signed overflow (`OF = 1`) happens when `A` and `B` have **different signs**, and the result has a sign **different from the minuend `A`** (`positive − negative → negative`, or `negative − positive → positive`). Subtracting two numbers that have the same sign (such as `+3 − +5 = −2`) can never cause signed overflow.

| Feature | Carry Flag (CF) | Overflow Flag (OF) |
|---------|-----------------|--------------------|
| Number interpretation | Unsigned integers | Signed integers (two's complement) |
| Valid n-bit range | `0` to `2ⁿ − 1` | `−2ⁿ⁻¹` to `2ⁿ⁻¹ − 1` |
| Condition in `ADD` (`A + B`) | Carry out of the most significant bit (sum ≥ `2ⁿ`) | `A` and `B` have the **same sign**, but the result has the **opposite sign** |
| Condition in `SUB` (`A − B`) | Borrow into the most significant bit (unsigned `A < B`) | `A` and `B` have **different signs**, and the result's sign **differs from `A`** |
| Experiment where it became 1 | `3 − 5` in 16-bit (`AX = 0xFFFE`, borrow) | `127 + 1` in 8-bit (`AL = 0x80`, `+128` wraps to `−128`) |
| Conditional jumps | `jc` / `jnc`, `jb`, `ja` | `jo` / `jno`, `jl`, `jg` |

### Part E: Flag analysis

Values verified in the SASM debugger:

| Operation | Result | SASM `eflags` | ZF | CF | SF | OF |
|-----------|--------|---------------|----|----|----|----|
| `25 − 25` (64-bit `RAX`) | `0` | `0x246 [ PF ZF IF ]` | 1 | 0 | 0 | 0 |
| `3 − 5` (16-bit `AX`) | `0xFFFE` | `0x293 [ CF AF SF IF ]` | 0 | 1 | 1 | 0 |
| `127 + 1` (8-bit `AL`) | `0x80` | `0xa92 [ AF SF IF OF ]` | 0 | 0 | 1 | 1 |

**Why the combinations are different:**

- **25 − 25:** the result is zero, so ZF = 1. Since `25 ≥ 25`, no unsigned borrow occurs (CF = 0); the MSB is 0 (SF = 0); and subtracting two positive numbers stays in signed range (OF = 0).
- **3 − 5:** unsigned `3 < 5` requires a borrow (CF = 1), and bit 15 of `0xFFFE` is 1 (SF = 1). However, both operands have the same sign in subtraction and the signed result `−2` fits in 16 bits, so OF = 0.
- **127 + 1:** unsigned `128` fits in one byte without carry (CF = 0), while bit 7 of `0x80` is 1 (SF = 1). Because two positive 8-bit signed numbers produced a negative 8-bit signed result (`−128`), signed overflow occurred (OF = 1).

---

## E. Bitwise Operations

Variables:

```nasm
bit_a db 0x3C    ; 0011 1100
bit_b db 0x0F    ; 0000 1111
```

Bitwise instructions work on each bit position separately. There is no carry between positions. All four operations execute in the 8-bit register `AL` so every result is one byte, and each result is immediately copied from `AL` into its own `.bss` variable (`and_result`, `or_result`, `xor_result`, `not_result`) before `AL` is reused by the next instruction.

### Part A: AND

```nasm
mov al, [bit_a]
and al, [bit_b]
mov [and_result], al
```

AND gives 1 **only if both bits are 1**.

```
  0011 1100   (0x3C)
& 0000 1111   (0x0F)
  ---------
  0000 1100   (0x0C)
```

Bits that stay set: **bit 2 and bit 3**. These are the only positions where both operands have 1. AND is often used as a **mask** to keep some bits and clear others. Here `0x0F` keeps only the lower 4 bits, and `and_result` stores `0x0C`.

### Part B: OR

```nasm
mov al, [bit_a]
or  al, [bit_b]
mov [or_result], al
```

OR gives 1 **if at least one bit is 1**.

```
  0011 1100   (0x3C)
| 0000 1111   (0x0F)
  ---------
  0011 1111   (0x3F)
```

Bits that are set: **bits 0, 1, 2, 3, 4, 5**. OR is used to **turn bits on** without changing the other bits, and `or_result` stores `0x3F`.

### Part C: XOR

```nasm
mov al, [bit_a]
xor al, [bit_b]
mov [xor_result], al
```

XOR gives 1 **if the two bits are different**.

```
  0011 1100   (0x3C)
^ 0000 1111   (0x0F)
  ---------
  0011 0011   (0x33)
```

Bits that are different: **bits 0, 1, 4, 5**. Bits 2 and 3 are 1 in both operands, so they become 0. XOR is used to **flip bits**, to compare values, and `xor reg, reg` is a common way to set a register to zero. `xor_result` stores `0x33`.

### Part D: NOT

```nasm
mov al, [bit_a]
not al
mov [not_result], al
```

NOT changes **every bit to the opposite**: 0 → 1, 1 → 0.

```
~ 0011 1100   (0x3C)
  ---------
  1100 0011   (0xC3)
```

**Why NOT does not change the flags:** this is how Intel designed the instruction (the Intel manual states *"Flags Affected: None"*). NOT is a unary one's-complement bit flip and does not perform arithmetic or test a condition, so leaving `RFLAGS` untouched lets a programmer invert a mask between an arithmetic comparison and a conditional jump without losing the flags. We can confirm this directly in `07_bitwise_registers.png`: even though `0xC3` (`1100 0011`) has bit 7 equal to `1`, `SF` is **not** set in `eflags = 0x206 [ PF IF ]` — `eflags` still holds the flags left by the earlier `xor al, [bit_b]` (`0x33` had bit 7 equal to `0` and an even number of set bits, so `PF = 1, SF = 0`). If flag updates are needed, `xor al, 0xFF` produces the same inverted byte while updating `ZF`, `SF`, `PF` and clearing `CF`, `OF`.

AND, OR and XOR **do** change flags: they always clear CF and OF to 0, and update ZF, SF and PF according to the result.

### Part E: Bitwise analysis

| Operation | Operand A | Operand B | Result in `AL` and memory |
|-----------|-----------|-----------|---------------------------|
| AND | 0x3C | 0x0F | 0x0C (`and_result`) |
| OR | 0x3C | 0x0F | 0x3F (`or_result`) |
| XOR | 0x3C | 0x0F | 0x33 (`xor_result`) |
| NOT | 0x3C | — | 0xC3 (`not_result`) |

Binary form (8-bit):

| Operation | Operand A | Operand B | Result |
|-----------|-----------|-----------|--------|
| AND | `0011 1100` | `0000 1111` | `0000 1100` |
| OR | `0011 1100` | `0000 1111` | `0011 1111` |
| XOR | `0011 1100` | `0000 1111` | `0011 0011` |
| NOT | `0011 1100` | — | `1100 0011` |

**Difference between the four operations:**

- **AND** — outputs 1 only when both corresponding bits are 1. Used for masking (clearing selected bits) and testing bits.
- **OR** — outputs 1 when at least one corresponding bit is 1. Used for setting selected bits to 1.
- **XOR** — outputs 1 when the two corresponding bits differ. Used for toggling bits and checking bit differences.
- **NOT** — unary operation that inverts every bit (`0 ↔ 1`) and does not modify `RFLAGS`.

**SASM Registers at `finish` (`rax = 0xc3` after `not al`, with `eflags = 0x206 [ PF IF ]` unchanged by `NOT`; all four intermediate `AL` results `0xc`, `0x3f`, `0x33`, `0xc3` are verified in the SASM Memory screenshot `08_memory_results.png` in Section C):**

![Bitwise register result](docs/screenshots/07_bitwise_registers.png)

---

## F. Instructions to Compile and Run

### Environment

| Tool | Version / setting |
|------|-------------------|
| OS | Windows 10/11 (also works on Linux) |
| IDE | SASM 3.x |
| Assembler | NASM (comes with SASM) |
| Linker | GCC (comes with SASM) |
| Mode | **x64** |

### SASM settings

1. Open SASM.
2. Go to **Settings → Build**.
3. Set **Assembler** = `NASM`.
4. Set **Mode** = `x64`.
5. Click **OK**.

### Open the project

1. Clone the repository:
   ```bash
   git clone https://github.com/Bibinur7/assignment2-register-analyzer.git
   ```
2. In SASM choose **File → Open** and select `src/register_analyzer.asm`.

### Build and run

1. **Build → Build** (Ctrl+F9) — assembles and links the program.
2. **Build → Run** (F9) — runs it. The program has no output and finishes with exit code 0.

### Debug

1. Click on the left side of a line number to set a breakpoint (for example on each `mov [..._result], ...` line).
2. Choose **Debug → Debug** (F5).
3. Open **Debug → Show Registers** (Ctrl+R) to see RAX, RIP, RSP, EFLAGS.
4. Open **Debug → Show Memory** (Ctrl+M) and add variables, for example `and_result`, with the right size (`b` for 1 byte, `w` for 2 bytes, `q` for 8 bytes).
5. Use **Step into** (F11) or **Step over** (F10) to go one instruction at a time.

### Build without SASM (optional)

Windows:

```bash
nasm -f win64 src/register_analyzer.asm -o register_analyzer.obj
gcc register_analyzer.obj -o register_analyzer.exe
```

Linux:

```bash
nasm -f elf64 src/register_analyzer.asm -o register_analyzer.o
gcc -no-pie register_analyzer.o -o register_analyzer
```

---

## G. Reflection

This assignment helped me understand that registers are not separate boxes with different names. AL, AX, EAX and RAX are all the same physical register, just seen in different sizes. The most surprising thing for me was that writing to EAX clears the upper half of RAX, but writing to AX or AL does not. At first I thought it was a mistake in the debugger, but later I learned that it is a design decision of x86-64 to make the CPU faster. I also understood how addressing modes give us many ways to reach memory: a simple label for one variable, a register with an address for pointers, and the base + index × scale + displacement form for arrays. The scale is very important — if I forget to multiply the index by 8 for `dq` elements, I read the wrong bytes.

Processor flags are important because the CPU uses them to make decisions: every `if` and every loop in a high-level language becomes a compare and a conditional jump that reads the flags. The experiments showed me that the CPU does not know if a number is signed or unsigned; it sets both CF and OF, and the programmer must choose the right one. Bitwise operations are useful in real programs, for example for masks, permission bits, hardware registers, network protocols, fast multiplication with shifts and simple encryption with XOR. The main challenges were checking the flags at the right moment (any arithmetic instruction after the experiment would overwrite them, so I put breakpoints on the next `mov`), and making the memory addresses work in 64-bit mode — I had to use `default rel` and `lea` so that the program links correctly in SASM.
