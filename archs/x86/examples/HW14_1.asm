section .data
    fmt_in:  db "%ld %ld", 0
    fmt_out: db "%ld %ld %ld", 10, 0

section .bss
    ; رزرو فضا در بخش داده‌ها برای جلوگیری از پیچیدگی آفست استک
    val_a: resq 1
    val_b: resq 1
    res_x: resq 1
    res_y: resq 1

section .text
    global main
    extern printf
    extern scanf

main:
    push rbp
    mov rbp, rsp
    
    ; تراز کردن استک برای فراخوانی scanf
    sub rsp, 16 
    lea rdi, [rel fmt_in]
    lea rsi, [rel val_a]
    lea rdx, [rel val_b]
    xor eax, eax
    call scanf
    add rsp, 16

    ; بررسی اینکه آیا ورودی با موفقیت خوانده شده (اختیاری اما برای دیباگ خوب است)
    
    ; فراخوانی تابع بازگشتی
    mov rdi, [rel val_a]
    mov rsi, [rel val_b]
    lea rdx, [rel res_x]
    lea rcx, [rel res_y]
    call extended_gcd

    ; چاپ خروجی - حتماً استک باید تراز باشد
    sub rsp, 16
    lea rdi, [rel fmt_out]
    mov rsi, rax           ; GCD
    mov rdx, [rel res_x]   ; x
    mov rcx, [rel res_y]   ; y
    xor eax, eax
    call printf
    add rsp, 16

    mov eax, 0
    leave
    ret

; --- Extended GCD Function ---
extended_gcd:
    push rbp
    mov rbp, rsp
    
    ; ذخیره ریجیسترهای callee-saved برای حفظ مقادیر در طول بازگشت
    push rbx
    push r12
    push r13
    push r14
    push r15
    push rax ; فقط برای حفظ تراز 16 بایتی (چون 5 ریجیستر بالا + rbp شد 6 تا، با این می‌شود 7 تا که با آدرس بازگشت می‌شود 8 تا یا همان 64 بایت)

    ; Base Case: if (b == 0)
    test rsi, rsi
    jnz .recursive_step
    mov qword [rdx], 1
    mov qword [rcx], 0
    mov rax, rdi
    jmp .exit

.recursive_step:
    mov r12, rdi        ; r12 = a
    mov r13, rsi        ; r13 = b
    mov r14, rdx        ; r14 = address of x
    mov r15, rcx        ; r15 = address of y

    ; آماده‌سازی تقسیم a / b
    xor rdx, rdx
    mov rax, r12
    div r13             ; RAX = quotient, RDX = remainder
    
    ; ذخیره Quotient در یک ریجیستر امن یا روی استک
    push rax            ; حفظ a/b
    sub rsp, 24         ; فضای محلی برای x1 و y1 + پدینگ برای تراز 16 بایت
    
    ; فراخوانی بازگشتی: extended_gcd(b, a % b, &x1, &y1)
    mov rdi, r13
    mov rsi, rdx        ; remainder
    lea rdx, [rbp - 72] ; آدرس x1 محلی
    lea rcx, [rbp - 80] ; آدرس y1 محلی
    call extended_gcd
    
    ; RAX اکنون حاوی GCD است، آن را در جریان محاسبات حفظ می‌کنیم
    
    mov r8, [rbp - 72]  ; r8 = x1
    mov r9, [rbp - 80]  ; r9 = y1
    
    add rsp, 24         ; پاکسازی فضای x1, y1
    pop rbx             ; rbx = quotient (a/b)

    ; x = y1
    mov [r14], r9
    
    ; y = x1 - (a / b) * y1
    imul rbx, r9
    sub r8, rbx
    mov [r15], r8

.exit:
    ; بازیابی ریجیسترها به ترتیب معکوس
    pop r11 ; همان rax که برای تراز گذاشته بودیم
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret