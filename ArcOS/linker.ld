ENTRY(_start)

SECTIONS
{
    . = 0x100000;
    
    .text : {
        *(.text)
    }
    
    .data : {
        *(.data)
    }
    
    .bss : {
        *(.bss)
    }
    
    /DISCARD/ : {
        *(.pdata)
        *(.xdata)
        *(.eh_frame)
        *(.eh_frame_hdr)
    }
}