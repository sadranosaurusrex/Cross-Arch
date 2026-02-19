; filepath: d:\Sharif\ساختار\AHMZ\archs\x86\examples\HW22_0.asm
; DECIMAL WORLD - x86-64 Assembly Solution (NASM)
; Fixed Scope Version with Zero Cleanup

section .data
    fmt_count   db "%lld", 0
    fmt_dbl     db "%lf", 0
    fmt_str     db "%s", 0
    fmt_idx     db "%lld", 0
    fmt_out     db "%.3f", 0
    str_space   db " ", 0
    str_nl      db 10, 0

    cmd_exit    db "exit", 0
    cmd_neg     db "neg", 0
    cmd_pow     db "pow", 0
    cmd_zero    db "zero", 0
    cmd_round   db "round", 0
    cmd_print   db "print", 0
    cmd_maxc    db "maxc", 0
    cmd_lowa    db "lowa", 0
    cmd_sorta   db "sorta", 0
    cmd_sortd   db "sortd", 0
    cmd_max     db "max", 0
    cmd_min     db "min", 0
    cmd_low     db "low", 0
    cmd_high    db "high", 0

    mask_abs    dq 0x7FFFFFFFFFFFFFFF
    mask_sign   dq 0x8000000000000000
    threshold   dq 0x3F50624DD2F1A9FC ; 0.001

section .bss
    n           resq 1
    arr         resq 10000
    cmd_buf     resb 64
    idx_i       resq 1
    idx_j       resq 1

section .text
    global main
    extern printf, scanf, strcmp

main:
    push rbp
    mov rbp, rsp
    sub rsp, 16

    lea rdi, [fmt_count]
    lea rsi, [n]
    xor eax, eax
    call scanf

    xor r12, r12
.input_loop:
    cmp r12, [n]
    jge .cmd_start
    lea rdi, [fmt_dbl]
    lea rsi, [arr + r12*8]
    xor eax, eax
    call scanf
    inc r12
    jmp .input_loop

.cmd_start:
    lea rdi, [fmt_str]
    lea rsi, [cmd_buf]
    xor eax, eax
    call scanf

    cmp eax, 0
    jle .exit_prog

    lea rdi, [cmd_buf]
    lea rsi, [cmd_exit]
    call strcmp
    test eax, eax
    jz .exit_prog

    lea rdi, [cmd_buf]
    lea rsi, [cmd_neg]
    call strcmp
    test eax, eax
    jz .do_neg

    lea rdi, [cmd_buf]
    lea rsi, [cmd_pow]
    call strcmp
    test eax, eax
    jz .do_pow

    lea rdi, [cmd_buf]
    lea rsi, [cmd_zero]
    call strcmp
    test eax, eax
    jz .do_zero

    lea rdi, [cmd_buf]
    lea rsi, [cmd_round]
    call strcmp
    test eax, eax
    jz .do_round

    lea rdi, [fmt_idx]
    lea rsi, [idx_i]
    xor eax, eax
    call scanf
    
    lea rdi, [fmt_idx]
    lea rsi, [idx_j]
    xor eax, eax
    call scanf

    lea rdi, [cmd_buf]
    lea rsi, [cmd_print]
    call strcmp
    test eax, eax
    jz .do_print

    lea rdi, [cmd_buf]
    lea rsi, [cmd_maxc]
    call strcmp
    test eax, eax
    jz .do_maxc

    lea rdi, [cmd_buf]
    lea rsi, [cmd_lowa]
    call strcmp
    test eax, eax
    jz .do_lowa

    lea rdi, [cmd_buf]
    lea rsi, [cmd_sorta]
    call strcmp
    test eax, eax
    jz .do_sorta

    lea rdi, [cmd_buf]
    lea rsi, [cmd_sortd]
    call strcmp
    test eax, eax
    jz .do_sortd

    lea rdi, [cmd_buf]
    lea rsi, [cmd_max]
    call strcmp
    test eax, eax
    jz .do_max

    lea rdi, [cmd_buf]
    lea rsi, [cmd_min]
    call strcmp
    test eax, eax
    jz .do_min
    
    lea rdi, [cmd_buf]
    lea rsi, [cmd_low]
    call strcmp
    test eax, eax
    jz .do_low
    
    lea rdi, [cmd_buf]
    lea rsi, [cmd_high]
    call strcmp
    test eax, eax
    jz .do_high

    jmp .cmd_start

