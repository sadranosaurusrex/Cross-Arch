; -----------------------------------------------------------------------------
; Function: apply_filter_simd
; RDI: src_ptr, RSI: dest_ptr, RDX: width, RCX: height
; -----------------------------------------------------------------------------
global apply_filter_simd

section .text
apply_filter_simd:
    push rbp
    mov rbp, rsp
    
    ; Edge case
    mov r8, 1               ; current_row = 1
    
.row_loop:
    mov rax, r8
    mul rdx                 ; RAX = row * width
    lea r9, [rdi + rax]     ; R9 = pointer to start of current row
    lea r10, [rsi + rax]    ; R10 = pointer to output row
    
    mov r11, 1              ; current_col = 1

.col_loop:
    ; Check if we can process 32 pixels at once
    mov rax, rdx
    sub rax, r11
    cmp rax, 33             ; Leave room for the +1 neighbor
    jl .scalar_fallback

    ; --- SIMD MAGIC: Processing 32 pixels in parallel ---
    ; Load current pixels and their neighbors
    vmovdqu ymm0, [r9 + r11]         ; Center pixels
    vmovdqu ymm1, [r9 + r11 + 1]     ; Right neighbors
    vmovdqu ymm2, [r9 + r11 - 1]     ; Left neighbors
    
    ; Example: Simple horizontal gradient (Right - Left)
    vpsubusb ymm3, ymm1, ymm2        ; YMM3 = Right - Left (Parallel subtract)
    
    vmovdqu [r10 + r11], ymm3        ; Store 32 results
    
    add r11, 32
    jmp .col_loop

.scalar_fallback:
    ; Handle the remaining pixels of the row or edge pixels
    ; (Simplified for brevity, usually a standard loop)
    inc r11                 ; decrement column to make space for our process. 
    cmp r11, rdx
    jl .col_loop

    inc r8
    mov rax, rcx
    dec rax                 ; height - 1
    cmp r8, rax
    jl .row_loop

    vzeroupper
    leave
    ret