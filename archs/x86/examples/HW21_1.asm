section .data
    fmt_in: db " %ld %ld %ld", 0
    fmt_out_int: db "%ld", 10, 0
    fmt_out_str: db "%s", 10, 0
    true: db "TRUE", 0, 0
    false: db "FALSE", 0

section .bss
    _id: resq 1
    a1: resq 1
    a2: resq 1
    ; TorF: resq 1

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
    push rbx
    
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

    ; Mul operation lower byte
    mov rbx, [a1]
    mov rcx, [a2]
    xor rax, rax
    ; xor rdx, rdx
    mov rax, 1
    mul rbx
    mul rcx
    ; push rdx ;last 64 bits
    push rax ;first 64 bits
    mov rax, [_id]
    sub rax, 3
    shr rax, 63
    push rax
    mov rax, [_id]
    sub rax, 3
    imul rax, -1
    shr rax, 63
    pop rcx
    add rax, rcx
    sub rax, 1
    pop rbx
    and rbx, rax
    pop rcx
    add rbx, rcx     
    push rbx
    
    ; Mul operation upper byte
    mov rbx, [a1]
    mov rcx, [a2]
    xor rax, rax
    xor rdx, rdx
    mov rax, 1
    mul rbx
    mul rcx
    push rdx ;last 64 bits
    ; push rax ;first 64 bits
    mov rax, [_id]
    sub rax, 4
    shr rax, 63
    push rax
    mov rax, [_id]
    sub rax, 4
    imul rax, -1
    shr rax, 63
    pop rcx
    add rax, rcx
    sub rax, 1
    pop rbx
    and rbx, rax
    pop rcx
    add rbx, rcx     
    push rbx

    ; a1 > a2
    mov rbx, [a1]
    mov rcx, [a2]
    sub rcx, rbx
    shr rcx, 63
    sub rcx, 1
    mov rbx, rcx
    and rcx, false
    not rbx
    and rbx, true
    add rbx, rcx
    mov rax, [_id]
    sub rax, 5
    shr rax, 63
    push rax
    mov rax, [_id]
    sub rax, 5
    imul rax, -1
    shr rax, 63
    pop rcx
    add rax, rcx
    sub rax, 1
    and rbx, rax
    pop rcx
    add rbx, rcx     
    push rbx

    ; Choosing the print method
    ; fmt_out if id < 5
    mov rax, [_id]
    sub rax, 5
    shr rax, 63
    sub rax, 1
    lea rbx, [fmt_out_str]
    and rbx, rax
    ; fmt_out if id > 4
    not rax
    lea rcx, [fmt_out_int]
    and rcx, rax
    add rbx, rcx
    ; not rax
    ; and rax, true
    ; pop rcx
    ; add rax, rcx
    ; push rax
    ;Printing whether integer or string
    pop qword rdx
    lea rsi, [rdx]
    mov rdi, rbx
    xor eax, eax
    call printf
    ; exiting the programme
    xor rax, rax
    add rsp, 16
    mov rsp, rbp
    pop rbp
    ret

