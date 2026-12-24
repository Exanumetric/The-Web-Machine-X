BITS 64
DEFAULT REL

%define SYS_write 1
%define SYS_exit 60
%define STDOUT 1
%define ARRAY_COUNT 8
%define BUFFER_SIZE 256

section .data
    title db 10, "The Web Machine X v0.4", 10, 0
    start_msg db "[WMX] Running tests...", 10, 0
    g1 db 10, "[1] Arithmetic", 10, 0
    g2 db 10, "[2] DIV and IDIV", 10, 0
    g3 db 10, "[3] Logic and bit operations", 10, 0
    g4 db 10, "[4] Control flow", 10, 0
    g5 db 10, "[5] Stack and procedures", 10, 0
    g6 db 10, "[6] Memory and arrays", 10, 0
    g7 db 10, "[7] String instructions", 10, 0
    g8 db 10, "[8] Operand widths", 10, 0
    g9 db 10, "[9] Condition flags", 10, 0
    g10 db 10, "[10] Multiplication", 10, 0
    g11 db 10, "[11] Shifts and rotates", 10, 0
    g12 db 10, "[12] Memory layout", 10, 0
    g13 db 10, "[13] Stack preservation", 10, 0
    g14 db 10, "[14] Loops and counters", 10, 0
    g15 db 10, "[15] Bit scans", 10, 0
    g16 db 10, "[16] String fill and search", 10, 0
    g17 db 10, "[17] Signed division edges", 10, 0
    g18 db 10, "[18] Arithmetic flags", 10, 0
    g19 db 10, "[19] Byte swapping", 10, 0
    g20 db 10, "[20] Sign extension", 10, 0
    g21 db 10, "[21] Parity conditions", 10, 0
    g22 db 10, "[22] Exchange instructions", 10, 0
    g23 db 10, "[23] Effective addresses", 10, 0
    g24 db 10, "[24] String comparison edges", 10, 0
    g25 db 10, "[25] Byte extraction", 10, 0
    pass_msg db "PASS", 10, 0
    fail_msg db "FAIL", 10, 0
    done_msg db 10, "[WMX] Test groups complete.", 10, 0
    div_msg db "100 / 9 = ", 0
    rem_msg db " remainder ", 0
    idiv_msg db "-100 / 9 = ", 0
    sum_msg db "Array sum = ", 0
    newline db 10, 0
    minus db "-", 0

    array dq 3, 6, 9, 12, 15, 18, 21, 24
    source db "Web Machine X", 0
    source_len equ $ - source - 1
    byte_sequence db 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88
    stack_test_value dq 0x123456789ABCDEF0

section .bss
    copy_buffer resb BUFFER_SIZE
    number_buffer resb 32
    failures resq 1
    sum_value resq 1
    last_q resq 1
    last_r resq 1

section .text
    global _start

_start:
    lea rsi, [rel title]
    call print_string
    lea rsi, [rel start_msg]
    call print_string
    mov qword [rel failures], 0

    call test_arithmetic
    call test_division
    call test_logic
    call test_control
    call test_stack
    call test_memory
    call test_strings
    call test_widths
    call test_conditions
    call test_multiplication
    call test_shifts
    call test_layout
    call test_stack_preservation
    call test_loops
    call test_bit_scans
    call test_string_fill
    call test_signed_division
    call test_arithmetic_flags
    call test_byte_swap
    call test_sign_extension
    call test_parity
    call test_exchange
    call test_effective_addresses
    call test_string_compare_edges
    call test_byte_extraction

    lea rsi, [rel done_msg]
    call print_string

    cmp qword [rel failures], 0
    jne .bad
    mov edi, 0
    jmp exit_process
.bad:
    mov edi, 1
    jmp exit_process

