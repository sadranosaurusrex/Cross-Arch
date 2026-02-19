section .text
    global blend_sse
    global blend_avx
    global blend_sse_optimized

; -------------------------------------------------------------
; نسخه پایه SSE (۸ عنصر در هر تکرار)
; -------------------------------------------------------------
blend_sse:
    push rbp
    mov rbp, rsp
    
    mov r8, rcx        ; r8 = n
    shr r8, 3          ; n / 8
    
    test r8, r8
    jz .end_sse
    
.sse_loop:
    ; بارگذاری داده
    movdqu xmm0, [rdi]
    movdqu xmm1, [rsi]
    
    ; ایجاد ماسک
    movdqa xmm2, xmm0
    pcmpgtw xmm2, xmm1
    
    ; محاسبات
    movdqa xmm3, xmm0
    paddsw xmm3, xmm1
    
    movdqa xmm4, xmm0
    psubsw xmm4, xmm1
    
    ; انتخاب نتیجه
    movdqa xmm5, xmm2
    pand xmm5, xmm4
    pandn xmm2, xmm3
    por xmm5, xmm2
    
    ; ذخیره
    movdqu [rdx], xmm5
    
    ; حرکت به جلو
    add rdi, 16
    add rsi, 16
    add rdx, 16
    
    dec r8
    jnz .sse_loop
    
.end_sse:
    mov rsp, rbp
    pop rbp
    ret

; -------------------------------------------------------------
; نسخه AVX (۱۶ عنصر در هر تکرار)
; -------------------------------------------------------------
blend_avx:
    push rbp
    mov rbp, rsp
    
    mov r8, rcx        ; r8 = n
    shr r8, 4          ; n / 16
    
    test r8, r8
    jz .end_avx
    
.avx_loop:
    ; بارگذاری داده
    vmovdqu ymm0, [rdi]
    vmovdqu ymm1, [rsi]
    
    ; ایجاد ماسک
    vpcmpgtw ymm2, ymm0, ymm1
    
    ; محاسبات
    vpaddsw ymm3, ymm0, ymm1
    vpsubsw ymm4, ymm0, ymm1
    
    ; انتخاب نتیجه
    vpand ymm5, ymm4, ymm2
    vpandn ymm2, ymm2, ymm3
    vpor ymm5, ymm5, ymm2
    
    ; ذخیره
    vmovdqu [rdx], ymm5
    
    ; حرکت به جلو
    add rdi, 32
    add rsi, 32
    add rdx, 32
    
    dec r8
    jnz .avx_loop
    
    vzeroupper
    
.end_avx:
    mov rsp, rbp
    pop rbp
    ret
