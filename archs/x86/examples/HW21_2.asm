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
    or  rbx, rcx 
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
    ; pop rcx
    ; add rbx, rcx     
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
    mov rax, rbx
    shr rax, 63
    sub rax, 1
    mov rsi, rax
    not rax
    mov rcx, [a2]
    mov rdx, rcx
    shr rdx, 63
    sub rdx, 1
    and rax, rdx
    not rdx
    and rdx, rsi
    sub rcx, rbx
    shr rcx, 63
    sub rcx, 1
    not rdx
    and rcx, rdx
    or rcx, rax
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
    ; -9223372036854775807

    ; a1 >= a2
    mov rcx, [a1]
    mov rax, rcx
    shr rax, 63
    sub rax, 1
    mov rsi, rax
    not rax
    mov rbx, [a2]
    mov rdx, rbx
    shr rdx, 63
    sub rdx, 1
    and rax, rdx
    not rdx
    and rdx, rsi
    sub rcx, rbx
    shr rcx, 63
    sub rcx, 1
    not rax
    and rcx, rax
    or rcx, rdx
    mov rbx, rcx
    and rcx, true
    not rbx
    and rbx, false
    add rbx, rcx
    mov rax, [_id]
    sub rax, 6
    shr rax, 63
    push rax
    mov rax, [_id]
    sub rax, 6
    imul rax, -1
    shr rax, 63
    pop rcx
    add rax, rcx
    sub rax, 1
    and rbx, rax
    pop rcx
    add rbx, rcx     
    push rbx

    ; a1 < a2 unsigned
    mov rcx, [a1]
    mov rax, rcx
    sal rax, 63
    sar rax, 63
    mov rbx, [a2]
    mov rdx, rbx
    sal rdx, 63
    sar rdx, 63
    sub rax, rdx 
    shr rax, 63 ; keep sign of substraction of lower bits
    shr rcx, 1
    shr rbx, 1
    sub rcx, rbx
    sub rcx, rax
    shr rcx, 63
    sub rcx, 1
    mov rbx, rcx
    and rcx, false
    not rbx
    and rbx, true
    add rbx, rcx
    mov rax, [_id]
    sub rax, 7
    shr rax, 63
    push rax
    mov rax, [_id]
    sub rax, 7
    imul rax, -1
    shr rax, 63
    pop rcx
    add rax, rcx
    sub rax, 1
    and rbx, rax
    pop rcx
    add rbx, rcx     
    push rbx

    ; a1 <= a2 unsigned
    mov rbx, [a1]
    mov rax, rbx
    sal rax, 63
    sar rax, 63
    mov rcx, [a2]
    mov rdx, rcx
    sal rdx, 63
    sar rdx, 63
    sub rax, rdx 
    shr rax, 63 ; keep sign of substraction of lower bits
    shr rcx, 1
    shr rbx, 1
    sub rcx, rbx
    sub rcx, rax
    shr rcx, 63
    sub rcx, 1
    mov rbx, rcx
    and rcx, true
    not rbx
    and rbx, false
    add rbx, rcx
    mov rax, [_id]
    sub rax, 8
    shr rax, 63
    push rax
    mov rax, [_id]
    sub rax, 8
    imul rax, -1
    shr rax, 63
    pop rcx
    add rax, rcx
    sub rax, 1
    and rbx, rax
    pop rcx
    add rbx, rcx     
    push rbx

    ; over flow check
    mov rbx, [a1] ; when both are negative
    mov rcx, [a2]
        mov rax, rbx
        mov rdx, rcx
        shr rax, 63
        shr rdx, 63
    add rbx, rcx
    shr rbx, 63
    mov rcx, rbx
    not rbx
    and rbx, rax
    and rbx, rdx
    not rax
    not rdx
    and rcx, rax
    and rcx, rdx
    or  rbx, rcx
    dec rbx
    mov rcx, rbx
    not rbx
    and rbx, true
    and rcx, false
    add rbx, rcx
    mov rsi, rbx
    
    mov rax, [_id]
    sub rax, 9
    shr rax, 63
    push rax
    mov rax, [_id]
    sub rax, 9
    imul rax, -1
    shr rax, 63
    pop rcx
    add rax, rcx
    sub rax, 1
    and rbx, rax
    pop rcx
    add rbx, rcx     
    push rbx
    ; 18446744073709551616

    ; Choosing the print method
    ; fmt_out if id < 5
    mov rax, [_id]
    sub rax, 5
    shr rax, 63
    sub rax, 1
    lea rbx, [fmt_out_str]
    ; lea rbx, [fmt_out_int] 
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