; ----------------------------------------------------------------------
; 1. Arithmetic: ADD, SUB, MUL, IMUL, INC, DEC, NEG, CMP, TEST
; ----------------------------------------------------------------------
test_arithmetic:
    lea rsi, [rel g1]
    call print_string

    mov rax, 84
    add rax, 7
    cmp rax, 91
    jne .fail

    sub rax, 14
    cmp rax, 77
    jne .fail

    mov rax, 7
    mul qword [rel divisor7]
    cmp rax, 49
    jne .fail
    test rdx, rdx
    jne .fail

    mov rax, -12
    imul rax, 5
    cmp rax, -60
    jne .fail

    mov rax, 9
    inc rax
    dec rax
    cmp rax, 9
    jne .fail

    neg rax
    cmp rax, -9
    jne .fail

    mov rax, 0b1010
    test rax, 0b0010
    jz .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 2. Unsigned DIV and signed IDIV
; DIV uses RDX:RAX as dividend. Clear RDX for a simple 64-bit dividend.
; IDIV uses a signed RDX:RAX dividend. CQO sign-extends RAX into RDX:RAX.
; ----------------------------------------------------------------------
test_division:
    lea rsi, [rel g2]
    call print_string

    mov rax, 100
    xor edx, edx
    mov rcx, 9
    div rcx
    mov [rel last_q], rax
    mov [rel last_r], rdx
    cmp rax, 11
    jne .fail
    cmp rdx, 1
    jne .fail

    lea rsi, [rel div_msg]
    call print_string
    mov rax, [rel last_q]
    call print_u64
    lea rsi, [rel rem_msg]
    call print_string
    mov rax, [rel last_r]
    call print_u64
    call print_newline

    mov rax, -100
    cqo
    mov rcx, 9
    idiv rcx
    cmp rax, -11
    jne .fail
    cmp rdx, -1
    jne .fail

    lea rsi, [rel idiv_msg]
    call print_string
    mov rax, -11
    call print_i64
    call print_newline

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 3. Logic and bit operations: AND, OR, XOR, NOT, shifts, rotates, BT
; ----------------------------------------------------------------------
test_logic:
    lea rsi, [rel g3]
    call print_string

    mov rax, 0b1100
    and rax, 0b1010
    cmp rax, 0b1000
    jne .fail

    mov rax, 0b1100
    or rax, 0b0011
    cmp rax, 0b1111
    jne .fail

    xor rax, 0b0101
    cmp rax, 0b1010
    jne .fail

    mov al, 0b00001111
    not al
    cmp al, 0b11110000
    jne .fail

    mov rax, 3
    shl rax, 2
    cmp rax, 12
    jne .fail
    shr rax, 2
    cmp rax, 3
    jne .fail

    mov rax, -16
    sar rax, 2
    cmp rax, -4
    jne .fail

    mov al, 0b10000001
    rol al, 1
    cmp al, 0b00000011
    jne .fail
    ror al, 1
    cmp al, 0b10000001
    jne .fail

    mov rax, 8
    bt rax, 3
    jnc .fail

    mov rax, 0
    bts rax, 5
    cmp rax, 32
    jne .fail
    btr rax, 5
    test rax, rax
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 4. Control flow: CMP, conditional jumps, LOOP, CMOV, SETcc
; ----------------------------------------------------------------------
test_control:
    lea rsi, [rel g4]
    call print_string

    mov rax, 20
    cmp rax, 20
    jne .fail

    mov rax, -2
    cmp rax, 3
    jge .fail

    mov rcx, 5
    xor rax, rax
.loop:
    inc rax
    loop .loop
    cmp rax, 5
    jne .fail

    mov rax, 10
    mov rbx, 20
    cmp rax, rbx
    cmovl rax, rbx
    cmp rax, 20
    jne .fail

    mov rax, 7
    cmp rax, 7
    sete dl
    cmp dl, 1
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 5. Stack and procedures: PUSH, POP, CALL, RET
; System V AMD64 integer args: RDI, RSI, RDX, RCX, R8, R9; result RAX.
; ----------------------------------------------------------------------
test_stack:
    lea rsi, [rel g5]
    call print_string

    mov rax, 1234
    push rax
    xor rax, rax
    pop rax
    cmp rax, 1234
    jne .fail

    mov rdi, 20
    mov rsi, 22
    call add_two
    cmp rax, 42
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

