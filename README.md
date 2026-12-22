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
| Addressing | Direct, indirect, based-indexed, displacement | `direct_addressing` вЂ¦ `displacement_indexed` |
| Flags | ZF, CF, SF, OF experiments | `zero_flag`, `carry_sign_flags`, `overflow_flag` |
| Bitwise | AND, OR, XOR, NOT | `bitwise_and` вЂ¦ `bitwise_not` |

Every part has its own label, so it is easy to find it in the code and to put a breakpoint there. All results are saved in variables in the `.bss` section.

### Repository structure

```
assignment2-register-analyzer/
в”њв”Ђв”Ђ src/
в”‚   в””в”Ђв”Ђ register_analyzer.asm
в”њв”Ђв”Ђ docs/
в”‚   в””в”Ђв”Ђ screenshots/
в”њв”Ђв”Ђ README.md
в””в”Ђв”Ђ .gitignore
```

---

## B. Register Organization

### General-purpose registers

x86-64 has 16 general-purpose registers, each 64 bits wide: RAX, RBX, RCX, RDX, RSI, RDI, RBP, RSP and R8вЂ“R15. We can use them for normal calculations and for moving data. Some of them also have a "traditional" job:

| Register | Traditional role |
|----------|------------------|
| RAX | Accumulator, return value of a function |
| RBX | Base register (often keeps an address) |
| RCX | Counter (loops, shifts) |
| RDX | Data register (multiplication, division, I/O) |

### Register sizes and relationships

One 64-bit register can be used in smaller parts. The smaller parts are **not new registers** вЂ” they are just the lower bits of the same register.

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

| 64-bit | 32-bit | 16-bit | High 8-bit (bits 8вЂ“15) | Low 8-bit (bits 0вЂ“7) |
|--------|--------|--------|------------------------|----------------------|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

### Task 1: Register assignment

```nasm
mov edx, 0
mov rax, [value_a]      ; RAX = 100
mov rbx, [value_b]      ; RBX = 250
mov rcx, [value_c]      ; RCX = 500
mov al,  [byte_data]    ; AL  = 0x3A
mov dx,  [word_data]    ; DX  = 0x1234
```

The size of the register must match the size of the variable: `dq` в†’ 64-bit register, `db` в†’ 8-bit register, `dw` в†’ 16-bit register.

Interesting detail: after `mov al, [byte_data]` RAX is not 100 any more. 100 is `0x64`, and its lowest byte is replaced by `0x3A`, so RAX becomes `0x3A`. This already shows that AL is a part of RAX.

### Task 2: RAX experiment

| Step | Instruction | RAX after the step | Comment |
|------|-------------|--------------------|---------|
| 1 | `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` | Start value |
| 2 | вЂ” (inspect) | EAX = `0x9ABCDEF0`, AX = `0xDEF0`, AH = `0xDE`, AL = `0xF0` | Smaller parts of the same value |
| 3 | `mov al, 0x55` | `0x123456789ABCDE55` | Only the lowest byte changed |
| 5 | `mov ax, 0x1122` | `0x123456789ABC1122` | Only the lowest 2 bytes changed |
| 7 | `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` | Upper 32 bits became **zero** |

**1. Registers before RAX modification (also showing RBX = 250, RCX = 500, RDX = 0x1234, RIP, RSP, and RFLAGS):**

![RAX before modification](docs/screenshots/01_rax_before.png)

**2. Registers after modifying 8-bit AL and 16-bit AX (upper bits of RAX stay unchanged):**

![RAX after AL and AX](docs/screenshots/02_rax_after_al_ax.png)

**3. Registers after modifying 32-bit EAX (upper 32 bits of RAX are cleared to zero):**

![RAX after EAX](docs/screenshots/03_rax_after_eax.png)

### Same experiment with RBX, RCX and RDX

