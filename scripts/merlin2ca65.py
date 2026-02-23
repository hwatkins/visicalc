#!/usr/bin/env python3
"""Convert Merlin 6502 assembly source to ca65 syntax.

Usage: python3 merlin2ca65.py input.s > output.s

Handles:
- Comment conversion (* → ;)
- Directive conversion (EQU, ORG, DB, DCI, TYP, MX, HEX, ASC, DS)
- Label colon insertion
- DCI → .byte expansion (with high-bit toggle on last byte)
- Force-absolute addressing (| → a:)
- Address gap detection and .res padding insertion
- Auto-generation of equates for undefined labels
"""

import re
import sys

# Map Merlin ORG addresses to ca65 segment names
ORG_TO_SEGMENT = {
    "$800": "MAIN",
    "$200": "LOADER",
    "$0000": "ZPINIT",
}

# All 6502 opcodes
OPCODES_6502 = {
    "ADC", "AND", "ASL", "BCC", "BCS", "BEQ", "BIT", "BMI",
    "BNE", "BPL", "BRK", "BVC", "BVS", "CLC", "CLD", "CLI",
    "CLV", "CMP", "CPX", "CPY", "DEC", "DEX", "DEY", "EOR",
    "INC", "INX", "INY", "JMP", "JSR", "LDA", "LDX", "LDY",
    "LSR", "NOP", "ORA", "PHA", "PHP", "PLA", "PLP", "ROL",
    "ROR", "RTI", "RTS", "SBC", "SEC", "SED", "SEI", "STA",
    "STX", "STY", "TAX", "TAY", "TSX", "TXA", "TXS", "TYA",
}

# Implied (1-byte) opcodes
IMPLIED_OPCODES = {
    "BRK", "CLC", "CLD", "CLI", "CLV", "DEX", "DEY", "INX",
    "INY", "NOP", "PHA", "PHP", "PLA", "PLP", "RTI", "RTS",
    "SEC", "SED", "SEI", "TAX", "TAY", "TSX", "TXA", "TXS",
    "TYA",
}

# Merlin directives
MERLIN_DIRECTIVES = {
    "ORG", "TYP", "MX", "DB", "DW", "DS", "HEX", "DCI",
    "ASC", "EQU", "PUT", "USE", "DSK", "SAV", "LUP", "DFB",
    "DDB", "ADR", "ADRL", "DA", "XC",
}

ALL_MNEMONICS = OPCODES_6502 | MERLIN_DIRECTIVES


def parse_merlin_line(line):
    """Parse a Merlin source line into (label, opcode, operand, comment)."""
    if line.startswith("*"):
        return (None, None, None, line[1:])

    stripped = line.rstrip()
    if not stripped:
        return (None, None, None, None)

    if line[0] in (" ", "\t"):
        rest = line.lstrip()
        return _parse_opcode_operand(None, rest)

    parts = stripped.split(None, 1)
    first = parts[0]
    rest = parts[1] if len(parts) > 1 else ""

    if first.upper() in ALL_MNEMONICS:
        return _parse_opcode_operand(None, stripped)
    else:
        return _parse_opcode_operand(first, rest)


def _parse_opcode_operand(label, rest):
    """Parse opcode, operand, and inline comment from the remainder."""
    rest = rest.strip()
    if not rest:
        return (label, None, None, None)

    parts = rest.split(None, 1)
    opcode = parts[0]
    remainder = parts[1] if len(parts) > 1 else ""

    if opcode.upper() in ("DCI", "ASC", "HEX"):
        return (label, opcode, remainder, None)

    operand = remainder
    comment = None
    if ";" in remainder:
        idx = remainder.index(";")
        operand = remainder[:idx].rstrip()
        comment = remainder[idx + 1:]

    return (label, opcode, operand if operand else None, comment)


# --- Byte size calculation for 6502 instructions ---

def instruction_size(opcode, operand):
    """Calculate the byte size of a 6502 instruction."""
    up = opcode.upper()

    if up in IMPLIED_OPCODES:
        return 1

    if up == "ASL" or up == "LSR" or up == "ROL" or up == "ROR":
        if not operand or operand.upper() == "A":
            return 1  # accumulator mode

    if not operand:
        return 1

    op = operand.strip()

    # Immediate: #$xx
    if op.startswith("#"):
        return 2

    # Branches are always 2 bytes (opcode + relative offset)
    if up in ("BCC", "BCS", "BEQ", "BMI", "BNE", "BPL", "BVC", "BVS"):
        return 2

    # Strip off ,X ,Y ,S indexing for address analysis
    parts = op.split(",")
    base = parts[0].strip()
    index = parts[1].strip().upper() if len(parts) > 1 else None

    # Indirect modes
    if op.startswith("("):
        # (zp,X) or (zp),Y or (abs) for JMP
        if up == "JMP":
            return 3  # JMP ($xxxx)
        return 2  # (zp,X) or (zp),Y

    # Force-absolute with | prefix
    if base.startswith("|"):
        return 3

    # Determine address size
    addr_val = None
    if base.startswith("$"):
        hex_part = base[1:]
        try:
            addr_val = int(hex_part, 16)
        except ValueError:
            pass
        # Check hex digit count for addressing mode
        if len(hex_part) <= 2 and addr_val is not None and addr_val < 0x100:
            # ZP,Y only exists for LDX and STX; all other ,Y are absolute
            if index == "Y" and up not in ("LDX", "STX"):
                return 3  # absolute,Y (no ZP,Y for this opcode)
            return 2  # zero page
        return 3  # absolute

    # Label reference — assume 16-bit absolute
    return 3


