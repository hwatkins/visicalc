#!/usr/bin/env python3
"""Fix data-as-code in disassembled regions of merlin/vc.s.

The da65 disassembler misidentified data bytes as code instructions.
This script reads the source and binary, identifies data areas, and
replaces nonsensical instructions with proper data directives.

Usage: python3 scripts/fix_data_regions.py
"""

import re
import sys
from pathlib import Path

# Import line_size and parsing from the converter
sys.path.insert(0, str(Path(__file__).parent))
from merlin2ca65 import (
    parse_merlin_line,
    line_size,
    OPCODES_6502,
    MERLIN_DIRECTIVES,
)

# ---------------------------------------------------------------------------
# Configuration: data regions to fix
# ---------------------------------------------------------------------------

# Address ranges for bulk data regions: (start_addr, end_addr_exclusive, type)
# Types: 'hex_table', 'string_table', 'func_names'
BULK_REGIONS = [
    (0x505D, 0x50D2, 'hex_table'),     # Lookup/index tables
    (0x50D2, 0x53D5, 'string_table'),  # UI prompt strings (0x80-terminated)
    (0x53D5, 0x545B, 'func_names'),    # Operator chars + DCI function names
    (0x2756, 0x2848, 'hex_table'),     # Region 1 dispatch table
]

# Labels that must be preserved within data regions
# (they're referenced elsewhere in the code)
PRESERVE_LABELS = {
    # Lookup tables
    'L507C', 'L50B3', 'L50CE', 'L50D0',
    # String table
    'L50D3', 'L5149', 'L5155', 'L5179', 'L5220', 'L5280',
    'L5318', 'L5320', 'L5336', 'L53D5',
    # Function name table
    'L53E6',
    # Region 1 data table
    'L27C1', 'L27D6', 'L284C', 'L286F',
}

# EQU labels to remove (they become real labels in data regions,
# or were only referenced from misidentified instruction lines)
EQUS_TO_REMOVE = {
    'L5180', 'L5220', 'L5320', 'L5336', 'L53E6',
}

# Binary segment info
MAIN_SEG_BASE = 0x0800


# ---------------------------------------------------------------------------
# Build line→address mapping
# ---------------------------------------------------------------------------

def build_address_map(lines):
    """Build a mapping from 1-based line number to starting address.

    Returns: dict {line_number: address} and dict {address: line_number}
    """
    line_to_addr = {}
    addr_to_line = {}
    pc = None

    for i, raw in enumerate(lines):
        line = raw.rstrip('\n').rstrip('\r')
        label, opcode, operand, comment = parse_merlin_line(line)

        # Handle ORG
        if opcode and opcode.upper() == 'ORG':
            val = operand.strip() if operand else ''
            if val.startswith('$'):
                pc = int(val[1:].lstrip('0') or '0', 16)
            continue

        # Handle label-implied address gaps
        if label and pc is not None:
            m = re.match(r'^L([0-9A-F]{4})$', label)
            if m:
                expected = int(m.group(1), 16)
                if expected > pc:
                    pc = expected

        if pc is not None:
            line_to_addr[i] = pc
            if pc not in addr_to_line:
                addr_to_line[pc] = i

        sz = line_size(label, opcode, operand)
        if pc is not None:
            pc += sz

    return line_to_addr, addr_to_line


def find_lines_for_range(line_to_addr, start_addr, end_addr, total_lines):
    """Find the range of line indices covering [start_addr, end_addr).

    Only matches lines within the same segment — stops if address drops
    below start_addr (indicating a new ORG to a different segment).
    """
    first_line = None
    last_line = None

    for i in range(total_lines):
        addr = line_to_addr.get(i)
        if addr is None:
            continue
        if first_line is None:
            if start_addr <= addr < end_addr:
                first_line = i
                last_line = i
        else:
            if start_addr <= addr < end_addr:
                last_line = i
            elif addr >= end_addr:
                break  # past our region
            elif addr < start_addr:
                break  # new ORG / different segment

    return first_line, last_line


# ---------------------------------------------------------------------------
# Read binary data
# ---------------------------------------------------------------------------

def read_binary(binary_path, base_addr):
    """Read binary file and return bytes with base address."""
    data = Path(binary_path).read_bytes()
    return data, base_addr


def get_bytes(data, base, start, length):
    """Get bytes from binary at given address."""
    offset = start - base
    return data[offset:offset + length]


# ---------------------------------------------------------------------------
# Generate replacement lines for data regions
# ---------------------------------------------------------------------------

