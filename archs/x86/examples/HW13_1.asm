; -----------------------------------------------------------------------------
; File: solution.asm
; Description: Standalone x86_64 NASM program (No libc)
; FIXED: Added bounds checking to input to prevent Segmentation Faults.
; FIXED: Added edge case check for INT_MIN / -1 to prevent Floating Point Exceptions.
; -----------------------------------------------------------------------------

section .data
    ; Constants
    SYS_READ    equ 0
    SYS_WRITE   equ 1
    SYS_EXIT    equ 60
    STDIN       equ 0
    STDOUT      equ 1

    msg_error   db "Error", 10, 0
    newline_char db 10

    ; Command strings
    cmd_mul     db "mul", 0
    cmd_div     db "div", 0
    cmd_lower   db "lower", 0
    cmd_trim    db "trim", 0
    cmd_exit    db "exit", 0

section .bss
    buffer      resb 1024    ; General purpose input buffer
    out_buf     resb 1024    ; Buffer for text processing output
    temp_char   resb 1       ; Single byte buffer for reading

section .text
    global _start

_start:
.main_loop:
    ; Read the command (first word)
    mov rdi, buffer
    call fn_read_word
    test rax, rax
    jz .exit_prog            ; Exit if empty or EOF

    ; Compare command strings
    mov rdi, buffer
    mov rsi, cmd_exit
    call fn_strcmp
    test rax, rax
    jz .exit_prog

    mov rdi, buffer
    mov rsi, cmd_mul
    call fn_strcmp
    test rax, rax
    jz .do_mul

    mov rdi, buffer
    mov rsi, cmd_div
    call fn_strcmp
    test rax, rax
    jz .do_div

    mov rdi, buffer
    mov rsi, cmd_lower
    call fn_strcmp
    test rax, rax
    jz .do_lower

    mov rdi, buffer
    mov rsi, cmd_trim
    call fn_strcmp
    test rax, rax
    jz .do_trim

    jmp .main_loop

.exit_prog:
    mov rax, SYS_EXIT
    xor rdi, rdi
    syscall

; --- Numerical Handlers ---

.do_mul:
    mov rdi, buffer
    call fn_read_word        ; Read a1
    call fn_atoi
    mov r12, rax             ; Store a1
    
    mov rdi, buffer
    call fn_read_word        ; Read a2
    call fn_atoi
    
    imul rax, r12            ; rax = a1 * a2
    mov rdi, rax
    call fn_print_int
    call fn_print_newline
    jmp .main_loop

.do_div:
    mov rdi, buffer
    call fn_read_word
    call fn_atoi
    mov r12, rax             ; Dividend
    
    mov rdi, buffer
    call fn_read_word
    call fn_atoi
    mov r13, rax             ; Divisor
    
    test r13, r13
    jz .div_error            ; Check for division by zero

    ; --- FIX: Check for Integer Overflow (INT_MIN / -1) ---
    ; -9223372036854775808 / -1 crashes x86_64
    mov rax, 0x8000000000000000 ; INT64_MIN
    cmp r12, rax
    jne .perform_div
    cmp r13, -1
    je .div_error            ; Treat overflow as error (or handle specifically)

.perform_div:
    ; Perform division
    mov rax, r12             ; Get dividend
    cqo                      ; Sign-extend RAX into RDX:RAX
    idiv r13                 ; Divide RDX:RAX by r13
    ; Now RAX = quotient, RDX = remainder
    
    ; Check if floor adjustment is needed
    test rdx, rdx            ; Check if remainder is zero
    jz .print_quotient
    
    ; Check if signs differ (need floor adjustment)
    mov r8, r12
    mov r9, r13
    xor r8, r9               ; XOR checks if signs are different
    test r8, r8
    jns .print_quotient      ; If positive (same signs), no adjustment
    
    dec rax                  ; Floor adjustment for negative result
    
.print_quotient:
    mov rdi, rax
    call fn_print_int
    call fn_print_newline
    jmp .main_loop

.div_error:
    mov rdi, msg_error
    call fn_print_string
    jmp .main_loop

; --- Text Handlers ---

.do_lower:
    mov rdi, buffer
    call fn_read_line_rest
    mov rsi, buffer
    mov rdi, out_buf
.lower_loop:
    mov al, [rsi]
    test al, al
    jz .lower_done
    cmp al, 'A'
    jl .not_upper
    cmp al, 'Z'
    jg .not_upper
    add al, 32               ; Convert to lowercase
.not_upper:
    mov [rdi], al
    inc rsi
    inc rdi
    jmp .lower_loop
.lower_done:
    mov byte [rdi], 0
    mov rdi, out_buf
    call fn_print_string
    call fn_print_newline
    jmp .main_loop

.do_trim:
    mov rdi, buffer
    call fn_read_line_rest
    mov rsi, buffer
    mov rdi, out_buf
    xor rbx, rbx             ; Space flag
    
