; -----------------------------------------------------------------------------
; File: solution.asm
; Description: Standalone x86_64 NASM program (No libc)
; -----------------------------------------------------------------------------

section .data
    ; Constants from constants.inc and syscalls.inc
    SYS_READ    equ 0
    SYS_WRITE   equ 1
    SYS_EXIT    equ 60
    STDIN       equ 0
    STDOUT      equ 1

    msg_error   db "Error", 10, 0
    newline_char db 10

    ; Command strings for comparison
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
    ; Ensure stack is 16-byte aligned (System V ABI requirement)
    and rsp, -16
    
.main_loop:
    ; Read the command (first word)
    mov rdi, buffer
    call fn_read_word
    test rax, rax
    jz .exit_prog            ; Exit if empty or EOF

    ; Compare command strings using integrated strcmp logic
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

    ; If no command matched, read and discard rest of line
    mov rdi, buffer
    call fn_read_line_rest
    jmp .main_loop

.exit_prog:
    mov rax, SYS_EXIT
    xor rdi, rdi
    syscall

; --- Numerical Handlers ---

.do_mul:
    ; Read first number
    mov rdi, buffer
    call fn_read_word
    test rax, rax
    jz .invalid_input
    
    ; Convert to integer
    push rbx
    mov rdi, buffer
    call fn_atoi
    mov rbx, rax             ; Store a1 in rbx (caller-saved)
    
    ; Read second number
    mov rdi, buffer
    call fn_read_word
    test rax, rax
    jz .invalid_input
    
    ; Convert to integer and multiply
    mov rdi, buffer
    call fn_atoi
    imul rax, rbx            ; rax = a1 * a2
    
    ; Print result
    mov rdi, rax
    call fn_print_int
    call fn_print_newline
    
    pop rbx
    jmp .main_loop

.do_div:
    ; Save callee-saved registers
    push r12
    push r13
    push rbx
    
    ; Read first number (dividend)
    mov rdi, buffer
    call fn_read_word
    test rax, rax
    jz .div_error_pop
    
    ; Convert to integer
    mov rdi, buffer
    call fn_atoi
    mov r12, rax             ; Store dividend in r12
    
    ; Read second number (divisor)
    mov rdi, buffer
    call fn_read_word
    test rax, rax
    jz .div_error_pop
    
    ; Convert to integer
    mov rdi, buffer
    call fn_atoi
    mov r13, rax             ; Store divisor in r13
    
    ; Check for division by zero
    test r13, r13
    jz .div_error_pop
    
    ; Perform division
    mov rax, r12             ; Get dividend
    cqo                      ; Sign-extend RAX into RDX:RAX
    idiv r13                 ; Divide RDX:RAX by r13
    ; Now RAX = quotient, RDX = remainder
    
    ; Check if floor adjustment is needed
    ; Floor division: round toward negative infinity
    test rdx, rdx            ; Check if remainder is zero
    jz .print_quotient       ; If remainder is zero, quotient is correct
    
    ; Check if signs differ (need floor adjustment)
    ; If (dividend < 0) != (divisor < 0) and remainder != 0
    mov rbx, r12             ; Get dividend again for sign check
    xor rbx, r13             ; XOR the two numbers
    test rbx, rbx            ; Check the sign bit (bit 63)
    jns .print_quotient      ; If sign bit is 0 (same signs), no adjustment
    
    ; Signs differ and remainder != 0, adjust for floor division
    dec rax                  ; Quotient = quotient - 1
    
.print_quotient:
    mov rdi, rax
    call fn_print_int
    call fn_print_newline
    
    ; Restore callee-saved registers
    pop rbx
    pop r13
    pop r12
    jmp .main_loop

.div_error_pop:
    ; Restore registers before error
    pop rbx
    pop r13
    pop r12
    
.div_error:
    mov rdi, msg_error
    call fn_print_string
    jmp .main_loop

.invalid_input:
    ; Clean up and continue
    cmp rsp, 0              ; Check if we have something to pop
    jle .main_loop
    test rbx, rbx           ; Check if we pushed rbx
    jz .main_loop
    pop rbx
    jmp .main_loop

; --- Text Handlers ---

.do_lower:
    ; Read the string to process
    mov rdi, buffer
    call fn_read_line_rest
    
    ; Convert to lowercase
    mov rsi, buffer
    mov rdi, out_buf
    xor rcx, rcx            ; Counter for bounds checking
    