def data_directive_size(opcode, operand):
    """Calculate the byte size of a data directive."""
    up = opcode.upper()

    if up in ("DB", "DFB"):
        # Count comma-separated values: DB $50,$2C = 2 bytes
        return operand.strip().count(",") + 1

    if up in ("DW", "DA"):
        return 2

    if up == "DS":
        # DS $100 → reserves that many bytes
        op = operand.strip()
        if op.startswith("$"):
            return int(op[1:], 16)
        return int(op)

    if up == "HEX":
        # HEX 03483818 → len/2 bytes
        return len(operand.strip()) // 2

    if up == "DCI":
        raw = _parse_dci_operand(operand)
        return len(raw)

    if up == "ASC":
        raw = _parse_asc_bytes(operand)
        return len(raw)

    return 0


def line_size(label, opcode, operand):
    """Calculate the byte size contribution of a parsed line."""
    if not opcode:
        return 0

    up = opcode.upper()

    # Skip directives that don't emit bytes
    if up in ("EQU", "ORG", "TYP", "MX"):
        return 0

    if up in OPCODES_6502:
        return instruction_size(opcode, operand)

    if up in ("DB", "DFB", "DW", "DA", "DS", "HEX", "DCI", "ASC"):
        return data_directive_size(opcode, operand)

    return 0


# --- DCI / ASC / HEX conversion ---

def _parse_dci_operand(operand):
    """Parse a DCI/ASC operand into a list of byte values."""
    result = []
    i = 0
    s = operand.strip()
    while i < len(s):
        if s[i] == "'":
            end = s.index("'", i + 1)
            for ch in s[i + 1 : end]:
                result.append(ord(ch))
            i = end + 1
        elif s[i] in " \t":
            i += 1
        else:
            hex_str = ""
            while i < len(s) and s[i] not in ("'", " ", "\t"):
                hex_str += s[i]
                i += 1
            for j in range(0, len(hex_str), 2):
                result.append(int(hex_str[j : j + 2], 16))
    return result

_parse_asc_bytes = _parse_dci_operand  # same parsing, different semantics


def convert_dci(operand):
    """Convert a Merlin DCI operand to ca65 .byte directives."""
    raw_bytes = _parse_dci_operand(operand)
    if not raw_bytes:
        return ";; empty DCI"
    raw_bytes[-1] ^= 0x80
    return format_byte_list(raw_bytes)


def convert_asc(operand):
    """Convert a Merlin ASC operand to ca65 .byte directive."""
    raw_bytes = _parse_asc_bytes(operand)
    return format_byte_list(raw_bytes)


def convert_hex(operand):
    """Convert Merlin HEX directive to ca65 .byte."""
    raw_bytes = []
    hex_str = operand.strip()
    for i in range(0, len(hex_str), 2):
        raw_bytes.append(int(hex_str[i : i + 2], 16))
    return format_byte_list(raw_bytes)


def format_byte_list(raw_bytes):
    """Format a list of byte values as a ca65 .byte directive."""
    if not raw_bytes:
        return ""
    lines = []
    for i in range(0, len(raw_bytes), 16):
        chunk = raw_bytes[i : i + 16]
        lines.append("    .byte " + ",".join(f"${b:02X}" for b in chunk))
    return "\n".join(lines)


def convert_operand_addressing(operand):
    """Convert Merlin addressing mode syntax to ca65."""
    if not operand:
        return operand
    if operand.startswith("|"):
        return "a:" + operand[1:]
    return operand


def label_address(label_name):
    """Extract the hex address from a label name like L2E98 → 0x2E98.

    Returns None if the label doesn't follow the Lxxxx convention.
    """
    if label_name and re.match(r"^L[0-9A-F]{4}$", label_name):
        return int(label_name[1:], 16)
    return None


# --- Main conversion ---

def collect_labels(lines):
    """Find defined and referenced labels."""
    defined = set()
    referenced = set()
    label_re = re.compile(r"\bL([0-9A-F]{4})\b")

    for line in lines:
        raw = line.rstrip("\n").rstrip("\r")
        label, opcode, operand, comment = parse_merlin_line(raw)

        if label:
            defined.add(label)

        if operand:
            for m in label_re.finditer(operand):
                referenced.add(m.group(0))

    return defined, referenced


