section .data
    failure_msg db "LOW--BATTERY!"
    success_msg db "MISSION OK!"

section .text
; default rel
global _start

_start:
    xor rax, rax
    mov r10, 100

scan: 
    xor rax, rax
    mov rax, 100
    syscall
        test r10, r10
        je  failure
    dec r10
        test r10, r10
        je  failure
    jmp movement

movement: 
        test r10, r10
        je  failure
    cmp rax, 1
    je  jump
    jmp walk

jump:
    mov rdi, 1
    mov rax, 101
    syscall
    dec r10
    dec r10
    jmp scan

walk:
    mov rbx, rax
    mov rdi, 0
    mov rax, 101
    syscall
    dec r10
    dec r10
        cmp rbx, 1
        jg  successful
    jmp scan

successful: 
    mov rax, 102
    mov rdi, success_msg
    mov rsi, 11
    syscall 
    jmp exit ; prevents programme crashing from syscall 

failure: 
    mov rax, 102
    mov rdi, failure_msg
    mov rsi, 13
    syscall
    jmp exit ; prevents programme crashing from syscall 

exit:
    mov     rax, 60
    mov     rdi, 0
    syscall
     