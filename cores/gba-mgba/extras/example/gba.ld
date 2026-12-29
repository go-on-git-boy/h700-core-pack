SECTIONS {
  . = 0x08000000;
  .header : { KEEP(*(.header)) }
  .text : { *(.text*) *(.rodata*) }
  .bss 0x02000000 (NOLOAD) : { *(.bss*) *(COMMON) }
  /DISCARD/ : { *(.ARM.*) }
}