def convert_line_simple(line):
    """Convert a single Merlin source line to ca65 syntax (no PC tracking)."""
    label, opcode, operand, comment = parse_merlin_line(line)

    if opcode is None and label is None and comment is not None:
        return ";" + comment

    if opcode is None and label is None and comment is None:
        return ""

    if opcode and opcode.upper() in ("TYP", "MX"):
        return f";; {line.rstrip()}"

    up = opcode.upper() if opcode else ""

    if up == "EQU":
        if label:
            return f"{label} = {operand}"
        return f";; orphan EQU: {line.rstrip()}"

    elif up == "ORG":
        val = operand.strip() if operand else ""
        if val.startswith("$"):
            val = "$" + val[1:].lstrip("0")
            if val == "$":
                val = "$0000"
        seg = ORG_TO_SEGMENT.get(val, None)
        if seg:
            directive = f'.segment "{seg}"'
        else:
            directive = f"    .org {val}"
        if label:
            return f"{label}:\n{directive}"
        return directive

    elif up in ("DB", "DFB"):
        operand_str = operand if operand else ""
        lbl = f"{label}: " if label else "    "
        return f"{lbl}.byte {operand_str}"

    elif up in ("DW", "DA"):
        operand_str = operand if operand else ""
        lbl = f"{label}: " if label else "    "
        return f"{lbl}.word {operand_str}"

    elif up == "DS":
        operand_str = operand if operand else ""
        lbl = f"{label}: " if label else "    "
        return f"{lbl}.res {operand_str}"

    elif up == "DCI":
        result = convert_dci(operand)
        if label:
            return f"{label}:\n{result}"
        return result

    elif up == "ASC":
        result = convert_asc(operand)
        if label:
            return f"{label}:\n{result}"
        return result

    elif up == "HEX":
        result = convert_hex(operand)
        if label:
            return f"{label}:\n{result}"
        return result

    else:
        op_str = ""
        if opcode:
            converted_operand = convert_operand_addressing(operand)
            if converted_operand:
                op_str = f"{opcode} {converted_operand}"
            else:
                op_str = opcode

        lbl = f"{label}: " if label else "    "
        result = f"{lbl}{op_str}"

        if comment:
            result += f" ; {comment}"
        return result


def convert_file(input_path):
    """Convert an entire Merlin source file to ca65 syntax.

    Uses a two-pass approach:
    1. Collect label definitions/references, compute undefined labels
    2. Convert lines while tracking program counter to detect and fill gaps
    """
    with open(input_path, "r") as f:
        lines = f.readlines()

    # Pass 1: collect labels
    defined, referenced = collect_labels(lines)
    undefined = referenced - defined

    # Emit header
    output = []
    output.append("; VisiCalc for Apple II")
    output.append("; Converted from Merlin syntax to ca65 syntax")
    output.append("; Original disassembly by Brutal Deluxe Software")
    output.append("")
    output.append('.setcpu "6502"')
    output.append("")

    # Emit equates for undefined labels
    if undefined:
        output.append("; Missing label definitions (addresses referenced but")
        output.append("; not labeled by the disassembler)")
        for sym in sorted(undefined):
            addr = sym[1:]
            output.append(f"{sym} = ${addr}")
        output.append("")

    # Pass 2: convert with PC tracking
    pc = None  # current program counter (None until first ORG)

    for raw_line in lines:
        line = raw_line.rstrip("\n").rstrip("\r")
        label, opcode, operand, comment = parse_merlin_line(line)

        # Handle ORG — reset PC
        if opcode and opcode.upper() == "ORG":
            val = operand.strip() if operand else ""
            if val.startswith("$"):
                val_norm = val[1:].lstrip("0") or "0"
                pc = int(val_norm, 16)
            output.append(convert_line_simple(line))
            continue

        # Check if this label implies an address different from current PC
        if label and pc is not None:
            expected = label_address(label)
            if expected is not None and expected > pc:
                gap = expected - pc
                output.append(
                    f"    .res {gap}"
                    f"  ; padding: ${pc:04X}-${expected - 1:04X}"
                    f" ({gap} bytes)"
                )
                pc = expected
            elif expected is not None and expected < pc:
                output.append(
                    f";; WARNING: label {label} expects ${expected:04X}"
                    f" but PC is at ${pc:04X}"
                )

        # Calculate size of this line and advance PC
        sz = line_size(label, opcode, operand)
        if pc is not None:
            pc += sz

        output.append(convert_line_simple(line))

    return "\n".join(output) + "\n"


def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <input.s>", file=sys.stderr)
        sys.exit(1)

    result = convert_file(sys.argv[1])
    sys.stdout.write(result)


if __name__ == "__main__":
    main()
