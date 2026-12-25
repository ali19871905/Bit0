section .bss
    buffer resb 65536
    output resb 1
    variables resb 256
    function_stack resq 64
    function_depth resq 1

section .text
    global _start

_start:
    mov rax, 2
    mov rdi, [rsp + 16]
    xor rsi, rsi
    syscall

    test rax, rax
    js error

    mov rdi, rax
    xor rax, rax
    mov rsi, buffer
    mov rdx, 65536
    syscall

    test rax, rax
    js error

    mov r12, buffer
    lea r13, [buffer + rax]

    xor r14, r14

loop:
    call next_byte

    cmp eax, 0
    je exit

    cmp eax, 1
    je set_value

    cmp eax, 2
    je print_value

    cmp eax, 3
    je increment

    cmp eax, 4
    je decrement
    
    cmp eax, 5
    je save_variable

    cmp eax, 6
    je load_variable
    
    cmp eax, 7
    je logic_equal

    cmp eax, 8
    je logic_not

    cmp eax, 9
    je logic_and

    cmp eax, 10
    je logic_or

    cmp eax, 11
    je jump

    cmp eax, 12
    je jump_zero

    cmp eax, 13
    je function_call

    cmp eax, 14
    je function_return
    
    cmp eax, 15
    je input_value

    jmp error

set_value:
    call next_byte
    test eax, eax
    js error

    mov r14b, al
    jmp loop

print_value:
    mov [output], r14b

    mov rax, 1
    mov rdi, 1
    mov rsi, output
    mov rdx, 1
    syscall

    jmp loop

input_value:
    ; Read one character from stdin
    xor rax, rax
    xor rdi, rdi
    mov rsi, output
    mov rdx, 1
    syscall

    test rax, rax
    jle error

    mov r14b, [output]
    jmp loop

increment:
    inc r14b
    jmp loop

decrement:
    dec r14b
    jmp loop

save_variable:
    call next_byte

    test eax, eax
    js error

    mov [variables + rax], r14b

    jmp loop

load_variable:
    call next_byte

    test eax, eax
    js error

    mov r14b, [variables + rax]

    jmp loop

logic_equal:
    call next_byte
    cmp r14b, [variables + rax]
    sete r14b
    jmp loop

logic_not:
    test r14b, r14b
    sete r14b
    jmp loop

logic_and:
    call next_byte
    and r14b, [variables + rax]
    jmp loop

logic_or:
    call next_byte
    or r14b, [variables + rax]
    jmp loop
jump:
    call next_byte
    mov r15, rax
    call seek_byte
    jmp loop

jump_zero:
    call next_byte
    mov r15, rax

    cmp r14b, 0
    jne loop

    call seek_byte
    jmp loop

seek_byte:
    mov r12, buffer

.seek:
    test r15, r15
    jz .done

    call next_byte
    dec r15
    jmp .seek

.done:
    ret

function_call:
    call next_byte
    mov r15, rax

    mov rax, [function_depth]
    cmp rax, 64
    jae error

    mov [function_stack + rax * 8], r12
    inc qword [function_depth]

    call seek_byte
    jmp loop

function_return:
    cmp qword [function_depth], 0
    je error

    dec qword [function_depth]
    mov rax, [function_depth]
    mov r12, [function_stack + rax * 8]

    jmp loop

next_byte:
    xor ebx, ebx
    xor ecx, ecx

.read:
    cmp r12, r13
    jae error

    mov al, [r12]
    inc r12

    cmp al, '#'
    je .skip_comment

    cmp al, 32
    jbe .read

    cmp al, '0'
    jb error

    cmp al, '1'
    ja error

    sub al, '0'
    shl ebx, 1
    or bl, al
    inc ecx

    cmp ecx, 8
    jne .read

    mov eax, ebx
    ret

.skip_comment:
    cmp r12, r13
    jae error

    mov al, [r12]
    inc r12

    cmp al, 10
    jne .skip_comment

    jmp .read

exit:
    mov rax, 60
    xor rdi, rdi
    syscall

error:
    mov rax, 60
    mov rdi, 1
    syscall