def make_hex_lines(data, base, start_addr, end_addr, labels_at):
    """Generate HEX directives for a data table region.

    labels_at: dict {address: label_name} for labels within the region.
    """
    raw = get_bytes(data, base, start_addr, end_addr - start_addr)
    lines = []
    pos = 0
    addr = start_addr

    while pos < len(raw):
        # Check if there's a label at this address
        if addr in labels_at:
            lines.append(labels_at[addr])

        # Find the next label or end of region
        chunk_end = len(raw)
        for label_addr in sorted(labels_at.keys()):
            if label_addr > addr:
                chunk_end = min(chunk_end, label_addr - start_addr)
                break

        # Emit HEX lines (up to 16 bytes per line)
        remaining = chunk_end - pos
        chunk_size = min(remaining, 16)
        if chunk_size <= 0:
            chunk_size = min(len(raw) - pos, 16)

        hex_str = ''.join(f'{b:02X}' for b in raw[pos:pos + chunk_size])
        lines.append(f' HEX {hex_str}')
        pos += chunk_size
        addr += chunk_size

    return lines


def make_string_table_lines(data, base, start_addr, end_addr, labels_at):
    """Generate ASC + DB $80 directives for the string table.

    Strings are 0x80-terminated in the binary.
    Labels are inserted at the correct byte offset, potentially splitting
    a string into two ASC directives.
    """
    raw = get_bytes(data, base, start_addr, end_addr - start_addr)
    lines = []
    pos = 0

    while pos < len(raw):
        addr = start_addr + pos

        # Check if there's a label at this address
        if addr in labels_at:
            lines.append(labels_at[addr])

        # Read until 0x80 terminator or next label
        string_bytes = []
        while pos < len(raw) and raw[pos] != 0x80:
            next_addr = start_addr + pos + 1
            string_bytes.append(raw[pos])
            pos += 1
            # Break at label boundaries (but not at current position)
            if next_addr in labels_at and pos < len(raw) and raw[pos] != 0x80:
                break

        if string_bytes:
            text = ''
            for b in string_bytes:
                if 0x20 <= b <= 0x7E:
                    text += chr(b)
                else:
                    text += f'\\x{b:02X}'
            text = text.replace("'", "''")
            lines.append(f" ASC '{text}'")

        # Emit the 0x80 terminator
        if pos < len(raw) and raw[pos] == 0x80:
            lines.append(' DB $80')
            pos += 1

    return lines


def make_func_name_lines(data, base, start_addr, end_addr, labels_at):
    """Generate directives for the function name table.

    Structure:
    - First 17 bytes: operator/token character table (indexed by X)
      Contains: + - ( NUL + - * / ^ ) , < < > > < =
    - Followed by DCI-encoded function names (last byte has high bit set)
      NA, ERROR, SUM, NPV, MIN, MAX, LOOKUP, COUNT, etc.
    """
    raw = get_bytes(data, base, start_addr, end_addr - start_addr)
    lines = []
    pos = 0
    addr = start_addr

    # Check for label at start
    if addr in labels_at:
        lines.append(labels_at[addr])

    # First section: 17 operator/token characters
    op_chars = raw[0:17]
    op_str = ','.join(f'${b:02X}' for b in op_chars)
    lines.append(f' DB {op_str}')
    pos = 17
    addr = start_addr + 17

    # DCI function names
    while pos < len(raw):
        # Check for label
        if addr in labels_at:
            lines.append(labels_at[addr])

        # Read DCI string: bytes until one with high bit set
        name_bytes = []
        while pos < len(raw):
            b = raw[pos]
            name_bytes.append(b)
            pos += 1
            if b & 0x80:
                break

        if not name_bytes:
            break

        # Format as DCI directive
        text = ''
        for b in name_bytes[:-1]:
            if 0x20 <= b <= 0x7E:
                text += chr(b)
            else:
                break
        last_char = name_bytes[-1] & 0x7F
        if 0x20 <= last_char <= 0x7E:
            text += chr(last_char)

        if text and all(0x20 <= b <= 0x7E for b in name_bytes[:-1]):
            lines.append(f" DCI '{text}'")
        else:
            # Fallback to HEX for non-printable sequences
            hex_str = ''.join(f'{b:02X}' for b in name_bytes)
            lines.append(f' HEX {hex_str}')

        addr = start_addr + pos

    return lines


# ---------------------------------------------------------------------------
# Fix inline data after JSR subroutines
# ---------------------------------------------------------------------------