| Instruction | Result | What we see |
|-------------|--------|-------------|
| `mov rbx, 0x1122334455667788` | `0x1122334455667788` | Start value |
| `mov bl, 0xAA` | `0x11223344556677AA` | BL = bits 0вЂ“7 |
| `mov bh, 0xBB` | `0x112233445566BBAA` | BH = bits 8вЂ“15 |
| `mov rcx, 0x1122334455667788` в†’ `mov cx, 0xCCCC` | `0x112233445566CCCC` | CX = bits 0вЂ“15, upper part is kept |
| `mov rdx, 0x1122334455667788` в†’ `mov edx, 0xDDDDDDDD` | `0x00000000DDDDDDDD` | Writing EDX clears the upper 32 bits |

### Why writing to EAX clears the upper 32 bits of RAX

This is a rule of the x86-64 architecture: **every write to a 32-bit register sets bits 32вЂ“63 of the full register to zero**. Writing to an 8-bit or 16-bit part does not do this.

AMD made this rule when they designed x86-64. The reason is speed. If the CPU had to keep the old upper bits, every 32-bit instruction would depend on the old value of the register. The CPU would have to wait for that old value and merge the new and old parts. With zero-extension, the new value does not depend on the old one, so the CPU can execute instructions in parallel more easily. The 8-bit and 16-bit registers keep the old behaviour only for compatibility with old programs.

A useful side effect: `mov eax, value` is a short way to put a small unsigned number into the whole RAX.

### Special-purpose registers

| Register | Name | Role |
|----------|------|------|
| **RIP** | Instruction Pointer | Keeps the address of the **next** instruction. We cannot write to it with `mov`; only jumps, calls and returns change it. |
| **RFLAGS** | Flags register | Each bit is a flag. Arithmetic and logic instructions set the flags (ZF, CF, SF, OF, вЂ¦). Conditional jumps read them. |
| **RSP** | Stack Pointer | Points to the top of the stack. `push` makes it smaller by 8, `pop` makes it bigger by 8. |
| **RBP** | Base Pointer | Usually points to the start of the current function's stack frame, so local variables can be found at a fixed offset. |
| **CS** | Code Segment | Segment of the program code. In 64-bit mode it also defines the CPU mode and privilege level. |
| **DS** | Data Segment | Segment for normal data. In 64-bit mode its base is always 0 (flat memory). |
| **SS** | Stack Segment | Segment for the stack. Also base 0 in 64-bit mode. |
| **ES** | Extra Segment | Extra data segment, used by string instructions. Also base 0 in 64-bit mode. |

In 64-bit mode memory is "flat", so segment registers are almost not used any more. They are only shown here for understanding. The program does not change them.

**General-purpose vs special-purpose:**

- For calculations: RAX, RBX, RCX, RDX, RSI, RDI, R8вЂ“R15.
- Special purpose: RIP, RFLAGS, CS, DS, SS, ES.
- RSP and RBP are general-purpose by design, but in practice they have a special job (the stack), so we should not use them for normal math. In my program I set `mov rbp, rsp` at the start of `main` (required by SASM for proper GDB debugging) and save/restore RBX with `push rbx` and `pop rbx`.

### Observing RIP, RSP and RFLAGS

In the three screenshots above (`01_rax_before.png` to `03_rax_after_eax.png`), we can directly observe `rip`, `rsp`, `rbp`, `eflags`, and the segment registers in the SASM Registers table:

- In `01_rax_before.png`, `rbp = 0x60fe68` and `rsp = 0x60fe60` (an 8-byte difference after `push rbx`), while `rip = 0x401515`.
- In `02_rax_after_al_ax.png`, `rip` moves to `0x40151b` (+6 bytes: 2 bytes for `mov al, 0x55` and 4 bytes for `mov ax, 0x1122`).
- In `03_rax_after_eax.png`, `rip` moves to `0x401520` (+5 bytes for `mov eax, 0xAABBCCDD`).

**How RIP changes:** RIP always points to the next instruction. When the CPU executes one instruction, RIP grows by the **length of that instruction in bytes**. x86 instructions have different lengths, so the step is not always the same. For example:

- `mov al, 0x55` is 2 bytes в†’ RIP + 2
- `mov eax, 0xAABBCCDD` is 5 bytes в†’ RIP + 5
- `mov rax, 0x123456789ABCDEF0` is 10 bytes в†’ RIP + 10

Only jumps, `call` and `ret` can move RIP to a different place.

**How RSP changes:** at the start `push rbx` makes RSP smaller by 8 bytes. At the end `pop rbx` adds 8 bytes back so RSP returns to its original value before `ret`.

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
EA = base + index Г— scale + displacement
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

EA = RBX + 2 Г— 8 = numbers + 16 в†’ **numbers[2] = 30**.

The index must be multiplied by 8. If I wrote `[rbx + rcx]`, the address would be numbers + 2, which is in the middle of the first element, and the result would be wrong.

### Task 4: Displacement and indexed addressing

| Element | Instruction | Effective address | Result |
|---------|-------------|-------------------|--------|
| numbers[1] | `mov rax, [rbx + 8]` | RBX + 8 | **20** |
| numbers[2] | `mov rcx, 1` / `mov rax, [rbx + rcx*8 + 8]` | RBX + 1Г—8 + 8 = RBX + 16 | **30** |
| numbers[4] | `mov rcx, 2` / `mov rax, [rbx + rcx*8 + 16]` | RBX + 2Г—8 + 16 = RBX + 32 | **50** |

The first one uses **base + displacement**. The other two use the full form **base + index Г— scale + displacement**.

### Results in memory

| Variable | Addressing mode | Value |
|----------|-----------------|-------|
| `direct_result` | Direct | 10 |
| `indirect_result` | Register indirect | 10 |
| `indexed_result` | Based-indexed | 30 |
| `second_element` | Base + displacement | 20 |
| `third_element` | Base + indexГ—scale + displacement | 30 |
| `fifth_element` | Base + indexГ—scale + displacement | 50 |

**SASM Memory view showing the `numbers` array and all retrieved memory values:**

![Memory addressing and results](docs/screenshots/08_memory_results.png)

---

## D. Processor Flags

### The four flags

| Flag | Name | When it is 1 |
|------|------|--------------|
| **ZF** | Zero Flag | The result is exactly zero. |
| **CF** | Carry Flag | Unsigned result does not fit: carry out of the top bit (addition) or borrow (subtraction). |
| **SF** | Sign Flag | The most significant bit of the result is 1 (negative number in signed view). |
| **OF** | Overflow Flag | Signed result does not fit in the register size. |

`mov` does not change any flags. That is why in my program the `mov [result], reg` line after each arithmetic instruction is a good place for a breakpoint: when the debugger stops there, the flags still show the result of the arithmetic instruction.

### Part A: Zero Flag

```nasm
mov rax, 25
sub rax, 25
```

RAX = **0**, ZF = **1**.
The result has no 1 bits at all, so the CPU sets ZF. CF = 0 because 25 в‰Ґ 25 (no borrow). SF = 0 because bit 63 is 0. OF = 0 because 25 в€’ 25 is a normal signed result.

![Zero flag](docs/screenshots/04_flag_zf.png)

### Part B: Carry Flag

```nasm
mov ax, 3
sub ax, 5
```

AX = **0xFFFE**, CF = **1**.
In unsigned numbers 3 is smaller than 5, so we need to "borrow" from a bit that does not exist (bit 16). The CPU shows this borrow with CF = 1. The result wraps around: 3 в€’ 5 + 65536 = 65534 = 0xFFFE.

### Part C: Sign Flag

Same instruction. AX = `0xFFFE` = `1111 1111 1111 1110` in binary.

