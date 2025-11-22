[BITS 32]

global stack_canary_protect
global stack_canary_check_asm
global dep_enable_nx_bit
global cfi_verify_call_asm
global pac_sign_asm
global pac_auth_asm

section .text

stack_canary_protect:
    push ebp
    mov ebp, esp
    mov eax, [ebp+8]
    mov dword [eax], 0xDEADBEEF
    pop ebp
    ret

stack_canary_check_asm:
    push ebp
    mov ebp, esp
    mov eax, [ebp+8]
    mov edx, [eax]
    cmp edx, 0xDEADBEEF
    je .ok
    mov eax, 0
    jmp .end
.ok:
    mov eax, 1
.end:
    pop ebp
    ret

dep_enable_nx_bit:
    push ebp
    mov ebp, esp
    mov eax, cr0
    or eax, 0x80000000
    mov cr0, eax
    pop ebp
    ret

cfi_verify_call_asm:
    push ebp
    mov ebp, esp
    mov eax, [ebp+8]
    test eax, eax
    jz .invalid
    mov eax, 1
    jmp .end
.invalid:
    mov eax, 0
.end:
    pop ebp
    ret

pac_sign_asm:
    push ebp
    mov ebp, esp
    push ebx
    mov eax, [ebp+8]
    mov ebx, [ebp+12]
    xor eax, ebx
    mov ebx, 0x12345678
    xor eax, ebx
    mov ebx, 0x87654321
    mul ebx
    pop ebx
    pop ebp
    ret

pac_auth_asm:
    push ebp
    mov ebp, esp
    push ebx
    mov eax, [ebp+8]
    mov ebx, [ebp+12]
    mov ecx, eax
    shr ecx, 32
    and eax, 0xFFFFFFFF
    xor eax, ebx
    mov ebx, 0x12345678
    xor eax, ebx
    mov ebx, 0x87654321
    mul ebx
    cmp eax, ecx
    je .ok
    mov eax, 0
    jmp .end
.ok:
    mov eax, [ebp+8]
    and eax, 0xFFFFFFFF
.end:
    pop ebx
    pop ebp
    ret

