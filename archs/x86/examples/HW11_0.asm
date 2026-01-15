; -----------------------------------------------------------------------------
; HW11: Fixed version with proper stack alignment
; -----------------------------------------------------------------------------

extern printf
extern scanf


section .data
    count_prompt db "How many times? ", 0
    count_fmt    db "%ld", 0
    prompt_msg   db "Enter three integers: ", 0
    scan_fmt     db "%ld %ld %ld", 0
    result_msg   db "You entered: %ld, %ld, %ld", 10, 0
    fmt_result   db 10, "%ld", 10, 0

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
    
    ; Ask for loop count
    ; lea rdi, [count_prompt]
    ; xor eax, eax        ; Use 32-bit xor to clear entire rax
    ; call printf

    ; Read loop count
    lea rdi, [count_fmt]
    lea rsi, [loop_count]
    xor eax, eax
    call scanf
    
    ; Check if scanf succeeded
    ; cmp eax, 1
    ; jl exit_program

main_loop:
    ; Display prompt
    ; lea rdi, [prompt_msg]
    ; xor eax, eax
    ; call printf

    ; Read three integers
    ; IMPORTANT: The arguments for scanf go in RDI, RSI, RDX, RCX, R8, R9
    ; But we need to pass ADDRESSES, not values!
    lea rdi, [scan_fmt]
    lea rsi, [input_num]
    lea rdx, [input_num + 8]
    lea rcx, [input_num + 16]
    xor eax, eax                ; AL = 0 (no vector arguments for scanf)
    call scanf
    
    ; Check if we read 3 values
    ; cmp eax, 3
    ; jl exit_program

    ; Check operation type
    mov rax, [input_num]
    
    ; Jump table implementation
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
    jmp after_check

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
    mov rax, [input_num + 8]
    cqo                     ; Sign-extend RAX into RDX:RAX
    mov rcx, [input_num + 16] ; Use RCX instead of RBX
    test rcx, rcx
    jz division_zero       ; Avoid division by zero
    idiv rcx
    jmp after_check
    
division_zero:
    mov rax, 0             ; Return 0 on division by zero
    jmp after_check

power_operation:
    mov rbx, [input_num + 8]   ; Base
    mov rcx, [input_num + 16]  ; Exponent
    mov rax, 1                 ; Result = 1
    
    test rcx, rcx
    jz after_check             ; If exponent is 0, result is 1
    
    test rcx, rcx
    js power_zero              ; If negative, return 0
    
power_loop:
    imul rax, rbx
    dec rcx
    jnz power_loop
    jmp after_check

power_zero:
    mov rax, 0
    jmp after_check

after_check:
    ; Print result - IMPORTANT: printf uses RAX for vector count
    lea rdi, [fmt_result]
    mov rsi, rax
    xor eax, eax        ; No vector arguments for printf
    call printf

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