add_two:
    push rbp
    mov rbp, rsp
    mov rax, rdi
    add rax, rsi
    pop rbp
    ret

; ----------------------------------------------------------------------
; 6. Memory: MOV, LEA, indexed addressing, MOVZX, MOVSX
; ----------------------------------------------------------------------
test_memory:
    lea rsi, [rel g6]
    call print_string

    lea rsi, [rel array]
    xor rax, rax
    xor rcx, rcx
.sum:
    add rax, [rsi + rcx*8]
    inc rcx
    cmp rcx, ARRAY_COUNT
    jne .sum
    cmp rax, 108
    jne .fail
    mov [rel sum_value], rax

    lea rsi, [rel sum_msg]
    call print_string
    mov rax, [rel sum_value]
    call print_u64
    call print_newline

    mov byte [rel copy_buffer], 0xFE
    movzx rax, byte [rel copy_buffer]
    cmp rax, 254
    jne .fail

    mov byte [rel copy_buffer], -2
    movsx rax, byte [rel copy_buffer]
    cmp rax, -2
    jne .fail

    lea rax, [rel array]
    test rax, rax
    jz .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 7. String instructions: CLD, REP MOVSB, REPE CMPSB, REPNE SCASB
; ----------------------------------------------------------------------
test_strings:
    lea rsi, [rel g7]
    call print_string

    cld
    lea rsi, [rel source]
    lea rdi, [rel copy_buffer]
    mov rcx, source_len
    rep movsb
    mov byte [rel copy_buffer + source_len], 0

    lea rsi, [rel source]
    lea rdi, [rel copy_buffer]
    mov rcx, source_len
    repe cmpsb
    jne .fail

    lea rdi, [rel copy_buffer]
    xor eax, eax
    mov rcx, BUFFER_SIZE
    repne scasb
    jnz .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 8. Operand widths: byte, word, dword and qword register behavior
; ----------------------------------------------------------------------
test_widths:
    lea rsi, [rel g8]
    call print_string

    mov al, 0x7F
    add al, 1
    cmp al, 0x80
    jne .fail

    mov ax, 0xFFFF
    add ax, 1
    cmp ax, 0
    jne .fail

    mov eax, 0x80000000
    mov ecx, 0x80000000
    add eax, ecx
    cmp eax, 0
    jne .fail

    mov rax, -1
    mov eax, 1
    cmp rax, 1
    jne .fail

    mov rax, 0x1122334455667788
    mov dx, ax
    cmp dx, 0x7788
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 9. Condition flags: signed and unsigned comparisons, SETcc, and branches
; ----------------------------------------------------------------------
test_conditions:
    lea rsi, [rel g9]
    call print_string

    mov rax, -5
    cmp rax, 2
    setl bl
    cmp bl, 1
    jne .fail

    mov rax, 2
    cmp rax, -5
    setg bl
    cmp bl, 1
    jne .fail

    mov eax, 0xFFFFFFFF
    cmp eax, 1
    setb bl
    cmp bl, 0
    jne .fail

    mov eax, 1
    cmp eax, 0xFFFFFFFF
    setb bl
    cmp bl, 1
    jne .fail

    mov rax, 42
    cmp rax, 42
    je .equal
    jmp .fail
.equal:
    cmp rax, 41
    jne .not_equal
    jmp .fail
.not_equal:
    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 10. Multiplication: low/high halves, signed results, and overflow detection
; ----------------------------------------------------------------------
test_multiplication:
    lea rsi, [rel g10]
    call print_string

    mov rax, 0xFFFFFFFF
    mov rcx, 2
    mul rcx
    mov rbx, 0x1FFFFFFFE
    cmp rax, rbx
    jne .fail
    test rdx, rdx
    jne .fail

    mov rax, 0x8000000000000000
    mov rcx, 2
    mul rcx
    test rax, rax
    jne .fail
    cmp rdx, 1
    jne .fail

    mov rax, -3
    imul rax, 7
    cmp rax, -21
    jne .fail

    mov rax, 0x4000000000000000
    imul rax, 2
    jno .fail

    mov rax, -7
    imul rax, rax, 6
    cmp rax, -42
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 11. Shifts and rotates, including carry transfer through RCL
; ----------------------------------------------------------------------
test_shifts:
    lea rsi, [rel g11]
    call print_string

    mov al, 0x81
    shl al, 1
    cmp al, 0x02
    jne .fail
    jc .carry_set
    jmp .fail
