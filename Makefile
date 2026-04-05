# ============================================================
# Kernel Bootcamp Volume 1 — ARM32 Edition
# ============================================================

CROSS   := arm-none-eabi
CC      := $(CROSS)-gcc
AS      := $(CROSS)-as
LD      := $(CROSS)-ld
OBJCOPY := $(CROSS)-objcopy
OBJDUMP := $(CROSS)-objdump
READELF := $(CROSS)-readelf
NM      := $(CROSS)-nm
SIZE    := $(CROSS)-size

ARCH    := -mcpu=cortex-a15
CFLAGS  := $(ARCH) -nostdlib -nostartfiles -ffreestanding -O0 -g -Wall -Wextra
ASFLAGS := $(ARCH)

SRC     := src
BUILD   := build
LINKER  := linker

C_SRC   := $(wildcard $(SRC)/*.c)
S_SRC   := $(wildcard $(SRC)/*.s)
OBJS    := $(patsubst $(SRC)/%.c,$(BUILD)/%.o,$(C_SRC))
OBJS    += $(patsubst $(SRC)/%.s,$(BUILD)/%.o,$(S_SRC))

ELF     := $(BUILD)/kernel.elf
BIN     := $(BUILD)/kernel.bin

QEMU    := qemu-system-arm
QMACHINE:= -machine virt,highmem=off -cpu cortex-a15
QFLAGS  := $(QMACHINE) -m 128M -nographic -serial mon:stdio -semihosting -d int,cpu_reset -D /tmp/qemu.log

.PHONY: all clean run debug gdb inspect

all: $(BIN)

$(BUILD)/%.o: $(SRC)/%.c | $(BUILD)
	@echo "  CC   $<"
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/%.o: $(SRC)/%.s | $(BUILD)
	@echo "  AS   $<"
	$(CC) $(CFLAGS) -c $< -o $@

$(ELF): $(OBJS) $(LINKER)/kernel.ld
	@echo "  LD   $@"
	$(LD) -T $(LINKER)/kernel.ld -o $@ $(OBJS)
	$(SIZE) $@

$(BIN): $(ELF)
	@echo "  BIN  $@"
	$(OBJCOPY) -O binary $< $@

$(BUILD):
	mkdir -p $(BUILD)

clean:
	rm -rf $(BUILD)

run: all
	$(QEMU) $(QFLAGS) -kernel $(ELF)

debug: all
	@echo "GDB stub on :1234 — run 'make gdb' in another terminal"
	$(QEMU) $(QFLAGS) -s -S -kernel $(ELF)

gdb:
	gdb-multiarch $(ELF) \
	  -ex "target remote :1234" \
	  -ex "set architecture arm" \
	  -ex "break _start" \
	  -ex "continue"

inspect: all
	$(READELF) -h $(ELF)
	$(READELF) -S $(ELF)
	$(NM) --numeric-sort $(ELF) | head -20