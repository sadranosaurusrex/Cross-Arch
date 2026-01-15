section .data
    fmt_in: db "%ld %ld %ld", 0
    fmt_out_int: db "%ld", 10, 0
    fmt_out_str: db "%s", 10, 0
    true: db "TRUE", 0
    false: db "FALSE", 0

section .bss
    _id: resq 1
    a1: resq 1
    a2: resq 1

section .text
    global main
    extern printf
    extern scanf

main:
    push rbp 
    mov rbp, rsp

    sub rsp, 16
    lea rdi, [rel fmt_in]
    lea rsi, [rel _id]
    lea rdx, [rel a1]
    lea rcx, [rel a2]
    xor eax, eax
    call scanf
    ; add rsp, 16

    mov rax, [_id]
    cmp rax, 0
    je or_op
    cmp rax, 1
    je and_op
    cmp rax, 2
    je add_op
    
    lea rsi, [true]
    call print_str

exit_program:
    add rsp, 16
    mov rsp, rbp
    pop rbp
    ret

or_op:
    mov rbx, [a1]
    mov rcx, [a2]
    or rbx, rcx 
    mov rsi, rbx 
    call print_int

and_op: 
    mov rbx, [a1]
    mov rcx, [a2]
    and rbx, rcx 
    mov rsi, rbx 
    call print_int

add_op:
    mov rbx, [a1]
    mov rcx, [a2]
    add rbx, rcx 
    mov rsi, rbx 
    call print_int

    
print_int:
    ; sub rsp, 16
    lea rdi, [fmt_out_int]
    xor eax, eax
    call printf
    ; add rsp, 16
    jmp exit_program

print_str: 
    ; sub rsp, 16
    lea rdi, [fmt_out_str]
    xor eax, eax
    call printf
    ; add rsp, 16
    jmp exit_program