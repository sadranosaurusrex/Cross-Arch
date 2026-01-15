section .data
    fmt_in:  db "%ld %ld", 0
    fmt_out: db "%ld %ld %ld", 10, 0

section .text
    global main
    extern printf
    extern scanf

main:
    push rbp
    mov rbp, rsp
    sub rsp, 16             ; تراز کردن استک و ایجاد فضا برای a و b

    ; دریافت ورودی
    lea rdi, [rel fmt_in]
    lea rsi, [rbp-8]        ; آدرس a
    lea rdx, [rbp-16]       ; آدرس b
    xor rax, rax
    call scanf

    cmp rax, 2
    jne .exit

    ; فراخوانی تابع با پارامترهای a و b
    mov rdi, [rbp-8]
    mov rsi, [rbp-16]
    call extgcd
    
    ; چاپ خروجی: rax=gcd, rdx=x, rcx=y
    mov rsi, rax            ; GCD
    ; rdx و rcx توسط تابع extgcd به درستی تنظیم شده‌اند
    lea rdi, [rel fmt_out]
    xor rax, rax
    call printf

.exit:
    add rsp, 16
    pop rbp
    xor rax, rax
    ret

; ---------------------------------------------------------
; تابع بازگشتی extgcd
; ورودی: rdi = a, rsi = b
; خروجی: rax = gcd, rdx = x, rcx = y
; ---------------------------------------------------------
extgcd:
    push rbp
    mov rbp, rsp
    
    ; بررسی شرط پایه: if (b == 0)
    test rsi, rsi
    jnz .recursive_part

    mov rax, rdi    ; gcd = a
    mov rdx, 1      ; x = 1
    mov rcx, 0      ; y = 0
    pop rbp
    ret

.recursive_part:
    ; حفظ رجیسترهای مهم در استک
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8      ; تراز کردن استک روی 16 بایت

    mov r12, rdi    ; r12 = a
    mov r13, rsi    ; r13 = b

    ; آماده‌سازی برای فراخوانی بازگشتی: extgcd(b, a % b)
    mov rax, rdi
    xor rdx, rdx
    div rsi         ; rax = a/b, rdx = a%b
    
    mov r14, rax    ; r14 = a/b (ذخیره برای بعد از بازگشت)
    
    mov rdi, r13    ; آرگومان اول: b
    mov rsi, rdx    ; آرگومان دوم: a % b
    call extgcd     
    
    ; حاصل بازگشت: rax = gcd, rdx = x', rcx = y'
    
    ; محاسبات نهایی:
    ; x = y'
    ; y = x' - (a/b) * y'
    
    mov r15, rdx    ; r15 = x'
    mov rbx, rcx    ; rbx = y'
    
    ; محاسبه (a/b) * y'
    mov rax, r14    ; rax = a/b
    imul rax, rbx   ; rax = (a/b) * y'
    
    ; محاسبه y جدید
    sub r15, rax    ; r15 = x' - (a/b)*y'
    
    ; قرار دادن نتایج در رجیسترهای خروجی
    mov rdx, rbx    ; x = y'
    mov rcx, r15    ; y = x' - (a/b)*y'
    ; rax قبلاً حاوی gcd است و تغییر نکرده

    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret