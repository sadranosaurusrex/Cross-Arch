section .data
    format_int db "%ld", 0
    format_str db " %s ", 0
    format_space db " ", 0
    format_newline db 10, 0
    
    command_reverse db "reverse", 0
    command_sort db "sort", 0
    command_min db "min", 0
    command_print db "print", 0

section .bss
    n resq 1
    m resq 1
    array resq 200   ; حداکثر 200 عدد
    command resb 20  ; فضای کافی برای دستور (بزرگتر از قبل)
    a1 resq 1
    a2 resq 1
    min_val resq 1
    temp resq 1

section .text
    global main
    extern scanf, printf

main:
    push rbp
    mov rbp, rsp
    
    ; خواندن n و m
    lea rdi, [format_int]
    lea rsi, [n]
    xor rax, rax
    call scanf
    
    lea rdi, [format_int]
    lea rsi, [m]
    xor rax, rax
    call scanf
    
    ; خواندن آرایه
    mov rbx, 0
read_loop:
    cmp rbx, [n]
    jge read_done
    
    ; خواندن هر عدد
    lea rdi, [format_int]
    lea rsi, [temp]
    xor rax, rax
    call scanf
    
    ; ذخیره در آرایه
    mov rax, [temp]
    mov [array + rbx*8], rax
    
    inc rbx
    jmp read_loop
read_done:

    ; پردازش m دستور
    mov r12, 0  ; شمارنده دستورات
command_loop:
    mov rax, [m]
    cmp r12, rax
    jge end_program
    
    ; خواندن دستور (با خواندن کاراکتر به کاراکتر)
    mov rbx, command
    mov rcx, 0
read_command:
    ; خواندن یک کاراکتر
    push rbx
    push rcx
    lea rdi, [format_str]
    mov rsi, rbx
    xor rax, rax
    call scanf
    pop rcx
    pop rbx
    
    ; اگر کاراکتر فاصله یا newline باشد، دستور تمام شده
    mov al, [rbx]
    cmp al, ' '
    je command_read
    cmp al, 10
    je command_read
    cmp al, 0
    je command_read
    
    inc rbx
    inc rcx
    cmp rcx, 19
    jl read_command
    
command_read:
    mov byte [rbx], 0  ; پایان رشته
    
    ; خواندن a1
    lea rdi, [format_int]
    lea rsi, [a1]
    xor rax, rax
    call scanf
    
    ; خواندن a2
    lea rdi, [format_int]
    lea rsi, [a2]
    xor rax, rax
    call scanf
    
    ; بررسی نوع دستور
    lea rdi, [command]
    lea rsi, [command_reverse]
    call strcmp
    cmp rax, 0
    je do_reverse
    
    lea rdi, [command]
    lea rsi, [command_sort]
    call strcmp
    cmp rax, 0
    je do_sort
    
    lea rdi, [command]
    lea rsi, [command_min]
    call strcmp
    cmp rax, 0
    je do_min
    
    lea rdi, [command]
    lea rsi, [command_print]
    call strcmp
    cmp rax, 0
    je do_print
    
    jmp next_command

do_reverse:
    mov rbx, [a1]
    mov rcx, [a2]
reverse_loop:
    cmp rbx, rcx
    jge reverse_done
    
    ; تعویض مقادیر
    mov rax, [array + rbx*8]
    mov rdx, [array + rcx*8]
    mov [array + rbx*8], rdx
    mov [array + rcx*8], rax
    
    inc rbx
    dec rcx
    jmp reverse_loop
reverse_done:
    jmp next_command

do_sort:
    ; مرتب‌سازی حبابی برای بازه [a1, a2]
    mov rbx, [a1]
    
outer_sort_loop:
    mov rax, [a2]
    sub rax, [a1]
    mov rcx, rax  ; rcx = a2 - a1 (تعداد مراحل)
    
    mov rsi, [a1]  ; اندیس شروع
inner_sort_loop:
    cmp rsi, [a2]
    jge inner_done
    
    mov rax, [array + rsi*8]
    mov rdi, [array + (rsi+1)*8]
    cmp rax, rdi
    jle no_swap_sort
    
    ; تعویض
    mov [array + rsi*8], rdi
    mov [array + (rsi+1)*8], rax
    
no_swap_sort:
    inc rsi
    jmp inner_sort_loop
    
inner_done:
    ; تکرار حلقه خارجی
    dec rcx
    jnz outer_sort_loop
    
    jmp next_command

do_min:
    mov rbx, [a1]
    mov rax, [array + rbx*8]  ; مقدار اول به عنوان مینیمم
    mov [min_val], rax
    
    inc rbx
min_loop:
    cmp rbx, [a2]
    jg min_done
    
    mov rax, [array + rbx*8]
    cmp rax, [min_val]
    jge not_min
    
    mov [min_val], rax
    
not_min:
    inc rbx
    jmp min_loop
    
min_done:
    ; چاپ مینیمم
    lea rdi, [format_int]
    mov rsi, [min_val]
    xor rax, rax
    call printf
    
    lea rdi, [format_newline]
    xor rax, rax
    call printf
    
    jmp next_command

do_print:
    mov rbx, [a1]
print_loop:
    cmp rbx, [a2]
    jg print_done
    
    ; چاپ عدد
    lea rdi, [format_int]
    mov rsi, [array + rbx*8]
    xor rax, rax
    call printf
    
    ; چاپ فاصله اگر آخرین عدد نباشد
    mov rax, [a2]
    cmp rbx, rax
    je no_space_print
    
    lea rdi, [format_space]
    xor rax, rax
    call printf
    
no_space_print:
    inc rbx
    jmp print_loop
    
print_done:
    lea rdi, [format_newline]
    xor rax, rax
    call printf
    
    jmp next_command

next_command:
    inc r12
    jmp command_loop

end_program:
    mov rsp, rbp
    pop rbp
    xor rax, rax
    ret

; تابع مقایسه رشته‌ها
strcmp:
    mov al, [rdi]
    cmp al, [rsi]
    jne not_equal
    test al, al
    jz equal
    inc rdi
    inc rsi
    jmp strcmp
    
equal:
    xor rax, rax
    ret
    
not_equal:
    movzx rax, byte [rdi]
    movzx rdx, byte [rsi]
    sub rax, rdx
    ret