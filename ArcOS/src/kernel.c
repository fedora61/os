// VGA text mode buffer
#define VGA_ADDR 0xb8000
#define VGA_WIDTH 80
#define VGA_HEIGHT 25

void kmain(void) {
    volatile char *vga = (volatile char*)VGA_ADDR;
    
    // Clear screen
    for (int i = 0; i < VGA_WIDTH * VGA_HEIGHT * 2; i++) {
        vga[i] = 0;
    }
    
    // Print message
    const char *msg = "ArcOS test version";
    int pos = 0;
    while (msg[pos]) {
        vga[pos * 2] = msg[pos];
        vga[pos * 2 + 1] = 0x07;  // Light gray on black
        pos++;
    }
    
    // Hang
    while (1);
}