SF = **1**. SF is simply a copy of the most significant bit of the result. For a 16-bit operation it is bit 15. Here bit 15 is 1, so SF = 1. In signed (two's complement) view, `0xFFFE` is **в€’2**, and 3 в€’ 5 = в€’2 is correct. So OF = 0: the signed answer is right.

![Carry and sign flags](docs/screenshots/05_flag_cf_sf.png)

### Part D: Overflow Flag

```nasm
mov eax, 0
mov al, 127
add al, 1
```

AL = **0x80**, OF = **1**, SF = **1**, CF = **0**.

A signed 8-bit register can hold numbers from в€’128 to +127. 127 is the biggest positive value (`0111 1111`). When we add 1, we get `1000 0000`. In signed view this is **в€’128**, not +128. Positive + positive gave a negative number, so the signed result is wrong, and the CPU sets OF = 1.

In unsigned view 127 + 1 = 128 = `0x80` is correct and fits in 8 bits (max 255). There is no carry out of bit 7, so CF = 0.

![Overflow flag](docs/screenshots/06_flag_of.png)

### Signed overflow vs unsigned carry

The CPU does not know if our numbers are signed or unsigned. It does one binary operation and sets both flags. The programmer chooses which flag to check.

| | Carry Flag (CF) | Overflow Flag (OF) |
|---|---|---|
| Number type | Unsigned | Signed |
| Meaning | The result is out of range 0 вЂ¦ 2вЃїв€’1 | The result is out of range в€’2вЃївЃ»В№ вЂ¦ 2вЃївЃ»В№в€’1 |
| How it happens | Carry out of / borrow into the top bit | Two numbers with the same sign give a result with the other sign |
| Example | 3 в€’ 5 (16-bit) | 127 + 1 (8-bit) |
| Jump instructions | `jc`, `jb`, `ja` | `jo`, `jl`, `jg` |

### Part E: Flag analysis

Values checked in the SASM debugger:

| Operation | Result | ZF | CF | SF | OF |
|-----------|--------|----|----|----|----|
| 25 в€’ 25 (64-bit) | 0 | 1 | 0 | 0 | 0 |
| 3 в€’ 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

**Why the combinations are different:**

- **25 в€’ 25:** the result is zero, so only ZF is set. There is no borrow, no negative sign and no signed error.
- **3 в€’ 5:** the unsigned answer needs a borrow (CF = 1). The top bit is 1 (SF = 1). But the signed answer в€’2 is correct, so OF = 0.
- **127 + 1:** the unsigned answer 128 fits in a byte (CF = 0). The top bit is 1 (SF = 1). The signed answer is wrong (+128 does not fit), so OF = 1.

Each flag looks at the same result from a different point of view, so one operation can set some flags and not others.

---

## E. Bitwise Operations

Variables:

```nasm
bit_a db 0x3C    ; 0011 1100
bit_b db 0x0F    ; 0000 1111
```

Bitwise instructions work on each bit position separately. There is no carry between positions. I use the 8-bit register AL, so every result is one byte.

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

Bits that stay set: **bit 2 and bit 3**. These are the only positions where both operands have 1. AND is often used as a **mask** to keep some bits and clear others. Here `0x0F` keeps only the lower 4 bits.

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

Bits that are set: **bits 0, 1, 2, 3, 4, 5**. OR is used to **turn bits on** without changing the other bits.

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

Bits that are different: **bits 0, 1, 4, 5**. Bits 2 and 3 are 1 in both operands, so they become 0. XOR is used to **flip bits**, to compare values, and `xor reg, reg` is a common way to set a register to zero.

### Part D: NOT

```nasm
mov al, [bit_a]
not al
mov [not_result], al
```

NOT changes **every bit to the opposite**: 0 в†’ 1, 1 в†’ 0.

```
~ 0011 1100   (0x3C)
  ---------
  1100 0011   (0xC3)
```

**Why NOT does not change the flags:** this is how Intel designed the instruction (the Intel manual says "Flags Affected: None"). NOT has only one operand and does not compare or calculate anything, so there is no carry, no overflow and no useful "result is zero" information to report. Because of this, a programmer can use NOT between an arithmetic instruction and a conditional jump without losing the flags. If we need flags, we can use `xor al, 0xFF`, which gives the same result but updates the flags.

AND, OR and XOR **do** change flags: they always clear CF and OF, and set ZF and SF from the result.

### Part E: Bitwise analysis

| Operation | Operand A | Operand B | Result |
|-----------|-----------|-----------|--------|
| AND | 0x3C | 0x0F | 0x0C |
| OR | 0x3C | 0x0F | 0x3F |
| XOR | 0x3C | 0x0F | 0x33 |
| NOT | 0x3C | вЂ” | 0xC3 |

Binary form:

| Operation | Operand A | Operand B | Result |
|-----------|-----------|-----------|--------|
| AND | `0011 1100` | `0000 1111` | `0000 1100` |
| OR | `0011 1100` | `0000 1111` | `0011 1111` |
| XOR | `0011 1100` | `0000 1111` | `0011 0011` |
| NOT | `0011 1100` | вЂ” | `1100 0011` |

**Difference between the four operations:**

- **AND** вЂ” 1 only when both bits are 1. Used to clear bits / test bits.
- **OR** вЂ” 1 when any bit is 1. Used to set bits.
- **XOR** вЂ” 1 when the bits are different. Used to toggle bits.
- **NOT** вЂ” has one operand and flips all bits. Does not touch the flags.

**SASM Registers after bitwise operations (`rax = 0xc3` after `not al`) and stored results (`and_result = 0xc`, `or_result = 0x3f`, `xor_result = 0x33`, `not_result = 0xc3` in Memory view above):**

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
2. Go to **Settings в†’ Build**.
3. Set **Assembler** = `NASM`.
4. Set **Mode** = `x64`.
5. Click **OK**.

### Open the project

1. Clone the repository:
   ```bash
   git clone https://github.com/Bibinur7/assignment2-register-analyzer.git
   ```
2. In SASM choose **File в†’ Open** and select `src/register_analyzer.asm`.

### Build and run

1. **Build в†’ Build** (Ctrl+F9) вЂ” assembles and links the program.
2. **Build в†’ Run** (F9) вЂ” runs it. The program has no output and finishes with exit code 0.

### Debug

1. Click on the left side of a line number to set a breakpoint (for example on each `mov [..._result], ...` line).
2. Choose **Debug в†’ Debug** (F5).
3. Open **Debug в†’ Show Registers** (Ctrl+R) to see RAX, RIP, RSP, EFLAGS.
4. Open **Debug в†’ Show Memory** (Ctrl+M) and add variables, for example `and_result`, with the right size (`b` for 1 byte, `w` for 2 bytes, `q` for 8 bytes).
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

This assignment helped me understand that registers are not separate boxes with different names. AL, AX, EAX and RAX are all the same physical register, just seen in different sizes. The most surprising thing for me was that writing to EAX clears the upper half of RAX, but writing to AX or AL does not. At first I thought it was a mistake in the debugger, but later I learned that it is a design decision of x86-64 to make the CPU faster. I also understood how addressing modes give us many ways to reach memory: a simple label for one variable, a register with an address for pointers, and the base + index Г— scale + displacement form for arrays. The scale is very important вЂ” if I forget to multiply the index by 8 for `dq` elements, I read the wrong bytes.

Processor flags are important because the CPU uses them to make decisions: every `if` and every loop in a high-level language becomes a compare and a conditional jump that reads the flags. The experiments showed me that the CPU does not know if a number is signed or unsigned; it sets both CF and OF, and the programmer must choose the right one. Bitwise operations are useful in real programs, for example for masks, permission bits, hardware registers, network protocols, fast multiplication with shifts and simple encryption with XOR. The main challenges were checking the flags at the right moment (any arithmetic instruction after the experiment would overwrite them, so I put breakpoints on the next `mov`), and making the memory addresses work in 64-bit mode вЂ” I had to use `default rel` and `lea` so that the program links correctly in SASM.
