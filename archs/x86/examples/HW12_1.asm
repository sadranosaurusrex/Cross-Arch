; -----------------------------------------------------------------------------
; main.asm
; Description: Fixed runtime errors by strictly enforcing 16-byte stack alignment
; Compile: nasm -f elf64 main.asm && gcc -no-pie -o main main.o
; -----------------------------------------------------------------------------

section .data
    fmt_scan_two    db "%lld %lld", 0
    fmt_scan_one    db "%lld", 0
    fmt_scan_str    db "%s ", 0
    fmt_out_num     db "%lld", 0
    fmt_out_space   db " ", 0
    fmt_newline     db 10, 0
    msg_unknown     db "Error: Unknown command", 10, 0

    str_reverse     db "reverse", 0
    str_sort        db "sort", 0
    str_min         db "min", 0
    str_print       db "print", 0

section .bss
    n           resq 1
    m           resq 1
    array       resq 200    ; Max 200 elements
    cmd_buf     resb 64
    a1          resq 1
    a2          resq 1

section .text
    global main
    extern printf
    extern scanf
    extern strcmp

main:
    push rbp
    mov rbp, rsp
    ; Stack is 16-byte aligned here

    ; 1. Read N and M
    lea rdi, [fmt_scan_two]
    lea rsi, [n]
    lea rdx, [m]
    xor rax, rax
    call scanf

    ; 2. Read N integers
    mov rcx, 0
.input_loop:
    cmp rcx, [n]
    jge .input_done
    
    ; Save RCX (8 bytes) -> Stack Misaligned
    push rcx
    ; Align Stack (subtract 8 bytes)
    sub rsp, 8
    
    lea rdi, [fmt_scan_one]
    lea rsi, [array + rcx*8]
    xor rax, rax
    call scanf
    
    ; Restore Stack
    add rsp, 8
    pop rcx
    
    inc rcx
    jmp .input_loop

.input_done:
    mov rbx, [m]            ; RBX is callee-saved, safe across calls

.cmd_loop:
    test rbx, rbx
    jz .exit_program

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

    ; --- Command Dispatch ---
    lea rdi, [cmd_buf]
    lea rsi, [str_reverse]
    call strcmp
    test eax, eax
    jz .do_reverse

    lea rdi, [cmd_buf]
    lea rsi, [str_sort]
    call strcmp
    test eax, eax
    jz .do_sort

    lea rdi, [cmd_buf]
    lea rsi, [str_min]
    call strcmp
    test eax, eax
    jz .do_min

    lea rdi, [cmd_buf]
    lea rsi, [str_print]
    call strcmp
    test eax, eax
    jz .do_print

    ; Error case
    lea rdi, [msg_unknown]
    xor rax, rax
    call printf
    jmp .next_cmd

.do_reverse:
    mov rdi, [a1]
    mov rsi, [a2]
    call reverse_segment
    jmp .next_cmd

.do_sort:
    mov rdi, [a1]
    mov rsi, [a2]
    call bubble_sort
    jmp .next_cmd

.do_min:
    mov rdi, [a1]
    mov rsi, [a2]
    call find_min
    
    ; Print Min Result (RAX)
    mov rsi, rax
    lea rdi, [fmt_out_num]
    xor rax, rax
    call printf
    
    lea rdi, [fmt_newline]
    xor rax, rax
    call printf
    jmp .next_cmd

.do_print:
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
; Logic Functions
; -----------------------------------------------------------------------------

reverse_segment:
    lea rax, [array + rdi*8]
    lea rbx, [array + rsi*8]
.rev_loop:
    cmp rax, rbx
    jge .rev_ret
    mov rcx, [rax]
    mov rdx, [rbx]
    mov [rax], rdx
    mov [rbx], rcx
    add rax, 8
    sub rbx, 8
    jmp .rev_loop
.rev_ret:
    ret

find_min:
    mov rcx, rdi
    mov rax, [array + rdi*8]
    inc rcx
.min_loop:
    cmp rcx, rsi
    jg .min_ret
    mov rdx, [array + rcx*8]
    cmp rdx, rax
    jge .skip_min
    mov rax, rdx
.skip_min:
    inc rcx
    jmp .min_loop
.min_ret:
    ret

bubble_sort:
    cmp rdi, rsi
    jge .sort_ret
    mov rcx, rdi
.outer:
    cmp rcx, rsi
    jge .sort_ret
    mov r8, rcx             ; min_idx
    mov r9, [array + rcx*8] ; min_val
    mov rdx, rcx
    inc rdx
.inner:
    cmp rdx, rsi
    jg .swap
    mov r10, [array + rdx*8]
    cmp r10, r9
    jge .inner_next
    mov r8, rdx
    mov r9, r10
.inner_next:
    inc rdx
    jmp .inner
.swap:
    cmp r8, rcx
    je .outer_next
    mov rax, [array + rcx*8]
    mov [array + rcx*8], r9
    mov [array + r8*8], rax
.outer_next:
    inc rcx
    jmp .outer
.sort_ret:
    ret

; -----------------------------------------------------------------------------
; FIX IS HERE: Stack alignment handled for print_segment
; -----------------------------------------------------------------------------
print_segment:
    push rbx
    push r12
    ; Stack is Misaligned here (Return Addr + 8 + 8 = 24 bytes off 16-byte boundary)
    ; We need to subtract 8 to make it 32 (aligned)
    
    sub rsp, 8   ; <--- CRITICAL FIX
    
    mov rbx, [a1]
    mov r12, [a2]

.pr_loop:
    cmp rbx, r12
    jg .pr_done
    
    lea rdi, [fmt_out_num]
    mov rsi, [array + rbx*8]
    xor rax, rax
    call printf
    
    cmp rbx, r12
    je .skip_space
    lea rdi, [fmt_out_space]
    xor rax, rax
    call printf
.skip_space:
    inc rbx
    jmp .pr_loop

.pr_done:
    lea rdi, [fmt_newline]
    xor rax, rax
    call printf
    
    add rsp, 8   ; <--- CRITICAL RESTORE
    pop r12
    pop rbx
    ret