def _has_misidentified_code(lines, first_line, last_line):
    """Check if any source lines in the range contain 6502 instructions.

    Returns True if any lines are decoded as instructions (not DB/HEX/etc),
    indicating the disassembler misidentified data as code.
    """
    for j in range(first_line, last_line + 1):
        jline = lines[j].rstrip('\n').rstrip('\r')
        _, jopcode, _, _ = parse_merlin_line(jline)
        if jopcode and jopcode.upper() in OPCODES_6502:
            return True
    return False


def _find_data_lines_exact(lines, line_to_addr, start_line, data_addr,
                           data_length):
    """Find source lines covering exactly the inline data bytes.

    Accumulates byte sizes from source lines until we've covered all
    data_length bytes.  When a misidentified instruction straddles the
    data/code boundary (consumes bytes beyond the inline data), we
    include that line but emit the FULL byte range it covers, so the
    replacement produces the exact same number of bytes.

    Returns (first_line, last_line, total_bytes) or None.
    """
    first_data_line = None
    last_data_line = None
    bytes_covered = 0

    for j in range(start_line, min(start_line + 30, len(lines))):
        ja = line_to_addr.get(j)
        if ja is None:
            continue

        jline = lines[j].rstrip('\n').rstrip('\r')
        jlabel, jopcode, joperand, _ = parse_merlin_line(jline)
        jsz = line_size(jlabel, jopcode, joperand)

        if ja >= data_addr and first_data_line is None:
            first_data_line = j

        if first_data_line is not None:
            bytes_covered += jsz
            last_data_line = j
            if bytes_covered >= data_length:
                break

    if first_data_line is None or last_data_line is None:
        return None

    return first_data_line, last_data_line, bytes_covered


def find_inline_jsr_l2336(lines, line_to_addr, data, base):
    """Find JSR L2336 calls and their 8-byte inline data.

    L2336 reads 8 bytes of inline floating-point data after the JSR.
    Only fixes regions containing misidentified instructions.
    Returns list of (data_start_line, data_end_line, replacement_lines).
    """
    fixes = []

    for i, raw in enumerate(lines):
        line = raw.rstrip('\n').rstrip('\r')
        label, opcode, operand, comment = parse_merlin_line(line)
        if (opcode and opcode.upper() == 'JSR' and
                operand and operand.strip().startswith('L2336')):
            addr = line_to_addr.get(i)
            if addr is None:
                continue

            data_addr = addr + 3
            data_length = 8

            result = _find_data_lines_exact(
                lines, line_to_addr, i + 1, data_addr, data_length)
            if result is None:
                continue

            first_data_line, last_data_line, total_bytes = result

            if not _has_misidentified_code(lines, first_data_line,
                                           last_data_line):
                continue

            # Read the full byte range from binary (may be > 8 if
            # last instruction straddled the boundary)
            all_bytes = get_bytes(data, base, data_addr, total_bytes)
            db_str = ','.join(f'${b:02X}' for b in all_bytes)
            replacement = [f' DB {db_str}']

            fixes.append((first_data_line, last_data_line, replacement))

    return fixes


def find_inline_jsr_l63b9(lines, line_to_addr, data, base):
    """Find JSR L63B9 calls and their FF-terminated inline data.

    L63B9 reads inline command table data terminated by $FF.
    Only fixes regions containing misidentified instructions.
    Returns list of (data_start_line, data_end_line, replacement_lines).
    """
    fixes = []

    for i, raw in enumerate(lines):
        line = raw.rstrip('\n').rstrip('\r')
        label, opcode, operand, comment = parse_merlin_line(line)
        if (opcode and opcode.upper() == 'JSR' and
                operand and operand.strip().startswith('L63B9')):
            addr = line_to_addr.get(i)
            if addr is None:
                continue

            data_addr = addr + 3

            # Read inline data from binary until $FF
            offset = data_addr - base
            end = offset
            while end < len(data) and data[end] != 0xFF:
                end += 1
            if end >= len(data):
                continue
            end += 1  # include the $FF
            data_length = end - offset

            if data_length <= 0 or data_length > 40:
                continue

            result = _find_data_lines_exact(
                lines, line_to_addr, i + 1, data_addr, data_length)
            if result is None:
                continue

            first_data_line, last_data_line, total_bytes = result

            if not _has_misidentified_code(lines, first_data_line,
                                           last_data_line):
                continue

            # Read the full byte range (may extend past $FF if last
            # instruction straddled the boundary)
            all_bytes = get_bytes(data, base, data_addr, total_bytes)
            replacement = []
            for chunk_start in range(0, len(all_bytes), 16):
                chunk = all_bytes[chunk_start:chunk_start + 16]
                db_str = ','.join(f'${b:02X}' for b in chunk)
                replacement.append(f' DB {db_str}')

            fixes.append((first_data_line, last_data_line, replacement))

    return fixes