.trim_process:
    mov al, [rsi]
    test al, al
    jz .trim_finish
    cmp al, ' '
    je .is_ws
    cmp al, 9                ; Tab character
    je .is_ws
    
    test rbx, rbx
    jz .write_now
    cmp rdi, out_buf         ; Don't insert leading space
    je .write_now
    mov byte [rdi], ' '
    inc rdi
.write_now:
    mov [rdi], al
    inc rdi
    xor rbx, rbx
    inc rsi
    jmp .trim_process

.is_ws:
    mov rbx, 1               ; Found [ \t]+
    inc rsi
    jmp .trim_process

.trim_finish:
    mov byte [rdi], 0
    mov rdi, out_buf
    call fn_print_string
    call fn_print_newline
    jmp .main_loop

; --- Helper Functions ---

fn_read_word:
    xor rcx, rcx             ; Character count
.rl:
    ; --- FIX: SEGFAULT PROTECTION ---
    ; Check if we have reached buffer limit (1023 bytes)
    cmp rcx, 1023
    jge .rdone               ; Stop reading if buffer full

    push rdi
    push rcx
    mov rax, SYS_READ
    mov rdi, STDIN
    mov rsi, temp_char
    mov rdx, 1
    syscall
    pop rcx
    pop rdi
    
    cmp rax, 1
    jne .rdone
    
    mov al, [temp_char]
    cmp al, 10
    je .rdone
    cmp al, ' '
    je .check_empty
    cmp al, 9
    je .check_empty
    
    mov [rdi + rcx], al
    inc rcx
    jmp .rl

.check_empty:
    test rcx, rcx
    jz .rl
.rdone:
    mov byte [rdi + rcx], 0
    mov rax, rcx
    ret
    
fn_read_line_rest:
    xor rcx, rcx
.rll:
    cmp rcx, 1023
    jge .rldone

    push rdi
    push rcx
    mov rax, SYS_READ
    mov rdi, STDIN
    mov rsi, temp_char
    mov rdx, 1
    syscall
    pop rcx
    pop rdi
    
    cmp rax, 1
    jne .rldone
    
    mov al, [temp_char]
    cmp al, 10        ; Stop at newline
    je .rldone
    
    ; REMOVED the "cmp al, ' '" and "cmp al, 9" skip checks here
    
.store:
    mov [rdi + rcx], al
    inc rcx
    jmp .rll
.rldone:
    mov byte [rdi + rcx], 0
    ret

fn_skip_line:
    push rcx
.skip_loop:
    mov rax, SYS_READ
    mov rdi, STDIN
    mov rsi, temp_char
    mov rdx, 1
    syscall
    pop rcx
    
    cmp rax, 1
    jne .skip_done
    
    mov al, [temp_char]
    cmp al, 10
    je .skip_done
    
    push rcx
    jmp .skip_loop
.skip_done:
    ret

fn_strcmp:
    xor rax, rax
.loop:
    mov cl, [rdi]
    mov dl, [rsi]
    cmp cl, dl
    jne .diff
    test cl, cl
    jz .same
    inc rdi
    inc rsi
    jmp .loop
.diff:
    mov rax, 1
    ret
.same:
    xor rax, rax
    ret

fn_atoi:
    xor rax, rax
    xor rbx, rbx
    mov rcx, 1               ; Sign
    mov rsi, buffer
    
    mov bl, [rsi]
    cmp bl, '-'
    jne .loop
    mov rcx, -1
    inc rsi
.loop:
    movzx rbx, byte [rsi]
    test bl, bl
    jz .done
    sub bl, '0'
    imul rax, 10
    add rax, rbx
    inc rsi
    jmp .loop
.done:
    imul rax, rcx
    ret

fn_print_string:
    push rdi
    call fn_string_length
    mov rdx, rax
    pop rsi
    mov rdi, STDOUT
    mov rax, SYS_WRITE
    syscall
    ret

fn_string_length:
    xor rax, rax
.sl:
    cmp byte [rdi + rax], 0
    je .sd
    inc rax
    jmp .sl
.sd:
    ret

fn_print_newline:
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    mov rsi, newline_char
    mov rdx, 1
    syscall
    ret

fn_print_int:
    push rbp
    mov rbp, rsp
    sub rsp, 32              ; Local buffer
    
    mov rax, rdi
    test rax, rax
    jns .prep
    
    push rax
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    mov [temp_char], byte '-'
    mov rsi, temp_char
    mov rdx, 1
    syscall
    pop rax
    neg rax

.prep:
    mov rbx, 10
    lea rsi, [rbp-1]
    mov byte [rsi], 0
    
.divloop:
    xor rdx, rdx
    div rbx
    add dl, '0'
    dec rsi
    mov [rsi], dl
    test rax, rax
    jnz .divloop

    mov rdi, rsi
    call fn_print_string
    
    mov rsp, rbp
    pop rbp
    ret