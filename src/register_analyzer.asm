default rel

section .data
    value_a         dq 100
    value_b         dq 250
    value_c         dq 500
    byte_data       db 0x3A
    word_data       dw 0x1234

section .bss

section .text
global main

main:
    mov rbp, rsp
    push rbx

register_assignment:
    mov edx, 0
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al, [byte_data]
    mov dx, [word_data]

rax_experiment:
    mov rax, 0x123456789ABCDEF0
    mov al, 0x55
    mov ax, 0x1122
    mov eax, 0xAABBCCDD

other_registers:
    mov rbx, 0x1122334455667788
    mov bl, 0xAA
    mov bh, 0xBB
    mov rcx, 0x1122334455667788
    mov cx, 0xCCCC
    mov rdx, 0x1122334455667788
    mov edx, 0xDDDDDDDD

finish:
    pop rbx
    xor eax, eax
    ret