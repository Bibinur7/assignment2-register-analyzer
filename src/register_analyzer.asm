default rel

section .data
    value_a         dq 100
    value_b         dq 250
    value_c         dq 500
    byte_data       db 0x3A
    word_data       dw 0x1234

    numbers         dq 10, 20, 30, 40, 50

    bit_a           db 0x3C
    bit_b           db 0x0F

section .bss
    direct_result   resq 1
    indirect_result resq 1
    indexed_result  resq 1
    second_element  resq 1
    third_element   resq 1
    fifth_element   resq 1

    zf_result       resq 1
    cf_sf_result    resw 1
    of_result       resb 1

    and_result      resb 1
    or_result       resb 1
    xor_result      resb 1
    not_result      resb 1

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

register_immediate:
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

direct_addressing:
    mov rax, [numbers]
    mov [direct_result], rax

register_indirect:
    lea rbx, [numbers]
    mov rax, [rbx]
    mov [indirect_result], rax

based_indexed:
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [indexed_result], rax

displacement_indexed:
    mov rax, [rbx + 8]
    mov [second_element], rax

    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]
    mov [third_element], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8 + 16]
    mov [fifth_element], rax

zero_flag:
    mov rax, 25
    sub rax, 25
    mov [zf_result], rax

carry_sign_flags:
    mov ax, 3
    sub ax, 5
    mov [cf_sf_result], ax

overflow_flag:
    mov eax, 0
    mov al, 127
    add al, 1
    mov [of_result], al

bitwise_and:
    mov eax, 0
    mov al, [bit_a]
    and al, [bit_b]
    mov [and_result], al

bitwise_or:
    mov al, [bit_a]
    or al, [bit_b]
    mov [or_result], al

bitwise_xor:
    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_result], al

bitwise_not:
    mov al, [bit_a]
    not al
    mov [not_result], al

finish:
    pop rbx
    xor eax, eax
    ret