.lower_loop:
    ; Check bounds
    cmp rcx, 1023
    jge .lower_done
    
    ; Get character
    mov al, [rsi]
    test al, al
    jz .lower_done
    
    ; Check if uppercase
    cmp al, 'A'
    jl .not_upper
    cmp al, 'Z'
    jg .not_upper
    add al, 32              ; Convert to lowercase
    
.not_upper:
    ; Store character
    mov [rdi], al
    inc rsi
    inc rdi
    inc rcx
    jmp .lower_loop
    
.lower_done:
    ; Null-terminate and print
    mov byte [rdi], 0
    mov rdi, out_buf
    call fn_print_string
    call fn_print_newline
    jmp .main_loop

.do_trim:
    ; Read the string to process
    mov rdi, buffer
    call fn_read_line_rest
    
    ; Trim whitespace
    mov rsi, buffer
    mov rdi, out_buf
    xor rbx, rbx            ; Space flag
    xor rcx, rcx            ; Counter for bounds checking
    
.trim_process:
    ; Check bounds
    cmp rcx, 1023
    jge .trim_finish
    
    ; Get character
    mov al, [rsi]
    test al, al
    jz .trim_finish
    
    ; Check for whitespace
    cmp al, ' '
    je .is_ws
    cmp al, 9               ; Tab character
    je .is_ws
    
    ; Non-whitespace character
    test rbx, rbx
    jz .write_now
    cmp rdi, out_buf        ; Don't insert leading space
    je .write_now
    
    ; Insert single space before word
    mov byte [rdi], ' '
    inc rdi
    inc rcx
    
.write_now:
    ; Write character
    mov [rdi], al
    inc rdi
    inc rcx
    xor rbx, rbx            ; Reset space flag
    inc rsi
    jmp .trim_process

.is_ws:
    ; Set space flag and move to next character
    mov rbx, 1
    inc rsi
    jmp .trim_process

.trim_finish:
    ; Null-terminate and print
    mov byte [rdi], 0
    mov rdi, out_buf
    call fn_print_string
    call fn_print_newline
    jmp .main_loop

; --- Helper Functions (Fixed) ---

fn_read_word:
    ; Read a word (sequence of non-whitespace characters)
    ; Input: RDI = buffer pointer
    ; Output: RAX = number of characters read (0 on EOF/error)
    push rbx
    xor rcx, rcx            ; Character count
    
.rl_skip_ws:
    ; Skip leading whitespace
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
    jne .rdone_eof          ; EOF or error
    
    mov al, [temp_char]
    cmp al, 10
    je .rl_skip_ws          ; Skip newlines at start
    cmp al, ' '
    je .rl_skip_ws
    cmp al, 9
    je .rl_skip_ws
    
.rl_read_word:
    ; Check buffer bounds
    cmp rcx, 1023
    jge .rdone              ; Buffer full
    
    ; Store character
    mov [rdi + rcx], al
    inc rcx
    
.rl_next:
    ; Read next character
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
    jne .rdone              ; EOF or error
    
    mov al, [temp_char]
    cmp al, 10
    je .rdone               ; End of word at newline
    cmp al, ' '
    je .rdone               ; End of word at space
    cmp al, 9
    je .rdone               ; End of word at tab
    
    jmp .rl_read_word

.rdone:
    ; Null-terminate the string
    mov byte [rdi + rcx], 0
    mov rax, rcx
    pop rbx
    ret

.rdone_eof:
    ; EOF before reading any characters
    xor rax, rax
    mov byte [rdi], 0
    pop rbx
    ret

fn_read_line_rest:
    ; Read the rest of the line
    ; Input: RDI = buffer pointer
    ; Output: RAX = number of characters read
    push rbx
    xor rcx, rcx            ; Character count
    
.rll_skip_leading_ws:
    ; Skip leading whitespace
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
    jne .rldone_eof
    
    mov al, [temp_char]
    cmp al, 10
    je .rldone              ; Empty line
    
    ; Check if whitespace
    cmp al, ' '
    je .rll_skip_leading_ws
    cmp al, 9
    je .rll_skip_leading_ws
    
.rll_store:
    ; Check bounds
    cmp rcx, 1023
    jge .rldone
    
    ; Store first non-whitespace character
    mov [rdi + rcx], al
    inc rcx
    
