# Merlin32 build for VisiCalc
# Requires: Merlin32

MERLIN32 ?= ~/bin/Merlin32
SRC = vc.s
BIN = vc

.PHONY: build clean

build: $(BIN)

$(BIN): $(SRC)
	$(MERLIN32) . $(SRC)

clean:
	rm -f $(BIN) error_output.txt