.exit_prog:
    xor eax, eax
    leave
    ret

.do_neg:
    call read_one_idx
    mov rbx, [idx_i]
    movsd xmm0, [arr + rbx*8]
    mov rax, [mask_sign]
    movq xmm1, rax
    xorpd xmm0, xmm1
    movsd [arr + rbx*8], xmm0
    jmp .cmd_start

.do_pow:
    call read_one_idx
    mov rbx, [idx_i]
    movsd xmm0, [arr + rbx*8]
    mulsd xmm0, xmm0
    movsd [arr + rbx*8], xmm0
    jmp .cmd_start

.do_zero:
    call read_one_idx
    mov rbx, [idx_i]
    xorpd xmm0, xmm0
    movsd [arr + rbx*8], xmm0
    jmp .cmd_start

.do_round:
    call read_one_idx
    mov rbx, [idx_i]
    movsd xmm0, [arr + rbx*8]
    roundsd xmm0, xmm0, 00b
    movsd [arr + rbx*8], xmm0
    jmp .cmd_start

.do_print:
    mov r12, [idx_i]
.print_loop:
    cmp r12, [idx_j]
    jg .print_done

    movsd xmm0, [arr + r12*8]
    call clean_zero
    movsd [arr + r12*8], xmm0

    lea rdi, [fmt_out]
    mov al, 1
    call printf

    cmp r12, [idx_j]
    jl .p_space
    jmp .p_nl
.p_space:
    lea rdi, [str_space]
    xor eax, eax
    call printf
    jmp .p_next
.p_nl:
    lea rdi, [str_nl]
    xor eax, eax
    call printf
.p_next:
    inc r12
    jmp .print_loop
.print_done:
    jmp .cmd_start

.do_maxc:
    mov r12, [idx_i]
    movsd xmm0, [arr + r12*8]
    mov r13, r12
    inc r13
.maxc_search:
    cmp r13, [idx_j]
    jg .maxc_apply
    movsd xmm1, [arr + r13*8]
    ucomisd xmm1, xmm0
    jbe .maxc_skip
    movsd xmm0, xmm1
.maxc_skip:
    inc r13
    jmp .maxc_search
.maxc_apply:
    mov r12, [idx_i]
.maxc_fill:
    cmp r12, [idx_j]
    jg .cmd_start
    movsd [arr + r12*8], xmm0
    inc r12
    jmp .maxc_fill

.do_lowa:
    mov r12, [idx_i]
    movsd xmm0, [arr + r12*8]
    movapd xmm2, xmm0
    mov rax, [mask_abs]
    movq xmm3, rax
    andpd xmm2, xmm3

    mov r13, r12
    inc r13
.lowa_search:
    cmp r13, [idx_j]
    jg .lowa_apply
    movsd xmm1, [arr + r13*8]
    movapd xmm4, xmm1
    andpd xmm4, xmm3
    ucomisd xmm4, xmm2
    jae .lowa_skip
    movsd xmm0, xmm1
    movapd xmm2, xmm4
.lowa_skip:
    inc r13
    jmp .lowa_search
.lowa_apply:
    mov r12, [idx_i]
.lowa_fill:
    cmp r12, [idx_j]
    jg .cmd_start
    movsd [arr + r12*8], xmm0
    inc r12
    jmp .lowa_fill

.do_sorta:
    mov r12, [idx_i]
    mov r14, [idx_j]
.sorta_outer:
    cmp r12, r14
    jge .cmd_start
    mov r13, [idx_i]
.sorta_inner:
    cmp r13, r14
    jge .sorta_outer_next
    movsd xmm0, [arr + r13*8]
    movsd xmm1, [arr + r13*8 + 8]
    ucomisd xmm0, xmm1
    jbe .sorta_noswap
    movsd [arr + r13*8], xmm1
    movsd [arr + r13*8 + 8], xmm0
.sorta_noswap:
    inc r13
    jmp .sorta_inner
.sorta_outer_next:
    inc r12
    jmp .sorta_outer

.do_sortd:
    mov r12, [idx_i]
    mov r14, [idx_j]
