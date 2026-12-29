.section .header,"ax"
.arm
.global _start
_start:
  b main_entry
  .space 0x9C            @ the logo area: emulators don't need it
  .ascii "H700 EXAMPLE"
  .ascii "H7EX"
  .ascii "00"
  .byte 0x96
  .space 0x0D
  .space 0x10            @ 0xC0-0xCF stays empty: 0xC4-0xC9 is the cartridge clock's port
main_entry:
  ldr sp, =0x03007F00
  ldr r0, =main
  bx r0
