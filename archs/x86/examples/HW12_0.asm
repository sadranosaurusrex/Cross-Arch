section .data
    fmt_scan_two    db "%lld %lld", 0
    fmt_scan_one    db "%lld", 0
    fmt_scan_str    db "%s", 0
    fmt_out_num     db "%lld", 0
    fmt_out_space   db " ", 0
    fmt_newline     db 10, 0

    str_reverse     db "reverse", 0
    str_sort        db "sort", 0
    str_min         db "min", 0
    str_print       db "print", 0

section .bss
    n           resq 1
    m           resq 1
    array       resq 200    ; Hard limit of 200
    cmd_buf     resb 64
    a1          resq 1
    a2          resq 1

section .text
    global main
    extern printf, scanf, strcmp, putchar

main:
    push rbp
    mov rbp, rsp

    ; 1. Read N and M
    lea rdi, [fmt_scan_two]
    lea rsi, [n]
    lea rdx, [m]
    xor rax, rax
    call scanf

    ; --- Bounds Safety: Cap N at 200 ---
    cmp qword [n], 200
    jle .n_ok
    mov qword [n], 200
.n_ok:

    ; 2. Read N integers
    xor r12, r12            ; Use r12 (callee-saved) as index
.input_loop:
    cmp r12, [n]
    jge .input_done
    
    lea rdi, [fmt_scan_one]
    lea rsi, [array + r12*8]
    xor rax, rax
    call scanf
    
    inc r12
    jmp .input_loop

.input_done:
    mov rbx, [m]            ; RBX = loop counter

.cmd_loop:
    cmp rbx, 0
    jle .exit_program

    ; Read command string
    lea rdi, [fmt_scan_str]
    lea rsi, [cmd_buf]
    xor rax, rax
    call scanf

    ; Read indices
    lea rdi, [fmt_scan_two]
    lea rsi, [a1]
    lea rdx, [a2]
    xor rax, rax
    call scanf

    ; --- Dispatch (Logic remains same, but safer) ---
    lea rdi, [cmd_buf]
    lea rsi, [str_reverse]
    call strcmp
    test eax, eax
    jz .call_reverse

    lea rdi, [cmd_buf]
    lea rsi, [str_sort]
    call strcmp
    test eax, eax
    jz .call_sort

    lea rdi, [cmd_buf]
    lea rsi, [str_min]
    call strcmp
    test eax, eax
    jz .call_min

    lea rdi, [cmd_buf]
    lea rsi, [str_print]
    call strcmp
    test eax, eax
    jz .call_print
    jmp .next_cmd

.call_reverse:
    mov rdi, [a1]
    mov rsi, [a2]
    call reverse_segment
    jmp .next_cmd

.call_sort:
    mov rdi, [a1]
    mov rsi, [a2]
    call bubble_sort
    jmp .next_cmd

.call_min:
    mov rdi, [a1]
    mov rsi, [a2]
    call find_min
    mov rsi, rax
    lea rdi, [fmt_out_num]
    xor rax, rax
    call printf
    mov rdi, 10
    call putchar
    jmp .next_cmd

.call_print:
    call print_segment
    jmp .next_cmd

.next_cmd:
    dec rbx
    jmp .cmd_loop

.exit_program:
    xor rax, rax
    leave
    ret

; -----------------------------------------------------------------------------
; Logic Subroutines
; -----------------------------------------------------------------------------

reverse_segment:
    mov rax, rdi
    mov rdx, rsi
    cmp rax, rdx
    jge .ret
.loop:
    mov rcx, [array + rax*8]
    mov r8,  [array + rdx*8]
    mov [array + rax*8], r8
    mov [array + rdx*8], rcx
    inc rax
    dec rdx
    cmp rax, rdx
    jl .loop
.ret:
    ret

find_min:
    mov rax, [array + rdi*8]
    mov rcx, rdi
.loop:
    cmp rcx, rsi
    jg .ret
    mov rdx, [array + rcx*8]
    cmp rdx, rax
    cmovl rax, rdx          ; Conditional move (very safe)
    inc rcx
    jmp .loop
.ret:
    ret

bubble_sort:
    ; Selection sort implementation
    mov r8, rdi             ; i
.outer:
    cmp r8, rsi
    jge .ret
    mov r9, r8              ; min_idx = i
    mov r10, r8
    inc r10                 ; j = i + 1
.inner:
    cmp r10, rsi
    jg .swap
    mov rax, [array + r9*8]
    mov rdx, [array + r10*8]
    cmp rdx, rax
    cmovl r9, r10           ; if array[j] < array[min_idx], min_idx = j
    inc r10
    jmp .inner
.swap:
    mov rax, [array + r8*8]
    mov rdx, [array + r9*8]
    mov [array + r8*8], rdx
    mov [array + r9*8], rax
    inc r8
    jmp .outer
.ret:
    ret

print_segment:
    push rbx
    push r12
    sub rsp, 8              ; Alignment

    mov rbx, [a1]
    mov r12, [a2]
.loop:
    cmp rbx, r12
    jg .done
    lea rdi, [fmt_out_num]
    mov rsi, [array + rbx*8]
    xor rax, rax
    call printf
    cmp rbx, r12
    je .no_sp
    mov rdi, ' '
    call putchar
.no_sp:
    inc rbx
    jmp .loop
.done:
    mov rdi, 10
    call putchar
    add rsp, 8
    pop r12
    pop rbx
    ret