# ---------------------------------------------------------------------------
# Remove orphaned EQU definitions
# ---------------------------------------------------------------------------

def find_referenced_labels(lines, skip_ranges):
    """Find all labels referenced in operand fields, excluding lines in skip_ranges."""
    referenced = set()
    label_re = re.compile(r'\bL([0-9A-F]{4})\b')
    skip_set = set()
    for start, end in skip_ranges:
        for i in range(start, end + 1):
            skip_set.add(i)

    for i, raw in enumerate(lines):
        if i in skip_set:
            continue
        line = raw.rstrip('\n').rstrip('\r')
        _, opcode, operand, comment = parse_merlin_line(line)
        if operand:
            for m in label_re.finditer(operand):
                referenced.add(m.group(0))

    return referenced


def find_equs_to_remove(lines, data, base, new_labels):
    """Find EQU lines that should be removed.

    Remove EQUs for labels that:
    1. Are explicitly in the EQUS_TO_REMOVE set, OR
    2. Are only referenced from lines that will be replaced with data directives
       (bogus labels from misidentified instructions)
    """
    to_remove = set()

    for i, raw in enumerate(lines):
        line = raw.rstrip('\n').rstrip('\r')
        label, opcode, operand, _ = parse_merlin_line(line)
        if label and opcode and opcode.upper() == 'EQU':
            if label in EQUS_TO_REMOVE:
                to_remove.add(i)
            elif label in new_labels:
                # This label is now defined as a real label in data
                to_remove.add(i)

    return to_remove


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    src_path = Path('merlin/vc.s')
    bin_path = Path('ca65/visicalc.bin')

    if not src_path.exists():
        print(f'Error: {src_path} not found', file=sys.stderr)
        sys.exit(1)
    if not bin_path.exists():
        print(f'Error: {bin_path} not found (run "make ca65" first)',
              file=sys.stderr)
        sys.exit(1)

    # Read source
    with open(src_path) as f:
        lines = f.readlines()

    # Read binary
    data, base = read_binary(bin_path, MAIN_SEG_BASE)

    # Build address map
    print('Building address map...')
    line_to_addr, addr_to_line = build_address_map(lines)

    # --------------- Collect all replacements ---------------
    # Each replacement is: (start_line, end_line, [replacement_lines])
    replacements = []
    new_label_set = set()  # labels that become real (defined in data)

    # --- Bulk data regions ---
    for region_start, region_end, region_type in BULK_REGIONS:
        print(f'Processing {region_type} ${region_start:04X}-${region_end:04X}...')

        first_line, last_line = find_lines_for_range(
            line_to_addr, region_start, region_end, len(lines))

        if first_line is None or last_line is None:
            print(f'  WARNING: Could not find lines for range', file=sys.stderr)
            continue

        # Compute the actual byte range covered by the replaced source lines.
        # The configured region_start may fall in the middle of a prior
        # instruction, so use the address of the first replaced line instead.
        actual_start = line_to_addr.get(first_line, region_start)
        # Compute actual end from the last replaced line
        last_raw = lines[last_line].rstrip('\n').rstrip('\r')
        ll, lo, lop, _ = parse_merlin_line(last_raw)
        actual_end = line_to_addr.get(last_line, region_end) + line_size(ll, lo, lop)

        if actual_start != region_start or actual_end != region_end:
            print(f'  Adjusted byte range: ${actual_start:04X}-${actual_end:04X}'
                  f' (configured ${region_start:04X}-${region_end:04X})')

        # Collect labels within this region from existing source
        labels_at = {}  # {address: label_name}
        for j in range(first_line, last_line + 1):
            jline = lines[j].rstrip('\n').rstrip('\r')
            jlabel, _, _, _ = parse_merlin_line(jline)
            if jlabel and re.match(r'^L[0-9A-F]{4}$', jlabel):
                label_addr = int(jlabel[1:], 16)
                if actual_start <= label_addr < actual_end:
                    labels_at[label_addr] = jlabel
                    new_label_set.add(jlabel)

        # Also check PRESERVE_LABELS for any that should be in this region
        for pl in PRESERVE_LABELS:
            m = re.match(r'^L([0-9A-F]{4})$', pl)
            if m:
                pl_addr = int(m.group(1), 16)
                if actual_start <= pl_addr < actual_end:
                    labels_at[pl_addr] = pl
                    new_label_set.add(pl)

        # Generate replacement lines using actual byte range
        if region_type == 'hex_table':
            rep_lines = make_hex_lines(data, base, actual_start, actual_end,
                                       labels_at)
        elif region_type == 'string_table':
            rep_lines = make_string_table_lines(data, base, actual_start,
                                                 actual_end, labels_at)
        elif region_type == 'func_names':
            rep_lines = make_func_name_lines(data, base, actual_start,
                                              actual_end, labels_at)
        else:
            continue

        print(f'  Lines {first_line+1}-{last_line+1} → '
              f'{len(rep_lines)} replacement lines')
        replacements.append((first_line, last_line, rep_lines))

    # --- Inline data after JSR L2336 ---
    print('Processing inline data after JSR L2336...')
    jsr2336_fixes = find_inline_jsr_l2336(lines, line_to_addr, data, base)
    for first, last, rep in jsr2336_fixes:
        addr = line_to_addr.get(first, 0)
        print(f'  Lines {first+1}-{last+1} (${addr:04X})')
        replacements.append((first, last, rep))

    # --- Inline data after JSR L63B9 ---
    print('Processing inline data after JSR L63B9...')
    jsr63b9_fixes = find_inline_jsr_l63b9(lines, line_to_addr, data, base)
    for first, last, rep in jsr63b9_fixes:
        addr = line_to_addr.get(first, 0)
        print(f'  Lines {first+1}-{last+1} (${addr:04X})')
        replacements.append((first, last, rep))

    # Sort replacements by start line (descending) to apply from bottom up
    replacements.sort(key=lambda r: r[0], reverse=True)

    # Check for overlapping replacements (sorted descending by start)
    for i in range(len(replacements) - 1):
        start_i, _, _ = replacements[i]      # later in file
        _, end_next, _ = replacements[i + 1]  # earlier in file
        if end_next >= start_i:
            print(f'  WARNING: overlapping replacements at lines '
                  f'{end_next+1} and {start_i+1}', file=sys.stderr)

    # --------------- Apply replacements ---------------
    print(f'\nApplying {len(replacements)} replacements...')
    for start, end, rep_lines in replacements:
        # Replace lines[start:end+1] with rep_lines
        new_lines = [line + '\n' for line in rep_lines]
        lines[start:end + 1] = new_lines

    # --------------- Remove orphaned EQU definitions ---------------
    # Rebuild address map after replacements (not needed for EQU removal)
    # Just scan for EQUs to remove
    print('Removing orphaned EQU definitions...')
    equs_removed = 0
    # Find EQU lines for labels in EQUS_TO_REMOVE or new_label_set
    i = 0
    while i < len(lines):
        line = lines[i].rstrip('\n').rstrip('\r')
        label, opcode, operand, _ = parse_merlin_line(line)
        if label and opcode and opcode.upper() == 'EQU':
            if label in EQUS_TO_REMOVE or label in new_label_set:
                del lines[i]
                equs_removed += 1
                continue
        i += 1

    # Also remove L-format EQU definitions that are no longer referenced
    # after our data fixes (e.g., bogus labels like L6F43 that came from
    # misidentified "JSR L6F43" decoding string data as instructions).
    # Only consider L[0-9A-F]{4} labels — never remove named EQUs like
    # KBD, COUT, INIT, etc.
    print('Scanning for unreferenced bogus EQUs...')
    all_referenced = set()
    label_re = re.compile(r'\bL([0-9A-F]{4})\b')
    l_equ_lines = {}  # {label: line_index} — only L-format EQUs

    for i, raw in enumerate(lines):
        line = raw.rstrip('\n').rstrip('\r')
        label, opcode, operand, _ = parse_merlin_line(line)
        if (label and opcode and opcode.upper() == 'EQU' and
                re.match(r'^L[0-9A-F]{4}$', label)):
            l_equ_lines[label] = i
        if operand:
            for m in label_re.finditer(operand):
                all_referenced.add(m.group(0))

    # Remove L-format EQUs that are defined but never referenced
    orphan_indices = []
    for label, idx in l_equ_lines.items():
        if label not in all_referenced:
            orphan_indices.append(idx)
            equs_removed += 1

    for idx in sorted(orphan_indices, reverse=True):
        del lines[idx]

    print(f'  Removed {equs_removed} EQU definitions')

    # --------------- Write output ---------------
    with open(src_path, 'w') as f:
        f.writelines(lines)

    print(f'\nDone! Updated {src_path}')
    print(f'Run "make convert && make ca65 && make merlin && make verify" '
          f'to validate.')


if __name__ == '__main__':
    main()
