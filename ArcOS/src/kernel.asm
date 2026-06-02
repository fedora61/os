[bits 64]
[global _start]
[extern kmain]

section .text
_start:
    mov rsp, 0x200000
    mov rbp, rsp
    cli
    call kmain
    cli
    hlt

section .bss
    resb 16384