[bits 16]
[org 0x7e00]

start_stage2:
    ; Set DS to 0 for correct GDT addressing
    xor ax, ax
    mov ds, ax
    
    ; 1. Enable A20 line using BIOS
    mov ax, 0x2401
    int 0x15
    jc a20_failed
    
    ; 2. Load GDT
    lgdt [gdt_descriptor]
    
    ; 3. Enable Protected Mode
    mov eax, cr0
    or eax, 1
    mov cr0, eax
    
    ; 4. Far jump to 32-bit code
    jmp 0x08:protected_mode

a20_failed:
    cli
    hlt

[bits 32]
protected_mode:
    ; Set up segments
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, 0x9c000
    
    ; 5. Enable PAE
    mov eax, cr4
    or eax, 1 << 5
    mov cr4, eax
    
    ; 6. Set up PML4 at 0x1000
    mov dword [0x1000], 0x2003      ; PML4[0] -> PDPT at 0x2000
    
    ; 7. Set up PDPT at 0x2000
    mov dword [0x2000], 0x3003      ; PDPT[0] -> PDT at 0x3000
    
    ; 8. Clear entire PDT (4096 bytes: 0x3000 - 0x4000)
    mov edi, 0x3000
    mov ecx, 4096 / 4               ; 1024 dwords
    xor eax, eax
    rep stosd
    
    ; 9. Fill PDT with 2MB huge pages (identity map first 1GB)
    mov edi, 0x3000
    mov ecx, 512                    ; 512 entries = 1GB (512 * 2MB)
    mov eax, 0x83                   ; Present + Write + 2MB page
    
setup_pdt:
    mov dword [edi], eax            ; Lower 32 bits
    mov dword [edi + 4], 0          ; Upper 32 bits
    add eax, 0x200000               ; Next 2MB
    add edi, 8
    loop setup_pdt
    
    ; 10. Load PML4 into CR3
    mov eax, 0x1000
    mov cr3, eax
    
    ; 11. Enable Long Mode
    mov ecx, 0xC0000080             ; EFER MSR
    rdmsr
    or eax, 1 << 8                  ; Set LME bit
    wrmsr
    
    ; 12. Enable Paging
    mov eax, cr0
    or eax, 1 << 31
    mov cr0, eax
    
    ; 13. Far jump to 64-bit code
    jmp 0x18:long_mode

[bits 64]
long_mode:
    ; Set up 64-bit data segments
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    
    ; Set up stack
    mov rsp, 0x9c000
    mov rbp, rsp
    
    ; Clear interrupts
    cli
    
    ; For now, just print a character to VGA and halt
    mov qword [0xb8000], 0x0f420f58  ; "XB" in white on black
    hlt

; ----- GDT -----
align 8
gdt_start:
    dq 0x0000000000000000           ; Null descriptor
code32_desc:
    dw 0xffff                       ; Limit (low)
    dw 0x0000                       ; Base (low)
    db 0x00                         ; Base (mid)
    db 0x9a                         ; Access (code/exec)
    db 0xcf                         ; Flags + limit high
    db 0x00                         ; Base (high)
data_desc:
    dw 0xffff
    dw 0x0000
    db 0x00
    db 0x92                         ; Access (data)
    db 0xcf
    db 0x00
code64_desc:
    dw 0x0000
    dw 0x0000
    db 0x00
    db 0x9a                         ; 64-bit code
    db 0x20                         ; Flags (64-bit)
    db 0x00
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start