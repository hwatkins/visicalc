# Memory Management

![Animated diagram of VisiCalc cell memory management](./memory-management.svg)

This document describes how VisiCalc stores cells in memory at the allocation level. The short version is:

- Every worksheet coordinate maps to a 2-byte directory entry.
- That directory entry is either `00 00` for an empty cell or a pointer to the first 8-byte cell block.
- Cell blocks come from a fixed pool initialized at startup.
- Long cell contents are stored as a linked chain of 8-byte blocks.
- Byte 0 bit 0 is reused as the allocator's free/allocated marker.

## Storage Model

There are two layers involved in cell storage:

1. A dense coordinate directory.
2. A block allocator for the actual cell payload.

The coordinate lookup happens in `L5F4C`, which converts the current column and row in `$95/$96` into the address of the cell's 2-byte descriptor in `$71/$72`.

Relevant code:

- [`ca65/vc.s` `L5F4C`](../ca65/vc.s)

The descriptor at `($71),0..1` is not the cell body. It is only the pointer to the first block for that cell. `L5F6B` loads those two bytes and turns them into a usable block pointer in `$6B/$6C`.

## Block Layout

The allocator manages memory in fixed 8-byte blocks:

- Bytes `0-1`: next-block pointer
- Bytes `2-7`: payload bytes

Bit 0 of byte 0 is overloaded:

- `1` means the block is free
- `0` means the block is in use

Whenever code wants to treat bytes `0-1` as a real pointer, it masks off bit 0 first. That happens in `L47A0`.

Relevant code:

- [`ca65/vc.s` `L47A0`](../ca65/vc.s)

## Pool Initialization

`L4855` sets up the allocator:

- It aligns the pool start to an 8-byte boundary.
- It stores the allocation bounds in `$766D-$7672`.
- It walks the pool in 8-byte increments.
- It writes `#$01` into byte 0 of each block, marking the block free.
- It counts the initialized blocks in `L6E2B/L6E2C`.

Relevant code:

- [`ca65/vc.s` `L4855`](../ca65/vc.s)

This is not a general heap. It is a simple fixed-block pool with a linear scan allocator.

## Allocation Path

`L4801` searches for a free block:

- Start from the current scan pointer in `$7671/$7672`.
- Move backward by 8 bytes.
- Read byte 0 of the candidate block.
- If bit 0 is clear, the block is in use, so keep scanning.
- If bit 0 is set, the block is free:
  - clear bytes 0 and 1
  - store the block address in `$69/$6A`
  - return success

Relevant code:

- [`ca65/vc.s` `L4801`](../ca65/vc.s)

`L4763` then links the newly found block into the cell:

- It preserves the previous first-block pointer from the directory entry.
- It writes the new block address into the directory entry.
- It stores the previous pointer into bytes `0-1` of the new block.

So insertion happens at the head of the chain rather than at the tail.

Relevant code:

- [`ca65/vc.s` `L4763`](../ca65/vc.s)

## Read Path

`L4B69` reads a cell by following the block chain:

- Resolve the current cell's descriptor through `L5F6B`.
- Copy bytes `2-7` from the current block into the temporary display/input buffer at `$714C`.
- Call `L4791` to load the next-block pointer from bytes `0-1`.
- Continue until the next pointer is zero.

Relevant code:

- [`ca65/vc.s` `L4B69`](../ca65/vc.s)
- [`ca65/vc.s` `L4791`](../ca65/vc.s)

This is why short cells fit in one block and longer formulas expand into additional linked blocks.

## Free Path

`L47C8` releases a block:

- Load the block pointer from `$69/$6A`.
- Copy the stored next-block pointer back out to `$69/$6A`.
- Zero bytes 0 and 1 in the current block.
- Decrement the block counter.

Relevant code:

- [`ca65/vc.s` `L47C8`](../ca65/vc.s)

Because the next-block pointer is returned before the block is cleared, the caller can walk and release an entire chain block by block.

## Compaction and Relocation

The code around `L4A99` handles moving cell block chains when memory layout changes. The routine temporarily marks blocks, allocates replacement blocks, copies the 8-byte contents, updates the descriptor pointers, and restores the chain.

Relevant code:

- [`ca65/vc.s` `L4A99`](../ca65/vc.s)

That is a relocation pass, not the ordinary per-cell allocation fast path.

## Relation To The Other "Cell Arrays"

`docs/ARCHITECTURE.md` also describes parallel arrays such as `$6F2C`, `$6FAB`, and `$70AC`. Those arrays are real, but they are not the allocator-backed persistent cell heap described here. They are working structures used by formula parsing, buffering, and indexed cell processing.

The allocation model for persistent cell contents is:

- coordinate directory entry
- pointer to first 8-byte block
- zero or more linked continuation blocks

## Worked Example

Suppose `B3` is currently empty:

- The coordinate directory entry for `B3` contains `00 00`.
- Editing `B3` allocates one 8-byte block.
- The directory entry is updated to point to that block.
- The first six payload bytes go into bytes `2-7`.
- If more bytes are needed, another free 8-byte block is allocated.
- The new block becomes the chain head and points to the prior head through bytes `0-1`.
- Reading the cell walks that chain and reconstructs the full encoded cell content.

The embedded SVG at the top of this document animates that sequence.
