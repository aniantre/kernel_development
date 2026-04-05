/* linker/kernel.ld — minimal version to get the first boot working */
OUTPUT_FORMAT("elf32-littlearm")
OUTPUT_ARCH(arm)
ENTRY(_start)

SECTIONS {
    . = 0x40000000;   /* QEMU -kernel loads here */

    .text ALIGN(4096) : {
        KEEP(*(.text.start))
        *(.text) *(.text.*)
    }
    .rodata ALIGN(4096) : { *(.rodata) *(.rodata.*) }
    .data   ALIGN(4096) : { *(.data) *(.data.*) }

    .bss ALIGN(4096) : {
        __bss_start = .;
        *(.bss) *(.bss.*) *(COMMON)
        __bss_end = .;
    }

    .stack ALIGN(4096) (NOLOAD) : {
        . = . + 0x4000;          /* 16 KB stack */
        __stack_top = .;
    }

    __kernel_end = .;

    /DISCARD/ : { *(.comment) *(.note*) *(.ARM.exidx*) }
}