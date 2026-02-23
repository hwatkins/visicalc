# VisiCalc Apple II — Top-level Makefile
#
# Targets:
#   make merlin   — build using Merlin32
#   make ca65     — build using ca65/ld65
#   make all      — build both
#   make verify   — build both and diff the main binaries
#   make disk     — create a .dsk Apple II disk image (from ca65 build)
#   make convert  — regenerate ca65/vc.s from the Merlin source
#   make clean    — clean all build artifacts
#   make deps     — install tooling via Homebrew

.PHONY: all merlin ca65 verify disk convert clean deps

all: merlin ca65

merlin:
	$(MAKE) -C merlin build

ca65:
	$(MAKE) -C ca65 build

convert:
	python3 scripts/merlin2ca65.py merlin/vc.s > ca65/vc.s

verify: merlin ca65
	@echo "Comparing binaries (Merlin32 concatenates all 3 segments)..."
	@cat ca65/visicalc.bin ca65/loader.bin ca65/zpinit.bin > /tmp/vc_ca65_combined.bin
	cmp merlin/vc /tmp/vc_ca65_combined.bin && echo "MATCH: binaries are identical" || echo "MISMATCH: binaries differ"
	@rm -f /tmp/vc_ca65_combined.bin

disk: ca65
	@echo "Creating DOS 3.3 disk image..."
	rm -f visicalc.dsk
	a2kit mkdsk -v 254 -d visicalc.dsk -o dos33 -t do -b
	python3 -c "import sys; stub=bytes([0xA2,0x00,0xBD,0x00,0x70,0x9D,0x00,0x02,0xE8,0xD0,0xF7,0xBD,0x00,0x71,0x9D,0x00,0x03,0xE8,0xD0,0xF7,0xAD,0x00,0x72,0x8D,0x00,0x04,0x4C,0x37,0x5A]).ljust(0x20,b'\xEA'); sys.stdout.buffer.write(stub+open('ca65/visicalc.bin','rb').read()+open('ca65/loader.bin','rb').read())" | a2kit put -d visicalc.dsk -f vc -t bin -a 0x7E0
	printf '10 PRINT CHR$$(4);"BRUN VC"\n' | a2kit tokenize -a 2049 -t atxt | a2kit put -d visicalc.dsk -f hello -t atok
	@echo "Disk image: visicalc.dsk"

clean:
	$(MAKE) -C merlin clean
	$(MAKE) -C ca65 clean
	rm -f visicalc.dsk

deps:
	brew install cc65
	@echo ""
	@echo "Optional: brew install merlin32  (for Merlin32 builds)"
	@echo "Optional: cargo install a2kit    (for disk image creation)"
