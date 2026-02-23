# ca65/ld65 build for VisiCalc
# Requires: cc65 suite (brew install cc65)

SRC = vc.s
CFG = visicalc.cfg
OBJ = vc.o
BIN = visicalc.bin
LOADER = loader.bin
ZPINIT = zpinit.bin

.PHONY: build clean

build: $(BIN)

$(BIN): $(OBJ) $(CFG)
	ld65 -C $(CFG) $(OBJ)

$(OBJ): $(SRC)
	ca65 -o $(OBJ) $(SRC)

clean:
	rm -f $(OBJ) $(BIN) $(LOADER) $(ZPINIT)
