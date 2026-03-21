# VisiCalc Architecture Overview

This document describes the high-level architecture of VisiCalc (VC-208B0-AP2)
for the Apple II, based on analysis of the Brutal Deluxe disassembly and the
[VisiCalc User's Guide](10911-2212_VisiCalc_Apple_II_Jan82.pdf) (January 1982).

![Animated overview of the VisiCalc architecture flow](./architecture-process-flow.svg)

The animated overview above shows the main runtime path described in this
document:

- startup initializes hardware, workspace, and state
- the main loop polls the keyboard and drains the input queue
- command and edit handlers resolve the current cell and update storage
- formula parsing and recalculation run when cell contents change
- the display layer renders the updated window through Apple II ROM routines

## Memory Map

VisiCalc occupies three regions of the Apple II's 64K address space:

```
$0000-$00FF  Zero page — working variables, pointers, cell coordinates
$0200-$0400  Loader — secondary bootstrap and utility routines
$0800-$6FFF  Main program — code, data tables, and cell storage (26K)
  $0800-$0D88  Initialization, hardware setup, keyboard driver
  $0D89-$0F9A  Input processing, key queue management
  $0F9B-$234B  Screen display, cursor movement, character output
  $2E98-$3967  Cell editing, format commands, string output (L2905)
  $3968-$45A5  Error handling, DIF file I/O, disk operations
  $45A6-$5AE2  Formula parser, arithmetic engine, recalculation
  $5AE3-$5B42  Entry point, main loop
  $5B43-$63FF  Command dispatch, slash-command handlers
  $6400-$65FF  Inline data interpreter (L63B9), ROM banking, variables
  $6600-$6BFF  Lookup tables, character maps
  $6C00-$6FFF  Cell storage arrays, keyboard buffer, state variables
```

Two address ranges ($2356-$2E97 and $49D3-$57B3) were not decoded by the
original Flaming Bird Disassembler. These have been recovered by
disassembling the original binary with da65. The regions contain 62 entry
points (35 + 27) referenced by the surrounding code, including string
output (L2905), character output (L28ED), pointer increment (L2364),
cell navigation, and formula evaluation routines.

Several data areas within the da65-recovered regions were initially
misidentified as code. These have been corrected to proper data directives
(see `scripts/fix_data_regions.py`):
- String table at $50D2-$53D4 (~45 UI prompt strings)
- Lookup/index tables at $505D-$50D1
- Function name table at $53D5-$5400
- Data table at $2756-$2848
- Inline data following JSR L2336 (floating-point constants) and
  JSR L63B9 (encoded command streams)

### Zero Page ($00-$FF)

The zero page stores the most frequently accessed variables. Key allocations:

| Address | Purpose |
|---------|---------|
| $61-$62 | Screen row address calculation |
| $63-$64 | General-purpose pointer (cell data access) |
| $65-$66 | General-purpose pointer (display output) |
| $68-$6C | Cell address manipulation workspace |
| $71-$72 | Column/row working registers |
| $73-$7E | Recalculation workspace (swapped on each calc pass) |
| $75-$76 | Saved cell coordinates |
| $95-$96 | **Current cell row/column** (the most important variable pair) |
| $98     | Temp storage for Y register |
| $9B     | Current cell index in formula buffer |
| $9C-$9F | Pointer pairs for cell content access |
| $A6     | Indirect pointer for cell data |
| $B2-$B3 | Return address for inline data interpreter |

### Global State ($6E00-$6E2F)

| Address | Purpose |
|---------|---------|
| $6E01   | Mode/state byte |
| $6E02   | Recalculation generation counter (toggles each pass) |
| $6E06-$6E07 | Current cell column and row during recalc |
| $6E0D   | Recalculation-needed flag |
| $6E0E   | Error/iteration counter |
| $6E11   | Last key/action processed |
| $6E12   | Display mode selector |
| $6E14-$6E15 | Line pointer and boundary for input area |
| $6E2D   | Column count / boundary value |

### Workspace ($7600-$76FF)

| Address | Purpose |
|---------|---------|
| $760B-$760E | Display window: current col, current row, max col, max row |
| $760F   | Active column/row selector |
| $7613-$7614 | Column width values |
| $761C-$761D | Column/row indices during formatting |
| $7620-$763C | Arithmetic workspace (number parsing, decimal handling) |
| $7629   | Running column position accumulator |
| $7640-$7660 | Multi-byte arithmetic results and temporaries |
| $764B   | Saved stack pointer (for error recovery) |
| $764C-$764E | Bit flags for calculation/display state |
| $769B   | Inline data flag for L63B9 interpreter |

## Startup and Main Loop

### Entry Point ($0800)

```
$0800: JSR $5AE3    ; Main initialization
       JSR $B9C3    ; Applesoft BASIC cold-start vector
       JSR $03D0    ; DOS warmstart
       JSR $03D9    ; DOS command handler
       BCS $080E    ; Continue on carry
```

The entry point calls `L5AE3`, which never returns — it enters the main loop
directly.

### Initialization (L5AE3)

```
L5AE3: CLD              ; Clear decimal mode
       JSR L5ADD        ; → L0D89 (init variables) → L3968 (init state)
L5AE7: JSR L0DF0        ; Check keyboard, process input
       JSR L5B43        ; Update display / process commands
       JMP L5AE7        ; Loop forever
```

The main loop is a tight infinite loop that alternates between:
1. **L0DF0** — polling the keyboard and processing buffered input
2. **L5B43** — updating the display and processing spreadsheet commands

### Hardware Initialization (L0881)

Called during setup, this routine initializes the Apple II hardware through
ROM banking:

```
L0881: JSR L08B9        ; BIT RDROM1 — bank in ROM
       JSR INIT         ; Apple II hardware init ($FB2F)
       JSR L08B9        ; Bank ROM again
       JSR SETKBD       ; Set keyboard handler ($FE89)
       JSR L08B9
       JSR SETVID       ; Set video handler ($FE93)
       RTS
```

Each ROM call is wrapped with bank-switching (L08B9/L08BD) because VisiCalc
uses the Language Card RAM at $D000-$FFFF and must temporarily bank in the
ROM to call firmware routines.

## Keyboard Input

### Key Queue (L0E0C)

VisiCalc maintains a 32-byte circular buffer for keyboard input:

- **$68C9-$68E8** — 32-byte key buffer
- **$68EF** — write pointer (head)
- **$68F0** — read pointer (tail)

The keyboard polling routine:

```
L0E0C: BIT KBD          ; Test $C000 — key available?
       BMI L0E14        ; Yes — read it
       RTS              ; No — return

L0E14: LDA KBD          ; Read key value
       BIT KBDSTROBE    ; Clear keyboard strobe ($C010)
       AND #$7F         ; Strip high bit (Apple II convention)
       CMP #$03         ; Ctrl+C?
       BNE L0E2A        ; No — normal key
       JSR L0D9B        ; Yes — handle break
       LDA #$1B         ; Convert to Escape
```

Keys are placed in the circular buffer. If the buffer is full, VisiCalc beeps
the speaker (L0854).

## Display Engine

VisiCalc uses the Apple II's 40-column x 24-row text display. It does not
write directly to screen memory ($0400-$07FF) — instead it calls the Apple II
firmware `COUT` ($FDED) routine through ROM banking wrappers.

### Screen Layout

```
Row 0:  Command/status line (shows current command or cell content)
Row 1:  Entry/edit line (shows formula being entered)
Row 2:  Column headers (A  B  C  D  ... )
Row 3+: Cell grid (scrollable window into the spreadsheet)
Row 23: Status line
```

The visible window is tracked by:
- **$760B/$760C** — top-left cell column/row of the visible window
- **$760D/$760E** — right/bottom boundaries

### String Output (L2905)

The string output routine uses an inline-data pattern common in 6502 code.
The caller places a DCI-encoded string immediately after the JSR:

```
JSR L2905
DCI 'ERROR: '80      ; String data follows the JSR
; execution continues here after the string is printed
```

L2905 pulls the return address from the stack, reads the string bytes, outputs
them via L28ED (character output), then pushes the adjusted return address
back and returns past the string data.

The DCI encoding stores all characters as normal ASCII except the last byte,
which has its high bit toggled (XOR $80). This serves as a string terminator.

### Character Output (L28ED)

The workhorse character output routine. It sends a character to the screen at
the current cursor position, handling the ROM banking needed to call Apple II
firmware.

## Cell Storage

### Cell Arrays

VisiCalc stores cell data in parallel arrays indexed by cell number:

| Array | Size | Purpose |
|-------|------|---------|
| $6F2C | 127 bytes | Column index for each cell |
| $6FAB | 127 bytes | Cell type/attribute byte |
| $70AC | 127 bytes | Cell content/formula data |

The cell index ($9B) selects a cell across all three arrays. A maximum of
~127 cells can be active simultaneously.

- **$70A9** — current write pointer into the formula buffer
- **$9B** — current cell index

### Cell Types

The attribute byte at $6FAB,X encodes the cell type:
- **$FF** — empty/unused cell
- **$F0** — special marker (triggers specific handling)
- **$E9** — another special type
- **$C0-$DF** — cell with reference (low 5 bits index into $546C table)
- Other values — formula or literal content

### Cell Coordinates

Cell positions use row/column pairs stored in $95/$96. The column is typically
a letter (A-Z mapped to 0-25+) and the row is a number (1-254).

## Formula Evaluation

### Expression Parser (L45A6)

VisiCalc's formula parser is a recursive-descent evaluator:

```
L45A6: JSR L5E2F        ; Set up recalculation state
       JSR L45E6        ; Parse and evaluate expression
       STA $70AA        ; Store result
       STY $70AB
```

The parser handles:
- Numeric literals (integer and decimal, with scientific notation)
- Cell references (e.g., A1, B5) and cell ranges (A1...B5)
- Arithmetic operators: `+`, `-`, `*`, `/`, `^` (exponentiation)
- Parenthesized sub-expressions
- Built-in `@` functions (see below)

### Arithmetic Engine

The core arithmetic routines operate on multi-byte floating-point values:

| Routine | Operation |
|---------|-----------|
| L1D43   | Addition |
| L1DA8   | Subtraction |
| L1EE5-L1F54 | Multiplication (binary shift-and-add loop) |
| L1FA4   | Division |

Number parsing uses a workspace at $7620-$763C:
- **$762E-$762F** — accumulator for parsed values
- **$763A** — exponent/scale factor
- **$763B** — digit position counter
- **$763C** — decimal point flag

### Built-in @Functions

VisiCalc provides 31 built-in functions, all invoked with the `@` prefix.
The function name table is stored as DCI-encoded strings at L53E6, with an
operator/precedence table at L53D5.

**Aggregate functions** (operate on cell ranges):

| Function | Description |
|----------|-------------|
| @SUM     | Sum of values in a range |
| @MIN     | Minimum value |
| @MAX     | Maximum value |
| @COUNT   | Number of non-empty cells |
| @AVERAGE | Arithmetic mean |
| @NPV     | Net present value |
| @LOOKUP  | Table lookup (find value in a sorted range) |

**Mathematical functions**:

| Function | Description |
|----------|-------------|
| @ABS     | Absolute value |
| @INT     | Integer part (truncate toward zero) |
| @SQRT    | Square root |
| @EXP     | Exponential (e^x) |
| @LN      | Natural logarithm |
| @LOG10   | Common (base-10) logarithm |
| @PI      | The constant pi (3.14159...) |

**Trigonometric functions** (arguments in radians):

| Function | Description |
|----------|-------------|
| @SIN     | Sine |
| @COS     | Cosine |
| @TAN     | Tangent |
| @ASIN    | Arc sine (inverse sine) |
| @ACOS    | Arc cosine |
| @ATAN    | Arc tangent |

**Logical and special functions**:

| Function | Description |
|----------|-------------|
| @IF      | Conditional: @IF(cond, true_val, false_val) |
| @CHOOSE  | Select from list by index |
| @AND     | Logical AND |
| @OR      | Logical OR |
| @NOT     | Logical NOT |
| @TRUE    | Boolean true (1) |
| @FALSE   | Boolean false (0) |
| @NA      | "Not available" error value |
| @ERROR   | Explicit error value |
| @ISNA    | Test if value is @NA |
| @ISERROR | Test if value is an error |

Inline floating-point constants used by the math functions (e.g., polynomial
coefficients for @SIN, @EXP, @LN) are embedded directly after `JSR L2336`
instructions. L2336 reads the constant from the bytes following the JSR via
the return address on the stack.

### Recalculation Engine

When a cell value changes, VisiCalc recalculates all dependent cells. The
engine uses a generation-counting scheme:

1. **L6E02** stores the current generation counter, toggled each pass
2. The recalc loop iterates through all cells (counter in $73, limit in $79)
3. For each cell, L3A09 evaluates its formula
4. A **workspace swap** (L6217) exchanges 34 bytes of zero-page state
   ($73-$94) with a backup at $6DDF, allowing the display to remain stable
   while recalculation proceeds

```
L6217: LDX #$21            ; 34 bytes to swap
L6219: LDA $73,X           ; Load from working area
       LDY L6DDF,X         ; Load from backup
       STA L6DDF,X         ; Store working → backup
       STY $73,X           ; Store backup → working
       DEX
       BPL L6219
       LDA L6E02
       EOR #$01            ; Toggle generation counter
       STA L6E02
       RTS
```

This dual-buffer technique lets VisiCalc update cells without visual glitches.

## Command System

### Slash Commands

VisiCalc commands begin with `/`. The command prompt string at L50D3 lists
the available keys: `BCDEFGIMPRSTVW-`. Each maps to a handler dispatched
via the L63B9 inline data interpreter:

| Key | Command | Description | UI Prompt |
|-----|---------|-------------|-----------|
| /B  | Blank   | Clear a single cell | |
| /C  | Clear   | Clear entire spreadsheet | `Clear: Y N` |
| /D  | Delete  | Delete row or column | `Delete: R C` |
| /E  | Edit    | Edit current cell formula | `[Edit]` |
| /F  | Format  | Set cell display format | `Format: D G I L R $ *` |
| /G  | Global  | Global settings | `Global: C O R F` |
| /I  | Insert  | Insert row or column | `Insert: R C` |
| /M  | Move    | Move row or column | `Move: From...To` |
| /P  | Print   | Print to printer | |
| /R  | Replicate | Copy cells to a range | `Replicate: Source range` / `Target range` / `N=No change, R=Relative` |
| /S  | Storage | File operations (save/load) | `Storage: S L D I Q` |
| /T  | Titles  | Lock title rows/columns | `Titles: H V B N` |
| /V  | Version | Display version info | |
| /W  | Window  | Split window | `Window: H V 1 S U` |
| /-  | Repeat  | Fill cells with repeating character | |

The UI prompt strings are stored as ASCII with $80 terminators in the string
table at $50D2-$53D4.

### Format Sub-commands

The 7-byte table `'D$I*GRL'` at L319A maps format keys to handler indices:

| Key | Format | Description |
|-----|--------|-------------|
| D   | Default | Use global format setting |
| G   | General | Automatic (integer or decimal as needed) |
| I   | Integer | Whole numbers only |
| L   | Left    | Left-justified text |
| R   | Right   | Right-justified text |
| $   | Dollar  | Currency format with two decimal places |
| *   | Graph   | Bar chart using repeated characters |

### Inline Data Interpreter (L63B9)

VisiCalc uses a sophisticated inline-data interpreter for compact command
dispatch. Callers use `JSR L63B9` followed by an encoded data stream:

```
L63B9: PLA / PLA          ; Pull return address (points to data)
       STA $B2 / STA $B3  ; Store as data pointer
       ...
       LDA ($B2),Y        ; Read data bytes sequentially
```

Data byte encoding:
- **$00-$7F** — function code (looked up in dispatch table at $68EB)
- **$80-$FC** — string/literal data
- **$FD** — continuation flag
- **$FE** — end of stream
- **$FF** — indirect call (next bytes are a subroutine address)

This acts as a mini bytecode interpreter, allowing complex command menus to
be encoded very compactly.

## File I/O

### DIF Format

VisiCalc supports the Data Interchange Format (DIF) for importing and
exporting spreadsheet data. DIF is a text-based format with these sections:

```
TABLE                    ; Header
0,1
""
VECTORS                  ; Number of columns
0,<ncols>
""
TUPLES                   ; Number of rows
0,<nrows>
""
DATA                     ; Cell data follows
0,0
""
-1,0                     ; Start of row (BOT)
<type>,<value>           ; Cell values (1=number, 0=string)
...
EOD                      ; End of data
```

The DIF strings are visible in the source at L3534-L35AA as DCI-encoded
inline data used with the L2905 string output routine.

### Disk Error Messages

VisiCalc defines 10 disk error messages (L3964-L396D):

| # | Message |
|---|---------|
| 0 | Bad name syntax |
| 1 | Name too long |
| 2 | Not found |
| 3 | File type mismatch |
| 4 | Read |
| 5 | Write protected |
| 6 | Disk full |
| 7 | File locked |
| 8 | Too big |
| 9 | I/O |

Errors are displayed on the status line prefixed with `"ERROR: "`.

## Sound

VisiCalc makes two sounds by toggling the Apple II speaker at $C030:

### Short High Beep (L0854)
Used for: buffer full warning, calculation complete notification.
~192 speaker toggles with a short delay ($0C), producing a brief high-pitched
beep around 2-3 kHz.

### Low Tone (L0867)
Used for: error confirmation, warning.
~8 speaker toggles with a longer delay ($28), producing a short low-frequency
click.

The delay loop (L0875) is a nested `SEC/SBC #$01` loop that burns cycles
proportional to the delay value, giving precise timing control for the tone
frequency.

## ROM Banking

The Apple II's Language Card provides 16K of RAM at $D000-$FFFF that overlaps
the ROM. VisiCalc uses this RAM for additional storage but must temporarily
bank in the ROM whenever it needs to call firmware routines (INIT, HOME, COUT,
SETKBD, SETVID).

- **L08B9**: `BIT RDROM1` ($C08A) — reads the ROM bank switch
- **L08BD**: Manages the bank state via `LDA $C083,X` with the current bank
  index stored in **$65B5**

Every call to Apple II firmware follows the pattern:
```
JSR L08B9        ; Bank in ROM
JSR <firmware>   ; Call ROM routine
PHP              ; Save flags
JSR L08BD        ; Bank in Language Card RAM
PLP              ; Restore flags
```

## The Loader Segment ($0200-$0400)

The loader segment contains secondary routines that must reside in the
$0200-$03FF range (the Apple II's input buffer area). These routines handle:

- **L0200**: Recalculation entry point (calls the recalc engine and display
  update)
- **L0217**: Cell coordinate save/restore for mode changes
- **L0247**: Forward navigation (increment line pointer)
- **L025D**: Backward navigation (decrement line pointer)
- **L02B8-L0303**: Command execution loop with error handling and stack
  pointer save/restore for recovery
- **L036B-L03AB**: Cell array initialization (fills $70AC with $FF, clears
  $6F2C and $6FAB)
