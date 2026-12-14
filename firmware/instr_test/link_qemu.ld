/* Linker script for QEMU virt machine */

OUTPUT_ARCH(riscv)

MEMORY
{
    ram         : ORIGIN = 0x80000000, LENGTH = 0x30000 /* 192 kB */
    stack       : ORIGIN = 0x80030000, LENGTH = 0x8000  /* 32 kB */
}

/* Stack information variables */
_min_stack      = 0x2000;   /* 8K - minimum stack space to reserve */
_stack_len     = LENGTH(stack);
_stack_start   = ORIGIN(stack) + LENGTH(stack);

ENTRY(reset_handler)

SECTIONS
{
    .vectors :
    {
        . = ALIGN(4);
        KEEP(*(.vectors))
        /* Ensure reset_handler is at the very beginning of the binary for QEMU */
        *(.text.reset_handler)
    } > ram

    .text : {
        . = ALIGN(4);
        *(.text)
        *(.text.*)
    }  > ram

    .rodata : {
        . = ALIGN(4);
        *(.srodata)
        *(.srodata.*)
        *(.rodata);
        *(.rodata.*)
    } > ram

    _data_load = LOADADDR(.data);
    .data : {
        . = ALIGN(4);
        _data_start = .;
        *(.sdata)
        *(.sdata.*)
        *(.data);
        *(.data.*)
        _data_end = .;
    } > ram

    /* Hardware MMIO regions have no meaning under QEMU: keep the objects in RAM
       (QEMU_MODE firmware never dereferences them). */
    .memcrypt :
    {
        . = ALIGN(4);
        *(.memcrypt)
    } > ram

    .prolead :
    {
        . = ALIGN(4);
        *(.prolead)
    } > ram

    .bss :
    {
        . = ALIGN(4);
        _bss_start = .;
        *(.sbss)
        *(.sbss.*)
        *(.bss)
        *(.bss.*)
        *(COMMON)
        _bss_end = .;
    } > ram

    /* ensure there is enough room for stack */
    .stack (NOLOAD): {
        . = ALIGN(4);
        . = . + _min_stack ;
        . = ALIGN(4);
        stack = . ;
        _stack = . ;
    } > stack
}
