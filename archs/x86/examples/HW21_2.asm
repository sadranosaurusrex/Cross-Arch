section .data
    fmt_in: db " %ld %ld %ld", 0
    fmt_out_int: db "%ld", 10, 0
    ; fmt_out_str: db "%s", 10, 0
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

    ; Or operation
    mov rbx, [a1]
    mov rcx, [a2]
    or rbx, rcx 
    mov rax, [_id]
    imul rax, -1
    mov rcx, 8000000000000000h
    div rcx
    ; push rax
    sub rax, 1
    and rbx, rax       
    push rbx

    ; And operation
    mov rbx, [a1]
    mov rcx, [a2]
    and rbx, rcx 
    mov rax, [_id]
    sub rax, 1
    shr rax, 63
    push rax
    mov rax, [_id]
    sub rax, 1
    imul rax, -1
    shr rax, 63
    pop rcx
    add rax, rcx
    sub rax, 1
    ; push rax
    and rbx, rax
    pop rcx
    add rbx, rcx     
    push rbx0
    
    ; Add operation
    mov rbx, [a1]
    mov rcx, [a2]
    add rbx, rcx 
    mov rax, [_id]
    sub rax, 2
    shr rax, 63
    push rax
    mov rax, [_id]
    sub rax, 2
    imul rax, -1
    shr rax, 63
    pop rcx
    add rax, rcx
    sub rax, 1
    and rbx, rax
    pop rcx
    add rbx, rcx     
    push rbx

    ;Printing if integer
    ; add rsp, 8
    print_int:
    pop rsi
    lea rdi, [fmt_out_int]
    xor eax, eax
    call printf

    add rsp, 16
    mov rsp, rbp
    pop rbp
    ret