.rll_loop:
    ; Read next character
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
    cmp al, 10
    je .rldone              ; End of line
    
    ; Check bounds
    cmp rcx, 1023
    jge .rldone
    
    ; Store character
    mov [rdi + rcx], al
    inc rcx
    jmp .rll_loop

.rldone:
    ; Null-terminate
    mov byte [rdi + rcx], 0
    mov rax, rcx
    pop rbx
    ret

.rldone_eof:
    ; EOF
    xor rax, rax
    mov byte [rdi], 0
    pop rbx
    ret

fn_strcmp:
    ; Compare two null-terminated strings
    ; Input: RDI = string1, RSI = string2
    ; Output: RAX = 0 if equal, 1 if not equal
    push rbx
    
.strcmp_loop:
    mov bl, [rdi]
    mov bh, [rsi]
    cmp bl, bh
    jne .strcmp_diff
    
    test bl, bl
    jz .strcmp_same
    
    inc rdi
    inc rsi
    jmp .strcmp_loop

.strcmp_diff:
    mov rax, 1
    pop rbx
    ret

.strcmp_same:
    xor rax, rax
    pop rbx
    ret

fn_atoi:
    ; Convert string to integer
    ; Input: RDI = null-terminated string
    ; Output: RAX = integer value
    push rbx
    push r12
    
    xor rax, rax            ; Initialize result
    xor rbx, rbx            ; Clear for character
    mov r12, 1              ; Sign (positive by default)
    
    ; Check for sign
    mov bl, [rdi]
    cmp bl, '-'
    jne .atoi_loop_setup
    
    ; Negative number
    mov r12, -1
    inc rdi

.atoi_loop_setup:
    mov rsi, rdi            ; Use RSI to traverse string
    
.atoi_loop:
    movzx rbx, byte [rsi]
    test bl, bl
    jz .atoi_done
    
    ; Check if digit
    cmp bl, '0'
    jl .atoi_invalid
    cmp bl, '9'
    jg .atoi_invalid
    
    ; Convert digit and add to result
    sub bl, '0'
    imul rax, 10
    add rax, rbx
    inc rsi
    jmp .atoi_loop

.atoi_done:
    ; Apply sign
    imul rax, r12
    pop r12
    pop rbx
    ret

.atoi_invalid:
    ; Return 0 on invalid input
    xor rax, rax
    pop r12
    pop rbx
    ret

fn_print_string:
    ; Print a null-terminated string
    ; Input: RDI = string pointer
    push rbx
    push r12
    push r13
    
    ; Calculate string length
    xor rcx, rcx
    mov r12, rdi            ; Save pointer
    
.strlen_loop:
    cmp byte [r12 + rcx], 0
    je .strlen_done
    inc rcx
    jmp .strlen_loop

.strlen_done:
    ; Write string
    test rcx, rcx
    jz .print_string_done
    
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    mov rsi, r12
    mov rdx, rcx
    syscall

.print_string_done:
    pop r13
    pop r12
    pop rbx
    ret

fn_print_newline:
    ; Print a newline character
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    mov rsi, newline_char
    mov rdx, 1
    syscall
    ret

fn_print_int:
    ; Print a signed integer
    ; Input: RDI = integer value
    push rbp
    mov rbp, rsp
    sub rsp, 32             ; Local buffer
    
    push rbx
    push r12
    
    mov rax, rdi
    test rax, rax
    jns .print_int_positive
    
    ; Negative number - print minus sign
    push rax
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    mov byte [temp_char], '-'
    mov rsi, temp_char
    mov rdx, 1
    syscall
    pop rax
    neg rax

.print_int_positive:
    mov rbx, 10             ; Base 10
    lea r12, [rbp-1]        ; Pointer to end of buffer
    mov byte [r12], 0       ; Null terminator
    
.div_loop:
    xor rdx, rdx
    div rbx                 ; RAX = quotient, RDX = remainder
    add dl, '0'             ; Convert to ASCII
    dec r12
    mov [r12], dl
    test rax, rax
    jnz .div_loop
    
    ; Print the number
    mov rdi, STDOUT
    mov rsi, r12
    mov rdx, rbp
    sub rdx, r12            ; Calculate length
    mov rax, SYS_WRITE
    syscall
    
    pop r12
    pop rbx
    
    mov rsp, rbp
    pop rbp
    ret

    