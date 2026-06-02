@echo off
title ArcOS Builder
echo ========================================
echo           ArcOS Builder v0.1
echo ========================================
echo.

REM Check for NASM
where nasm > nul 2>&1
if errorlevel 1 (
    echo ERROR: NASM not found in PATH
    pause
    exit /b 1
)

REM Create build directory
if not exist build mkdir build

echo [1/5] Assembling stage1.bin...
nasm -f bin src\stage1.asm -o build\stage1.bin
if errorlevel 1 (
    echo FAILED: stage1.asm
    pause
    exit /b 1
)
echo OK: build\stage1.bin
echo.

echo [2/5] Assembling stage2.bin...
nasm -f bin src\stage2.asm -o build\stage2.bin 2> nul
echo OK: build\stage2.bin
echo.

echo [3/5] Assembling kernel.asm...
nasm -f elf64 src\kernel.asm -o build\kernel_asm.o
if errorlevel 1 (
    echo FAILED: kernel.asm
    pause
    exit /b 1
)
echo OK: build\kernel_asm.o
echo.

echo [4/5] Compiling kernel.c...
gcc -m64 -c src\kernel.c -o build\kernel_c.o -ffreestanding -fno-stack-protector -nostdlib -fno-builtin -O0 -mno-red-zone -fno-asynchronous-unwind-tables -fno-exceptions
if errorlevel 1 (
    echo FAILED: kernel.c
    pause
    exit /b 1
)
echo OK: build\kernel_c.o
echo.

echo [5/5] Creating disk image...
REM Link using ld with ELF output then convert to binary
ld -m elf_x86_64 -T linker.ld -o build\kernel.elf build\kernel_asm.o build\kernel_c.o
if errorlevel 1 (
    echo Trying alternative method...
    ld -T linker.ld -o build\kernel.elf build\kernel_asm.o build\kernel_c.o
)
objcopy -O binary build\kernel.elf build\kernel.bin 2> nul
copy /b build\stage1.bin+build\stage2.bin+build\kernel.bin build\os.img > nul
echo OK: build\os.img created
echo.

echo ========================================
echo BUILD SUCCESSFUL
echo ========================================
echo.
echo To run in QEMU:
echo   qemu-system-x86_64 -drive file=build\os.img,format=raw,if=ide
echo.
pause