.carry_set:
    shr al, 1
    cmp al, 1
    jne .fail

    mov al, 0x80
    stc
    rcl al, 1
    jnc .fail
    cmp al, 1
    jne .fail

    mov al, 0x96
    rol al, 4
    ror al, 4
    cmp al, 0x96
    jne .fail

    mov rax, 0x8000000000000000
    sar rax, 63
    cmp rax, -1
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 12. Memory layout: little-endian loads, stores, and scaled indexing
; ----------------------------------------------------------------------
test_layout:
    lea rsi, [rel g12]
    call print_string

    lea rbx, [rel byte_sequence]
    mov eax, [rbx]
    cmp eax, 0x44332211
    jne .fail

    mov rax, [rel stack_test_value]
    mov [rel sum_value], rax
    mov rax, [rel sum_value]
    mov rdx, 0x123456789ABCDEF0
    cmp rax, rdx
    jne .fail

    mov byte [rbx + 4], 0xAA
    movzx eax, byte [rbx + 4]
    cmp eax, 0xAA
    jne .fail

    lea rbx, [rel array]
    mov rcx, 5
    mov rax, [rbx + rcx*8]
    cmp rax, 18
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 13. Stack preservation: a callee saves its nonvolatile register and locals
; ----------------------------------------------------------------------
test_stack_preservation:
    lea rsi, [rel g13]
    call print_string

    mov rbx, 0x55AA55AA55AA55AA
    mov rdi, 19
    mov rsi, 23
    call multiply_two
    cmp rax, 437
    jne .fail
    mov rax, 0x55AA55AA55AA55AA
    cmp rbx, rax
    jne .fail

    mov rax, [rel stack_test_value]
    push rax
    mov qword [rsp], 99
    cmp qword [rsp], 99
    jne .fail
    pop rax
    cmp rax, 99
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

multiply_two:
    push rbx
    mov rbx, rdi
    imul rbx, rsi
    mov rax, rbx
    pop rbx
    ret

; ----------------------------------------------------------------------
; 14. Loops and counters: LOOP, JRCXZ, and a descending counter
; ----------------------------------------------------------------------
test_loops:
    lea rsi, [rel g14]
    call print_string

    mov rcx, 4
    xor rax, rax
.count_up:
    add rax, rcx
    loop .count_up
    cmp rax, 10
    jne .fail

    xor rcx, rcx
    jrcxz .counter_zero
    jmp .fail
.counter_zero:
    mov rcx, 3
    xor rax, rax
.count_down:
    inc rax
    dec rcx
    jrcxz .done
    jmp .count_down
.done:
    cmp rax, 3
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 15. Bit scans: locate the first and highest set bits in nonzero values
; ----------------------------------------------------------------------
test_bit_scans:
    lea rsi, [rel g15]
    call print_string

    mov rax, 0x00100100
    bsf rcx, rax
    cmp rcx, 8
    jne .fail

    bsr rcx, rax
    cmp rcx, 20
    jne .fail

    mov rax, 1
    bts rax, 63
    bt rax, 63
    jnc .fail
    btr rax, 0
    bt rax, 0
    jc .fail
    bt rax, 63
    jnc .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 16. String fill and search: REP STOSB and REPNE SCASB
