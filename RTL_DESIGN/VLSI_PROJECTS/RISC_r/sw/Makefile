# make        -> builds the demo and writes ../rtl/imem_ram.v and ../rtl/data_ram.v
# make dump   -> disassembly
CC      = riscv64-unknown-elf-gcc
OBJCOPY = riscv64-unknown-elf-objcopy
OBJDUMP = riscv64-unknown-elf-objdump
CFLAGS  = -march=rv32i -mabi=ilp32 -O1 -nostdlib -ffreestanding -fno-builtin -mno-relax \
          -fno-pic -Wall -Wextra -I. -Wl,-T,link.ld

all: ../rtl/imem_ram.v

prog.elf: crt0.S main.c link.ld
	$(CC) $(CFLAGS) -o $@ crt0.S main.c
text.bin: prog.elf
	$(OBJCOPY) -O binary -j .text $< $@
data.bin: prog.elf
	$(OBJCOPY) -O binary -j .rodata -j .data $< $@ || : > $@
../rtl/imem_ram.v: text.bin data.bin mkimage.py
	python3 mkimage.py text.bin data.bin ../rtl
dump: prog.elf
	$(OBJDUMP) -d $<
check: prog.elf
	@$(OBJDUMP) -d $< | awk '/^ +[0-9a-f]+:/{print $$3}' | sort -u | tr '\n' ' '; echo
clean:
	rm -f prog.elf text.bin data.bin

# ---- compile any program (used by ../run.sh):  make prog SRC=examples/hello.c OUT=../build
prog:
	mkdir -p $(OUT)
	$(CC) $(CFLAGS) -I. -o $(OUT)/prog.elf crt0.S $(SRC)
	$(OBJCOPY) -O binary -j .text $(OUT)/prog.elf $(OUT)/text.bin
	$(OBJCOPY) -O binary -j .rodata -j .data $(OUT)/prog.elf $(OUT)/data.bin || : > $(OUT)/data.bin
	@$(OBJDUMP) -d $(OUT)/prog.elf | awk '/^ +[0-9a-f]+:/{print $$3}' | sort -u | tr '\n' ' '; echo
	@ls -l $(OUT)/text.bin $(OUT)/data.bin
