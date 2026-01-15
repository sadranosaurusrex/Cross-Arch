; -----------------------------------------------------------------------------
; HW11: Receive an integer from user using C libraries
; Student ID: 403106668
; Mode: Nasm-GCC (Links with libc)
; Demonstrates:
; - Using scanf to read an integer
; - Using printf to display it
; -----------------------------------------------------------------------------

extern printf
extern scanf

section .data
    count_prompt db "How many times? ", 0
    count_fmt    db "%ld", 0
    prompt_msg   db "Enter three integers: ", 0
    scan_fmt     db "%ld %ld %ld", 0
    fmt_result   db 10, "%ld", 10, 0
    error_msg    db 10, "Error", 10, 0    ; <-- ADD THIS LINE

section .bss
    loop_count   resq 1
    input_num    resq 3

section .text
default rel
global main

main:
    ; PROLOGUE - Standard stack frame
    push rbp
    mov rbp, rsp
    
    ; IMPORTANT: Reserve space AND align stack
    sub rsp, 32        ; Allocate 32 bytes (16-byte aligned)
    ; and rsp, -16             ; Force 16-byte alignment

    ; Read loop count
    lea rdi, [count_fmt]
    lea rsi, [loop_count]
    xor eax, eax
    call scanf
    ; dec dword [loop_count]  ; Adjust for zero-based loop

main_loop:
    ; Read three integers
    lea rdi, [scan_fmt]
    lea rsi, [input_num]
    lea rdx, [input_num + 8]
    lea rcx, [input_num + 16]
    xor eax, eax                ; AL = 0 (no vector arguments for scanf)
    call scanf

    ; Check the first input to decide the operation
    mov rax, [input_num]
    cmp rax, 0
    je summation
    cmp rax, 1
    je substraction
    cmp rax, 2
    je logical_and
    cmp rax, 3
    je logical_or
    cmp rax, 4
    je multiplication
    cmp rax, 5
    je division
    cmp rax, 6
    je power_operation

    ; Default: just use the first number
    jmp after_check ; not sure if this is a good idea

after_check:
    ; Print the result
    lea rdi, [fmt_result]
    mov rsi, rax
    xor eax, eax
    call printf

print_done:                     ; <-- ADD THIS LABEL
    ; Decrement counter and check
    dec qword [loop_count]
    cmp qword [loop_count], 0
    jg main_loop

exit_program:
    ; EPILOGUE - Restore stack
    mov rsp, rbp
    pop rbp
    
    xor eax, eax        ; Return 0 (success)
    ret

summation:
    mov rax, [input_num + 8]
    add rax, [input_num + 16]
    jmp after_check

substraction:
    mov rax, [input_num + 8]
    sub rax, [input_num + 16]
    jmp after_check

logical_and:
    mov rax, [input_num + 8]
    and rax, [input_num + 16]
    jmp after_check

logical_or:
    mov rax, [input_num + 8]
    or rax, [input_num + 16]
    jmp after_check
    
multiplication:
    mov rax, [input_num + 8]
    imul rax, [input_num + 16]
    jmp after_check

division:
    ; Check for division by zero
    mov rcx, [input_num + 16]  ; Get divisor
    test rcx, rcx              ; Check if divisor is zero
    jz division_by_zero        ; Jump to error handler if zero
    
    ; Perform division
    mov rax, [input_num + 8]   ; Get dividend
    cqo                        ; Sign-extend RAX into RDX:RAX
    idiv rcx                   ; Divide RDX:RAX by RCX
    ; Now RAX = quotient, RDX = remainder
    
    ; Check if floor adjustment is needed
    ; Floor division: round toward negative infinity
    test rdx, rdx              ; Check if remainder is zero
    jz after_check             ; If remainder is zero, quotient is correct
    
    ; Check if signs differ (need floor adjustment)
    ; If (dividend < 0) != (divisor < 0) and remainder != 0
    mov r8, [input_num + 8]    ; Get dividend again for sign check
    mov r9, rcx                ; Get divisor again for sign check
    
    ; Check if signs differ using XOR
    xor r8, r9                 ; XOR the two numbers
    test r8, r8                ; Check the sign bit
    jns after_check            ; If sign bit is 0 (same signs), no adjustment
    
    ; Signs differ and remainder != 0, adjust for floor division
    dec rax                    ; Quotient = quotient - 1
    jmp after_check

division_by_zero:
    ; Print "Error" message instead of normal result
    lea rdi, [error_msg]
    xor eax, eax
    call printf
    ; Jump to print_done to skip the normal result printing
    jmp print_done              ; <-- SKIP THE RESULT PRINTING

power_operation:
    mov rbx, [input_num + 8]   ; Base (64-bit)
    mov rcx, [input_num + 16]  ; Exponent (64-bit)
    mov rax, 1                 ; Result = 1 (64-bit)
    
    test rcx, rcx              ; Check if exponent is 0
    jz after_check              ; If 0, result is 1
    
power_loop:
    imul rax, rbx              ; Result *= base (64-bit multiply)
    dec rcx                    ; Exponent--
    jnz power_loop             ; Continue if exponent > 0
    jmp after_check            ; when done, continue to after_check