; ----------------------------------------------------------------------
test_string_fill:
    lea rsi, [rel g16]
    call print_string

    cld
    lea rdi, [rel copy_buffer]
    mov al, 'X'
    mov rcx, 16
    rep stosb

    lea rdi, [rel copy_buffer]
    mov rcx, 16
    mov al, 'X'
    repe scasb
    jne .fail
    test rcx, rcx
    jne .fail

    lea rdi, [rel copy_buffer]
    mov rcx, 16
    mov al, 'X'
    repne scasb
    jnz .fail
    cmp rcx, 15
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 17. Signed division edges: quotient truncates toward zero, remainder signs
; ----------------------------------------------------------------------
test_signed_division:
    lea rsi, [rel g17]
    call print_string

    mov rax, -101
    cqo
    mov rcx, 10
    idiv rcx
    cmp rax, -10
    jne .fail
    cmp rdx, -1
    jne .fail

    mov rax, 101
    cqo
    mov rcx, -10
    idiv rcx
    cmp rax, -10
    jne .fail
    cmp rdx, 1
    jne .fail

    mov rax, -99
    cqo
    mov rcx, 11
    idiv rcx
    cmp rax, -9
    jne .fail
    test rdx, rdx
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 18. Arithmetic flags: carry, borrow, signed overflow, and ADC/SBB results
; ----------------------------------------------------------------------
test_arithmetic_flags:
    lea rsi, [rel g18]
    call print_string

    mov al, 0x7F
    add al, 1
    jo .signed_overflow
    jmp .fail
.signed_overflow:
    mov rax, -1
    add rax, 1
    jnc .fail
    cmp rax, 0
    jne .fail

    mov rax, 10
    stc
    adc rax, 4
    cmp rax, 15
    jne .fail

    mov rax, 10
    stc
    sbb rax, 4
    cmp rax, 5
    jne .fail

    mov rax, 3
    sub rax, 5
    jnc .fail
    cmp rax, -2
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret
; ----------------------------------------------------------------------
; 19. Byte swapping: reverse byte order with BSWAP and verify round trips.
; ----------------------------------------------------------------------
test_byte_swap:
    lea rsi, [rel g19]
    call print_string

    mov rax, 0x0123456789ABCDEF
    bswap rax
    mov rdx, 0xEFCDAB8967452301
    cmp rax, rdx
    jne .fail
    bswap rax
    mov rdx, 0x0123456789ABCDEF
    cmp rax, rdx
    jne .fail

    mov eax, 0x11223344
    bswap eax
    cmp eax, 0x44332211
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 20. Sign extension: CBW, CWDE, CDQE, and a 32-bit signed boundary.
; ----------------------------------------------------------------------
test_sign_extension:
    lea rsi, [rel g20]
    call print_string

    mov al, 0x80
    cbw
    cmp ax, 0xFF80
    jne .fail
    cwde
    cmp eax, 0xFFFFFF80
    jne .fail
    cdqe
    cmp rax, -128
    jne .fail

    mov eax, 0x80000000
    cdqe
    cmp rax, -2147483648
    jne .fail

    mov al, 0x7F
    cbw
    cmp ax, 0x007F
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 21. Parity conditions: even parity flag behavior after TEST operations.
; ----------------------------------------------------------------------
test_parity:
    lea rsi, [rel g21]
    call print_string

    mov al, 0b00000011
    test al, al
    setp bl
    cmp bl, 1
    jne .fail

    mov al, 0b00000111
    test al, al
    setnp bl
    cmp bl, 1
    jne .fail

    xor al, al
    test al, al
    setz bl
    setp bh
    cmp bl, 1
    jne .fail
    cmp bh, 1
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 22. Exchange instructions: XCHG swaps values and XADD returns the old one.
; ----------------------------------------------------------------------
test_exchange:
    lea rsi, [rel g22]
    call print_string

    mov rax, 10
    mov rbx, 20
    xchg rax, rbx
    cmp rax, 20
    jne .fail
    cmp rbx, 10
    jne .fail

    mov rax, 10
    mov rbx, 5
    xadd rax, rbx
    cmp rax, 15
    jne .fail
    cmp rbx, 10
    jne .fail

    mov byte [rel copy_buffer], 0x12
    mov al, 0x34
    xchg al, [rel copy_buffer]
    cmp al, 0x12
    jne .fail
    cmp byte [rel copy_buffer], 0x34
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 23. Effective addresses: LEA computes base + scaled index + displacement.
; ----------------------------------------------------------------------
test_effective_addresses:
    lea rsi, [rel g23]
    call print_string

    mov rbx, 100
    mov rcx, 3
    lea rax, [rbx + rcx*4 + 8]
    cmp rax, 120
    jne .fail

    mov rbx, -40
    mov rcx, 5
    lea rax, [rbx + rcx*8 - 2]
    cmp rax, -2
    jne .fail

    lea rax, [rel array + 3*8]
    mov rdx, [rax]
    cmp rdx, 12
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 24. String comparisons: equal prefixes and early mismatch accounting.
; ----------------------------------------------------------------------
test_string_compare_edges:
    lea rsi, [rel g24]
    call print_string

    cld
    lea rsi, [rel source]
    lea rdi, [rel copy_buffer]
    mov rcx, 3
    repe cmpsb
    jne .fail
    test rcx, rcx
    jne .fail

    mov byte [rel copy_buffer], 'W'
    mov byte [rel copy_buffer + 1], 'X'
    lea rsi, [rel source]
    lea rdi, [rel copy_buffer]
    mov rcx, 4
    repe cmpsb
    je .fail
    cmp rcx, 2
    jne .fail
    cmp byte [rsi - 1], 'b'
    jne .fail
    cmp byte [rdi - 1], 'X'
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; 25. Byte extraction: isolate each byte using shifts and masks.
; ----------------------------------------------------------------------
test_byte_extraction:
    lea rsi, [rel g25]
    call print_string

    mov rax, 0x8877665544332211
    mov rbx, rax
    and ebx, 0xFF
    cmp ebx, 0x11
    jne .fail

    mov rbx, rax
    shr rbx, 8
    and ebx, 0xFF
    cmp ebx, 0x22
    jne .fail

    mov rbx, rax
    shr rbx, 32
    and ebx, 0xFF
    cmp ebx, 0x55
    jne .fail

    mov rbx, rax
    shr rbx, 56
    and ebx, 0xFF
    cmp ebx, 0x88
    jne .fail

    call report_pass
    ret