.sortd_outer:
    cmp r12, r14
    jge .cmd_start
    mov r13, [idx_i]
.sortd_inner:
    cmp r13, r14
    jge .sortd_outer_next
    movsd xmm0, [arr + r13*8]
    movsd xmm1, [arr + r13*8 + 8]
    ucomisd xmm0, xmm1
    jae .sortd_noswap
    movsd [arr + r13*8], xmm1
    movsd [arr + r13*8 + 8], xmm0
.sortd_noswap:
    inc r13
    jmp .sortd_inner
.sortd_outer_next:
    inc r12
    jmp .sortd_outer

.do_max:
    mov r12, [idx_i]
    movsd xmm0, [arr + r12*8]
    mov r13, r12
    inc r13
.max_loop:
    cmp r13, [idx_j]
    jg .max_found
    movsd xmm1, [arr + r13*8]
    ucomisd xmm1, xmm0
    jbe .max_nxt
    movsd xmm0, xmm1
.max_nxt:
    inc r13
    jmp .max_loop
.max_found:
    call clean_zero
    lea rdi, [fmt_out]
    mov al, 1
    call printf
    lea rdi, [str_nl]
    xor eax, eax
    call printf
    jmp .cmd_start

.do_min:
    mov r12, [idx_i]
    movsd xmm0, [arr + r12*8]
    mov r13, r12
    inc r13
.min_loop:
    cmp r13, [idx_j]
    jg .min_found
    movsd xmm1, [arr + r13*8]
    ucomisd xmm0, xmm1
    jbe .min_nxt
    movsd xmm0, xmm1
.min_nxt:
    inc r13
    jmp .min_loop
.min_found:
    call clean_zero
    lea rdi, [fmt_out]
    mov al, 1
    call printf
    lea rdi, [str_nl]
    xor eax, eax
    call printf
    jmp .cmd_start

.do_low:
    mov r12, [idx_i]
    movsd xmm0, [arr + r12*8]
    movapd xmm2, xmm0
    mov rax, [mask_abs]
    movq xmm3, rax
    andpd xmm2, xmm3
    mov r13, r12
    inc r13
.low_loop:
    cmp r13, [idx_j]
    jg .low_found
    movsd xmm1, [arr + r13*8]
    movapd xmm4, xmm1
    andpd xmm4, xmm3
    ucomisd xmm4, xmm2
    jae .low_nxt
    movsd xmm0, xmm1
    movapd xmm2, xmm4
.low_nxt:
    inc r13
    jmp .low_loop
.low_found:
    call clean_zero
    lea rdi, [fmt_out]
    mov al, 1
    call printf
    lea rdi, [str_nl]
    xor eax, eax
    call printf
    jmp .cmd_start

.do_high:
    mov r12, [idx_i]
    movsd xmm0, [arr + r12*8]
    movapd xmm2, xmm0
    mov rax, [mask_abs]
    movq xmm3, rax
    andpd xmm2, xmm3
    mov r13, r12
    inc r13
.high_loop:
    cmp r13, [idx_j]
    jg .high_found
    movsd xmm1, [arr + r13*8]
    movapd xmm4, xmm1
    andpd xmm4, xmm3
    ucomisd xmm4, xmm2
    jbe .high_nxt
    movsd xmm0, xmm1
    movapd xmm2, xmm4
.high_nxt:
    inc r13
    jmp .high_loop
.high_found:
    call clean_zero
    lea rdi, [fmt_out]
    mov al, 1
    call printf
    lea rdi, [str_nl]
    xor eax, eax
    call printf
    jmp .cmd_start

; Helper function to clean near-zero values
; Input: xmm0 = value
; Output: xmm0 = cleaned value (positive zero if close to 0)
clean_zero:
    sub rsp, 8

    movsd xmm1, [threshold]
    movapd xmm2, xmm0
    movupd xmm3, [mask_abs]     ; ← کلیدی
    andpd xmm2, xmm3

    ucomisd xmm2, xmm1
    jae .done

    pxor xmm0, xmm0             ; +0.0 مطلق

.done:
    add rsp, 8
    ret

read_one_idx:
    sub rsp, 8
    lea rdi, [fmt_idx]
    lea rsi, [idx_i]
    xor eax, eax
    call scanf
    add rsp, 8
    ret