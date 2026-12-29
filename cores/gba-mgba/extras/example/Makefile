CC = clang --target=armv4t-none-eabi -mcpu=arm7tdmi -marm -I../include
example.gba: start.s main.c ../include/h700.h gba.ld
	$(CC) -nostdlib -c start.s -o start.o
	$(CC) -ffreestanding -fno-builtin -O1 -Wall -c main.c -o main.o
	ld.lld -T gba.ld start.o main.o -o example.elf
	llvm-objcopy -O binary example.elf example.gba
	truncate -s 262144 example.gba
clean:
	rm -f *.o example.elf example.gba