.fail:
    call report_fail
    ret

; ----------------------------------------------------------------------
; Output helpers. Linux write syscall: RAX=1, RDI=fd, RSI=buffer, RDX=len.
; ----------------------------------------------------------------------
print_string:
    push rbx
    mov rbx, rsi
    xor edx, edx
.count:
    cmp byte [rbx + rdx], 0
    je .write
    inc rdx
    jmp .count
.write:
    mov eax, SYS_write
    mov edi, STDOUT
    mov rsi, rbx
    syscall
    pop rbx
    ret

print_newline:
    lea rsi, [rel newline]
    jmp print_string

report_pass:
    push rsi
    lea rsi, [rel pass_msg]
    call print_string
    pop rsi
    ret

report_fail:
    inc qword [rel failures]
    push rsi
    lea rsi, [rel fail_msg]
    call print_string
    pop rsi
    ret

; Print unsigned integer in RAX as decimal.
; DIV is also used internally here to extract base-10 digits.

print_u64:
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    lea rsi, [rel number_buffer + 31]
    mov byte [rsi], 10
    mov rcx, 1
    mov ebx, 10
    test rax, rax
    jnz .digits
    dec rsi
    mov byte [rsi], '0'
    inc rcx
    jmp .emit
.digits:
    xor edx, edx
    div rbx
    add dl, '0'
    dec rsi
    mov [rsi], dl
    inc rcx
    test rax, rax
    jnz .digits
.emit:
    mov eax, SYS_write
    mov edi, STDOUT
    mov rdx, rcx
    syscall

    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret

print_i64:
    test rax, rax
    jns print_u64
    push rax
    push rsi
    lea rsi, [rel minus]
    call print_string
    pop rsi
    pop rax
    neg rax
    jmp print_u64

exit_process:
    mov eax, SYS_exit
    syscall

section .data
    divisor7 dq 7
