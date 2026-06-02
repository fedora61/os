[bits 16]
[org 0x7c00]

start:
    ; Reset disk system first
    xor ah, ah
    mov dl, 0x80        ; First hard drive
    int 0x13
    jc disk_error
    
    ; Read Stage2 from disk
    mov ah, 0x02        ; BIOS read sectors
    mov al, 8           ; Read 8 sectors (safer, Stage2 up to 4KB)
    mov ch, 0           ; Cylinder 0
    mov cl, 2           ; Start from sector 2
    mov dh, 0           ; Head 0
    mov dl, 0x80        ; Drive 0x80 (first HDD)
    mov bx, 0x7e00      ; Load to 0x7e00
    int 0x13
    jc disk_error
    
    ; Verify we read at least 1 sector
    test al, al
    jz disk_error
    
    ; Jump to Stage2
    jmp 0x0000:0x7e00

disk_error:
    mov si, error_msg
    call print_string
    cli
    hlt

print_string:
    lodsb
    or al, al
    jz .done
    mov ah, 0x0e
    int 0x10
    jmp print_string
.done:
    ret

error_msg db "Disk error!", 0

times 510-($-$$) db 0
dw 0xaa55