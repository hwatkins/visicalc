*
* VisiCalc
*
*
* Disassembly by Brutal Deluxe Software
* Apple II hardware addresses
KBD EQU $C000                 ; Keyboard input register
KBDSTROBE EQU $C010           ; Keyboard strobe reset
SPKR EQU $C030                ; Speaker toggle
RDROM1 EQU $C08A              ; ROM read enable
INIT EQU $FB2F                ; Initialize system
HOME EQU $FC58                ; Clear screen
WAIT EQU $FCA8                ; Wait routine
COUT EQU $FDED                ; Character output
SETKBD EQU $FE89              ; Set keyboard as input
SETVID EQU $FE93              ; Set video as output
OUTPORT EQU $FE95             ; Output port
RESETV EQU $FFFC              ; Reset vector
* Missing label definitions (addresses referenced but
* not labeled by the disassembler)
* Process command
L0067 EQU $0067
L034F EQU $034F
L0800 EQU $0800
L2080 EQU $2080
L2902 EQU $2902
L2A42 EQU $2A42
L2D26 EQU $2D26
L408A EQU $408A
L5026 EQU $5026
L5720 EQU $5720
L5778 EQU $5778
L6159 EQU $6159
L7664 EQU $7664
LA980 EQU $A980
LAD80 EQU $AD80
LAE80 EQU $AE80
LE32C EQU $E32C
*---------------------------------------------------------*
* Disassembled with The Flaming Bird Disassembler *
* (c) Phoenix corp. 1992,93 - All rights reserved *
*---------------------------------------------------------*
 TYP BIN
 ORG $000800
 MX %11
 JSR L5AE3
 JSR $B9C3
 JSR $03D0
 JSR $03D9
 BCS L080E
* Jump table and version information
L080E BVS L0881               ; Branch to system initialization
 DB $10
 DB $64
 DB $67
 DB $62
 DB $6F
 DB $67
 DB $61
 DB $6B
 DB $7A
 DB $7B
 DB $7C
 DB $7D
 DB $7E
 DB $7F
 DB $80
 DB $81
 DB $82
 DB $83
 DB $20                       ; Space character
 DB $20                       ; Space character
 DB $42                       ; 'B' character
 DB $37                       ; '7' character
 DB $33                       ; '3' character
 DB $37                       ; '7' character
 DB $39                       ; '9' character
 DB $30                       ; '0' character
 DB $39                       ; '9' character
 DB $32                       ; '2' character
 DB $20                       ; Space character
 DB $20                       ; Space character
 DB $20                       ; Space character
 DB $20                       ; Space character
 DB $20                       ; Space character
 DB $20                       ; Space character
 DB $20                       ; Space character
 DB $20                       ; Space character
 DB $20                       ; Space character
 DB $20                       ; Space character
 DB $80
 DB $00
 DB $32                       ; '2' character
 DB $2E                       ; '.' character
 DB $30                       ; '0' character
 DB $38                       ; '8' character
 PHA
 LSR
 AND #$03
 ORA #$04
 STA $62
 PLA
 AND #$18
 BCC L084B
 ADC #$7F
L084B STA $61                 ; Store low byte of screen address
 ASL
 ASL
 ORA $61                      ; Combine with low byte
 STA $61                      ; Store final low byte
 RTS
* Sound bell
L0854 LDA #$40                ; Delay value
 JSR L0875                    ; Call delay routine
 LDY #$C0                     ; Loop counter
L085B LDA #$0C                ; Delay value
 JSR L0875                    ; Call delay routine
 LDA SPKR                     ; Toggle speaker
 DEY                          ; Decrement counter
 BNE L085B                    ; Continue loop
 RTS
* Sound click
L0867 LDY #$08                ; Loop counter
L0869 LDA #$28                ; Delay value
 JSR L0875                    ; Call delay routine
 LDA SPKR                     ; Toggle speaker
 DEY                          ; Decrement counter
 BNE L0869                    ; Continue loop
 RTS
* Delay routine
L0875 SEC
L0876 PHA
L0877 SBC #$01                ; Decrement A
 BNE L0877                    ; Continue inner loop
 PLA
 SBC #$01                     ; Decrement A
 BNE L0876                    ; Continue outer loop
 RTS
* Initialize system
L0881 JSR L08B9               ; Select ROM
 JSR INIT                     ; Initialize system
 PHP
 JSR L08BD                    ; Restore RAM
 PLP
 JSR L08B9                    ; Select ROM
 JSR SETKBD                   ; Set keyboard as input
 PHP
 JSR L08BD                    ; Restore RAM
 PLP
 JSR L08B9                    ; Select ROM
 JSR SETVID                   ; Set video as output
 PHP
 JSR L08BD                    ; Restore RAM
 PLP
 RTS
* Clear screen
L08A3 JSR L08B9               ; Select ROM
 JSR HOME                     ; Clear screen
 PHP
 JSR L08BD                    ; Restore RAM
 PLP
 RTS
 LDY #$27
 LDA #$A0
L08B3 STA ($61),Y             ; Store in screen memory
 DEY
 BPL L08B3                    ; Continue loop
 RTS
* Memory bank switching
L08B9 BIT RDROM1              ; Select ROM
 RTS
L08BD LDX L65B5               ; Get saved bank
 JMP L08CA                    ; Jump to bank switch
L08C3 LDX #$08                ; Bank 1
 JMP L08CA                    ; Jump to bank switch
L08C8 LDX #$00                ; Bank 0
L08CA STX L65B5               ; Save bank
 PHA
 LDA $C083,X                  ; Select RAM bank 1
 LDA $C083,X                  ; Select RAM bank 1 (required twice)
 PLA
 RTS
 JSR L08B9
 JMP (RESETV)
* Sound routines
L08DC JSR L0854               ; Sound bell
 RTS
L08E0 JSR L0867               ; Sound click
 RTS
* Utility routines
L08E4 CLC
 RTS
* Initialize memory
L08E6 LDX #$13                ; Init 19 bytes
 LDA #$00                     ; Zero value
L08EA STA L65B5,X             ; Clear memory
 DEX                          ; Decrement index
 BNE L08EA                    ; Continue loop
* Initialize display
L08F0 JSR L08A3               ; Clear screen
 LDX #$00                     ; Zero value
 STX L65B6                    ; Clear parameter
 STX L65B7                    ; Clear parameter
 CLC
 RTS
* Set window parameters
L08FD STX $63                 ; Store parameter pointer low byte
 STY $64                      ; Store parameter pointer high byte
 LDY #$05                     ; Copy 6 bytes
L0903 LDA ($63),Y             ; Get parameter
 STA L65B8,Y                  ; Store parameter
 DEY
 BPL L0903                    ; Continue copying
 LDA L65B9                    ; Get start position
 CMP L65BD                    ; Compare with end position
 BCC L0919                    ; Branch if start < end
 JSR L091D                    ; Process backward range
 JMP L091C                    ; Jump to return
L0919 JSR L093B               ; Process forward range
L091C RTS
* Process backward range
L091D LDA L65BB               ; Get range width
 CLC
 ADC L65B9                    ; Add start position
 SBC #$00                     ; Subtract 0 with carry
 STA L65BE                    ; Store end position
 LDY L65B9                    ; Get start position
L092C CPY L65BE               ; Compare with end position
 BCC L0933                    ; Branch if < end
 BNE L093A                    ; Branch if not equal
L0933 JSR L0950               ; Process position
 INY                          ; Increment position
 JMP L092C                    ; Continue loop
L093A RTS
* Process forward range
L093B LDA L65B9               ; Get start position
 CLC
 ADC L65BB                    ; Add range width
 TAY                          ; Transfer to Y
 DEY                          ; Decrement position
L0944 CPY L65B9               ; Compare with start position
 BCC L094F                    ; Branch if < start
 JSR L0950                    ; Process position
 DEY                          ; Decrement position
 BPL L0944                    ; Continue loop
L094F RTS
* Process screen position
L0950 STY L65BF               ; Store current position
 LDA L65BD                    ; Get end position
 SEC
 SBC L65B9                    ; Subtract start position
 CLC
 ADC L65BF                    ; Add current position
 STA L65C0                    ; Store destination position
 TAY                          ; Transfer to Y
 LDX L65BC                    ; Get destination column
 JSR L09A7                    ; Calculate screen address
 STX $65                      ; Store destination address low byte
 STY $66                      ; Store destination address high byte
 LDY L65BF                    ; Get current position
 LDX L65B8                    ; Get source column
 JSR L09A7                    ; Calculate screen address
 STX $63                      ; Store source address low byte
 STY $64                      ; Store source address high byte
 LDA L65B8                    ; Get source column
 CMP L65BC                    ; Compare with destination column
 BCC L0987                    ; Branch if source < destination
 JSR L099A                    ; Copy forward
 JMP L098A                    ; Jump to return
L0987 JSR L098E               ; Copy backward
L098A LDY L65BF               ; Restore current position
 RTS
* Copy backward (right to left)
L098E LDY L65BA               ; Get width
 DEY
L0992 LDA ($63),Y             ; Get source byte
 STA ($65),Y                  ; Store at destination
 DEY
 BPL L0992                    ; Continue loop
 RTS
* Copy forward (left to right)
L099A LDY #$00                ; Start at index 0
L099C LDA ($63),Y             ; Get source byte
 STA ($65),Y                  ; Store at destination
 INY
 CPY L65BA                    ; Compare with width
 BCC L099C                    ; Continue if < width
 RTS
* Calculate screen address
L09A7 STX L65C1+1             ; Store column
 TYA
 PHA
 LSR
 AND #$03                     ; Mask to 2 bits
 ORA #$04                     ; Set bit 2
 TAY                          ; Transfer to Y (high byte)
 PLA
 AND #$18                     ; Mask bits 3-4
 BCC L09B9                    ; Branch if carry clear
 ADC #$7F                     ; Add offset
L09B9 STA L65C1               ; Store low byte
 ASL
 ASL
 ORA L65C1                    ; Combine with low byte
 CLC
 ADC L65C1+1                  ; Add column
 TAX                          ; Transfer to X (low byte)
 BCC L09C9                    ; Branch if no carry
 INY                          ; Increment high byte
L09C9 RTS
* Get cursor position
L09CA LDX L65B6               ; Get cursor X
 LDY L65B7                    ; Get cursor Y
 JSR L09A7                    ; Calculate screen address
 STX $63                      ; Store address low byte
 STY $64                      ; Store address high byte
 LDY #$00                     ; Zero index
 RTS
* Save cursor position
L09DA TYA
 PHA                          ; Save Y
 TXA
 PHA                          ; Save X
 JSR L09F5                    ; Update cursor
 PLA                          ; Restore X
 STA L65B6                    ; Store cursor X
 PLA                          ; Restore Y
 STA L65B7                    ; Store cursor Y
 JSR L0A0D                    ; Update cursor
 RTS
* Restore cursor position
L09ED LDX L65B6               ; Get cursor X
 LDY L65B7                    ; Get cursor Y
 CLC
 RTS
* Update cursor (normal)
L09F5 BIT L65C1+2             ; Check flag
 CLC
 BMI L09FC                    ; Branch if negative
 RTS
L09FC LSR L65C1+2             ; Clear flag
 JSR L09CA                    ; Get cursor position
 LDA L65C7                    ; Get saved character
 STA ($63),Y                  ; Restore character at cursor
 CLC
 RTS
* Set cursor flag
L0A09 SEC
 ROR L65C1+2                  ; Set flag
* Update cursor (inverse)
L0A0D BIT L65C1+2             ; Check flag
 CLC
 BMI L0A14                    ; Branch if negative
 RTS
L0A14 JSR L09CA               ; Get cursor position
 LDA ($63),Y                  ; Get character at cursor
 STA L65C7                    ; Save character
 AND #$3F                     ; Mask to 6 bits
 ORA #$40                     ; Set inverse bit
 STA ($63),Y                  ; Store inverse character
 CLC
 RTS
 STA L65C4
 TAX
 BNE L0A2B
 RTS
L0A2B JSR L0A34               ; Output character
 DEC L65C4                    ; Decrement count
 BNE L0A2B                    ; Continue if not zero
 RTS
* Advance cursor
L0A34 LDX L65B6               ; Get cursor X
 LDY L65B7                    ; Get cursor Y
 INX
 CPX #$27                     ; Compare with 39
 BCC L0A4A                    ; Branch if < 39
 BEQ L0A4A                    ; Branch if = 39
 LDX #$00                     ; Reset X to 0
 INY
 CPY #$18                     ; Compare with 24
 BCC L0A4A                    ; Branch if < 24
 LDY #$00                     ; Reset Y to 0
L0A4A JSR L09DA               ; Save cursor position
 RTS
 PHA
 CMP #$60
 BCC L0A55
 AND #$5F
L0A55 AND #$3F                ; Mask to 6 bits
 JSR L0A6A                    ; Output character
 PLA                          ; Restore character
 RTS
* Output inverse character
L0A5C PHA                     ; Save character
 CMP #$60                     ; Compare with 96
 BCC L0A63                    ; Branch if < 96
 AND #$5F                     ; Convert to uppercase
L0A63 ORA #$80                ; Set inverse bit
 JSR L0A6A                    ; Output character
 PLA                          ; Restore character
 RTS
* Output character at cursor
L0A6A PHA                     ; Save character
 JSR L09CA                    ; Get cursor position
 PLA                          ; Restore character
 PHA                          ; Save character
 STA ($63),Y                  ; Store at cursor position
 JSR L0A34                    ; Advance cursor
 PLA                          ; Restore character
 CLC
 RTS
* Output normal character with save
L0A78 PHA                     ; Save character
 CMP #$60                     ; Compare with 96
 BCC L0A7F                    ; Branch if < 96
 AND #$5F                     ; Convert to uppercase
L0A7F AND #$3F                ; Mask to 6 bits
 PHA                          ; Save character
 JSR L09DA                    ; Save cursor position
 PLA                          ; Restore character
 JSR L0A6A                    ; Output character
 PLA                          ; Restore original character
 RTS
* Output flashing character
L0A8B PHA                     ; Save character
 AND #$3F                     ; Mask to 6 bits
 ORA #$40                     ; Set flash bit
 PHA                          ; Save character
 JSR L09DA                    ; Save cursor position
 PLA                          ; Restore character
 JSR L0A6A                    ; Output character
 PLA                          ; Restore original character
 RTS
* Output inverse character with save
L0A9A PHA                     ; Save character
 JSR L09DA                    ; Save cursor position
 PLA                          ; Restore character
 JSR L0A5C                    ; Output inverse character
 RTS
 JSR L09DA
 PLA
 CLC
 ADC #$01
 STA $65
 PLA
 ADC #$00
 STA $66
L0AB1 LDY #$00                ; Zero index
 LDA ($65),Y                  ; Get character from string
 INC $65                      ; Increment pointer low byte
 BNE L0ABB                    ; Branch if no overflow
 INC $66                      ; Increment pointer high byte
* Output string (continued)
L0ABB CMP #$80                ; Check for end of string marker
 BEQ L0AC5                    ; Branch if end of string
 JSR L0A5C                    ; Output character as flashing
 JMP L0AB1                    ; Continue with next character
L0AC5 JMP ($0065)             ; Jump to address after string
* Set text mode to flashing
L0AC8 SEC
 ROR L65C7+1                  ; Set text mode flag
 JSR L0AD3                    ; Continue to text output routine
 RTS
* Set text mode to normal
L0AD0 LSR L65C7+1             ; Clear text mode flag
* Output string at address
L0AD3 STX $65                 ; Store text address low byte
 STY $66                      ; Store text address high byte
 TAY                          ; Transfer length to Y
 CLC
 BNE L0ADC                    ; Branch if length not zero
 RTS
* Text output length check
L0ADC CMP #$FF                ; Check if length is $FF (special case)
 CLC
 BNE L0AE2                    ; Branch if not special case
 RTS
* Text output routine
L0AE2 STA L65C4+1             ; Store text length
 JSR L09CA                    ; Get cursor position
L0AE8 LDA ($65),Y             ; Get character from text
 BIT L65C7+1                  ; Check text mode
 BMI L0AFA                    ; Branch if flashing mode
 CMP #$60                     ; Check if lowercase
 BCC L0AF5                    ; Branch if not
 AND #$5F                     ; Convert to uppercase
L0AF5 ORA #$80                ; Set high bit for flashing
 JMP L0B02                    ; Jump to output
* Handle normal text mode
L0AFA CMP #$60                ; Check if lowercase
 BCC L0B00                    ; Branch if not
 AND #$5F                     ; Convert to uppercase
L0B00 AND #$3F                ; Mask for normal display
L0B02 STA ($63),Y             ; Store character at cursor position
 INY                          ; Move to next character
 CPY L65C4+1                  ; Compare with length
 BCC L0AE8                    ; Loop until all characters output
 LDA L65B6                    ; Get cursor X position
 CLC
 ADC L65C4+1                  ; Add text length
 STA L65B6                    ; Update cursor X position
 BCC L0B19                    ; Branch if no overflow
 INC L65B7                    ; Increment cursor Y position
L0B19 CLC
 RTS
* Character repeat routine - Normal mode
L0B1B TAY                     ; Transfer repeat count to Y
 TXA                          ; Transfer character to A
 CMP #$60                     ; Check if lowercase
 BCC L0B23                    ; Branch if not
 AND #$5F                     ; Convert to uppercase
L0B23 AND #$3F                ; Mask for normal display
 JSR L0B33                    ; Call character repeat helper
 RTS
* Character repeat routine - Flashing mode
L0B29 TAY                     ; Transfer repeat count to Y
 TXA                          ; Transfer character to A
 CMP #$60                     ; Check if lowercase
 BCC L0B31                    ; Branch if not
 AND #$5F                     ; Convert to uppercase
L0B31 ORA #$80                ; Set high bit for flashing
* Character repeat helper
L0B33 TAX                     ; Transfer character to X
 TYA                          ; Transfer repeat count to A
 CLC
 BNE L0B39                    ; Branch if count not zero
 RTS
* Character repeat count check
L0B39 CMP #$FF                ; Check if count is $FF (special case)
 CLC
 BNE L0B3F                    ; Branch if not special case
 RTS
* Character repeat implementation
L0B3F STA L65C4+1             ; Store repeat count
 TXA                          ; Transfer character to A
 PHA                          ; Save character
 JSR L09CA                    ; Get cursor position
 PLA                          ; Restore character
 LDY #$00                     ; Start at position 0
L0B4A STA ($63),Y             ; Store character at cursor position
 INY                          ; Move to next position
 CPY L65C4+1                  ; Compare with repeat count
 BCC L0B4A                    ; Loop until done
 CLC
 RTS
* Tab handling routine
L0B54 JSR L09DA               ; Save cursor position
L0B57 LDA L65B7               ; Get cursor Y position
 PHA                          ; Save Y position
 LDA L65B6                    ; Get cursor X position
 PHA                          ; Save X position
 LDA #$27                     ; Set column 39 (end of line)
 SEC
 SBC L65B6                    ; Subtract current X position
 BCS L0B71                    ; Branch if result positive
 PLA                          ; Restore X position
 STA L65B6                    ; Set cursor X position
 PLA                          ; Restore Y position
 STA L65B7                    ; Set cursor Y position
 CLC
 RTS
* Fill rest of line with spaces
L0B71 STA L65C4+1             ; Store number of spaces to output
 LDA #$00                     ; Zero value
 STA L65C4+2                  ; Initialize counter
L0B79 LDA #$20                ; Space character
 JSR L0A5C                    ; Output as flashing
 INC L65C4+2                  ; Increment counter
 LDY L65C4+2                  ; Get counter
 CPY L65C4+1                  ; Compare with target count
 BCC L0B79                    ; Loop if less
 BEQ L0B79                    ; Loop if equal
 PLA                          ; Restore X position
 STA L65B6                    ; Set cursor X position
 PLA                          ; Restore Y position
 STA L65B7                    ; Set cursor Y position
 CLC
 RTS
 SEC
 RTS
* Display mode handling routines
L0B97 LSR L65F4               ; Clear display mode flag 1
 LSR L65F5                    ; Clear display mode flag 2
 LDA #$00                     ; Zero value
 STA L6F28                    ; Clear buffer position
 LDX #$C3                     ; Load message address low byte
 LDY #$0C                     ; Load message address high byte
 JMP L0C32                    ; Jump to display routine
* Display error message
L0BA9 SEC
 ROR L65F5                    ; Set display mode flag 2
 LDX #$14                     ; Load error message address low byte
 LDY #$0C                     ; Load error message address high byte
 JMP L0C29                    ; Jump to error display routine
 JSR L2A87
 JSR L3B66
 STA L65F2
 SEC
 ROR L65F4
 LSR L65F5
 LDA L6E2D
 BNE L0BCC
 JMP L0C46
* Command display routine
L0BCC LDA #$00                ; Zero value
 STA L6F28                    ; Clear buffer position
 JSR L0CBC                    ; Call helper routine
 LDA L65F2                    ; Get command type
 BMI L0BE2                    ; Branch if negative
 LDA #$07                     ; Load message type 7
 SEC
 ROR L65F5                    ; Set display mode flag 2
 JMP L0BED                    ; Jump ahead
* Handle special command types
L0BE2 CMP #$80                ; Check if exactly $80
 BNE L0BEB                    ; Branch if not
 LDA #$06                     ; Load message type 6
 JMP L0BED                    ; Jump ahead
L0BEB LDA #$05                ; Load message type 5
L0BED JSR L4EB8               ; Call message handler
 LDA L65F2                    ; Get result
 BMI L0BFC                    ; Branch if negative
 LDX #$14                     ; Parameter
 LDY #$0C                     ; Parameter
 JMP L0C0B                    ; Jump to command handler
* Handle special command types
L0BFC CMP #$80                ; Check if exactly $80
 BNE L0C07                    ; Branch if not
 LDX #$8D                     ; Load message address low byte
 LDY #$32                     ; Load message address high byte
 JMP L0C0B                    ; Jump to display routine
L0C07 LDX #$86                ; Load message address low byte
 LDY #$32                     ; Load message address high byte
* Display message with context preservation
L0C0B JSR L0C32               ; Call display routine
 PHP
 JSR L2A87                    ; Call subroutine
 PLP
 RTS
 LDY L6F28
 BEQ L0C23
L0C19 LDA L6EAA,Y             ; Get character from buffer
 CMP #$20                     ; Compare with space
 BNE L0C23                    ; Branch if not space
 DEY                          ; Decrement position
 BNE L0C19                    ; Loop until non-space found
L0C23 STY L6F28               ; Store new buffer position
 JMP L2B90                    ; Jump to subroutine
* Error display setup
L0C29 LDA #$00                ; Zero value
 STA L6F28                    ; Clear buffer position
 SEC
 ROR L65F4                    ; Set display mode flag 1
* Message display routine
L0C32 STX L65F6               ; Store message address low byte
 STY L65F7                    ; Store message address high byte
 LDA #$FF                     ; Set maximum length
 STA L6F2B                    ; Store length
 JSR L0C62                    ; Call display helper
 BCC L0C43                    ; Branch if success
 RTS
* Display continuation
L0C43 JMP L0C52               ; Jump to next part
* Error handler
L0C46 JSR L0C4A               ; Call display routine
 RTS
* Display with status clear
L0C4A JSR L0C52               ; Call display routine
 JSR L2A87                    ; Call subroutine
 CLC
 RTS
* Main display routine
L0C52 LDA #$FF                ; Set maximum length
 STA L6F28                    ; Store in buffer position
 JSR L0F7C                    ; Call helper routine
 JSR L4EA0                    ; Call helper routine
 JSR L4EB2                    ; Call helper routine
 CLC
 RTS
* Input processing routine
* Checks for input and processes it
L0C62 BIT L68F1               ; Check input flag
 BPL L0C6C                    ; Branch if not set
 JSR L0C4A                    ; Call display routine
 SEC
 RTS
* Input handling loop
L0C6C JSR L0C91               ; Call input prompt routine
 BCC L0C62                    ; Loop if no input
 JSR L0D6A                    ; Process input
 BCC L0C90                    ; Branch if processed successfully
 JSR L0DA9                    ; Handle error
 LDA #$00                     ; Zero value
 STA L6E2D                    ; Clear input buffer
 LDA L6F2A                    ; Check repeat count
 BEQ L0C8D                    ; Branch if zero
L0C83 DEC L6F2A               ; Decrement repeat count
 BEQ L0C8D                    ; Branch if zero
 JSR L0D48                    ; Process character
 BCC L0C83                    ; Loop if successful
L0C8D JMP L0C62               ; Jump back to input loop
L0C90 RTS
* Input prompt display routine
L0C91 LDA #$08                ; Load parameter
 JSR L4EA2                    ; Call helper routine
 JSR L4EB2                    ; Call helper routine
 JSR L63B9                    ; Call string output routine
 DB $1B                       ; String data
 DB $C9                       ; Command table entry
 DB $0C                       ; Command table entry
 DB $FD                       ; Command table entry
 DB $0D                       ; Command table entry
 DB $BB                       ; Command table entry
 DB $5D                       ; Command table entry
 DB $80                       ; End of string marker
 DB $A9                       ; Command table entry
 DB $0C                       ; Command table entry
 DB $FF                       ; End of table marker
 JMP L0CD9                    ; Jump to input routine
 JSR L63B9
 DB $08
 DB $0E
 DB $0D
 DB $15
 DB $3D
 DB $0D
 DB $FF
 JSR L0E57
 JSR L08DC
 CLC
 RTS
* Buffer processing loop
* Processes characters in the buffer
L0CBC JSR L0D19               ; Process next character
 BCC L0CBC                    ; Loop until done
 CLC
 RTS
* Character processing loop
L0CC3 JSR L0D48               ; Process character
 BCC L0CC3                    ; Loop until done
 CLC
 RTS
 LDA L6E2D
 BNE L0CD4
 JSR L08E0
 CLC
 RTS
L0CD4 JSR L2AD1               ; Call helper routine
 CLC
 RTS
* Input character handling
L0CD9 LDA L68E9               ; Get normal input character
 BIT L65F5                    ; Check display mode
 BPL L0CE4                    ; Branch if normal mode
 LDA L68EA                    ; Get alternate input character
L0CE4 JSR L0E57               ; Get input
 CMP #$20                     ; Compare with space
 BCC L0CF2                    ; Branch if control character
 CMP #$7F                     ; Compare with delete
 BCS L0CF2                    ; Branch if delete or higher
 JMP L0CF7                    ; Jump to character processing
* Handle control characters
L0CF2 JSR L08DC               ; Sound beep
 CLC
 RTS
* Process input character
L0CF7 PHA                     ; Save character
 LDA L6E2D                    ; Get buffer length
 CLC
 ADC L6F28                    ; Add buffer position
 CMP #$7D                     ; Compare with maximum length
 BCC L0D09                    ; Branch if not full
 JSR L08E0                    ; Sound error beep
 PLA                          ; Restore character
 CLC
 RTS
* Add character to buffer
L0D09 PLA                     ; Restore character
 JSR L2A56                    ; Add to buffer
 CLC
 RTS
 JSR L0D19
 BCC L0D17
 JSR L08E0
L0D17 CLC
 RTS
* Process next character in buffer
L0D19 LDY L6E2D               ; Get buffer length
 BNE L0D20                    ; Branch if not empty
 SEC
 RTS
* Move characters in buffer
L0D20 LDA L6E2D,Y             ; Get character from buffer
 PHA                          ; Save character
 JSR L2AD1                    ; Call helper routine
 LDY L6F28                    ; Get buffer position
 BEQ L0D35                    ; Branch if at start
L0D2C LDA L6EAA,Y             ; Get character from buffer
 STA L6EAB,Y                  ; Move to next position
 DEY                          ; Decrement position
 BNE L0D2C                    ; Loop until done
L0D35 PLA                     ; Restore character
 STA L6EAB                    ; Store at buffer start
 INC L6F28                    ; Increment buffer position
 CLC
 RTS
 JSR L0D48
 BCC L0D46
 JSR L08E0
L0D46 CLC
 RTS
* Process backspace
L0D48 LDA L6F28               ; Get buffer position
 BNE L0D4F                    ; Branch if not at start
 SEC
 RTS
* Remove character from buffer
L0D4F LDA L6EAB               ; Get first character
 JSR L2A56                    ; Process character
 LDY #$01                     ; Start at position 1
L0D57 LDA L6EAB,Y             ; Get character from buffer
 STA L6EAA,Y                  ; Move to previous position
 INY                          ; Increment position
 CPY L6F28                    ; Compare with buffer end
 BCC L0D57                    ; Loop if not at end
 BEQ L0D57                    ; Loop if at end
 DEC L6F28                    ; Decrement buffer position
 CLC
 RTS
* Command processing
L0D6A BIT L65F4               ; Check display mode
 BPL L0D72                    ; Branch if normal mode
 JSR L0E57                    ; Get input
L0D72 JSR L0CBC               ; Process buffer
 JSR L0F6E                    ; Call helper routine
 LSR L65F3                    ; Clear flag
 JSR L0D86                    ; Call command handler
 CLC
 BIT L65F3                    ; Check flag
 BPL L0D85                    ; Branch if not set
 SEC
L0D85 RTS
* Jump to command handler
L0D86 JMP (L65F6)             ; Jump to address in L65F6
* Initialize display variables
L0D89 LDA #$00                ; Zero value
 LDX #$16                     ; Counter
L0D8D STA L68E8,X             ; Clear memory
 DEX                          ; Decrement counter
 BNE L0D8D                    ; Loop until done
 LDA #$FF                     ; Maximum value
 STA L6F28                    ; Set buffer position
 JMP L0DAF                    ; Jump to display routine
* Check and handle input flag
L0D9B BIT L68F1               ; Check input flag
 BPL L0DA1                    ; Branch if not set
 RTS
* Set input flag and sound beep
L0DA1 JSR L0DA9               ; Sound beep and clear flag
 SEC
 ROR L68F1                    ; Set input flag
 RTS
* Sound beep and clear input flag
L0DA9 JSR L0854               ; Sound high beep
 LSR L68F1                    ; Clear input flag
* Display refresh routine
L0DAF JSR L0F7C               ; Call display helper
 LSR L6E0D                    ; Clear flag
 LSR L68FB                    ; Clear flag
 BIT L68F2                    ; Check flag
 BPL L0DD5                    ; Branch if not set
 LSR L68F2                    ; Clear flag
 JSR L08B9                    ; Switch to ROM bank 1
 JSR L15DA                    ; Call ROM routine
 PHP
 JSR L08BD                    ; Restore ROM bank
 PLP
 BCC L0DD5                    ; Branch if carry clear
 LDX L6E11                    ; Check status
 BNE L0DD5                    ; Branch if not zero
 STA L6E11                    ; Store status
L0DD5 JSR L0DE4               ; Reset display counters
 JSR L0E0C                    ; Update display
 LDA L68EF                    ; Check display counter
 CMP L68F0                    ; Compare with target
 BNE L0DD5                    ; Loop until equal
 RTS
* Reset display counters
L0DE4 LDY #$00                ; Zero value
 STY L68EF                    ; Clear counter
 STY L68F0                    ; Clear target
 LSR L68EE                    ; Clear flag
 RTS
* Clear input flag and update display
L0DF0 BIT L68F1               ; Check input flag
 BPL L0DFD                    ; Branch if not set
 BIT L68F2                    ; Check display flag
 BPL L0DFD                    ; Branch if not set
 JSR L0DAF                    ; Update display
L0DFD LSR L68F1               ; Clear input flag
 RTS
* Set display parameters
L0E01 STX L68FC               ; Store X parameter
 STY L68FD                    ; Store Y parameter
 SEC
 ROR L68FB                    ; Set display flag
 RTS
* Keyboard input check routine
L0E0C PHP
 BIT KBD                      ; Check keyboard
 BMI L0E14                    ; Branch if key pressed
 PLP
 RTS
* Keyboard input handling
L0E14 PHA
 TXA
 PHA                          ; Save X
 TYA
 PHA                          ; Save Y
 LDA KBD                      ; Read keyboard
 BIT KBDSTROBE                ; Clear keyboard strobe
 AND #$7F                     ; Mask high bit
 CMP #$03                     ; Compare with CTRL-C
 BNE L0E2A                    ; Branch if not CTRL-C
 JSR L0D9B                    ; Handle special input
 LDA #$1B                     ; ESC character
L0E2A JSR L0E34               ; Add to input buffer
 PLA                          ; Restore Y
 TAY
 PLA                          ; Restore X
 TAX
 PLA
 PLP
 RTS
* Add character to input buffer
L0E34 TAY                     ; Transfer character to Y
 LDA L68EF                    ; Get buffer position
 TAX                          ; Transfer to X
 CLC
 ADC #$01                     ; Increment
 AND #$1F                     ; Mask to buffer size
 CMP L68F0                    ; Compare with buffer end
 BNE L0E48                    ; Branch if not at end
 JSR L0854                    ; Sound beep
 SEC
 RTS
* Store character in buffer
L0E48 STA L68EF               ; Update buffer position
 TYA                          ; Restore character
 STA L68C9,X                  ; Store in buffer
 CLC
 RTS
* Input and display update
L0E51 JSR L0E57               ; Get input
 JMP L0F8E                    ; Jump to display update
* Clear input flag
L0E57 LSR L68EE               ; Clear input flag
 RTS
* Display text routine
* Handles text display with formatting
L0E5B JSR L09F5               ; Check cursor state
 LDX #$00                     ; X position
 LDY #$02                     ; Y position
 JSR L09DA                    ; Set cursor position
 LDA #$00                     ; Zero value
 STA L68F5                    ; Clear offset
 LDA L6F2B                    ; Get text length
 CMP #$FF                     ; Check if special value
 BNE L0E74                    ; Branch if not
 LDA L6E2D                    ; Get buffer length
L0E74 STA L68FA               ; Store length
 EOR #$00                     ; Check if zero
 BEQ L0ED6                    ; Branch if zero
 CMP #$27                     ; Compare with 39
 BCS L0E86                    ; Branch if >= 39
 LDX #$2E                     ; Load text address low byte
 LDY #$6E                     ; Load text address high byte
 JMP L0E9F                    ; Jump to display
* Handle text longer than one line
L0E86 SEC
 SBC #$26                     ; Subtract 38
 STA L68F5                    ; Store offset
 LDA #$2E                     ; Base address low byte
 CLC
 ADC L68F5                    ; Add offset
 TAX                          ; Transfer to X
 LDA #$6E                     ; Base address high byte
 ADC #$00                     ; Add carry
 TAY                          ; Transfer to Y
 LDA L68FA                    ; Get length
 SEC
 SBC L68F5                    ; Subtract offset
* Display text with formatting
L0E9F BIT L68F7               ; Check format flag
 BPL L0EAA                    ; Branch if normal format
 JSR L0AD0                    ; Set normal text mode
 JMP L0ED6                    ; Jump to cursor handling
* Handle split text display
L0EAA PHA                     ; Save length
 LDA L68F7                    ; Get format flag
 SEC
 SBC L68F5                    ; Subtract offset
 PHA                          ; Save result
 BEQ L0EB8                    ; Branch if zero
 JSR L0AD0                    ; Set normal text mode
L0EB8 PLA                     ; Restore result
 STA L68F6                    ; Store split position
 CLC
 ADC #$2E                     ; Add to base address
 TAX                          ; Transfer to X
 LDA #$00                     ; Zero value
 ADC #$6E                     ; Add to high byte
 TAY                          ; Transfer to Y
 TXA
 CLC
 ADC L68F5                    ; Add offset
 TAX                          ; Transfer to X
 BCC L0ECE                    ; Branch if no carry
 INY
L0ECE PLA                     ; Restore length
 SEC
 SBC L68F6                    ; Subtract split position
 JSR L0AC8                    ; Set flashing text mode
* Cursor position handling
L0ED6 JSR L09ED               ; Restore cursor position
 STX L68F8                    ; Save X position
 STY L68F9                    ; Save Y position
 LDA L6F28                    ; Get buffer position
 BMI L0F09                    ; Branch if negative
 BEQ L0F09                    ; Branch if zero
 JSR L09ED                    ; Restore cursor position
 STX L68F5                    ; Save X position
 LDA #$28                     ; Line length (40)
 SEC
 SBC L68F5                    ; Subtract X position
 STA L68F5                    ; Store remaining space
 LDX #$AB                     ; Load buffer address low byte
 LDY #$6E                     ; Load buffer address high byte
 LDA L6F28                    ; Get buffer length
 CMP L68F5                    ; Compare with remaining space
 BCC L0F06                    ; Branch if less
 BEQ L0F06                    ; Branch if equal
 LDA L68F5                    ; Use remaining space
L0F06 JSR L0AD0               ; Set normal text mode
* Restore cursor position
L0F09 JSR L09ED               ; Restore cursor position
 CPY #$02                     ; Compare Y with 2
 BNE L0F13                    ; Branch if not equal
 JSR L0B57                    ; Handle tab
L0F13 LDX L68F8               ; Restore X position
 LDY L68F9                    ; Restore Y position
 JSR L09DA                    ; Set cursor position
 JMP L08E4                    ; Return with carry clear
* Cursor display routine
L0F1F BIT L6F29               ; Check cursor flag
 BMI L0F2C                    ; Branch if set
 BIT L6F28                    ; Check buffer position
 BPL L0F2C                    ; Branch if positive
 JMP L0F2F                    ; Jump ahead
L0F2C JSR L0A09               ; Turn cursor on
L0F2F JMP L08E4               ; Return with carry clear
* Set display format flag
L0F32 LDA L6F2B               ; Get text length
 CMP #$FF                     ; Check if special value
 BNE L0F3C                    ; Branch if not
 LDA L6E2D                    ; Get buffer length
L0F3C EOR #$00                ; Check if zero
 BNE L0F42                    ; Branch if not zero
 LDA #$FF                     ; Set to maximum
L0F42 STA L68F7               ; Store format flag
 RTS
* Shift buffer contents
L0F46 LDY #$00                ; Start at position 0
L0F48 LDA L6E2F,Y             ; Get character from buffer
 STA L6E2E,Y                  ; Move to previous position
 INY                          ; Increment position
 CPY #$7C                     ; Compare with buffer end
 BCC L0F48                    ; Loop until done
 LDA L6F2B                    ; Get text length
 CMP #$FF                     ; Check if special value
 BEQ L0F60                    ; Branch if special
 DEC L6F2B                    ; Decrement length
 JMP L0F65                    ; Jump ahead
L0F60 LDA #$7C                ; Maximum buffer size
 STA L6F2B                    ; Set length
L0F65 LDA L68F7               ; Get format flag
 BMI L0F6D                    ; Branch if negative
 DEC L68F7                    ; Decrement format flag
* Process input
L0F6D RTS
* Set input flags
L0F6E SEC
 ROR L68F3                    ; Set input flag 1
 SEC
 ROR L68F4                    ; Set input flag 2
 LDA #$00                     ; Zero value
 STA L6F2A                    ; Clear repeat count
 RTS
* Clear input flags
L0F7C LSR L68F3               ; Clear input flag 1
 LSR L68F4                    ; Clear input flag 2
 RTS
* Check input flag
L0F83 CLC
 BIT L68F4                    ; Check input flag 2
 BPL L0F8A                    ; Branch if not set
 SEC
L0F8A RTS
* Update display
L0F8B JSR L0DAF               ; Call display refresh
L0F8E JSR L0E0C               ; Check keyboard
 BIT L68F1                    ; Check input flag
 BPL L0F9B                    ; Branch if not set
 LDY #$1B                     ; ESC character
 JMP L0FFC                    ; Jump to input handler
* Check input mode
L0F9B BIT L68EE               ; Check input mode flag
 BPL L0FA4                    ; Branch if normal mode
 LDA L68EA                    ; Get alternate input character
 RTS
* Input buffer handling
L0FA4 LDA L68F3               ; Get input flag 1
 STA L68F4                    ; Store in flag 2
 BPL L0FC6                    ; Branch if not set
 LDX L6F2A                    ; Get repeat count
 CPX L6F28                    ; Compare with buffer position
 BCC L0FBC
 LSR L68F3
 LDY #$0D
 JMP L0FC3
L0FBC LDY L6EAB,X             ; Get character from buffer
 INX                          ; Increment position
 STX L6F2A                    ; Update position
L0FC3 JMP L0FFC               ; Jump to character handler
* Check display flag
L0FC6 BIT L68F2               ; Check display flag
 BPL L0FCE                    ; Branch if not set
 JMP L1069                    ; Jump to display handler
* Input processing loop
L0FCE JSR L0E0C               ; Check keyboard
 LDA L68F0                    ; Get buffer end
 CMP L68EF                    ; Compare with current position
 BNE L0FEB                    ; Branch if not equal
 BIT L68FE                    ; Check display flag
 BMI L0FE8                    ; Branch if set
 JSR L0E5B                    ; Display text
 JSR L0F1F                    ; Handle cursor
 SEC
 ROR L68FE                    ; Set display flag
L0FE8 JMP L0FCE               ; Loop back
* Process input character
L0FEB LSR L68FE               ; Clear display flag
 LDX L68F0                    ; Get buffer end
 LDA L68C9,X                  ; Get character from buffer
 INX                          ; Increment position
 TAY                          ; Transfer character to Y
 TXA                          ; Transfer position to A
 AND #$1F                     ; Mask to buffer size
 STA L68F0                    ; Update buffer end
* Character handler
* Processes input characters and sets appropriate flags
L0FFC JSR L100B               ; Process character
 BIT L68FB                    ; Check display flag
 BPL L1007                    ; Branch if not set
 JSR L1008                    ; Call display handler
L1007 RTS
* Jump to display handler
L1008 JMP (L68FC)             ; Jump to address in L68FC
* Character processing
* Sets flags based on character type (letter, number, control)
L100B SEC
 ROR L68EE                    ; Set input mode flag
 LDA #$00                     ; Zero value
 LDX #$03                     ; Counter
L1013 DEX                     ; Decrement counter
 STA L68EB,X                  ; Clear flag
 BNE L1013                    ; Loop until done
 TYA                          ; Transfer character to A
 AND #$7F                     ; Mask high bit
 CMP #$41                     ; Compare with 'A'
 BCC L1028                    ; Branch if less
 CMP #$5B                     ; Compare with '['
 BCS L1028                    ; Branch if greater or equal
 SEC
 ROR L68EC                    ; Set letter flag
L1028 CMP #$30                ; Compare with '0'
 BCC L1036                    ; Branch if less
 CMP #$39                     ; Compare with '9'
 BCC L1032                    ; Branch if less
 BNE L1036                    ; Branch if not equal
L1032 SEC
 ROR L68ED                    ; Set number flag
L1036 CMP #$08                ; Compare with backspace
 BNE L103D                    ; Branch if not equal
 ROR L68EB                    ; Set control flag
L103D CMP #$15                ; Compare with CTRL-U
 BNE L1044                    ; Branch if not equal
 ROR L68EB                    ; Set control flag
L1044 STA L68E9               ; Store character
 STA L68EA                    ; Store character (alternate)
 CMP #$61                     ; Compare with 'a'
 BCC L105B                    ; Branch if less
 CMP #$7B                     ; Compare with '{'
 BCS L105B                    ; Branch if greater or equal
 SEC
 ROR L68EC                    ; Set letter flag
 AND #$5F                     ; Convert to uppercase
 STA L68EA                    ; Store uppercase character
L105B CLC
 RTS
* Set display flags
L105D LDA #$FF                ; Maximum value
 STA L68F2                    ; Set display flag
 STA L6E0D                    ; Set flag
 STA L6E0E                    ; Set flag
 RTS
* Display handler
L1069 BIT L68F1               ; Check input flag
 BMI L1095                    ; Branch if set
 LDA #$00                     ; Zero value
 STA L6E11                    ; Clear status
 JSR L08B9                    ; Switch to ROM bank 1
 JSR L14D8                    ; Call ROM routine
 PHP
 JSR L08BD                    ; Restore ROM bank
 PLP
 BCS L1088                    ; Branch if carry set
 AND #$7F                     ; Mask high bit
 BEQ L1088                    ; Branch if zero
 TAY                          ; Transfer to Y
 JMP L0FFC                    ; Jump to character handler
* Handle special input
L1088 CMP #$03                ; Compare with CTRL-C
 BNE L108E                    ; Branch if not equal
 LDA #$00                     ; Zero value
L108E STA L6E11               ; Store status
 SEC
 ROR L68F1                    ; Set input flag
L1095 JMP L0F8B               ; Jump to display update
* Save and restore registers
L1098 LDA $7541               ; Load register
 PHA                          ; Save register
 LDA $74FA                    ; Load register
 PHA                          ; Save register
 JSR L10AF                    ; Call subroutine
 PLA                          ; Restore register
 STA $74FA                    ; Store register
 PLA                          ; Restore register
 STA $74F9                    ; Store register
 STA $7541                    ; Store register
 RTS
* Initialize data structures
L10AF JSR L1AB5               ; Call helper routine
 LDX #$66                     ; Counter
 LDA #$00                     ; Zero value
L10B6 STA $74DB,X             ; Clear memory
 DEX                          ; Decrement counter
 BPL L10B6                    ; Loop until done
 LDA $05F8                    ; Load configuration
 STA $7541                    ; Store configuration
 STA $74F9                    ; Store configuration
 STA $7507                    ; Store configuration
 LDA #$01                     ; Value 1
 STA $74F8                    ; Store parameter
 STA $74FA                    ; Store parameter
 LDA #$09                     ; Value 9
 STA $74FE                    ; Store parameter
 LDA #$75                     ; Value $75
 STA $74FF                    ; Store parameter
 LDA #$00                     ; Zero value
 STA $7509                    ; Clear parameter
 LDA #$01                     ; Value 1
 STA $750A                    ; Store parameter
 LDA #$EF                     ; Value $EF
 STA $750B                    ; Store parameter
 LDA #$D8                     ; Value $D8
 STA $750C                    ; Store parameter
 LDA #$FF                     ; Maximum value
 STA $753C                    ; Set flag
* Clear flags
L10F3 LDX #$02                ; Counter
 LDA #$FF                     ; Maximum value
L10F7 STA L65FB,X             ; Set flag
 DEX                          ; Decrement counter
 BPL L10F7                    ; Loop until done
 RTS
* Command processing routine
L10FE LDA #$80                ; Command value
 JSR L1119                    ; Process command
 BCC L1106                    ; Branch if successful
 RTS
L1106 BIT $753B               ; Check flag
 PHP
 JSR L15DA                    ; Call ROM routine
 PLP
 CLC
 BPL L1112                    ; Branch if positive
 SEC
L1112 RTS
* Command initialization
L1113 JSR L1AB5               ; Call helper routine
 JMP L1124                    ; Jump ahead
* Process command
L1119 JSR L1AB5               ; Call helper routine
 PHA                          ; Save command
 LSR $74DF                    ; Clear flag
 JSR L11ED                    ; Call helper routine
 PLA                          ; Restore command
* Command execution
L1124 PHA                     ; Save command
 JSR L15DA                    ; Call ROM routine
 JSR L10F3                    ; Clear flags
 LSR $7540                    ; Clear flag
 PLA                          ; Restore command
 JSR L1219                    ; Call command handler
 JSR L123C                    ; Process result
 LDX #$00                     ; Zero index
* Process buffer
L1137 LDA $750D,X             ; Get character from buffer
 CMP #$20                     ; Compare with space
 BEQ L114B                    ; Branch if space
 CMP #$2C                     ; Compare with comma
 BEQ L115B                    ; Branch if comma
 BIT $753B                    ; Check flag
 BPL L115B                    ; Branch if not set
 JSR L1AF1                    ; Call error handler
 DB $07                       ; Error code 7
L114B INX                     ; Increment position
 CPX #$28                     ; Compare with buffer end
 BCC L1159                    ; Branch if less
 BIT $753B                    ; Check flag
 BMI L115B                    ; Branch if set
 JSR L1AF1                    ; Call error handler
 DB $10                       ; Error code 16
L1159 BNE L1137               ; Loop back
* Process command parameters
L115B LDY #$00                ; Start at position 0
* Copy buffer
L115D LDA $750D,X             ; Get character from buffer
 CMP #$2C                     ; Compare with comma
 BEQ L116D                    ; Branch if comma
 STA $750D,Y                  ; Store in buffer
 INY                          ; Increment position
 INX                          ; Increment position
 CPX #$28                     ; Compare with buffer end
 BNE L115D                    ; Loop until done
* Command parameter validation
L116D CPY #$00                ; Check if buffer empty
 BNE L117A                    ; Branch if not empty
 BIT $753B                    ; Check flag
 BMI L117A                    ; Branch if set
 JSR L1AF1                    ; Call error handler
 DB $10                       ; Error code 16
* Pad command buffer with spaces
L117A LDA #$20                ; Space character
L117C CPY #$28                ; Compare with buffer end
 BEQ L1186                    ; Branch if at end
 STA $750D,Y                  ; Store space in buffer
 INY                          ; Increment position
 BNE L117C                    ; Loop until done
* Process command based on flags
L1186 LDA $753B               ; Get flag
 BPL L11A3                    ; Branch if not set
 BIT $74DC                    ; Check command flag
 BPL L1194                    ; Branch if not set
 JSR L1AF1                    ; Call error handler
 DB $04                       ; Error code 4
* Output command result
L1194 STA $74DB               ; Store result
 LDA $74F9                    ; Get configuration
 LSR
 LSR
 LSR
 LSR
 JSR OUTPORT                  ; Output to port
 CLC
 RTS
* Command lookup and execution
L11A3 LDX #$C4                ; Command table low byte
 LDY #$11                     ; Command table high byte
 JSR L12CD                    ; Look up command
 BCC L11C0                    ; Branch if found
 CMP #$03                     ; Compare with error code 3
 SEC
 BEQ L11B2                    ; Branch if equal
 RTS
* Handle special commands
L11B2 LDA #$01                ; Command code 1
 BIT $74DD                    ; Check command flag
 BMI L11BA                    ; Branch if set
 RTS
L11BA JSR L13C5               ; Call helper routine
 JMP L13F6                    ; Jump to command handler
* Return command result
L11C0 LDA $74E0               ; Get command result
 RTS
 LDX $74E2
 LDY #$00
L11C9 LDA $750D,Y             ; Get character from buffer
 ORA #$80                     ; Set high bit
 CMP $71DB,X                  ; Compare with table entry
 BNE L11D9                    ; Branch if not equal
 INX                          ; Increment table index
 INY                          ; Increment buffer index
 CPY #$1E                     ; Compare with maximum length
 BNE L11C9                    ; Loop until done
L11D9 SEC
 BEQ L11E0                    ; Branch if equal
 SEC
 LDA #$05                     ; Error code 5
 RTS
* Command validation
L11E0 JSR L1458               ; Validate command
 BCC L11E9                    ; Branch if valid
 TAX                          ; Transfer error code to X
 LDA #$03                     ; Error type 3
 RTS
L11E9 LDA #$04                ; Result code 4
 CLC
 RTS
* Command buffer initialization
L11ED STX $A0                 ; Store buffer address low byte
 STY $A1                      ; Store buffer address high byte
 LDY #$28                     ; Buffer length
 LDA #$20                     ; Space character
L11F5 STA $750C,Y             ; Clear buffer
 DEY                          ; Decrement position
 BNE L11F5                    ; Loop until done
* Skip leading spaces in command
L11FB LDA ($A0),Y             ; Get character from buffer
 CMP #$20                     ; Compare with space
 BNE L1206                    ; Branch if not space
 INY                          ; Increment position
 CPY #$28                     ; Compare with buffer end
 BCC L11FB                    ; Loop if not at end
* Copy command to buffer
L1206 LDX #$00                ; Start at position 0
L1208 CPY #$28                ; Compare with buffer end
 BCS L1218                    ; Branch if at end
 LDA ($A0),Y                  ; Get character from buffer
 AND #$7F                     ; Mask high bit
 STA $750D,X                  ; Store in command buffer
 INY                          ; Increment position
 INX                          ; Increment destination position
 JMP L1208                    ; Loop until done
L1218 RTS
* Command flag setup
* Sets flags based on command type
L1219 PHA                     ; Save command
 ASL
 ROR $74DC                    ; Set command flag 1
 ASL
 ROR $74DD                    ; Set command flag 2
 ASL
 ROR $74DE                    ; Set command flag 3
 ASL
 PLA                          ; Restore command
 AND #$07                     ; Mask to get command type
 STA $74E0                    ; Store command type
 BIT $74DE                    ; Check command flag 3
 BMI L1234                    ; Branch if set
 LDA #$00                     ; Zero value
L1234 BCC L1238               ; Branch if carry clear
 LDA #$04                     ; Value 4
L1238 STA $74E1               ; Store command subtype
 RTS
* Command parameter parsing
L123C LDA #$00                ; Zero value
 STA $7535                    ; Clear parameter
L1241 JSR L13B0               ; Get next character
 BCS L124A                    ; Branch if end of buffer
 CMP #$2C                     ; Compare with comma
 BNE L1241                    ; Loop if not comma
L124A JSR L13B0               ; Get next character
 BCS L12A9                    ; Branch if end of buffer
 CMP #$44                     ; Compare with 'D'
 BNE L1269                    ; Branch if not 'D'
 JSR L13B0                    ; Get next character
 CMP #$31                     ; Compare with '1'
 BEQ L1261                    ; Branch if equal
 CMP #$32                     ; Compare with '2'
 BEQ L1261                    ; Branch if equal
 JSR L1B01                    ; Handle error
L1261 AND #$03                ; Mask to get value
 STA $74FA                    ; Store parameter
 JMP L124A                    ; Continue parsing
* Handle S command parameter
L1269 CMP #$53                ; Compare with 'S'
 BNE L129F                    ; Branch if not 'S'
 JSR L13B0                    ; Get next character
 CMP #$50                     ; Compare with 'P'
 BNE L1288                    ; Branch if not 'P'
 LDA #$01                     ; Start value
L1276 JSR L1B92               ; Check validity
 BCS L127D                    ; Branch if invalid
 BEQ L1292                    ; Branch if valid
L127D CLC
 ADC #$01                     ; Increment value
 CMP #$08                     ; Compare with maximum
 BCC L1276                    ; Loop if less
 JSR L1AF1                    ; Call error handler
 DB $11                       ; Error code 17
* Handle numeric parameter
L1288 CMP #$30                ; Compare with '0'
 BCC L129C                    ; Branch if less
 CMP #$38                     ; Compare with '8'
 BCS L129C                    ; Branch if greater or equal
 AND #$07                     ; Mask to get value
L1292 ASL
 ASL
 ASL
 ASL
 STA $74F9                    ; Store parameter
 JMP L124A                    ; Continue parsing
* Handle invalid parameters
L129C JSR L1B01               ; Handle error
L129F CMP #$2C                ; Compare with comma
 BEQ L12A6                    ; Branch if comma
 JSR L1B01                    ; Handle error
L12A6 JMP L124A               ; Continue parsing
* Finalize command parameters
L12A9 LDA $74F9               ; Get configuration
 JSR L1B92                    ; Check validity
 PHP
 BCC L12B8                    ; Branch if valid
 LDA $74F9                    ; Get configuration
 STA $7541                    ; Store configuration
L12B8 PLA                     ; Restore processor status
 EOR #$01                     ; Flip bit 0
 LSR
 ROR $753B                    ; Set flag based on result
 RTS
* Command initialization
L12C0 JSR L1AB5               ; Call helper routine
 JSR L1219                    ; Set command flags
 SEC
 ROR $753D                    ; Set flag
 JMP L12D0                    ; Jump ahead
* Command lookup
L12CD LSR $753D               ; Clear flag
L12D0 STX $7536               ; Store command table address low byte
 STY $7537                    ; Store command table address high byte
 JSR L1A32                    ; Initialize
 LDA $73D9                    ; Get address low byte
 STA $74FC                    ; Store address
 LDA $73DA                    ; Get address high byte
 STA $74FD                    ; Store address
 SEC
 ROR $74EA                    ; Set flag
* Command search
L12E9 LDX #$00                ; Start at position 0
 JSR L1B56                    ; Search for command
 LDA #$0B                     ; Initial index
 STA $74E2                    ; Store index
L12F3 LDX $74E2               ; Get index
 LDA $71D8,X                  ; Get table entry
 BNE L12FF                    ; Branch if not zero
 LDA #$03                     ; Error code 3
 SEC
 RTS
* Command execution
L12FF CMP #$FF                ; Check for end of table
 BNE L1309                    ; Branch if not end
 JSR L13C5                    ; Call helper routine
 JMP L130F                    ; Jump ahead
L1309 JSR L1336               ; Execute command
 BCS L130F                    ; Branch if error
 RTS
* Command execution continuation
L130F CLC
 LDA $74E2                    ; Get command table index
 ADC #$23                     ; Add offset for next command
 STA $74E2                    ; Update index
 BNE L12F3                    ; Continue search
 LDA $71D9
 STA $74FC
 LDA $71DA
 STA $74FD
 ORA $74FD
 BNE L12E9
 LDA #$03
 BIT $74EA
 BPL L1334
 LDA #$05
L1334 SEC
 RTS
* Command execution
L1336 CLC
 LDA #$D8                     ; Base address low byte
 ADC $74E2                    ; Add command index
 STA $A0                      ; Store address low byte
 LDA #$71                     ; Base address high byte
 ADC #$00                     ; Add carry
 STA $A1                      ; Store address high byte
 LDY #$02                     ; Offset for command type
 LDA ($A0),Y                  ; Get command type
 STA $753E                    ; Store command type
 AND #$7F                     ; Mask high bit
 BIT $74DE                    ; Check command flag
 BMI L135B                    ; Branch if set
 CMP $74E1                    ; Compare with expected type
 BEQ L135B                    ; Branch if equal
 LDA #$04                     ; Error code 4 (wrong command type)
 SEC
 RTS
* Command help display
L135B BIT $753D               ; Check help flag
 BPL L137F                    ; Branch if not set
 LDY #$27                     ; Buffer length
 LDA #$20                     ; Space character
L1364 STA $750D,Y             ; Clear buffer
 DEY                          ; Decrement position
 BPL L1364                    ; Loop until done
 LDY #$03                     ; Start at offset 3
 LDX #$00                     ; Start at position 0
L136E LDA ($A0),Y             ; Get character from command help
 AND #$7F                     ; Mask high bit
 STA $750D,X                  ; Store in buffer
 INX                          ; Increment destination position
 INY                          ; Increment source position
 CPY #$21                     ; Compare with end of help
 BCC L136E                    ; Loop until done
 LDX #$0D                     ; Buffer address low byte
 LDY #$75                     ; Buffer address high byte
* Execute command
L137F LDA $753E               ; Get command type
 JSR L13AD                    ; Call command handler
 TAY                          ; Transfer result to Y
 TYA
 STX $753F                    ; Store X register
 BCS L138D                    ; Branch if error
 RTS
* Handle command errors
L138D CMP #$05                ; Compare with error code 5
 BNE L1392                    ; Branch if not equal
 RTS
L1392 PHA                     ; Save error code
 JSR L15DA                    ; Call helper routine
 PLA                          ; Restore error code
 CMP #$03                     ; Compare with error code 3
 BNE L13A1                    ; Branch if not equal
 LDA $753F                    ; Get saved X register
 JSR L1AFB                    ; Call error handler
L13A1 CMP #$02                ; Compare with error code 2
 BNE L13A9                    ; Branch if not equal
 JSR L1AF1                    ; Call error handler
 DB $03                       ; Error code 3
L13A9 JSR L1AF1               ; Call error handler
 DB $00                       ; Error code 0
* Jump to command handler
L13AD JMP ($7536)             ; Jump to address in command table
* Get next character from command buffer
L13B0 LDX $7535               ; Get buffer position
 CPX #$28                     ; Compare with buffer end
 BCC L13B9                    ; Branch if not at end
 SEC
 RTS
L13B9 LDA $750D,X             ; Get character from buffer
 INC $7535                    ; Increment position
 CMP #$20                     ; Compare with space
 BEQ L13B0                    ; Skip spaces
 CLC
 RTS
* Command table lookup
L13C5 BIT $74EA               ; Check flag
 BMI L13CB                    ; Branch if set
 RTS
L13CB LDA $74E2               ; Get command index
 STA $74EB                    ; Save index
 LDA L65F8                    ; Get table address low byte
 STA $74E9                    ; Store address
 LDA L65FB                    ; Get table address high byte
 STA $74EA                    ; Store address
 RTS
* Restore command table
L13DE LDA $74E9               ; Get saved address low byte
 STA $74FC                    ; Restore address
 LDA $74EA                    ; Get saved address high byte
 STA $74FD                    ; Restore address
 LDX #$00                     ; Start at position 0
 JSR L1B56                    ; Search for command
 LDA $74EB                    ; Get saved index
 STA $74E2                    ; Restore index
 RTS
* Command installation
L13F6 JSR L13DE               ; Restore command table
 JSR L197B                    ; Call helper routine
 LDX #$00                     ; Start at position 0
 TXA                          ; Zero A register
L13FF STA $72D8,X             ; Clear memory
 DEX                          ; Decrement position
 BNE L13FF                    ; Loop until done
 LDX $74EB                    ; Get command index
 STA $71F9,X                  ; Clear memory
 STA $71FA,X                  ; Clear memory
 LDA $74F5                    ; Get parameter
 STA $71D9,X                  ; Store parameter
 STA L65FC                    ; Store parameter
 LDA $74F4                    ; Get parameter
 STA $71D8,X                  ; Store parameter
 STA L65F9                    ; Store parameter
 LDA #$00                     ; Zero value
 STA $71F8,X                  ; Clear memory
 SEC
 ROR $74D9                    ; Set flag
 SEC
 ROR $74D8                    ; Set flag
 LDA $74E1                    ; Get command type
 BIT $74DE                    ; Check flag
 BPL L1438                    ; Branch if not set
 LDA $74E0                    ; Get command code
L1438 STA $71DA,X             ; Store command type
 STA $74E0                    ; Store command code
 LDY #$00                     ; Start at position 0
* Copy command name
L1440 LDA $750D,Y             ; Get character from buffer
 ORA #$80                     ; Set high bit
 STA $71DB,X                  ; Store in command table
 INX                          ; Increment position
 INY                          ; Increment position
 CPY #$1E                     ; Compare with maximum length
 BCC L1440                    ; Loop until done
 SEC
 ROR $74D8                    ; Set flag
 JSR L1AA5                    ; Call helper routine
 JMP L1458                    ; Jump to command validation
* Command validation
L1458 JSR L13CB               ; Get command table entry
 LDX $74EB                    ; Get command index
 LDA $71DA,X                  ; Get command type
 STA $74DF                    ; Store command type
 BPL L146F                    ; Branch if positive
 BIT $74DC                    ; Check command flag
 BMI L146F                    ; Branch if set
L146B JSR L1AF1               ; Call error handler
 DB $0B                       ; Error code 11
* Process command parameters
L146F AND #$7F                ; Mask high bit
 STA $74E0                    ; Store command type
 LDA $71D8,X                  ; Get parameter
 STA $74EE                    ; Store parameter
 LDA $71D9,X                  ; Get parameter
 STA $74F1                    ; Store parameter
 JSR L149F                    ; Process parameters
 LDX #$00                     ; Zero value
 STX $74E4                    ; Clear counter
 JSR L1A15                    ; Call helper routine
 LDX #$00                     ; Zero X
 LDY #$00                     ; Zero Y
 JSR L1827                    ; Call helper routine
 LDA #$FF                     ; Maximum value
 STA $74E6                    ; Set flag
 STA $74DB                    ; Set flag
 LDA $74E0                    ; Get command type
 CLC
 RTS
* Parameter initialization
L149F LDX #$02                ; Counter
 LDA #$00                     ; Zero value
* Process command
L14A3 STA $74EE,X             ; Clear parameter
 STA $74F1,X                  ; Clear parameter
 DEX                          ; Decrement counter
 BNE L14A3                    ; Loop until done
 STX $74E4                    ; Clear counter
 JSR L1A15                    ; Call helper routine
* Parameter processing loop
L14B2 LDA $72DA               ; Get parameter high byte
 ORA $72D9                    ; Combine with low byte
 BEQ L14D7                    ; Branch if zero
 LDX $74E4                    ; Get counter
 INX                          ; Increment counter
 STX $74E4                    ; Store counter
 LDA $72DA                    ; Get parameter high byte
 STA $74F1,X                  ; Store parameter
 LDA $72D9                    ; Get parameter low byte
 STA $74EE,X                  ; Store parameter
 JSR L1A15                    ; Call helper routine
 LDX $74E4                    ; Get counter
 CPX #$03                     ; Compare with maximum
 BCC L14B2                    ; Loop if less
L14D7 RTS
* Keyboard input routine
L14D8 JSR L14E0               ; Call input routine
 BCS L14DF                    ; Branch if error
 AND #$7F                     ; Mask high bit
L14DF RTS
* Input validation
L14E0 JSR L1AB5               ; Call helper routine
 BIT $74DC                    ; Check command flag
 BMI L14EC                    ; Branch if set
 LDA #$08                     ; Error code 8
 SEC
 RTS
* Process input
L14EC JSR L183A               ; Call helper routine
 BCC L14F2                    ; Branch if successful
 RTS
L14F2 LDY $74E2               ; Get command index
 LDA $71D8,Y                  ; Get command code
 PHA                          ; Save command code
 JSR L193D                    ; Call helper routine
 PLA                          ; Restore command code
 CLC
 RTS
* Character output routine
L14FF JSR L1AB5               ; Call helper routine
 PHA                          ; Save character
 ORA #$80                     ; Set high bit
 JSR L1526                    ; Output character
 BIT $753B                    ; Check flag
 BPL L1520                    ; Branch if not set
 CMP #$8D                     ; Compare with carriage return
 BNE L1520                    ; Branch if not equal
 BIT L65A1                    ; Check flag
 BPL L151B                    ; Branch if not set
 LDA #$8A                     ; Line feed character
 JSR L1526                    ; Output character
L151B LDA #$58                ; Delay value
 JSR WAIT                     ; Call wait routine
L1520 PLA                     ; Restore character
 CLC
 RTS
 JSR L1AB5
L1526 JSR L1966               ; Call helper routine
 PHA                          ; Save character
 BIT $753B                    ; Check flag
 BPL L1535                    ; Branch if not set
 JSR COUT                     ; Output to screen
 PLA                          ; Restore character
 CLC
 RTS
* Store character in command table
L1535 SEC
 ROR $7540                    ; Set flag
 JSR L183A                    ; Call helper routine
 PLA                          ; Restore character
 BCC L1540                    ; Branch if successful
 RTS
L1540 LDY $74E2               ; Get command index
 STA $71D8,Y                  ; Store character
 SEC
 ROR $74D8                    ; Set flag
 JSR L193D                    ; Call helper routine
 CLC
 RTS
* Clear command table
L154F JSR L1AB5               ; Call helper routine
 BIT $753B                    ; Check flag
 BPL L155B                    ; Branch if not set
 JSR L1AF1                    ; Call error handler
 DB $04                       ; Error code 4
L155B JSR L1966               ; Call helper routine
 LDA $74E2                    ; Get command index
 PHA                          ; Save index
 LDA $74E3                    ; Get command page
 PHA                          ; Save page
 JSR L1572                    ; Call clear routine
 PLA                          ; Restore page
 STA $74E3                    ; Store page
 PLA                          ; Restore index
 STA $74E2                    ; Store index
 RTS
* Clear command table entries
L1572 LDA $74E2               ; Get command index
 BEQ L158F                    ; Branch if zero
 JSR L183A                    ; Call helper routine
 LDX $74E2                    ; Get command index
 LDA #$00                     ; Zero value
L157F STA $71D8,X             ; Clear table entry
 INX                          ; Increment index
 BNE L157F                    ; Loop until done
 STX $74E2                    ; Store index
 INC $74E3                    ; Increment page
 SEC
 ROR $74D8                    ; Set flag
L158F JSR L18A7               ; Call helper routine
* Process command table entries
L1592 LDX $74E4               ; Get counter
 CPX #$03                     ; Compare with maximum
 BCS L15D8                    ; Branch if >= 3
 JSR L1A15                    ; Call helper routine
 BCS L15CD                    ; Branch if error
L159E LDX $74E5               ; Get index
 CPX #$F4                     ; Compare with maximum
 BCS L15CD                    ; Branch if >= F4
 LDA $72E4,X                  ; Get entry low byte
 STA $74F4                    ; Store entry
 LDA $72E5,X                  ; Get entry high byte
 STA $74F5                    ; Store entry
 INX                          ; Increment index
 INX                          ; Increment index
 STX $74E5                    ; Store index
 ORA $74F4                    ; Check if entry is zero
 BEQ L15CA                    ; Branch if zero
 LDA #$00                     ; Zero value
 STA $72E2,X                  ; Clear next entry
 STA $72E3,X                  ; Clear next entry
 SEC
 ROR $74D9                    ; Set flag
 JSR L19D5                    ; Call helper routine
L15CA JMP L159E               ; Continue loop
* Move to next table section
L15CD LDX #$00                ; Zero value
 STX $74E5                    ; Reset index
 INC $74E4                    ; Increment counter
 JMP L1592                    ; Continue processing
* End of table processing
L15D8 CLC
 RTS
* System initialization
L15DA JSR L1AB5               ; Call helper routine
 LDA #$00                     ; Zero value
 STA $7542                    ; Clear status
 CLC
 BIT $74DB                    ; Check flag
 BMI L15E9                    ; Branch if set
 RTS
* Reset system state
L15E9 BIT $753B               ; Check flag
 BPL L1602                    ; Branch if not set
 LSR $753B                    ; Clear flag
 LSR $74DB                    ; Clear flag
 JSR SETVID                   ; Set output to video
 JSR SETKBD                   ; Set input to keyboard
 LDA $7541                    ; Get configuration
 STA $74F9                    ; Store configuration
 CLC
 RTS
* Command mode handling
L1602 BIT $7540               ; Check flag
 BMI L1613                    ; Branch if set
 BIT $74DD                    ; Check command flag
 BPL L1613                    ; Branch if not set
 SEC
 ROR $7540                    ; Set flag
 JMP L1649                    ; Jump to command handler
* Process command
L1613 JSR L1625               ; Call helper routine
 BCS L161E                    ; Branch if error
 LDA $7542                    ; Get status
 BNE L161E                    ; Branch if not zero
 RTS
* Handle command error
L161E PHA                     ; Save error code
 JSR L10F3                    ; Clear flags
 PLA                          ; Restore error code
 SEC
 RTS
* Command processing
L1625 JSR L1AB5               ; Call helper routine
 JSR L1B05                    ; Call helper routine
 BIT $74DD                    ; Check command flag
 BPL L163B                    ; Branch if not set
 JSR L154F                    ; Clear command table
 BCC L1638                    ; Branch if successful
 STA $7542                    ; Store error code
L1638 JSR L17EA               ; Call helper routine
L163B JSR L1A8D               ; Call helper routine
 JSR L1A92                    ; Call helper routine
 JSR L1AA5                    ; Call helper routine
 LSR $74DB                    ; Clear flag
 CLC
 RTS
* Command execution
L1649 JSR L1AB5               ; Call helper routine
 BIT $753B                    ; Check flag
 BPL L1655                    ; Branch if not set
 JSR L1AF1                    ; Call error handler
 DB $04                       ; Error code 4
L1655 JSR L1966               ; Call helper routine
 LDX #$00                     ; Zero X
 LDY #$00                     ; Zero Y
 JSR L1827                    ; Call helper routine
 JSR L154F                    ; Clear command table
 BCC L1667                    ; Branch if successful
 JSR L1AFB                    ; Call error handler
L1667 JSR L13DE               ; Restore command table
 LDX $74EB                    ; Get command index
 LDA $71D8,X                  ; Get command code
 STA $71F8,X                  ; Store command code
 LDA #$FF                     ; Maximum value
 STA $74D8                    ; Set flag
 STA $71D8,X                  ; Set command flag
 LDA #$00                     ; Zero value
 STA $74E4                    ; Clear counter
 SEC
 ROR L65FC                    ; Set flag
* Process command parameters
L1684 LDX $74E4               ; Get counter
 CPX #$03                     ; Compare with maximum
 BCS L16B0                    ; Branch if >= 3
 LDA $74EE,X                  ; Get parameter low byte
 ORA $74F1,X                  ; Combine with high byte
 BEQ L16B0                    ; Branch if zero
 LDA $74EE,X                  ; Get parameter low byte
 STA $74F4                    ; Store parameter
 LDA $74F1,X                  ; Get parameter high byte
 STA $74F5                    ; Store parameter
 LDA #$00                     ; Zero value
 STA $74F1,X                  ; Clear parameter
 STA $74EE,X                  ; Clear parameter
 JSR L19D5                    ; Call helper routine
 INC $74E4
 JMP L1684
* Finalize command execution
L16B0 JSR L1A8D               ; Call helper routine
 JSR L1AA5                    ; Call helper routine
 LSR $74DB                    ; Clear flag
 CLC
 RTS
* Save and restore parameter
L16BB LDA $74FB               ; Get parameter
 STA $753A                    ; Save parameter
 LDA #$FE                     ; Special value
 STA $74FB                    ; Set parameter
 JSR L16D2                    ; Call helper routine
 PHA                          ; Save result
 LDA $753A                    ; Get saved parameter
 STA $74FB                    ; Restore parameter
 PLA                          ; Restore result
 RTS
* Command buffer initialization
L16D2 JSR L1AB5               ; Call helper routine
 JSR L11ED                    ; Initialize buffer
 JSR L123C                    ; Process parameters
 LDA $750D                    ; Get first character
 CMP #$20                     ; Compare with space
 BEQ L16EA                    ; Branch if space
 CMP #$2C                     ; Compare with comma
 BEQ L16EA                    ; Branch if comma
 JSR L1AF1                    ; Call error handler
 DB $07                       ; Error code 7
* Setup memory parameters
L16EA LDA #$04                ; Value 4
 STA $7504                    ; Set parameter
 JSR L1B36                    ; Call helper routine
 LDA #$11                     ; Value $11
 STA $74FC                    ; Set parameter
 LDA #$0F                     ; Value $0F
 STA $74FD                    ; Set parameter
 LDA #$01                     ; Value 1
 STA $7504                    ; Set parameter
 LDA #$D8                     ; Value $D8
 STA $7500                    ; Set parameter
 LDA #$73                     ; Value $73
 STA $7501                    ; Set parameter
 LDY #$F8                     ; Value $F8
 LDA #$74                     ; Value $74
 JSR L6511                    ; Call helper routine
 LDA #$0D                     ; Value $0D
 BCS L1718                    ; Branch if carry set
 LDA #$10                     ; Value $10
L1718 STA $753C               ; Store parameter
 LDX #$00
 TXA
L171E STA $73D8,X             ; Clear memory
 STA $71D8,X                  ; Clear memory
 DEX                          ; Decrement index
 BNE L171E                    ; Loop until done
 LDA #$11                     ; Value $11
 STA L65FA                    ; Set parameter
 STA $73D9                    ; Set parameter
 STA $71D9                    ; Set parameter
 STA L65F8                    ; Set parameter
 LDA #$00                     ; Zero value
 STA L65FD                    ; Clear parameter
 LDA #$23                     ; Value $23
 STA $740C                    ; Set parameter
 STA $74F4                    ; Set parameter
* Memory initialization loop
L1742 LDA $74F4               ; Get counter
 CMP #$11                     ; Compare with $11
 BEQ L1763                    ; Branch if equal
 LDA $753C                    ; Get parameter
 STA $740D                    ; Store parameter
 SEC
 SBC #$01                     ; Subtract 1
 STA $71DA                    ; Store parameter
 STA $73DA                    ; Store parameter
 STA $74F5                    ; Store parameter
L175B JSR L19D5               ; Call helper routine
 DEC $74F5                    ; Decrement counter
 BPL L175B                    ; Loop until negative
L1763 DEC $74F4               ; Decrement counter
 BNE L1742                    ; Loop until zero
 LDA #$02
 LDX $753C
 CPX #$10
 BNE L1773
 LDA #$03
L1773 STA $73DB               ; Store parameter
 LDA #$FE                     ; Value $FE
 STA $73DE                    ; Store parameter
 LDA #$7A                     ; Value $7A
 STA $73FF                    ; Store parameter
 LDA #$01                     ; Value 1
 STA $740F                    ; Store parameter
 LDA #$FF                     ; Maximum value
 STA $7408                    ; Set flag
 STA $74DA                    ; Set flag
 LDA #$F8                     ; Value $F8
 STA $7409                    ; Store parameter
 JSR L1AA5                    ; Call helper routine
* Memory cleanup loop
L1795 LDA $71D9               ; Get parameter
 STA L65F8                    ; Store parameter
 BEQ L17B7                    ; Branch if zero
 LDA $71DA                    ; Get parameter
 STA L65FB                    ; Store parameter
 DEC $71DA                    ; Decrement parameter
 BNE L17AD                    ; Branch if not zero
 LDA #$00                     ; Zero value
 STA $71D9                    ; Clear parameter
L17AD SEC
 ROR $74D8                    ; Set flag
 JSR L1A8D                    ; Call helper routine
 JMP L1795                    ; Continue loop
L17B7 CLC
 RTS
 PHA
 AND #$07
 BNE L17C7
 PLA
 BNE L17C3
 SEC
 RTS
L17C3 PHA                     ; Save parameter
 JMP L17CB                    ; Jump ahead
L17C7 ASL
 ASL
 ASL
 ASL
L17CB STA $74F9               ; Store parameter
 STA $7541                    ; Store parameter
 PLA                          ; Restore parameter
 CLC
 RTS
 STA $74FA
 CLC
 RTS
* Get configuration parameter
L17D9 LDA $74F9               ; Get configuration
 CLC
 RTS
* Get drive parameter
L17DE LDA $74FA               ; Get drive parameter
 CLC
 RTS
 LDA #$10
 BNE L17E9
 LDA #$0D
L17E9 RTS
* Count memory usage
L17EA LDX #$00                ; Zero value
 STX $74EC                    ; Clear counter
L17EF TXA
 PHA                          ; Save X
 JSR L1A15                    ; Call helper routine
 BCS L180A                    ; Branch if error
 INC $74EC                    ; Increment counter
 LDX #$0C                     ; Start at offset $0C
L17FB LDA $72D8,X             ; Get memory low byte
 ORA $72D9,X                  ; Combine with high byte
 BEQ L1806                    ; Branch if zero
 INC $74EC                    ; Increment counter
L1806 INX                     ; Increment index
 INX                          ; Increment index
 BNE L17FB                    ; Loop until overflow
L180A PLA                     ; Restore X
 TAX
 INX
 CPX #$03                     ; Compare with 3
 BCC L17EF                    ; Loop if less
 LDA #$FF                     ; Maximum value
 STA $74E6                    ; Set flag
 JSR L13DE                    ; Call helper routine
 LDX $74EB                    ; Get command index
 LDA $74EC                    ; Get counter
 STA $71F9,X                  ; Store counter
 SEC
 ROR $74D8                    ; Set flag
 RTS
* Store command index
L1827 STX $74E2               ; Store command index
 STY $74E3                    ; Store command page
 CLC
 RTS
 JSR L195C
 LDX $74E2
 LDY $74E3
 CLC
 RTS
* Check memory page
L183A JSR L195C               ; Call helper routine
 BIT L65FB                    ; Check flag
 BMI L184C                    ; Branch if set
 LDA $74E3                    ; Get command page
 CMP $74E6                    ; Compare with maximum
 BNE L184C                    ; Branch if not equal
 CLC
 RTS
* Load memory address
L184C JSR L18A7               ; Call helper routine
 TAX                          ; Transfer result to X
 LDA $72E4,X                  ; Get address low byte
 STA $74FC                    ; Store address
 LDA $72E5,X                  ; Get address high byte
 STA $74FD                    ; Store address
 ORA $74FC                    ; Check if address is zero
 BEQ L1869                    ; Branch if zero
 LDX #$00                     ; Zero value
 JSR L1B56                    ; Call helper routine
 JMP L189F                    ; Jump ahead
* Check command flag (continued)
L1869 BIT $74DD               ; Check command flag
 BMI L1872                    ; Branch if set
 JSR L1AF1                    ; Call error handler
 DB $03                       ; Error code 3
* Clear memory area
L1872 TXA
 PHA                          ; Save X
 JSR L1B05                    ; Call helper routine
 LDX #$00                     ; Zero value
 TXA
L187A STA $71D8,X             ; Clear memory
 INX                          ; Increment index
 BNE L187A                    ; Loop until overflow
 JSR L197B                    ; Call helper routine
 PLA                          ; Restore X
 TAX
 LDA $74F5                    ; Get parameter high byte
 STA $72E5,X                  ; Store in memory
 STA L65FB                    ; Store parameter
 LDA $74F4                    ; Get parameter low byte
 STA $72E4,X                  ; Store in memory
 STA L65F8                    ; Store parameter
 LDA #$FF                     ; Maximum value
 STA $74D9                    ; Set flag
 STA $74D8                    ; Set flag
L189F LDA $74E3               ; Get command page
 STA $74E6                    ; Store as maximum
 CLC
 RTS
* Calculate memory offset
L18A7 LDA $74E3               ; Get command page
 LDX #$00                     ; Zero value
L18AC CMP #$7A                ; Compare with $7A
 BCC L18B6                    ; Branch if less
 SEC
 SBC #$7A                     ; Subtract $7A
 INX
 BPL L18AC                    ; Loop if positive
L18B6 CPX #$03                ; Compare with 3
 BCC L18BE                    ; Branch if less
 JSR L1AF1                    ; Call error handler
 DB $06                       ; Error code 6
* Calculate memory address
L18BE ASL
 STA $74E5                    ; Store offset
 STX $74E4                    ; Store page
L18C5 LDX $74E4               ; Get page
 JSR L1A15                    ; Call helper routine
 BCC L18D3                    ; Branch if successful
 JSR L18DA                    ; Call memory allocation
 JMP L18C5                    ; Try again
* Return memory address
L18D3 LDA $74E5               ; Get offset
 LDX $74E4                    ; Get page
 RTS
* Memory allocation routine
L18DA BIT $74DD               ; Check command flag
 BMI L18E3                    ; Branch if set
 JSR L1AF1                    ; Call error handler
 DB $03                       ; Error code 3
L18E3 JSR L1A92               ; Call helper routine
 LDX #$00                     ; Zero value
L18E8 INX
 CPX #$03                     ; Compare with 3
 BCC L18F1                    ; Branch if less
 JSR L1AF1                    ; Call error handler
 DB $06                       ; Error code 6
* Find free memory slot
L18F1 LDA $74EE,X             ; Get memory low byte
 ORA $74F1,X                  ; Combine with high byte
 BNE L18E8                    ; Loop if not zero
 STX $7538                    ; Store index
 JSR L197B                    ; Call helper routine
 LDX #$00                     ; Zero value
 LDA #$00                     ; Zero value
L1903 STA $72D8,X             ; Clear memory
 DEX                          ; Decrement index
 BNE L1903                    ; Loop until overflow
 LDX $7538
 LDA $74F4
 STA L65F9
 STA $74EE,X
 LDA $74F5
 STA L65FC
 STA $74F1,X
 SEC
 ROR $74D9
 JSR L1A92
 LDX $7538
 DEX
 JSR L1A15
 LDA $74F4
 STA $72D9
 LDA $74F5
 STA $72DA
 SEC
 ROR $74D9
 RTS
* Increment command index
L193D INC $74E2               ; Increment command index
 BNE L1952                    ; Branch if not zero
 INC $74E3                    ; Increment command page
 PHA
 LDA $74E3                    ; Get command page
 CMP #$FF                     ; Compare with maximum
 BNE L1951                    ; Branch if not equal
 JSR L1AF1                    ; Call error handler
 DB $06                       ; Error code 6
L1951 PLA
L1952 RTS
* Clear line feed flag
L1953 LSR L65A1               ; Clear line feed flag
 RTS
* Set line feed flag
L1957 SEC
 ROR L65A1                    ; Set line feed flag
 RTS
* Check command flag
L195C BIT $74DB               ; Check command flag
 BMI L1965                    ; Branch if set
 JSR L1AF1                    ; Call error handler
 DB $02                       ; Error code 2
L1965 RTS
* Command validation
L1966 JSR L195C               ; Check command flag
 BIT $74DD                    ; Check command flag
 BMI L1972                    ; Branch if set
 JSR L1AF1                    ; Call error handler
 DB $09                       ; Error code 9
L1972 BIT $74DF               ; Check command type
 BPL L197A                    ; Branch if positive
 JMP L146B                    ; Jump to error handler
L197A RTS
* Memory initialization
L197B JSR L1A32               ; Call helper routine
 BIT $74E8                    ; Check flag
 BPL L1986                    ; Branch if not set
 JSR L1A92                    ; Call helper routine
L1986 SEC
 ROR $74E7                    ; Set flag
 LDX #$00                     ; Zero value
* Memory bitmap search
L198C LDA $7410,X             ; Get bitmap byte
 BEQ L19CC                    ; Branch if zero
 LDY #$00                     ; Zero value
L1993 ASL
 BCC L19C9                    ; Branch if bit not set
 STY $74F5                    ; Store bit position
* Calculate bit position
L1999 LSR
 DEY
 BPL L1999                    ; Loop until negative
 STA $7410,X                  ; Update bitmap
 TXA
 PHA                          ; Save X
 LSR
 LSR
 STA $74F4                    ; Store high byte
 PLA                          ; Restore X
 ASL
 ASL
 ASL
 ORA $74F5                    ; Combine with bit position
 AND #$1F                     ; Mask to 5 bits
 STA $74F5                    ; Store low byte
 CLC
 LDA $753C
 SBC $74F5
 BPL L19C0
 JSR L1AF1
 DB $0A
L19C0 STA $74F5               ; Store low byte
 SEC
 ROR $74DA                    ; Set flag
 CLC
 RTS
* Continue bitmap search
L19C9 INY                     ; Increment bit position
 BPL L1993                    ; Loop if positive
L19CC INX                     ; Increment bitmap index
 CPX #$8C                     ; Compare with maximum
 BCC L198C                    ; Loop if less
 JSR L1AF1                    ; Call error handler
 DB $05                       ; Error code 5
* Memory allocation
L19D5 JSR L1A32               ; Call helper routine
 BIT $74E7                    ; Check flag
 BPL L19E0                    ; Branch if not set
 JSR L1AA5                    ; Call helper routine
L19E0 LDA $753C               ; Get maximum
 CLC
 SBC $74F5                    ; Subtract low byte
 STA $74F6                    ; Store result
 SEC
 ROR $74E8                    ; Set flag
 LSR
 LSR
 LSR
 STA $74F7                    ; Store high byte
 LDA $74F4                    ; Get parameter
 ASL
 ASL
 ORA $74F7                    ; Combine with high byte
 TAX                          ; Transfer to X
 LDA $74F6                    ; Get result
 AND #$07                     ; Mask to 3 bits
 TAY                          ; Transfer to Y
 LDA #$00                     ; Zero value
 SEC
* Set bit in bitmap
L1A06 ROR
 DEY
 BPL L1A06                    ; Loop until negative
 ORA $7410,X                  ; Combine with bitmap
 STA $7410,X                  ; Update bitmap
 SEC
 ROR $74DA                    ; Set flag
 RTS
* Memory pointer lookup
L1A15 TXA
 PHA                          ; Save X
 LDA $74EE,X                  ; Get memory low byte
 STA $74FC                    ; Store address low byte
 LDA $74F1,X                  ; Get memory high byte
 STA $74FD                    ; Store address high byte
 ORA $74FC                    ; Check if address is zero
 SEC
 BEQ L1A2F                    ; Branch if zero
 LDX #$01                     ; Value 1
 JSR L1B56                    ; Call helper routine
 CLC
L1A2F PLA                     ; Restore X
 TAX
 RTS
* Memory initialization
L1A32 BIT L65FD               ; Check flag
 BPL L1A49                    ; Branch if not set
 LDA #$11                     ; Value $11
 STA $74FC                    ; Set address low byte
 LDA #$00                     ; Zero value
 STA $74FD                    ; Set address high byte
 LDX #$02                     ; Value 2
 JSR L1B56                    ; Call helper routine
 LSR $74DA                    ; Clear flag
L1A49 LDA $740D               ; Get parameter
 CMP #$0C                     ; Compare with $0C
 BNE L1A53                    ; Branch if not equal
 JSR L1A5C                    ; Call helper routine
L1A53 LDA $740D               ; Get parameter
 BEQ L1A5B                    ; Branch if zero
 STA $753C                    ; Store parameter
L1A5B RTS
* Memory configuration
L1A5C LDA #$0D                ; Value $0D
 STA $740D                    ; Set parameter
 LDA #$00                     ; Zero value
 STA $740E                    ; Clear parameter
 LDA #$01                     ; Value 1
 STA $740F                    ; Set parameter
 LDA $74DD                    ; Get command flag
 STA $74DA                    ; Store flag
 LDX #$38                     ; Start index
 LDY #$23                     ; Counter
* Clear memory area
L1A75 INX                     ; Increment index
 LDA $73D8,X                  ; Get memory byte
 AND #$F8                     ; Mask high 5 bits
 STA $73D8,X                  ; Store result
 INX                          ; Increment index
 LDA #$00                     ; Zero value
 STA $73D8,X                  ; Clear memory
 INX                          ; Increment index
 STA $73D8,X                  ; Clear memory
 INX                          ; Increment index
 DEY                          ; Decrement counter
 BNE L1A75                    ; Loop until done
 RTS
* Memory flag operations
L1A8D LDA #$00                ; Zero value
 JMP L1A94                    ; Jump ahead
L1A92 LDA #$01                ; Value 1
L1A94 PHA
 LSR $74E8                    ; Clear flag
 BIT $74E7                    ; Check flag
 BPL L1AA0                    ; Branch if not set
 JSR L1AA5                    ; Call helper routine
L1AA0 PLA
 TAX
 JMP L1B0A                    ; Jump to helper routine
* Memory flag clearing
L1AA5 LSR $74E7               ; Clear flag
 BIT $74E8                    ; Check flag
 BPL L1AB0                    ; Branch if not set
 JSR L1A92                    ; Call helper routine
L1AB0 LDX #$02                ; Value 2
 JMP L1B0A                    ; Jump to helper routine
* Register save and restore
* This is a sophisticated routine that saves and restores
* the processor state and registers across subroutine calls
L1AB5 STX $7544               ; Save X register
 STA $7543                    ; Save A register
 PLA                          ; Get return address low byte
 CLC
 ADC #$01                     ; Add 1
 STA $7545                    ; Store return address low byte
 PLA                          ; Get return address high byte
 ADC #$00                     ; Add carry
 STA $7546                    ; Store return address high byte
 LDA $7547                    ; Get stack pointer
 PHA                          ; Save stack pointer
 JSR L1AE4                    ; Call helper routine
 STA $7543                    ; Store A register
 PHP
 PLA                          ; Get processor status
 STA $74F7                    ; Store processor status
 PLA                          ; Get stack pointer
 STA $7547                    ; Restore stack pointer
 LDA $74F7                    ; Get processor status
 PHA                          ; Save processor status
 LDA $7543                    ; Get A register
 PLP
 RTS
* Stack manipulation
L1AE4 TSX
 STX $7547                    ; Save stack pointer
 LDA $7543                    ; Get A register
 LDX $7544                    ; Get X register
 JMP ($7545)                  ; Jump to return address
* Error handling routine
L1AF1 PLA                     ; Get return address low byte
 STA $A0                      ; Store in zero page
 PLA                          ; Get return address high byte
 STA $A1                      ; Store in zero page
 LDY #$01                     ; Offset 1
 LDA ($A0),Y                  ; Get error code
L1AFB LDX $7547               ; Get stack pointer
 TXS                          ; Restore stack pointer
 SEC
 RTS
* Invalid parameter error
L1B01 JSR L1AF1               ; Call error handler
 DB $07                       ; Error code 7
* Memory flag check
L1B05 BIT $74E7               ; Check flag
 LDX #$00                     ; Zero value
L1B0A LDA $74D8,X             ; Get flag
 BMI L1B10                    ; Branch if negative
 RTS
L1B10 LDA L65FB,X             ; Get parameter
 BPL L1B16                    ; Branch if positive
 RTS
* Memory update
L1B16 LSR $74D8,X             ; Clear flag
 LDA L65F8,X                  ; Get parameter low byte
 STA $74FC                    ; Store address low byte
 LDA L65FB,X                  ; Get parameter high byte
 STA $74FD                    ; Store address high byte
 LDA #$02                     ; Value 2
* File I/O setup
L1B27 STA $7504               ; Set parameter
 TXA
 CLC
 ADC #$71                     ; Add $71
 STA $7501                    ; Set parameter
 LDA #$D8                     ; Value $D8
 STA $7500                    ; Set parameter
* Call I/O routine
L1B36 LDY #$F8                ; Value $F8
 LDA #$74                     ; Value $74
 JSR L6511                    ; Call I/O routine
 BCS L1B40                    ; Branch if error
 RTS
* Handle I/O error
L1B40 LDA $7505               ; Get error code
 LDX #$04                     ; Counter
L1B45 ASL
 BCS L1B4B                    ; Branch if bit set
 DEX                          ; Decrement counter
 BNE L1B45                    ; Loop until done
L1B4B LDA L1B51,X             ; Get error code from table
 JSR L1AFB                    ; Call error handler
* Error code table
L1B51 DB $0A                  ; Error code 10
 DB $0E                       ; Error code 14
 DB $0F                       ; Error code 15
 DB $0D                       ; Error code 13
 DB $0C                       ; Error code 12
* Memory address comparison
L1B56 LDA $74FC               ; Get address low byte
 CMP L65F8,X                  ; Compare with stored address
 BNE L1B67                    ; Branch if not equal
 LDA $74FD                    ; Get address high byte
 CMP L65FB,X                  ; Compare with stored address
 BNE L1B67                    ; Branch if not equal
 RTS
* Memory address update
L1B67 LDA $74FC               ; Get address low byte
 PHA
 LDA $74FD                    ; Get address high byte
 PHA
 TXA
 PHA                          ; Save X
 JSR L1B0A                    ; Call helper routine
 PLA                          ; Restore X
 TAX
 PLA
 STA $74FD                    ; Store address high byte
 PLA
 STA $74FC                    ; Store address low byte
 LSR $74D8,X                  ; Clear flag
 LDA $74FC                    ; Get address low byte
 STA L65F8,X                  ; Store address
 LDA $74FD                    ; Get address high byte
 STA L65FB,X                  ; Store address
 LDA #$01                     ; Value 1
 JMP L1B27                    ; Jump to I/O setup
* Parameter validation
L1B92 PHA                     ; Save parameter
 CMP #$0F                     ; Compare with $0F
 BCC L1B9D                    ; Branch if less
 BEQ L1B9D                    ; Branch if equal
 LSR
 LSR
 LSR
 LSR
L1B9D ORA #$C0                ; Set high bits
 STA $A3                      ; Store in zero page
 LDA #$00                     ; Zero value
 STA $A2                      ; Store in zero page
 LDX #$03                     ; Counter
* Parameter lookup
L1BA7 LDY #$05                ; Offset 5
 LDA ($A2),Y                  ; Get byte from table
 CMP L1BD8,X                  ; Compare with table entry
 BNE L1BD2                    ; Branch if not equal
 LDY #$07                     ; Offset 7
 LDA ($A2),Y                  ; Get byte from table
 CMP L1BDC,X                  ; Compare with table entry
 BNE L1BD2                    ; Branch if not equal
 DEX                          ; Decrement counter
 BPL L1BCD
 LDY #$01
 LDA ($A2),Y
 CMP #$20
 BNE L1BD5
 LDY #$03
 LDA ($A2),Y
 BNE L1BD5
 PLA
 SEC
 RTS
* Parameter not found
L1BCD PLA                     ; Restore parameter
 LDX #$00                     ; Zero value
 CLC
 RTS
* Parameter lookup failed
L1BD2 DEX                     ; Decrement counter
 BPL L1BA7                    ; Continue search if positive
L1BD5 PLA                     ; Restore parameter
 CLC
 RTS
* Parameter lookup tables
L1BD8 HEX 03483818
L1BDC HEX 3C481838
* Clear numeric buffer
* Initializes the numeric calculation buffer
L1BE0 LDY #$09                ; Counter (10 bytes)
 LDA #$00                     ; Zero value
L1BE4 STA $7583,Y             ; Clear buffer byte
 DEY                          ; Decrement counter
 BPL L1BE4                    ; Loop until done
 RTS
* Swap numeric buffers
* Exchanges the contents of two numeric buffers
L1BEB LDX #$09                ; Counter (10 bytes)
L1BED LDY $7583,X             ; Get byte from first buffer
 LDA $758D,X                  ; Get byte from second buffer
 STA $7583,X                  ; Store in first buffer
 TYA
 STA $758D,X                  ; Store in second buffer
 DEX                          ; Decrement counter
 BPL L1BED                    ; Loop until done
 RTS
* Clear numeric pointer
L1BFE LDA #$00                ; Zero value
 STA $756E                    ; Clear pointer
 RTS
* Prepare numeric buffer
L1C04 JSR L1C0E               ; Check buffer size
 BCS L1C0D                    ; Branch if overflow
 JSR L1BE0                    ; Clear buffer
 CLC
L1C0D RTS
* Check numeric buffer size
L1C0E LDA $756E               ; Get buffer size
 CMP #$82                     ; Compare with maximum
 BCC L1C1C                    ; Branch if less
 LDA #$72                     ; Error value
 STA $7600                    ; Store error
 SEC
 RTS
* Expand numeric buffer
L1C1C TAX                     ; Transfer size to X
 CLC
 ADC #$0A                     ; Add 10
 STA $756E                    ; Update size
 TAY                          ; Transfer new size to Y
 INY
 INX
L1C26 LDA $7582,X             ; Get byte from buffer
 STA $7582,Y                  ; Store at new position
 DEY                          ; Decrement destination
 DEX                          ; Decrement source
 BNE L1C26                    ; Loop until done
 CLC
 RTS
* Numeric buffer cleanup
L1C32 JSR L1BEB               ; Swap buffers
L1C35 LDA $756E               ; Get buffer size
 BEQ L1C53                    ; Branch if zero
 SEC
 SBC #$0A                     ; Subtract 10
 STA $756E                    ; Update size
 LDX #$0A                     ; Start index
L1C42 LDA $758D,X             ; Get byte from second buffer
 STA $7583,X                  ; Store in first buffer
 INX                          ; Increment index
 CPX $756E                    ; Compare with buffer size
 BCC L1C42                    ; Loop if less
 LDA #$72                     ; Error value
 STA $7588,X                  ; Store error marker
L1C53 RTS
* Check numeric buffer
L1C54 LDA $756E               ; Get buffer size
 CMP #$0A                     ; Compare with 10
 BEQ L1C62                    ; Branch if equal
L1C5B LDA #$72                ; Error value
 STA $7588                    ; Store error marker
 SEC
 RTS
L1C62 CLC
 RTS
* Prepare numeric buffer with error check
L1C64 JSR L1C04               ; Prepare buffer
 JMP L1C5B                    ; Set error and return
* Convert signed number
L1C6A TAY                     ; Transfer value to Y
 BPL L1C7B                    ; Branch if positive
 PHA                          ; Save value
 EOR #$FF                     ; Invert bits
 CLC
 ADC #$01                     ; Add 1 (two's complement)
 JSR L1C7B                    ; Convert absolute value
 PLA                          ; Restore original value
 STA $758B                    ; Store sign
 RTS
* Convert number to decimal
L1C7B PHA                     ; Save value
 JSR L1C04                    ; Prepare buffer
 PLA                          ; Restore value
 PHA
 LDX #$00                     ; Zero counter
L1C83 CMP #$64                ; Compare with 100
 BCC L1C8C                    ; Branch if less
 SBC #$64                     ; Subtract 100
 INX                          ; Increment hundreds
 BNE L1C83                    ; Continue division
L1C8C STX $7588               ; Store hundreds
 STA $7587                    ; Store remainder
 LDA #$02                     ; Value 2
 STA $758C                    ; Set decimal places
 JSR L1E3C                    ; Format number
 PLA                          ; Restore original value
 RTS
* Convert decimal to number
L1C9C JSR L1CB1               ; Get numeric value
 PHP
 BIT $758B                    ; Check sign
 BPL L1CAA                    ; Branch if positive
 EOR #$FF                     ; Invert bits
 CLC
 ADC #$01                     ; Add 1 (two's complement)
L1CAA PHA                     ; Save result
 JSR L1C32                    ; Clean up buffer
 PLA                          ; Restore result
 PLP
 RTS
* Get numeric value
L1CB1 LDA $7588               ; Get hundreds
 BNE L1CB8                    ; Branch if not zero
 CLC
 RTS
L1CB8 LDA $758C               ; Get decimal places
 CMP #$01                     ; Compare with 1
 BCS L1CC2                    ; Branch if >= 1
 LDA #$00                     ; Zero value
 RTS
L1CC2 BNE L1CCC               ; Branch if not equal to 1
 LDA $7588                    ; Get hundreds
 CMP #$64                     ; Compare with 100
 BCS L1CCC                    ; Branch if >= 100
 RTS
L1CCC LDA #$64                ; Value 100
 RTS
* Convert numeric format
L1CCF LDA $758C               ; Get decimal places
 BNE L1CDE                    ; Branch if not zero
 SEC
 LDA $7588                    ; Get hundreds
 BNE L1CDB                    ; Branch if not zero
 CLC
L1CDB JMP L1CFB               ; Jump to result handling
L1CDE CMP #$01                ; Compare with 1
 BNE L1CE9                    ; Branch if not equal
 LDA $7588                    ; Get hundreds
 CLC
 JMP L1CFB                    ; Jump to result handling
L1CE9 CMP #$03                ; Compare with 3
 BCS L1CFB                    ; Branch if >= 3
 LDA $7588                    ; Get hundreds
 CMP #$03                     ; Compare with 3
 BCS L1CFB                    ; Branch if >= 3
 TAX                          ; Transfer to X
 LDA L1D03,X                  ; Get value from table
 ADC $7587                    ; Add remainder
L1CFB PHA                     ; Save result
 PHP
 JSR L1C32                    ; Clean up buffer
 PLP
 PLA                          ; Restore result
 RTS
* Value table
L1D03 DB $00                  ; Value 0
 DB $64                       ; Value 100
 DB $C8                       ; Value 200
 DB $00                       ; Value 0
* Format number with zero decimals
L1D07 LDA #$00                ; Zero decimals
 BEQ L1D0D                    ; Jump ahead
L1D0B LDA #$01                ; One decimal
L1D0D JSR L1D38               ; Format number
 LDX #$09                     ; Counter (10 bytes)
L1D12 DEY                     ; Decrement destination
 LDA $7583,X                  ; Get byte from buffer
 STA $756F,Y                  ; Store in output buffer
 DEX                          ; Decrement counter
 BPL L1D12                    ; Loop until done
 RTS
* Format number with specified decimals
L1D1D LDA #$00                ; Zero decimals
 BEQ L1D23                    ; Jump ahead
L1D21 LDA #$01                ; One decimal
L1D23 PHA                     ; Save decimal places
 JSR L1C04                    ; Prepare buffer
 PLA                          ; Restore decimal places
 JSR L1D38                    ; Format number
 LDX #$09                     ; Counter (10 bytes)
L1D2D DEY                     ; Decrement destination
 LDA $756F,Y                  ; Get byte from output buffer
 STA $7583,X                  ; Store in numeric buffer
 DEX                          ; Decrement counter
 BPL L1D2D
 RTS
* Calculate buffer offset
L1D38 TAX                     ; Transfer decimal places to X
 LDA #$00                     ; Zero value
L1D3B CLC
 ADC #$0A                     ; Add 10
 DEX                          ; Decrement counter
 BPL L1D3B                    ; Loop until done
 TAY                          ; Transfer result to Y
 RTS
* Addition operation
L1D43 JSR L20E8               ; Prepare operands
 LDA $7592                    ; Get second operand
 BNE L1D4E                    ; Branch if not zero
 JMP L1C35                    ; Clean up and return
L1D4E LDA $7588               ; Get first operand
 BNE L1D56                    ; Branch if not zero
 JMP L1C32                    ; Clean up and return
* Addition implementation
L1D56 LDA $758B               ; Get first sign
 EOR $7595                    ; XOR with second sign
 STA $7569                    ; Store sign comparison
 LDA #$80                     ; Value $80
 STA $7567                    ; Set flag
* Decimal place adjustment
L1D64 SEC
 LDA $758C                    ; Get first decimal places
 SBC $7596                    ; Subtract second decimal places
 BVC L1D70                    ; Branch if no overflow
 JMP L1FAF                    ; Jump to error handler
L1D70 BEQ L1D99               ; Branch if equal
 BMI L1D93                    ; Branch if negative
 TAX
 LDY #$00
L1D77 CPX #$06                ; Compare with 6
 BCS L1D86                    ; Branch if >= 6
 LDA $758D,X                  ; Get digit from first operand
 STA $758D,Y                  ; Store in adjusted position
 INX                          ; Increment source index
 INY                          ; Increment destination index
 JMP L1D77                    ; Continue adjustment
* Pad with zeros
L1D86 LDA #$00                ; Zero value
L1D88 STA $758D,Y             ; Store zero
 INY
 CPY #$06                     ; Compare with 6
 BCC L1D88                    ; Loop if < 6
 JMP L1D99                    ; Continue addition
* Swap operands if second has more decimal places
L1D93 JSR L1BEB               ; Swap operands
 JMP L1D64                    ; Retry decimal adjustment
* Perform addition or subtraction
L1D99 BIT $7569               ; Check sign comparison
 BPL L1DC2                    ; Branch if signs match (addition)
 JSR L1E23                    ; Compare absolute values
 BCS L1DA6                    ; Branch if first >= second
 JSR L1BEB                    ; Swap operands if second > first
L1DA6 LDX #$00                ; Zero index
* Subtraction loop
L1DA8 SEC
 LDA $7583,X                  ; Get digit from first operand
 SBC $758D,X                  ; Subtract digit from second operand
 BPL L1DB7                    ; Branch if no borrow needed
 CLC
 ADC #$64                     ; Add 100 (decimal)
 DEC $7584,X                  ; Borrow from next digit
L1DB7 STA $7583,X             ; Store result
 INX                          ; Increment index
 CPX #$06                     ; Compare with 6
 BCC L1DA8                    ; Loop if < 6
 JMP L1DDC                    ; Format result
* Addition loop
L1DC2 LDX #$00                ; Zero index
L1DC4 CLC
 LDA $7583,X                  ; Get digit from first operand
 ADC $758D,X                  ; Add digit from second operand
 CMP #$64                     ; Compare with 100
 BCC L1DD4                    ; Branch if no carry
 SBC #$64                     ; Subtract 100 (decimal)
 INC $7584,X                  ; Carry to next digit
L1DD4 STA $7583,X             ; Store result
 INX                          ; Increment index
 CPX #$06                     ; Compare with 6
 BCC L1DC4                    ; Loop if < 6
* Format result and return
L1DDC JSR L1E3C               ; Format result
 JMP L1C35                    ; Clean up and return
* Negation operation
L1DE2 JSR L1EA3               ; Negate operand
 JMP L1D43                    ; Continue with addition
* Compare operation
L1DE8 LDA $758B               ; Get first sign
 EOR $7595                    ; XOR with second sign
 BPL L1DFB                    ; Branch if signs match
 LDA $758B                    ; Get first sign
 ORA #$01                     ; Set bit 0
 BPL L1DF9                    ; Branch if positive
 CLC
 RTS
L1DF9 SEC
 RTS
* Compare with same signs
L1DFB BIT $758B               ; Check first sign
 BPL L1E0C                    ; Branch if positive
 JSR L1E0C                    ; Compare absolute values
 BEQ L1E0B                    ; Branch if equal
 PHP
 PLA                          ; Get status byte
 EOR #$01                     ; Flip carry flag
 PHA                          ; Save modified status
 PLP
L1E0B RTS
* Compare absolute values
L1E0C LDA $7588               ; Get first operand
 BEQ L1E14                    ; Branch if zero
 LDX $7592                    ; Get second operand
L1E14 BNE L1E1A               ; Branch if second not zero
 CMP $7592                    ; Compare operands
 RTS
* Compare decimal places
L1E1A SEC
 LDA $758C                    ; Get first decimal places
 SBC $7596                    ; Subtract second decimal places
 BNE L1E34                    ; Branch if not equal
* Compare digits
L1E23 LDX #$06                ; Start at highest digit
L1E25 DEX                     ; Decrement index
 BPL L1E2B                    ; Branch if not negative
 INX                          ; Increment index (equal)
 SEC
 RTS
L1E2B LDA $7583,X             ; Get digit from first operand
 CMP $758D,X                  ; Compare with second operand
 BEQ L1E25                    ; Continue if equal
 RTS
* Handle decimal place comparison
L1E34 BVS L1E38               ; Branch if overflow
 EOR #$80                     ; Flip sign bit
L1E38 ORA #$01                ; Set bit 0
 ASL
 RTS
* Format numeric result
L1E3C BIT $758C               ; Check decimal places
 BPL L1E46                    ; Branch if positive
 BVS L1E46                    ; Branch if overflow
 JMP L1F79                    ; Jump to zero result
L1E46 BMI L1E4D               ; Branch if negative
 BVC L1E4D                    ; Branch if no overflow
 JMP L1C5B                    ; Jump to error handler
* Find highest non-zero digit
L1E4D LDX #$07                ; Start at highest digit
L1E4F LDA $7583,X             ; Get digit
 BEQ L1E57                    ; Branch if zero
 JMP L1E5D                    ; Jump to normalization
L1E57 DEX                     ; Decrement index
 BPL L1E4F                    ; Continue search
 JMP L1F79                    ; Jump to zero result
* Normalize result
L1E5D TXA                     ; Transfer highest digit to A
 SEC
 SBC #$05                     ; Subtract 5
 BEQ L1EA2                    ; Branch if exactly 5
 CLC
 ADC $758C                    ; Add decimal places
 STA $758C                    ; Update decimal places
 CPX #$06                     ; Compare with 6
 BCC L1E8E                    ; Branch if < 6
 LDY #$01
 CPX #$07
 BCC L1E75
 INY
L1E75 LDX #$00                ; Zero destination index
L1E77 LDA $7583,Y             ; Get digit from source
 STA $7583,X                  ; Store at destination
 INY                          ; Increment source index
 INX                          ; Increment destination index
 CPX #$06                     ; Compare with 6
 BCC L1E77                    ; Loop if < 6
 LDA #$00                     ; Zero value
 STA $758A                    ; Clear high digits
 STA $7589                    ; Clear high digits
 JMP L1EA2                    ; Return from subroutine
* Shift digits right
L1E8E LDY #$05                ; Destination = highest digit
 INX                          ; Increment highest non-zero
L1E91 DEX                     ; Decrement source index
 BPL L1E99                    ; Branch if not negative
 LDA #$00                     ; Zero value
 JMP L1E9C                    ; Jump to store
L1E99 LDA $7583,X             ; Get digit from source
L1E9C STA $7583,Y             ; Store at destination
 DEY                          ; Decrement destination
 BPL L1E91                    ; Loop until done
* Process command
L1EA2 RTS
* Negate number
L1EA3 LDA $7588               ; Get value
 BEQ L1EB0                    ; Branch if zero
 LDA $758B                    ; Get sign
 EOR #$80                     ; Flip sign bit
 STA $758B                    ; Store new sign
L1EB0 RTS
 JSR L20E8
 JSR L1DE8
 BCC L1EBC
 JSR L1BEB
L1EBC JMP L1C35               ; Clean up and return
 JSR L20E8
 JSR L1DE8
 BCS L1ECA
 JSR L1BEB
L1ECA JMP L1C35               ; Clean up and return
* Multiplication operation
L1ECD JSR L20E8               ; Prepare operands
 JSR L0E0C                    ; Check keyboard
 JSR L207E                    ; Check for zero
 LDA $758C                    ; Get first decimal places
 CLC
 ADC $7596                    ; Add second decimal places
 STA $7557                    ; Store total decimal places
 LDX #$00                     ; Zero index
 STX $756C                    ; Clear accumulator
* Multiplication operation (continued)
L1EE5 LDA $758D,X             ; Get digit from second operand
 STA $7569                    ; Store as multiplier
 BEQ L1F54                    ; Skip if zero
 LDY #$00                     ; Zero index
* Multiply each digit of first operand
L1EEF LDA $7583,Y             ; Get digit from first operand
 BEQ L1F4E                    ; Skip if zero
 STA $7567                    ; Store as multiplicand
 LDA #$00                     ; Zero value
 STA $7568                    ; Clear high byte
 LDA $7569                    ; Get multiplier
 STA $756A                    ; Store in working variable
* Binary multiplication loop
L1F02 LDA $756A               ; Get multiplier
 BEQ L1F4E                    ; Skip if zero
 LSR $756A
 BCC L1F38                    ; Skip addition if bit clear
 CLC
 LDA $7567                    ; Get multiplicand
 ADC $7548,X                  ; Add to result
 CMP #$64                     ; Compare with 100
 BCC L1F1A                    ; Branch if no carry
 SBC #$64                     ; Subtract 100
 SEC
L1F1A STA $7548,X             ; Store result
 LDA $7568                    ; Get high byte
 STX $7558                    ; Save X register
* Propagate carry through result
L1F23 INX                     ; Increment result index
 ADC $7548,X                  ; Add with carry
 CMP #$64                     ; Compare with 100
 BCC L1F2E                    ; Branch if no carry
 SBC #$64                     ; Subtract 100
 SEC
L1F2E STA $7548,X             ; Store result
 LDA #$00                     ; Zero value
 BCS L1F23                    ; Continue if carry set
 LDX $7558                    ; Restore X register
* Shift multiplicand left
L1F38 ASL $7567               ; Shift multiplicand left
 LDA $7567                    ; Get multiplicand
 CMP #$64                     ; Compare with 100
 BCC L1F48                    ; Branch if no carry
 SBC #$64                     ; Subtract 100
 STA $7567                    ; Store result
 SEC
L1F48 ROL $7568               ; Rotate carry into high byte
 JMP L1F02                    ; Continue multiplication
* Process next digit
L1F4E INX                     ; Increment result index
 INY                          ; Increment operand index
 CPY #$06                     ; Compare with 6
 BCC L1EEF                    ; Loop if < 6
* Process next multiplier digit
L1F54 LDX $756C               ; Get multiplier index
 INX                          ; Increment index
 STX $756C                    ; Store updated index
 CPX #$06                     ; Compare with 6
 BCC L1EE5                    ; Loop if < 6
 JSR L1C35                    ; Clean up buffer
 LDX #$05                     ; Start at index 5
 LDA #$00                     ; Zero value
* Clear result buffer
L1F66 STA $7583,X             ; Clear buffer byte
 DEX                          ; Decrement index
 BPL L1F66                    ; Loop until done
 LDX #$0D                     ; Start at highest digit
* Find highest non-zero digit in result
L1F6E LDA $7548,X             ; Get digit from result
 BEQ L1F76                    ; Branch if zero
 JMP L1F84                    ; Jump to normalization
L1F76 DEX                     ; Decrement index
 BPL L1F6E                    ; Continue search
* Zero result handling
L1F79 LDA #$00                ; Zero value
 LDX #$09                     ; Counter (10 bytes)
L1F7D STA $7583,X             ; Clear buffer byte
 DEX                          ; Decrement counter
 BPL L1F7D                    ; Loop until done
 RTS
* Normalize multiplication result
L1F84 TXA                     ; Transfer highest digit to A
 CLC
 ADC $7557                    ; Add decimal places
 SEC
 SBC #$0B                     ; Subtract 11
 STA $758C                    ; Store as result decimal places
 LDY #$05                     ; Destination index
* Copy result to output buffer
L1F91 LDA $7548,X             ; Get digit from result
 STA $7583,Y                  ; Store in output buffer
 DEY                          ; Decrement destination index
 BMI L1F9D                    ; Branch if negative
 DEX                          ; Decrement source index
 BPL L1F91                    ; Continue copying
* Set result sign
L1F9D LDA $7556               ; Get combined sign
 STA $758B                    ; Store as result sign
 RTS
* Division operation
L1FA4 JSR L20E8               ; Prepare operands
 JSR L0E0C                    ; Check keyboard
 LDA $7588                    ; Get first operand
 BNE L1FB5                    ; Branch if not zero
* Division by zero error
L1FAF JSR L1C5B               ; Set error
 JMP L1C35                    ; Clean up and return
* Division implementation
L1FB5 JSR L207E               ; Check for zero
 SEC
 LDA $7596                    ; Get second decimal places
 SBC $758C                    ; Subtract first decimal places
 BVC L1FC4                    ; Branch if no overflow
 JMP L1FAF                    ; Jump to error handler
* Set up division
L1FC4 STA $7557               ; Store decimal place difference
 LDX #$05                     ; Counter (6 bytes)
L1FC9 LDA $758D,X             ; Get byte from second operand
 STA $755F,X                  ; Save in temporary buffer
 DEX                          ; Decrement counter
 BPL L1FC9                    ; Loop until done
 JSR L1BEB                    ; Swap operands
 LDY #$07                     ; Shift count
* Normalize dividend (shift left 7 bits)
L1FD7 LDX #$00                ; Start index
 STX $7567                    ; Clear carry
L1FDC ASL $7567               ; Shift carry left
 ROL $758D,X                  ; Rotate into dividend
 LDA $758D,X                  ; Get dividend byte
 SEC
 SBC #$64                     ; Subtract 100
 BMI L1FF1                    ; Branch if negative
 STA $758D,X                  ; Store normalized byte
 SEC
 ROR $7567                    ; Rotate carry right
L1FF1 INX                     ; Increment index
 CPX #$08                     ; Compare with 8
 BCC L1FDC                    ; Loop if < 8
 DEY                          ; Decrement shift count
 BNE L1FD7                    ; Continue shifting
 JSR L1BE0
 LDA #$06
 STA $756B
 LDA #$0D
 STA $7558
* Division loop
L2006 LDX #$07                ; Counter (8 bytes)
L2008 LDA $758D,X             ; Get dividend byte
 STA $754D,X                  ; Copy to working buffer
 LDA #$00                     ; Zero value
 STA $7548,X                  ; Clear remainder
 DEX                          ; Decrement counter
 BPL L2008                    ; Loop until done
 LDX #$08                     ; Set bit counter
 STX $7569                    ; Store bit counter
* Division bit loop
L201B LDY #$07                ; Start at highest byte
 LDX $7558                    ; Get divisor index
L2020 LDA $7559,X             ; Get divisor byte
 CMP $754D,Y                  ; Compare with dividend
 BNE L202D                    ; Branch if not equal
 DEX                          ; Decrement divisor index
 DEY                          ; Decrement dividend index
 SEC
 BPL L2020                    ; Continue comparison
* Set quotient bit
L202D LDX $756B               ; Get quotient index
 PHP
 ROL $7583,X                  ; Rotate carry into quotient
 PLP
 BCC L2054                    ; Skip subtraction if bit clear
 LDY #$00
 LDX $7558
L203C SEC
 LDA $7552,X                  ; Get dividend byte
 SBC $754D,Y                  ; Subtract divisor byte
 BPL L204B                    ; Branch if no borrow
 CLC
 ADC #$64                     ; Add 100 (decimal)
 DEC $7553,X                  ; Borrow from next byte
L204B STA $7552,X             ; Store result
 INX                          ; Increment dividend index
 INY                          ; Increment divisor index
 CPY #$08                     ; Compare with 8
 BCC L203C                    ; Loop if < 8
* Shift dividend right
L2054 LDX #$07                ; Start at highest byte
 CLC
L2057 LDA $754D,X             ; Get dividend byte
 BCC L205E                    ; Branch if no carry
 ADC #$63                     ; Add 99 (with carry = 100)
L205E LSR
 STA $754D,X                  ; Store shifted byte
 DEX                          ; Decrement index
 BPL L2057                    ; Continue shifting
 DEC $7569
 BNE L201B
 DEC $7558
 DEC $756B
 BPL L2006
 LDA $7557
 STA $758C
 JSR L1F9D
 JMP L1DDC
* Initialize multiplication/division
L207E LDA $758B               ; Get first sign
 EOR $7595                    ; XOR with second sign
 STA $7556                    ; Store result sign
 LDX #$0D                     ; Counter (14 bytes)
 LDA #$00                     ; Zero value
L208B STA $7548,X             ; Clear result buffer
 STA $7559,X                  ; Clear divisor buffer
 DEX                          ; Decrement counter
 BPL L208B                    ; Loop until done
 RTS
* Decimal value table
L2095 HEX 000A141E28323C46505A64
* Check buffer size
L20A0 LDA $756E               ; Get buffer size
 CMP #$0A                     ; Compare with 10
 BCS L20AC                    ; Branch if >= 10
 JSR L1C64                    ; Prepare buffer with error
 SEC
 RTS
* Return with success
L20AC CLC
 RTS
* Check buffer for TRUE value
L20AE LDA $756E               ; Get buffer size
 CMP #$0A                     ; Compare with 10
 BCS L20BB                    ; Branch if >= 10
 JSR L1C64                    ; Prepare buffer with error
 JMP L20C7                    ; Jump to error return
L20BB LDA $7588               ; Get value
 JSR L2198                    ; Validate value
 BCS L20C4                    ; Branch if valid
 RTS
L20C4 STA $7588               ; Store validated value
L20C7 PLA                     ; Pop return address
 PLA                          ; Pop return address
 SEC
 RTS
* Check buffer for FALSE value
L20CB LDA $756E               ; Get buffer size
 CMP #$0A                     ; Compare with 10
 BCS L20D8                    ; Branch if >= 10
 JSR L1C64                    ; Prepare buffer with error
 JMP L20E4                    ; Jump to error return
L20D8 LDA $7588               ; Get value
 JSR L2180                    ; Validate value
 BCS L20E1                    ; Branch if valid
 RTS
L20E1 STA $7588               ; Store validated value
L20E4 PLA                     ; Pop return address
 PLA                          ; Pop return address
 SEC
 RTS
* Prepare two operands for logical operation
L20E8 LDA $756E               ; Get buffer size
 CMP #$14                     ; Compare with 20
 BCS L20FE                    ; Branch if >= 20
 CMP #$0A                     ; Compare with 10
 BCS L20F6                    ; Branch if >= 10
 JSR L1C64                    ; Prepare buffer with error
L20F6 LDA #$72                ; Error value
 STA $7588                    ; Set error
 JMP L2130                    ; Jump to error return
* Validate both operands
L20FE LDA $7588               ; Get first operand
 JSR L2198                    ; Validate TRUE value
 BCS L2112                    ; Branch if valid
 LDA $7592                    ; Get second operand
 JSR L2198                    ; Validate TRUE value
 BCS L210F                    ; Branch if valid
 RTS
L210F JMP L212A               ; Jump to store second operand
* First operand valid, check second
L2112 STA $7588               ; Store validated first operand
 LDA $7592                    ; Get second operand
 JSR L2198                    ; Validate TRUE value
 BCS L2123                    ; Branch if valid
 LDA $7588                    ; Get first operand
 JMP L212A                    ; Jump to store as result
L2123 CMP #$71                ; Compare with special value
 BNE L212A                    ; Branch if not equal
 LDA $7588                    ; Get first operand
L212A STA $7592               ; Store as second operand
 JSR L1C32                    ; Clean up buffer
L2130 PLA                     ; Pop return address
 PLA                          ; Pop return address
 SEC
 RTS
* Prepare two operands for FALSE operation
L2134 LDA $756E               ; Get buffer size
 CMP #$14                     ; Compare with 20
 BCS L214A                    ; Branch if >= 20
 CMP #$0A                     ; Compare with 10
 BCS L2142                    ; Branch if >= 10
 JSR L1C64                    ; Prepare buffer with error
L2142 LDA #$72                ; Error value
 STA $7588                    ; Set error
 JMP L217C                    ; Jump to error return
* Validate both operands for FALSE
L214A LDA $7588               ; Get first operand
 JSR L2180                    ; Validate FALSE value
 BCS L215E                    ; Branch if valid
 LDA $7592                    ; Get second operand
 JSR L2180                    ; Validate FALSE value
 BCS L215B                    ; Branch if valid
 RTS
L215B JMP L2176               ; Jump to store second operand
* First operand valid, check second
L215E STA $7588               ; Store validated first operand
 LDA $7592                    ; Get second operand
 JSR L2180                    ; Validate FALSE value
 BCS L216F                    ; Branch if valid
 LDA $7588                    ; Get first operand
 JMP L2176                    ; Jump to store as result
L216F CMP #$71                ; Compare with special value
 BNE L2176                    ; Branch if not equal
 LDA $7588                    ; Get first operand
L2176 STA $7592               ; Store as second operand
 JSR L1C32                    ; Clean up buffer
L217C PLA                     ; Pop return address
 PLA                          ; Pop return address
 SEC
 RTS
* Validate FALSE value
L2180 CMP #$73                ; Compare with TRUE
 BCC L2186                    ; Branch if less
 CLC
 RTS
L2186 CMP #$70                ; Compare with minimum
 BCS L218C                    ; Branch if >= minimum
 LDA #$72                     ; Error value
L218C SEC
 RTS
* Validate and store TRUE value
L218E LDA $7588               ; Get value
 JSR L2198                    ; Validate TRUE value
 STA $7588                    ; Store validated value
 RTS
* Validate TRUE value
L2198 CMP #$70                ; Compare with minimum
 BCC L21A4                    ; Branch if < minimum
 PHP
 CMP #$73                     ; Compare with maximum
 BCC L21A3                    ; Branch if < maximum
 LDA #$72                     ; Error value
L21A3 PLP
* Process command
L21A4 RTS
* Set TRUE result
L21A5 JSR L1C04               ; Prepare buffer
L21A8 LDA #$73                ; TRUE value
 STA $7588                    ; Store result
 RTS
* Set FALSE result
L21AE JSR L1C04               ; Prepare buffer
L21B1 LDA #$74                ; FALSE value
 STA $7588                    ; Store result
 RTS
* NOT operation
L21B7 JSR L20CB               ; Check for FALSE value
 LDA $7588                    ; Get value
 CMP #$73                     ; Compare with TRUE
 BNE L21C6                    ; Branch if not TRUE
 LDA #$74                     ; FALSE value
 JMP L21C8                    ; Jump to store result
L21C6 LDA #$73                ; TRUE value
L21C8 STA $7588               ; Store result
 CLC
 RTS
 JSR L2134
 LDA $7588
 CMP #$73
 BEQ L21DA
 LDA $7592
L21DA PHA                     ; Save result
 JSR L1C32                    ; Clean up buffer
 PLA                          ; Restore result
 STA $7588                    ; Store result
 CLC
 RTS
 JSR L2134
 LDA $7588
 CMP #$74
 BEQ L21F1
 LDA $7592
L21F1 PHA                     ; Save result
 JSR L1C32                    ; Clean up buffer
 PLA                          ; Restore result
 STA $7588                    ; Store result
 CLC
 RTS
* Compare operation
L21FB JSR L1DE8               ; Compare operands
 PHP
 JSR L1C32                    ; Clean up buffer
 PLP
 RTS
* Equal operation
L2204 JSR L20A0               ; Check buffer size
 BCC L220A                    ; Branch if valid
 RTS
L220A LDA $7588               ; Get first operand
 JSR L2180                    ; Validate FALSE value
 BCC L2223                    ; Branch if not valid
 LDA $7592                    ; Get second operand
 JSR L2180                    ; Validate FALSE value
 BCC L2223                    ; Branch if not valid
 JSR L20E8                    ; Prepare operands
 JSR L21FB                    ; Compare operands
 JMP L2231                    ; Jump to result handling
* Compare numeric values
L2223 JSR L2134               ; Prepare operands for FALSE
 LDA $7588                    ; Get first operand
 CMP $7592                    ; Compare with second operand
 PHP
 JSR L1C32                    ; Clean up buffer
 PLP
L2231 BNE L2239               ; Branch if not equal
 JSR L21A8                    ; Set TRUE result
 JMP L223C                    ; Jump to return
L2239 JSR L21B1               ; Set FALSE result
L223C CLC
 RTS
 JSR L2204
 BCS L2246
 JSR L21B7
L2246 RTS
* Greater than operation
L2247 JSR L20E8               ; Prepare operands
 JSR L21FB                    ; Compare operands
 BCS L2255                    ; Branch if first >= second
 JSR L21A8                    ; Set TRUE result
 JMP L2258                    ; Jump to return
L2255 JSR L21B1               ; Set FALSE result
L2258 CLC
 RTS
 JSR L2247
 BCS L2262
 JSR L21B7
L2262 RTS
* Less than operation (continued)
L2263 JSR L20E8               ; Prepare operands
 JSR L21FB                    ; Compare operands
 BCC L2273                    ; Branch if first < second
 BEQ L2273                    ; Branch if equal
 JSR L21A8                    ; Set TRUE result
 JMP L2276                    ; Jump to return
L2273 JSR L21B1               ; Set FALSE result
L2276 CLC
 RTS
 JSR L2263
 BCS L2280
 JSR L21B7
* Process command
L2280 RTS
 JSR L20A0
 BCC L2287
 RTS
L2287 LDA $7588               ; Get value
 CMP #$71                     ; Compare with NA value
 BNE L2294                    ; Branch if not NA
 JSR L21A8                    ; Set TRUE result
 JMP L2297                    ; Jump to return
L2294 JSR L21B1               ; Set FALSE result
L2297 CLC
 RTS
 JSR L20A0
 BCC L229F
 RTS
L229F LDA $7588               ; Get value
 CMP #$72                     ; Compare with error value
 BNE L22AC                    ; Branch if not error
 JSR L21A8                    ; Set TRUE result
 JMP L22AF                    ; Jump to return
* Process command
L22AC JSR L21B1               ; Set FALSE result
L22AF CLC
 RTS
* Integer conversion
L22B1 JSR L20AE               ; Check for TRUE value
 SEC
 LDA #$05                     ; Value 5
 SBC $758C                    ; Subtract decimal places
 BPL L22BD                    ; Branch if positive
 RTS
L22BD CMP #$06                ; Compare with 6
 BCC L22C4                    ; Branch if < 6
 JMP L1BE0                    ; Clear buffer
L22C4 TAX                     ; Transfer count to X
 LDA #$00                     ; Zero value
L22C7 STA $7583,X             ; Clear decimal part
 DEX                          ; Decrement counter
 BPL L22C7                    ; Loop until done
 JMP L1E3C                    ; Format result
 LDA #$00
 STA $758B
 RTS
* NPV function
L22D6 JSR L20E8               ; Prepare operands
 JSR L1D07                    ; Format number
 JSR L1C32                    ; Clean up buffer
 JSR L1D0B                    ; Format with one decimal
 JSR L1D1D                    ; Format number
 JSR L1FA4                    ; Division operation
 JSR L22B1                    ; Integer conversion
 JSR L1D1D                    ; Format number
 JSR L1ECD                    ; Multiplication operation
 JSR L1EA3                    ; Negate operation
 JSR L1D21                    ; Format with one decimal
 JSR L1D43                    ; Addition operation
 BIT $758B                    ; Check sign
 BPL L2305                    ; Branch if positive
 JSR L1D1D                    ; Format number
 JSR L1D43                    ; Addition operation
L2305 RTS
* Sum function
L2306 STX $A6                 ; Store pointer low byte
 STY $A7                      ; Store pointer high byte
 JSR L1D07                    ; Format number
 JSR L1BE0                    ; Clear buffer
 LDA #$01                     ; Value 1
 JSR L1C7B                    ; Convert to decimal
L2315 LDY #$00                ; Zero index
 LDA ($A6),Y                  ; Get byte from list
 BMI L2333                    ; Branch if negative (end of list)
 JSR L1D0B                    ; Format with one decimal
 JSR L2345                    ; Convert string to number
 JSR L1ECD                    ; Multiplication operation
 JSR L1D43                    ; Addition operation
 JSR L1D21                    ; Format with one decimal
 JSR L1D1D                    ; Format number
 JSR L1ECD                    ; Multiplication operation
 JMP L2315                    ; Continue processing list
L2333 JMP L1C32               ; Clean up buffer
* Parse numeric parameter
L2336 PLA                     ; Get return address low byte
 STA $A6                      ; Store pointer low byte
 PLA                          ; Get return address high byte
 STA $A7                      ; Store pointer high byte
 JSR L2364                    ; Skip parameter
 JSR L2345                    ; Convert string to number
 JMP ($00A6)                  ; Jump to return address
* Convert string to number
L2345 JSR L1C04               ; Prepare buffer
 LDX #$05                     ; Destination index
 LDY #$00                     ; Source index
L234C LDA ($A6),Y             ; Get character from string
 STA $7583,X                  ; Store in buffer
* Disassembled region: $2351-$2E97
 JSR L2364
 DEX
 BPL L234C
 LDA ($A6),Y
 STA $758C
 JSR L2364
 LDA ($A6),Y
 STA $758B
L2364 INC $A6
 BNE L236A
 INC $A7
L236A RTS
L236B JSR L2336
 DB $2B,$2A,$5E,$30,$13,$03,$00,$00
 RTS
L2377 JSR L2336
 DB $02,$1E,$19,$55,$09,$1E,$01,$00
 RTS
 JSR L2336
 DB $03,$0E,$0F,$5C,$41,$24,$01,$00
 RTS
L238F JSR L2336
 DB $01,$39,$07,$60,$20,$44,$01,$00
 RTS
L239B LDA $758C
 ASL
 STA $65F1
 LDA $7588
 CMP #$0A
 BCS L23B4
 LDA #$0A
 JSR L1C7B
 JSR L1ECD
 DEC $65F1
L23B4 LDA #$00
 STA $758C
 RTS
L23BA JSR L1C0E
 JMP L1ECD
L23C0 JSR L20AE
 BIT $758B
 BPL L23CB
 JMP L1C5B
L23CB LDA $7588
 BNE L23D3
 JMP L1C5B
L23D3 JSR L239B
 JSR L2336
 DB $03,$10,$16,$4D,$42,$02,$01,$00
 JSR L1ECD
 JSR L1D07
 LDA #$01
 JSR L1C7B
 JSR L1DE2
 JSR L1D1D
L23F2 LDA #$01
 JSR L1C7B
 JSR L1D43
 JSR L1FA4
 JSR L1C0E
 JSR L1C0E
 JSR L1ECD
 JSR L1C0E
 LDX #$48
 LDY #$27
 JSR L2306
 JSR L1BEB
 LDX #$69
 LDY #$27
 JSR L2306
 JSR L1FA4
 JSR L1ECD
 LDA $65F1
 JSR L1C6A
 JSR L1D43
 JSR L2336
 DB $32,$00,$00,$00,$00,$00,$00,$00
 JMP L1DE2
L2437 JSR L23C0
 JSR L2377
 JMP L1ECD
L2440 JSR L20AE
 JSR L236B
 JSR L1ECD
 LDA $758B
 STA $7609
 JSR L1C0E
 JSR L22B1
 BIT $7609
 BPL L2462
 LDA #$FF
 JSR L1C6A
 JSR L1D43
L2462 JSR L1D0B
 JSR L1EA3
 JSR L1D43
 JSR L2377
 JSR L1ECD
 LDA #$02
 JSR L1C7B
 JSR L1FA4
 JSR L1C0E
 JSR L23BA
 JSR L1D07
 LDA #$0B
 JSR L1C7B
 PHA
L2488 JSR L1FA4
 PLA
 SEC
 SBC #$02
 PHA
 JSR L1C7B
 JSR L1D43
 PLA
 CMP #$01
 BEQ L24A5
 PHA
 JSR L1D1D
 JSR L1BEB
 JMP L2488
L24A5 JSR L1FA4
 JSR L1C0E
 LDA #$01
 JSR L1C7B
 JSR L1D43
 JSR L1BEB
 JSR L1EA3
 LDA #$01
 JSR L1C7B
 JSR L1D43
 JSR L1FA4
 LDA $758C
 ASL
 JSR L1C6A
 JSR L1D21
 JSR L1D43
 LDA $758C
 CMP #$01
 BEQ L24E0
 LDA $7588
 BEQ L24E0
 JMP L1C5B
L24E0 LDA $7588
 BIT $758B
 BPL L24ED
 EOR #$FF
 CLC
 ADC #$01
L24ED PHA
 JSR L1C32
 PLA
 CMP #$80
 ROR
 STA $758C
 BCC L2502
 LDA #$0A
 JSR L1C7B
 JSR L1ECD
L2502 RTS
L2503 JSR L20E8
 LDA $7588
 STA $7608
 LDA $758B
 STA $7607
 JSR L1BEB
 LDA $7588
 STA $7606
 LDA $758B
 STA $7605
 BIT $7605
 BPL L2572
 LDA $7608
 BNE L2537
 JSR L1C32
 JSR L1C32
 LDA #$01
 JSR L1C7B
 RTS
L2537 JSR L1BEB
 JSR L1C0E
 JSR L22B1
 JSR L1DE8
 BEQ L254E
 JSR L1C32
 JSR L1C32
 JMP L1C5B
L254E JSR L1C32
 SEC
 LDA #$06
 SBC $758C
 BPL L255E
 LDA #$00
 JMP L2564
L255E TAX
 LDA $7583,X
 LSR
 ROR
L2564 STA $7605
 JSR L1BEB
 LDA #$00
 STA $758B
 JMP L258D
L2572 LDA $7606
 BNE L258D
 LDA $7607
 BMI L2587
 LDA $7608
 BEQ L2587
 JSR L1C32
 JMP L1BE0
L2587 JSR L1C32
 JMP L1C5B
L258D JSR L2437
 JSR L1ECD
 JSR L2440
 LDA $7605
 AND #$80
 STA $758B
 RTS
L259F JSR L20AE
 LDA $758B
 STA $7609
 LSR $758B
 JSR L1C0E
 JSR L238F
 JSR L22D6
 JSR L1BEB
 JSR L238F
 JSR L1FA4
 LDA #$04
 JSR L1C7B
 JSR L22D6
 JSR L22B1
 LDA $7588
 PHA
 JSR L1C32
 PLA
 ROR
 ROR
 BPL L25E4
 PHP
 JSR L238F
 PLP
 BCS L25DE
 JSR L1BEB
L25DE JSR L1DE2
 JMP L25E9
L25E4 BCC L25E9
 JSR L1EA3
L25E9 LDA $758C
 BPL L25F5
 CMP #$FF
 BCS L25F5
 JMP L261C
L25F5 JSR L1C0E
 JSR L23BA
 LDX #$8A
 LDY #$27
 JSR L2306
 JSR L1ECD
 LDA $758C
 BMI L261C
 BEQ L261C
 LDA $758B
 PHA
 JSR L1C32
 LDA #$01
 JSR L1C7B
 PLA
 STA $758B
L261C LDA $7609
 EOR $758B
 STA $758B
 RTS
L2626 JSR L238F
 JSR L1D43
 JMP L259F
 JSR L1C0E
 JSR L259F
 JSR L1BEB
 JSR L2626
 JMP L1FA4
L263E JSR L2336
 DB $32,$00,$00,$00,$00,$00,$00,$00
 JMP L2503
L264C JSR L20AE
 LDA $758B
 AND #$80
 STA $760A
 LDA #$00
 STA $758B
 JSR L2336
 DB $46,$47,$06,$4E,$0B,$57,$00,$00
 JSR L1DE8
 BCS L2699
 JSR L1C32
 LDA #$01
 JSR L1C7B
 JSR L1DE8
 BCS L267F
 JSR L1C32
 JMP L1C5B
L267F JSR L1BEB
 JSR L23BA
 JSR L1EA3
 JSR L1D43
 JSR L263E
 LDA $760A
 ORA #$40
 STA $760A
 JMP L269C
L2699 JSR L1C32
L269C LDA $758C
 BPL L26A5
 CMP #$FF
 BCC L26C5
L26A5 JSR L1C0E
 JSR L23BA
 JSR L1C0E
 LDX #$CB
 LDY #$27
 JSR L2306
 JSR L1BEB
 LDX #$F4
 LDY #$27
 JSR L2306
 JSR L1FA4
 JSR L1ECD
L26C5 BIT $760A
 BVC L26D3
 JSR L1EA3
 JSR L238F
 JSR L1D43
L26D3 LDA $760A
 AND #$80
 EOR $758B
 STA $758B
 RTS
 JSR L264C
 JSR L1EA3
 JSR L238F
 JMP L1D43
 JSR L20AE
 LDA $758B
 AND #$80
 STA $760A
 LDA #$00
 STA $758B
 LDA #$01
 JSR L1C7B
 JSR L1DE8
 BCS L2716
 LDA $760A
 ORA #$40
 STA $760A
 JSR L1BEB
 JSR L1FA4
 JMP L2719
L2716 JSR L1C32
L2719 LDA $758C
 BPL L2725
 CMP #$FF
 BCS L2725
 JMP L26C5
L2725 JSR L1C0E
 JSR L23BA
 JSR L1C0E
 LDX #$1D
 LDY #$28
 JSR L2306
 JSR L1BEB
 LDX #$46
 LDY #$28
 JSR L2306
 JSR L1FA4
 JSR L1ECD
 JMP L26C5
 PHP
 ROL $4633,X
 DB $1F
 ADC ($01,X)
 DB $FF
 DB $0B
 LSR $03
 DB $0F
 ORA $015E
 HEX 00035D1D12562801FF133C3F11321900
 HEX 00FF095D005E1E0B01FF104E0511012F
 HEX 0100080D36195B3401FF010000000000
 HEX 0100FF01000000000001001042424242
 HEX 4300FF532121212121FF000162291A62
 HEX 29FFFF024B391F5C17FE000232340A53
 HEX 55FDFF013C3B042624FC
L27C1
 HEX 004C2F10251F51FAFFFF242A055F4053
 HEX 0100474558
L27D6
 HEX 0D481001FF2D00203D61140100092D5D
 HEX 42211F01FF244B1C471C310000FF242A
 HEX 055F405201004D4C590C630401FF3717
 HEX 2002376301000E2D512F275701FF0100
 HEX 000000000100FF4A502C560858010001
 HEX 125455175F0200373113431F38010007
 HEX 3736323F5201000D59563A20350000FF
 HEX 4A502C
 LSR $08,X
 DB $5A
L284C ORA ($00,X)
 ORA ($2B,X)
 LSR $3421
 ROL |$02,X
 CLI
 AND $3758
 DB $23
 EOR ($01,X)
 BRK
 DB $12
 ADC ($0E,X)
 ORA $16
 ORA $01
 BRK
 ORA ($00,X)
 BRK
 BRK
 BRK
 BRK
 ORA ($00,X)
 DB $FF
L286F PHA
 JSR L29D3
 PLA
 STA $6E12
 TAX
 LDA L2B72,X
 STA L6E19
 LDA L2B7A,X
 STA $6E1A
 LDA L2B82,X
 AND #$10
 SEC
 BNE L288D
 CLC
L288D ROR $6E22
 CLC
 RTS
L2892 CMP #$04
 BNE L2899
 LSR $6E13
L2899 PHA
 JSR L29D3
 PLA
 STA $6E12
 TAX
 LDA L2B72,X
 STA L6E19
 LDA L2B7A,X
 STA $6E1A
 LSR $6E22
 JSR L5DC8
 LDA L2B82,X
 BMI L28BC
 LDY L2B8A,X
L28BC STY $6E15
 ASL
 BPL L28E7
 STA $6E13
 ASL
 STA $6E18
 ASL
 STA $6E22
 ASL
 STA $6E1B
 BCC L28D6
 BPL L28D6
 RTS
L28D6 AND $6E13
 STA $6E13
 LDA #$00
 STA $6E17
 LDA L2B8D,X
L28E4 STA $6E16
L28E7 LDA #$00
 STA $6E14
 RTS
L28ED STA $97
 PHA
 TXA
 PHA
 TYA
 PHA
 LDA $97
 JSR L28FF
 PLA
 TAY
 PLA
 TAX
 PLA
 RTS
L28FF JMP (L6E19)
 JMP (L0067)
L2905 PLA
 STA $A8
 PLA
 STA $A9
 TYA
 PHA
 JSR L2920
 PLA
 TAY
 LDA $A9
 PHA
 LDA $A8
 PHA
 RTS
L2919 STX $A8
 STY $A9
 JMP L2926
L2920 INC $A8
 BNE L2926
 INC $A9
L2926 LDY #$00
 LDA ($A8),Y
L292A CMP #$80
 BEQ L2934
 JSR L28ED
 JMP L2920
L2934 RTS
L2935 STX $A8
 STY $A9
 LDY #$00
L293B CMP ($A8),Y
 BEQ L294D
 TAX
 LDA ($A8),Y
 CMP #$FF
 BEQ L294D
 TXA
 INY
 INY
 INY
 JMP L293B
L294D INY
 LDA ($A8),Y
 TAX
 INY
 LDA ($A8),Y
 STA $A9
 STX $A8
 JMP L2926
L295B ORA #$30
 JMP L28ED
L2960 JSR L5DC8
 JMP L2972
L2966 STA $97
 JSR L5DC8
 TYA
 SEC
 SBC $97
 TAY
L2970 LDA #$20
L2972 DEY
 BMI L297B
 JSR L28ED
 JMP L2972
L297B RTS
L297C LDA $6E12
 CMP #$05
 BNE L2989
 JSR L2AD1
 JMP L2996
L2989 CMP #$03
 BNE L2993
 JSR L2B5E
 JMP L2996
L2993 JSR L5DBE
L2996 RTS
 CMP #$0D
 BNE L29A3
 JSR L29D3
 LDA #$0D
 JMP L383A
L29A3 JSR L2A28
 LDY $6E14
 CPY $6E15
 BCC L29AF
 RTS
L29AF STA $65C9,Y
 INC $6E14
 CLC
 RTS
L29B7 LDA #$00
L29B9 CMP $6E15
 BCC L29BF
 RTS
L29BF TAX
 ADC #$01
 PHA
 LDA #$20
 CPX $6E14
 BCS L29CD
 LDA $65C9,X
L29CD JSR L383A
 PLA
 BNE L29B9
L29D3 BIT $6E13
 BMI L29D9
 RTS
L29D9 LSR $6E13
 BIT $6E1B
 BMI L29E4
 JMP L29B7
L29E4 LDA $6E16
 CMP #$FF
 BNE L29EC
 RTS
L29EC LDY $6E16
 LDX $6E17
 JSR L09DA
 LDX #$C9
 LDY #$65
 LDA $6E14
 BIT $6E18
 BPL L2A07
 JSR L0AC8
 JMP L2A0A
L2A07 JSR L0AD0
L2A0A LDA $6E15
 SEC
 SBC $6E14
 BCC L2A23
 LDX #$20
 BIT $6E18
 BMI L2A20
 JSR L0B29
 JMP L2A23
L2A20 JSR L0B1B
L2A23 RTS
L2A24 SEC
 ROR $6E18
L2A28 SEC
 ROR $6E13
 RTS
 LSR $6E18
 JMP L2A28
L2A33 PHA
 TYA
 CLC
 ADC $6E17
 TAX
 LDY $6E16
 PLA
 JSR L0A78
 RTS
 TAX
 TYA
 PHA
 TXA
 PHA
 TYA
 TAX
 LDY #$01
 PLA
 PHA
 JSR L0A9A
 PLA
 TAX
 PLA
 TAY
 TXA
 RTS
L2A56 PHA
 LDY $6E2D
 CPY #$7D
 BCC L2A76
 BIT $6E25
 BMI L2A66
 PLA
 SEC
 RTS
L2A66 LDY $6F2B
 CPY #$7D
 BCC L2A70
 JSR L0F46
L2A70 LDY $6F2B
 INC $6F2B
L2A76 PLA
 STA $6E2E,Y
 INC $6E2D
 CLC
L2A7E LDA $6E24
 EOR #$FF
 STA $6F29
 RTS
L2A87 LSR $6F29
 LDA #$FF
 STA $68F7
 LDA #$05
 JSR L2892
 LDA #$00
 STA $6E2D
 STA $6E24
 STA $6E23
 STA $6E25
 LDA #$FF
 STA $6F2B
 LDX #$7C
 LDA #$20
L2AAB STA $6E2E,X
 DEX
 BPL L2AAB
 RTS
L2AB2 JSR L2A87
 JMP L2A7E
L2AB8 LDX $6E12
 CPX #$05
 BEQ L2AC2
 JSR L5DBE
L2AC2 PHA
 CMP $6E2D
 BCS L2ACF
 JSR L2AD1
 PLA
 JMP L2AC2
L2ACF PLA
 RTS
L2AD1 LDY $6E2D
 BEQ L2AF2
 DEY
 STY $6E2D
 LDA $6F2B
 CMP #$FF
 BEQ L2AE4
 DEC $6F2B
L2AE4 LDA #$20
 CPY #$7D
 BCS L2AED
 STA $6E2E,Y
L2AED JSR L2A7E
 CLC
 RTS
L2AF2 SEC
 RTS
L2AF4 JSR L2892
L2AF7 JSR L2A28
 LDA #$00
 STA $6E14
 RTS
L2B00 JSR L5E8A
 BCS L2B10
 LDA #$00
 JSR L2AF4
 JSR L2A24
 JSR L29D3
L2B10 RTS
L2B11 JSR L5E66
 BCC L2B17
 RTS
L2B17 LDA $95
 STA $75
 LDA $96
 STA $76
L2B1F LDA $6E12
 PHA
 JSR L5EC0
 BCS L2B33
 LDA #$00
 JSR L2892
 JSR L2A24
 JSR L3A3E
L2B33 PLA
 JSR L286F
 CLC
 RTS
 PHA
 JSR L2A56
 PLA
 LDY $6E14
 CPY $6E15
 BCC L2B47
 RTS
L2B47 JSR L2A33
 INC $6E14
 CLC
 RTS
L2B4F LDY $6E14
 DEY
 BMI L2B5D
 STY $6E14
 LDA #$20
 JSR L2A33
L2B5D RTS
L2B5E JSR L2AD1
 PHP
L2B62 LDA $6E2D
 CMP $6E14
 BCS L2B70
 JSR L2B4F
 JMP L2B62
L2B70 PLP
 RTS
L2B72 DB $97
 DB $97
 DB $97
 AND $56BC,Y
 DB $97
 DB $3A
L2B7A AND #$29
 AND #$2B
 EOR L292A,X
 SEC
L2B82 CLD
 PLA
 PLA
 DB $80
 BRK
 BRK
 BNE L2B8A
L2B8A BRK
 ROL $26
L2B8D DB $FF
 ORA ($00,X)
L2B90 JSR L0F83
 BCS L2B9C
 LDX #$55
 LDY #$2C
 JSR L0E01
L2B9C LSR $764C
 JSR L2BB8
 PHP
 LSR $68FB
 BIT $764C
 BPL L2BB6
 PLP
 LDA #$04
 JSR L2892
 LDA #$00
 JMP L0BA9
L2BB6 PLP
 RTS
L2BB8 TSX
 STX $764B
 LDA #$05
 JSR L2892
 JSR L2AB2
 JSR L2C68
L2BC7 LSR $764E
 LSR $712B
 LDX $9B
 DEX
 BMI L2C03
 LDY $6F2C,X
 LDA $70AC,Y
 BPL L2BFF
 CMP #$F0
 BNE L2BE4
 JSR L2ECD
 JMP L2C40
L2BE4 CMP #$E9
 BEQ L2BFF
 ASL
 BPL L2BFF
 ROR
 AND #$E0
 CMP #$C0
 BNE L2C03
 LDA $70AC,Y
 AND #$1F
 TAX
 LDA $546C,X
 AND #$80
 BNE L2C03
L2BFF SEC
 ROR $712B
L2C03 LDA #$03
 JSR L4EB8
 JSR L2EB1
 BIT $712B
 DB $10,$0E
 JSR L63B9
 DB $80,$BF,$2C,$0D,$C2,$2C,$FD,$3B,$BF,$2C,$FF,$20
 STX $C90F
 DB $1B
 BNE L2C33
 JSR L0E57
 JSR L2ECD
 BCC L2C30
 JMP L2A87
L2C30 JMP L2BC7
L2C33 JSR L2DF4
 BCC L2C40
 LDA $9B
 BNE L2C40
 JSR L2C43
 RTS
L2C40 JMP L2BC7
L2C43 PHP
 JSR L0F83
 BCS L2C4B
 PLP
 RTS
L2C4B SEC
 ROR $65F3
 LDX $764B
 TXS
 SEC
 RTS
 PHP
 CMP #$05
 BNE L2C66
 JSR L0E57
 SEC
 ROR $764C
 LDX $764B
 TXS
 RTS
L2C66 PLP
 RTS
L2C68 LSR $764E
 JSR L1BFE
 LDY #$7F
 LDA #$FF
L2C72 DEY
 STA $70AC,Y
 BNE L2C72
 STY $70A9
 STY $9B
 TYA
 LDY #$7F
L2C80 DEY
 STA $6F2C,Y
 STA $6FAB,Y
 BNE L2C80
 LDA $6E2D
 STA $6FAB
 RTS
L2C90 STY $98
 PHA
 LDY $70A9
 CPY #$7E
 BCC L2CAB
 TXA
 PHA
 SEC
 ROR $764E
 JSR L2C43
 JSR L5DC3
 PLA
 TAX
 JMP L2CB3
L2CAB STA $70AC,Y
 INY
 STY $70A9
 CLC
L2CB3 PLA
 LDY $98
 RTS
L2CB7 LDY $9B
 LDX $6F2C,Y
 LDA $70AC,X
 RTS
 JSR L2C43
 JSR L3FA2
 JSR L5E2F
 JSR L2CDC
 JSR L5E0E
 JMP L43A6
L2CD2 SEC
 ROR $764D
 JSR L2CDF
 JSR L4BC9
L2CDC LSR $764D
L2CDF JSR L0200
 JSR L2CF6
 LDA #$00
 STA $714C
 JSR L2D3A
 JMP L4C49
L2CF0 JSR L2CF6
 JMP L4C49
L2CF6 JSR L1C54
 JSR L4BB9
 LDA #$10
 STA $714C
 JSR L4FC0
 STA $714D
 LDY #$02
 LDA $7588
 CMP #$70
 BCS L2D30
 LDX #$05
L2D12 LDA $7583,X
 STA $714C,Y
 INY
 DEX
 BPL L2D12
L2D1C LDA #$FF
 STA $714C,Y
 DEY
 BNE L2D2B
 TYA
 INY
 STA $714C,Y
 BNE L2D30
L2D2B LDA $714C,Y
 BEQ L2D1C
L2D30 ORA #$80
 STA $714C,Y
 INY
 STY $714B
 RTS
L2D3A LDX #$FF
 LDA #$E0
L2D3E INX
 CMP $70AC,X
 BEQ L2D3E
 LDY $6F2C,X
 LDA $70AC,Y
 BMI L2D5C
 LDY $6F2D,X
 LDA $70AC,Y
 CMP #$FF
 BNE L2D5C
 LDA #$10
 STA $714C
 RTS
L2D5C JSR L5E4A
 LDY $714B
 STY $764F
 LDY #$00
 STY $7650
L2D6A LDY $764F
 CPY #$8C
 BCC L2D74
 JSR L5DBE
L2D74 LDY $7650
 INC $7650
 LDX $6F2C,Y
 LDA $70AC,X
 AND #$C0
 CMP #$80
 BNE L2DCD
 BIT $764D
 BPL L2DCD
 LDA $702A,Y
 BPL L2DCD
 JSR L5EDA
 LDX #$01
L2D95 CLC
 LDA $95,X
 ADC $7629,X
 STA $70AA,X
 DEX
 BPL L2D95
 LDA $70AA
 BEQ L2DBF
 CMP #$FF
 BCS L2DBF
 LDA $70AB
 BEQ L2DBF
 CMP #$40
 BCS L2DBF
 LDX $764F
 JSR L5EF8
 STX $764F
 JMP L2DCA
L2DBF LDA #$C1
 LDX $764F
 STA $714C,X
 INC $764F
L2DCA JMP L2DED
L2DCD LDA $6F2D,Y
 STA $7651
 LDY $764F
L2DD6 LDA $70AC,X
 STA $714C,Y
 CMP #$FF
 BNE L2DE3
 JMP L2DF0
L2DE3 INY
 INX
 CPX $7651
 BCC L2DD6
 STY $764F
L2DED JMP L2D6A
L2DF0 JSR L5E57
 RTS
L2DF4 BIT $712B
 BMI L2E17
 JSR L63B9
 DB $23,$84,$2F,$81,$3F,$2F,$80,$3F,$2F,$82,$E9,$2E,$20,$C3,$39,$FD
 DB $3B,$3F,$2F,$FD,$2E,$E9,$2E,$40,$00,$30,$FF
L2E17 JSR L0E57
 SEC
 ROR $7652
 BIT $712B
 BPL L2E3B
 LSR $7652
 CMP #$23
 BNE L2E2D
 JMP L2F5E
L2E2D CMP #$21
 BNE L2E34
 JMP L2F8E
L2E34 CMP #$2E
 BNE L2E3B
 JMP L2FBB
L2E3B LDX #$11
 TAY
L2E3E TYA
 DEX
 BPL L2E48
 JSR L2C43
 JMP L5DC3
L2E48 CMP $53D5,X
 BNE L2E3E
 LDA $545B,X
 EOR $7652
 BMI L2E3E
 TYA
 CMP #$3E
 BNE L2E6C
 JSR L28ED
 JSR L0E57
 JSR L63B9
 DB $3D,$88,$2E,$FF
 LDA #$0E
 JMP L2E9B
L2E6C CMP #$3C
 BNE L2E85
 JSR L28ED
 JSR L0E57
 JSR L63B9
 DB $3D,$8D,$2E,$3E,$92,$2E,$FF
 LDA #$0F
 JMP L2E9B
L2E85 TXA
 JMP L2E98
 LDA #$0D
 JMP L2E9B
 LDA #$0C
 JMP L2E9B
 LDA #$0B
 JMP L2E9B


* Get input
L2E98 JSR L0E57               ; Get input character
L2E9B CMP #$0F                ; Compare with $0F
 BCS L2EA4                    ; Branch if >= $0F
 ORA #$E0                     ; Set high bits
 JMP L2EAB                    ; Jump to output
L2EA4 PHA                     ; Save character
 LDA #$EF                     ; Special character
 JSR L2C90                    ; Output character
 PLA                          ; Restore character
L2EAB JSR L2C90               ; Output character
 JMP L2F13                    ; Jump to input handling
* Initialize input buffer
L2EB1 LDX $9B                 ; Get buffer index
 LDA L6FAB,X                  ; Get buffer length
 JSR L2AB8                    ; Set cursor position
 LDY $70A9                    ; Get buffer position
 LDA #$FF                     ; End marker
L2EBE STA $70AC,Y             ; Set end marker
 INY                          ; Increment position
 CPY #$7F                     ; Compare with maximum
 BCC L2EBE                    ; Loop if < maximum
 RTS
 LDX $9B
 DEX
 JMP L2ED3
L2ECD LDX $9B                 ; Get buffer index
 DEX                          ; Decrement index
L2ED0 JSR L2C43               ; Check index
L2ED3 BPL L2ED7               ; Branch if positive
 SEC
 RTS
L2ED7 STX $9B                 ; Store buffer index
 LDA L6F2C,X                  ; Get buffer position
 STA $70A9                    ; Store buffer position
 JSR L2EB1                    ; Initialize buffer
 CLC
 RTS
* Clear input buffer
L2EE4 JSR L5DB6               ; Clear buffer
 JMP L2EB1                    ; Initialize buffer
 JSR L441B
 BCC L2EF0
 RTS
L2EF0 JSR L4FC0               ; Process input
 JSR L2C90                    ; Output character
 LDY #$00                     ; Zero index
L2EF8 LDA $7583,Y             ; Get character from buffer
 BEQ L2F0B                    ; Branch if zero
L2EFD LDA $7583,Y             ; Get character from buffer
 JSR L2C90                    ; Output character
 INY
 CPY #$06                     ; Compare with 6
 BCC L2EFD                    ; Loop if < 6
 JMP L2F10                    ; Jump to cleanup
L2F0B INY
 CPY #$06                     ; Compare with 6
 BCC L2EF8                    ; Loop if < 6
L2F10 JSR L1C32               ; Clean up buffer
L2F13 BIT $764E               ; Check flag
 BPL L2F1D                    ; Branch if not set
 JSR L2ECD                    ; Decrement buffer index
 SEC
 RTS
* Store input
L2F1D JSR L2EB1               ; Initialize buffer
 JSR L3FA2                    ; Process input
 LDX $9B                      ; Get buffer index
 INX                          ; Increment index
 CPX #$7D                     ; Compare with maximum
 BCC L2F30                    ; Branch if < maximum
 JSR L2C43                    ; Check index
 JMP L5DC3                    ; Jump to error handler
L2F30 STX $9B                 ; Store buffer index
 LDA $70A9                    ; Get buffer position
 STA L6F2C,X                  ; Store buffer position
 LDA L6E2D                    ; Get buffer length
 STA L6FAB,X                  ; Store buffer length
 CLC
 RTS
* Input validation
L2F40 JSR L45C8               ; Validate input
 BCC L2F49                    ; Branch if valid
 JSR L2C43                    ; Check index
 RTS
L2F49 LDX $70A9               ; Get buffer position
 JSR L5EFF                    ; Process input
 BCC L2F58                    ; Branch if successful
 JSR L2C43                    ; Check index
 SEC
 ROR $764E                    ; Set error flag
L2F58 STX $70A9               ; Store buffer position
 JMP L2F13                    ; Jump to input handling
* String processing
L2F5E JSR L2FB5               ; Process string
 BCC L2F69                    ; Branch if successful
 JSR L2C43                    ; Check index
 JMP L5DC3                    ; Jump to error handler
L2F69 LDA $95                 ; Get string pointer low byte
 STA $760B                    ; Store pointer
 LDA $96                      ; Get string pointer high byte
 STA $760C                    ; Store pointer
 JSR L5E4A                    ; Process string
 JSR L2FA3                    ; Format string
 JSR L408D                    ; Process string
 JSR L5E57
 JSR L2ECD
 JMP L2EF0
 JSR L5E2F
 JSR L4090
 JMP L2EF0
* Input processing
L2F8E JSR L0E57               ; Get input character
 JSR $0200                    ; Call ROM routine
 JSR L1D07                    ; Format number
 JSR L2C68                    ; Process input
 JSR L2A87                    ; Update display
 JSR L1D1D                    ; Format number
 JMP L2EF0                    ; Jump to input processing
* String validation
L2FA3 LDY $9B                 ; Get buffer index
 LDX L6F2B,Y                  ; Get string length
 LDA $70AC,X                  ; Get string character
 AND #$C0                     ; Mask high bits
 CMP #$80                     ; Compare with $80
 BNE L2FB3                    ; Branch if not equal
 CLC
 RTS
L2FB3 SEC
 RTS
* String processing
L2FB5 JSR L2FA3               ; Validate string
 JMP L5EDA                    ; Process string
L2FBB JSR L2FB5               ; Process string
 BCC L2FC6                    ; Branch if successful
 JSR L2C43                    ; Check index
 JMP L5DC3                    ; Jump to error handler
L2FC6 LDA $95                 ; Get string pointer low byte
 STA $760B                    ; Store pointer
 LDA $96                      ; Get string pointer high byte
 STA $760C                    ; Store pointer
 LDA #$F0                     ; Special character
 JSR L2EAB                    ; Output character
 JSR L63B9                    ; Output string
 DB $2E                       ; String data
 DB $D4
 DB $2F
 DB $FF                       ; End of string
 JSR L2F40                    ; Validate input
 BCC L2FE2                    ; Branch if valid
 RTS
* Store string parameters
L2FE2 LDA $70AA               ; Get string parameter
 STA $760D                    ; Store parameter
 LDA $70AB                    ; Get string parameter
 STA $760E                    ; Store parameter
 JSR L472B                    ; Process string
 BCC L2FFF                    ; Branch if successful
 JSR L2C43                    ; Check index
 JSR L0E57                    ; Get input
 JSR L2ECD                    ; Decrement buffer index
 JMP L5DC3                    ; Jump to error handler
L2FFF CLC
 RTS
 JSR L28ED
 LDA $9B
 PHA
 JSR L3013
 PLA
 BCC L3012
 TAX
 JSR L2ED0
 SEC
L3012 RTS
* Command initialization
L3013 LDX #$1F                ; Command table low byte
 LDY #$50                     ; Command table high byte
 JSR L6428                    ; Look up command
 BCC L301D                    ; Branch if found
 RTS
L301D LDX #$00                ; Zero value
 STX $99                      ; Clear parameter
 LDX #$E6                     ; Command handler low byte
 LDY #$53                     ; Command handler high byte
 LDA $769C                    ; Get command code
 JSR L6069                    ; Execute command
 BCC L3030                    ; Branch if successful
 JMP L5DC3                    ; Jump to error handler
* Command execution
L3030 STA $764A               ; Store result
 ORA #$C0                     ; Set high bits
 JSR L2C90                    ; Output character
 JSR L2F13                    ; Process input
 JSR L63B9                    ; Output string
 DB $28                       ; String data
 DB $41
 DB $30
 DB $FF                       ; End of string
 CLC
 RTS
* Main command loop
L3044 JSR L311D               ; Initialize
L3047 JSR L4EA6               ; Get command
 JSR L3056                    ; Process command
 JSR L5E0E                    ; Update display
 JSR L29D3                    ; Process result
 JMP L3047                    ; Continue command loop
* Command processing
L3056 JSR L0DF0               ; Clear input flag
 LDA L6E11                    ; Get error code
 BEQ L306C                    ; Branch if no error
 JSR L2A87                    ; Update display
 LDA L6E11                    ; Get error code
 LDX #$00                     ; Zero value
 STX L6E11                    ; Clear error code
 JMP L379D                    ; Jump to error handler
* Check display flags
L306C BIT L6E0D               ; Check display flag
 BPL L3077                    ; Branch if not set
 JSR L5BDA                    ; Update display
 JMP L308D                    ; Jump ahead
L3077 BIT L6E0E               ; Check display flag
 BPL L3082                    ; Branch if not set
 JSR L43AC                    ; Update display
 JSR L3968                    ; Process display
L3082 BIT L6E0F               ; Check display flag
 BPL L308D                    ; Branch if not set
 JSR L399A                    ; Update display
 JSR L5E0E                    ; Update display
* Command table lookup
L308D JSR L08E4               ; Clear carry
 LDA #$00                     ; Zero value
 JSR L63B6                    ; Call command handler
 DB $80                       ; Command table
 DB $1F
 DB $32
 DB $81
 DB $8C
 DB $32
 DB $22
 DB $8C
 DB $32
 DB $1B
 DB $CE
 DB $30
 DB $20
 DB $C3
 DB $39
 DB $82
 DB $8F
 DB $2B
 DB $FD
 DB $2B
 DB $8F
 DB $2B
 DB $FD
 DB $2D
 DB $8F
 DB $2B
 DB $FD
 DB $23
 DB $8F
 DB $2B
 DB $FD
 DB $2E
 DB $8F
 DB $2B
 DB $FD
 DB $40
 DB $8F
 DB $2B
 DB $FD
 DB $28
 DB $8F
 DB $2B
 DB $21
 DB $AB
 DB $43
 DB $3E
 DB $A0
 DB $31
 DB $2F
 DB $CF
 DB $30
 DB $0D
 DB $CE
 DB $30
 DB $3B
 DB $E6
 DB $61
 DB $FE
 RTS
 LDA #$04
 JSR L63B6
 DB $2F
 DB $CF
 DB $30
 DB $2D
 DB $85
 DB $32
 DB $42
 DB $08
 DB $31
 DB $43
 DB $3F
 DB $31
 DB $44
 DB $DE
 DB $54
 DB $46
 DB $4A
 DB $31
 DB $47
 DB $C4
 DB $31
 DB $49
 DB $29
 DB $55
 DB $4D
 DB $8A
 DB $54
 DB $50
 DB $B7
 DB $58
 DB $52
 DB $34
 DB $56
 DB $53
 DB $56
 DB $5B
 DB $45
 DB $B3
 DB $0B
 DB $54
 DB $76
 DB $62
 DB $56
 DB $1C
 DB $31
 DB $58
 DB $F9
 DB $32
 DB $57
 DB $AA
 DB $60
 DB $FE
 JSR L2A87
 LDA #$80
 STA L65FF
 LDA #$2A
 JSR L63B6
 DB $80
 DB $BF
 DB $32
 DB $0D
 DB $BF
 DB $32
 DB $FE
* Program initialization
L311D JSR L2A87               ; Update display
 LDX #$A2                     ; Parameter low byte
 LDY #$65                     ; Parameter high byte
 JSR L2919                    ; Initialize parameters
 SEC
 ROR L6E24                    ; Set flag
 SEC
 ROR L6E24                    ; Set flag
 LDX #$22                     ; Parameter low byte
 LDY #$08                     ; Parameter high byte
 JSR L2919                    ; Initialize parameters
 LDA #$2D                     ; Command count
 JSR L63B6                    ; Call command handler
 DB $FF                       ; End of table marker
 JSR L2A87                    ; Update display
 RTS
 LDA #$2C
 LDX #$2B
 JSR L63B0
 DB $59
 DB $4E
 DB $5A
 DB $FE
 JSR L3163
 STA L6E0A
 JMP L4C49
 JSR L3163
 CMP #$00
 BEQ L3160
 STA $94
 JSR L399A
L3160 JMP L5E0E               ; Jump to display update
* Get display option
L3163 LDA #$29                ; Parameter
 JSR L4EB8                    ; Set parameter
 JSR L0F8E                    ; Update display
 JSR L0E57                    ; Get input
 LDX #$06                     ; Option count
L3170 CMP L319A,X             ; Compare with option table
 BNE L3177                    ; Branch if not match
 TXA
 RTS
L3177 DEX                     ; Decrement option index
 BPL L3170                    ; Continue search
 PLA                          ; Pop return address
 PLA                          ; Pop return address
 JMP L5DC3                    ; Jump to error handler
* Display option handler
L317F PHA                     ; Save option
 LDA L6E12                    ; Get display mode
 CMP #$02                     ; Compare with 2
 BNE L318C                    ; Branch if not equal
 JSR L2905                    ; Output string
 ASC ' '
 DB $80
L318C JSR L2905               ; Output string
 ASC '/F'
 DB $80
 PLA                          ; Restore option
 TAX                          ; Transfer to X
 LDA L319A,X                  ; Get option character
 JMP L28ED                    ; Jump to command handler
* Option table
L319A ASC 'D$I*GRL'
* Load command
L31A1 LDA #$09                ; Command code
 JSR L4EB8                    ; Set command
 JSR L45A6                    ; Process command
 BCC L31B1                    ; Branch if successful
 JSR L5E2F                    ; Compare strings
 JMP L3280                    ; Jump to command handler
L31B1 JSR L5E0E               ; Update display
 JSR L39FD                    ; Process command
 LDA $70AA                    ; Get parameter
 STA $95                      ; Store parameter
 LDA $70AB                    ; Get parameter
 STA |$0096                   ; Store parameter
 JMP L5E11                    ; Jump to command handler
 LDA #$0D
 JSR L63B6
 DB $43
 DB $D6
 DB $31
 DB $52
 DB $08
 DB $32
 DB $4F
 DB $ED
 DB $31
 DB $46
 DB $53
 DB $31
 DB $FE
 LDA #$0E
 JSR L4EB8
 JSR L43F0
 BCS L31EB
 CMP #$03
 BCC L31EB
 JSR L6233
 JMP L3968
L31EB JMP L5DC3               ; Jump to error handler
 LDA #$0F
 JSR L63B6
 DB $52
 DB $F9
 DB $31
 DB $43
 DB $FD
 DB $31
 DB $FE
 LDA #$52
 BNE L3200
 LDA #$43
L3200 STA L6E0B               ; Store command
 JSR L39CA                    ; Process command
 JMP L43A6                    ; Jump to command handler
 LDA #$10
 JSR L63B6
 DB $41
 DB $14
 DB $32
 DB $4D
 DB $1A
 DB $32
 DB $FE
 JSR L43AC
 CLC
 BCC L321C
 SEC
L321C ROR L6E0C               ; Toggle flag
 RTS
 JSR L39FD
 JSR L3229
 JMP L5E11
* Cursor movement
L3229 JSR L63B9               ; Output string
 DB $08                       ; String data
 DB $32                       ; String data
 DB $32                       ; String data
 DB $15                       ; String data
 DB $62                       ; String data
 DB $32                       ; String data
 DB $FE                       ; End of string
 LDX #$00                     ; Zero index
 BIT $93                      ; Check flag
 BMI L323B                    ; Branch if negative
 LDX #$01                     ; Index 1
L323B LDA $95,X               ; Get cursor position
 CMP $81,X                    ; Compare with limit
 BNE L324D                    ; Branch if not equal
 TAY                          ; Transfer to Y
 LDA L6E06,X                  ; Get parameter
 CMP $81,X                    ; Compare with limit
 BCC L324C                    ; Branch if less
 JMP L3280                    ; Jump to command handler
L324C TYA
L324D SEC
 SBC #$01                     ; Subtract 1
 BNE L3255                    ; Branch if not zero
 JMP L3280                    ; Jump to command handler
L3255 CMP $7F,X               ; Compare with minimum
 BCC L325B                    ; Branch if less
 BNE L325E                    ; Branch if not equal
L325B JMP L3280               ; Jump to cursor boundary handler
L325E STA $95,X               ; Store new cursor position
 JMP L2B11                    ; Jump to display update
 LDX #$00
 BIT $93
 BMI L326B
 LDX #$01
L326B CLC
 LDA $95,X                    ; Get cursor position
 ADC #$01                     ; Add 1
 CMP L5022,X                  ; Compare with maximum
 BCC L327B                    ; Branch if less
 JMP L3280                    ; Jump to cursor boundary handler
 JMP L327D                    ; Jump ahead
L327B STA $95,X               ; Store new cursor position
L327D JMP L2B11               ; Jump to display update
* Cursor boundary handler
L3280 JSR L0867               ; Sound bell
 JMP L2B11                    ; Jump to display update
 LDX #$90
 LDA #$02
 JMP L3291
 LDX #$80
 LDA #$01
* Window handler
L3291 STX L65FF               ; Set window flag
 JSR L4EB8                    ; Set parameter
 JSR L5E8A                    ; Update display
 JSR L2AB2                    ; Set cursor position
 LDA #$05                     ; Value 5
 LDX L6E16                    ; Get window parameter
 CPX #$FF                     ; Compare with maximum
 BEQ L32AB                    ; Branch if equal
 JSR L2B00                    ; Update display
 LDA #$03                     ; Value 3
L32AB JSR L2AF4               ; Update display
 JSR L4E4A                    ; Get input
 BCC L32B9                    ; Branch if successful
 JSR L3A22                    ; Process input
 JMP L5E0E                    ; Jump to display update
* Display window
L32B9 JSR L63B9               ; Output string
 DB $0D                       ; String data
 DB $BF                       ; String data
 DB $32                       ; String data
 DB $FF                       ; End of string
* Window display handler
L32C0 LDA $714C               ; Get display parameter
 PHA                          ; Save parameter
 JSR L4BB9                    ; Update display
 LDA L6E2D                    ; Get window length
 BEQ L32E6                    ; Branch if zero
 LDA L65FF                    ; Get window flag
 STA $714C                    ; Store in display
 LDX #$01                     ; Start index
 LDY #$00                     ; Zero index
L32D6 CPY L6E2D               ; Compare with window length
 BEQ L32E6                    ; Branch if equal
 LDA L6E2E,Y                  ; Get window character
 STA $714C,X                  ; Store in display
 INX                          ; Increment destination
 INY                          ; Increment source
 JMP L32D6                    ; Continue copying
* Update display
L32E6 JSR L4C49               ; Update display
 PLA                          ; Restore parameter
 PHP
 BMI L32F0                    ; Branch if negative
 JSR L43A6                    ; Update display
L32F0 PLP
 RTS
* Set full window
L32F2 LDA #$80                ; Value $80
 STA L65FF                    ; Set window flag
 JMP L32C0                    ; Jump to window handler
 LDA #$36
 JSR L63B6
 DB $3E
 DB $0E
 DB $33
 DB $56
 DB $22
 DB $33
 DB $48
 DB $30
 DB $33
 DB $21
 DB $27
 DB $33
 DB $2D
 DB $2B
 DB $33
 DB $FE
 JSR L31A1
 LDX #$01
L3314 LDA $95,X               ; Get cursor position
 STA $77,X                    ; Store position
 DEC $77,X                    ; Decrement position
 DEX                          ; Decrement index
 BPL L3314                    ; Loop until done
 JSR L5E11                    ; Update display
 JMP L3968                    ; Jump to display handler
 LDA #$01
 JMP L3333
 LDA #$80
 BNE L332E
 LDA #$00
L332E JMP L39C8               ; Jump to format handler
 LDA #$00
L3333 PHA                     ; Save parameter
 LDA #$03                     ; Command code
 JSR L60EC                    ; Process command
 JSR L43F0                    ; Get parameter
 TAY                          ; Transfer to Y
 PLA                          ; Restore parameter
 TAX                          ; Transfer to X
 TYA
 BCS L336C                    ; Branch if error
 CPX #$00                     ; Compare with zero
 BNE L3355                    ; Branch if not zero
 CMP #$15                     ; Compare with 21
 BCC L334C                    ; Branch if less
 BNE L336C                    ; Branch if not equal
L334C CMP #$02                ; Compare with 2
 BCC L336C                    ; Branch if less
 STA $73,X                    ; Store parameter
 JMP L3366                    ; Jump ahead
L3355 CMP #$22                ; Compare with 34
 BCC L335B                    ; Branch if less
 BNE L336C                    ; Branch if not equal
L335B CMP #$06                ; Compare with 6
 BCC L336C                    ; Branch if less
 STA |$0088                   ; Store parameter
 LDA #$02                     ; Value 2
 STA $73,X                    ; Store parameter
L3366 INC L6E06,X             ; Increment parameter
 JSR L6114                    ; Update display
L336C RTS
 TSX
 STX L68FF
 JSR L4EA6
 LDA #$15
 JSR L63B6
 DB $4C
 DB $7F
 DB $33
 DB $53
 DB $2C
 DB $35
 DB $FE
 LDA #$16
 JSR L4EA8
 LDX #$19
 JSR L36D6
 BCC L338F
 JMP L37A2
L338F JSR L5501               ; Process command
 BCC L33A1                    ; Branch if successful
 JSR L08B9                    ; Save state
 JSR L15DA                    ; Initialize
 PHP
 JSR L08BD                    ; Restore state
 PLP
 SEC
 RTS
* Initialize cursor
L33A1 JSR L105D               ; Initialize
 LDA #$00                     ; Zero value
 STA $95                      ; Clear column
 STA |$0096                   ; Clear row
* Command loop
L33AB JSR L2A87               ; Update display
 JSR L4E4A                    ; Get input
 BCC L33B6                    ; Branch if successful
 JSR L3435                    ; Process input
L33B6 LDX #$1B                ; Command table low byte
 LDY #$35                     ; Command table high byte
 LDA #$00                     ; Zero parameter
 JSR L6069                    ; Execute command
 BCS L33E1                    ; Branch if error
 BNE L33E1                    ; Branch if not zero
 CMP #$00                     ; Compare with zero
 BEQ L33E7                    ; Branch if equal
 CMP #$01                     ; Compare with 1
 BNE L33D4                    ; Branch if not equal
 LDA $761C                    ; Get parameter
 JSR L3504                    ; Process parameter
 JMP L33AB                    ; Continue command loop
L33D4 CMP #$02                ; Compare with 2
 BNE L33E1                    ; Branch if not equal
 LDA $761D                    ; Get parameter
 JSR L3504                    ; Process parameter
 JMP L33AB                    ; Continue command loop
L33E1 JSR L34DB               ; Process command
 JMP L33AB                    ; Continue command loop
* Move cursor
L33E7 JSR L34DB               ; Process command
 LDX #$01                     ; Start at index 1
L33EC CLC
 LDA L6E06,X                  ; Get parameter
 ADC $95,X                    ; Add cursor position
 STA $95,X                    ; Store result
 DEC $95,X                    ; Decrement position
 DEX                          ; Decrement index
 BPL L33EC                    ; Loop until done
 JSR L48F8                    ; Update cursor
 BCC L3401                    ; Branch if successful
 JSR L3435                    ; Process cursor
* Data entry handling
L3401 LDX $761D               ; Get parameter
 LDA L6E06,X                  ; Get row height
 STA $95,X                    ; Store in cursor position
 JSR L34E1                    ; Clear display
* Input loop
L340C JSR L0E51               ; Get keyboard status
 CMP #$42                     ; Compare with 'B' key
 BNE L342B                    ; Branch if not equal
 JSR L34E1                    ; Clear display
 LDX $761C                    ; Get column parameter
 LDA L6E06,X                  ; Get column width
 STA $95,X                    ; Store in cursor position
 JSR L343B                    ; Process input
 JSR L34E1                    ; Clear display
 LDX $761D                    ; Get row parameter
 INC $95,X                    ; Increment row
 BNE L340C                    ; Continue input loop
* Command termination
L342B LDX L68FF               ; Get saved stack pointer
 TXS                          ; Restore stack pointer
 JSR L43A6                    ; Update display
 JMP L0DAF                    ; Jump to command handler
* Input error handler
L3435 JSR L0D9B               ; Sound bell
 JMP L342B                    ; Jump to command termination
* Process cell input
L343B JSR L4B69               ; Update cell
 JSR L34C1                    ; Get input
 CMP #$FF                     ; Compare with end marker
 BNE L3446                    ; Branch if not end
 RTS
* Process input
L3446 JSR L3454               ; Process input
 LDX $761C                    ; Get column parameter
 INC $95,X                    ; Increment column
 JSR L34E1                    ; Clear display
 JMP L343B                    ; Continue processing
* Input type handler
L3454 CMP #$01                ; Compare with 1 (string)
 BNE L3483                    ; Branch if not string
 JSR L34E1                    ; Clear display
 JSR L2A87                    ; Update display
 JSR L0F8E                    ; Get input
 CMP #$22                     ; Compare with quote
 BNE L3468                    ; Branch if not quote
 JSR L0E57                    ; Get input character
L3468 JSR L4E4A               ; Get input
 LDX L6E2D                    ; Get string length
 BEQ L347A                    ; Branch if zero
 LDA L6E2D,X                  ; Get last character
 CMP #$22                     ; Compare with quote
 BNE L347A                    ; Branch if not quote
 JSR L297C                    ; Process string
L347A JSR L32F2               ; Update display
 BCC L3482                    ; Branch if successful
 JSR L3435                    ; Handle error
L3482 RTS
* Numeric input handling
L3483 JSR L1BFE               ; Clear numeric buffer
 JSR L441B                    ; Get input
 BCC L348E                    ; Branch if successful
 JSR L3435                    ; Handle error
L348E JSR L34E1               ; Clear display
 JSR L34A2                    ; Process input
 BCC L3499                    ; Branch if successful
 JSR L3435                    ; Handle error
L3499 JSR L2CF0               ; Update cell
 BCC L34A1                    ; Branch if successful
 JSR L3435                    ; Handle error
L34A1 RTS
* Input validation
L34A2 JSR L63B9               ; Output string
 DB $56                       ; String data
 DB $BF                       ; String data
 DB $34                       ; String data
 DB $FF                       ; End of string
 JSR L1C32                    ; Clean up buffer
 JSR L63B9                    ; Output string
 DB $45                       ; 'E' character
 DB $4E                       ; 'N' character
 DB $03                       ; Control character
 DB $4E                       ; 'N' character
 DB $4A                       ; 'J' character
 DB $03                       ; Control character
 DB $54                       ; 'T' character
 DB $A4                       ; String data
 DB $21                       ; String data
 DB $46                       ; 'F' character
 DB $AD                       ; String data
 DB $21                       ; String data
 DB $FF                       ; End of string
 JSR $034F                    ; Call helper routine
 SEC
 RTS
* Get cell input
L34C1 JSR L2A87               ; Update display
 JSR L34F1                    ; Skip whitespace
 JSR L441B                    ; Get input
 BCC L34CF                    ; Branch if successful
 JSR L3435                    ; Handle error
L34CF JSR L34F1               ; Skip whitespace
 JSR L1C9C                    ; Convert to number
 BCC L34DA                    ; Branch if successful
 JSR L3435                    ; Handle error
L34DA RTS
* Clear display
L34DB JSR L34E1               ; Clear display
L34DE JSR L34E1               ; Clear display
L34E1 JSR L63B9               ; Output string
 DB $1B                       ; Escape character
 DB $34                       ; '4' character
 DB $34                       ; '4' character
 DB $0D                       ; Carriage return
 DB $BC                       ; String data
 DB $5D                       ; ']' character
 DB $FF                       ; End of string
 JSR L0E57                    ; Get input
 JMP L34E1                    ; Continue clearing
* Skip whitespace
L34F1 JSR L0F8E               ; Get input
 CMP #$20                     ; Compare with space
 BEQ L34FA                    ; Branch if space
 CMP #$2C                     ; Compare with comma
L34FA BEQ L34FE               ; Branch if comma
 CLC
 RTS
L34FE JSR L0E57               ; Get input
 JMP L34F1                    ; Continue skipping
* Set cursor position
L3504 PHA                     ; Save parameter
 JSR L34E1                    ; Clear display
 JSR L34C1                    ; Get input
 JSR L44BE                    ; Convert to number
 BCC L3513                    ; Branch if successful
 JSR L3435                    ; Handle error
L3513 TAY                     ; Transfer result to Y
 PLA                          ; Restore parameter
 TAX                          ; Transfer to X
 STY $95,X                    ; Store cursor position
 JMP L34DE                    ; Jump to display clear
 DCI 'DATA'
 DCI 'VECTORS'
 DCI 'TUPLES'
 DB $FF
 LDA #$17
 JSR L4EA8
 LDX #$1C
 JSR L370C
 BCC L353C
 JMP L37A2
L353C LDA #$18                ; Command code
 JSR L5A0F                    ; Process command
 BCC L3546                    ; Branch if successful
 JMP L35FB                    ; Jump to error handler
L3546 JSR L5501               ; Process command
 BCC L354E                    ; Branch if successful
 JMP L35FB                    ; Jump to error handler
* Output data table header
L354E LDA #$07                ; Parameter
 JSR L2892                    ; Set parameter
 JSR L2905                    ; Output string
 ASC 'TABLE'0D'0,1'0D'""'0D'VECTORS'0D'0,'
 DB $80
 LDX $761C                    ; Get column parameter
 JSR L35FE                    ; Calculate size
 JSR L2905                    ; Output string
 ASC 0D'""'0D'TUPLES'0D'0,'
 DB $80
 LDX $761D                    ; Get row parameter
 JSR L35FE                    ; Calculate size
 JSR L2905                    ; Output string
 ASC 0D'""'0D'DATA'0D'0,0'0D'""'0D
 DB $80
 LDA L6E06
 STA $95
 LDA L6E07
 STA |$0096
* Output data table rows
L35AA JSR L2905               ; Output string
 ASC '-1,0'0D
 DB $80
 LDX $761D                    ; Get row parameter
 LDA $760D,X                  ; Get row limit
 CMP $95,X                    ; Compare with position
 BCC L35F3                    ; Branch if less
 LDX $761C                    ; Get column parameter
 LDA L6E06,X                  ; Get column width
 STA $95,X                    ; Set column position
 JSR L2905                    ; Output string
 ASC 'BOT'0D
 DB $80
* Output data table cells
L35CD JSR L0E0C               ; Check keyboard
 BIT L68F1                    ; Check flag
 BPL L35D8                    ; Branch if not set
 JMP L35FB                    ; Jump to error handler
L35D8 LDX $761C               ; Get column parameter
 LDA $760D,X                  ; Get column limit
 CMP $95,X                    ; Compare with position
 BCC L35EC                    ; Branch if less
 JSR L360A                    ; Output cell
 LDX $761C                    ; Get column parameter
 INC $95,X                    ; Increment column
 BNE L35CD                    ; Continue row
L35EC LDX $761D               ; Get row parameter
 INC $95,X                    ; Increment row
 BNE L35AA                    ; Continue table
L35F3 JSR L2905               ; Output string
 ASC 'EOD'0D
 DB $80
L35FB JMP L5CEA               ; Jump to command handler
* Calculate table size
L35FE LDA $760D,X             ; Get limit
 SEC
 SBC $95,X                    ; Subtract position
 CLC
 ADC #$01                     ; Add 1
 JMP L3C05                    ; Jump to output
* Output cell data
L360A JSR L4B69               ; Get cell data
 BIT $714C                    ; Check cell type
 BPL L3625                    ; Branch if not string
 JSR L2905                    ; Output string
 ASC '1,0'0D'"'
 DB $80
 JSR L3A41
 JSR L2905
 ASC '"'0D
 DB $80
 RTS
* Numeric cell output
L3625 JSR L2905               ; Output string
 ASC '0,'
 DB $80
 JSR L4090                    ; Process value
 LDA $7588                    ; Get value type
 CMP #$70                     ; Compare with minimum
 BCC L3663                    ; Branch if less
 LDY #$03                     ; Start at index 3
L3637 CMP L3674,Y             ; Compare with type table
 BEQ L363F                    ; Branch if equal
 DEY
 BNE L3637                    ; Continue search
L363F LDA L3678,Y             ; Get type code
 PHA                          ; Save type code
 CMP #$16                     ; Compare with 22
 BNE L3650                    ; Branch if not equal
 JSR L2905                    ; Output string
 ASC '1'0D
 DB $80
 JMP L3656                    ; Jump ahead
L3650 JSR L2905               ; Output string
 ASC '0'0D
 DB $80
L3656 PLA                     ; Restore type code
 JSR L3F36                    ; Output type
 JSR L1C32                    ; Clean up buffer
 JSR L2905                    ; Output string
 ASC 0D
 DB $80
 RTS
* Value cell output
L3663 LDA #$C0                ; Format parameter
 LDX #$04                     ; Parameter
 LDY #$14                     ; Parameter
 JSR L3C11                    ; Format value
 JSR L2905                    ; Output string
 ASC 0D'V'0D
 DB $80
 RTS
* Type tables
L3674 HEX 72737471
L3678 HEX 01161700
 LDA #$13
 JSR L4EA8
 LDA #$14
 JSR L4EB8
 JSR L2A87
 JSR L2905
 ASC ',S'
 DB $80
 JSR L08B9
 JSR L17D9
 PHP
 JSR L08BD
 PLP
 LSR
 LSR
 LSR
 LSR
 JSR L3C05
 JSR L2905
 ASC ',D'
 DB $80
 JSR L08B9
 JSR L17DE
 PHP
 JSR L08BD
 PLP
 JSR L3C05
 JSR L4E87
 BCC L36BB
 RTS
* Check for abort
L36BB BIT L68F1               ; Check abort flag
 BPL L36C1                    ; Branch if not set
 RTS
L36C1 LDX #$2E                ; Parameter low byte
 LDY #$6E                     ; Parameter high byte
 JSR L08B9                    ; Save state
 JSR L16BB                    ; Process storage
 PHP
 JSR L08BD                    ; Restore state
 PLP
 BCC L36D5                    ; Branch if successful
 JMP L379D                    ; Jump to error handler
L36D5 RTS
* Command handlers
L36D6 LDA #$80                ; Parameter
 JMP L370E                    ; Jump to command handler
L36DB LDA #$A0                ; Parameter
 JMP L370E                    ; Jump to command handler
L36E0 LDA #$40                ; Parameter
 STA $7654                    ; Store parameter
 JSR L2A87                    ; Update display
 JSR L2905                    ; Output string
 ASC ',SP'
 DB $80
 JMP L372F                    ; Jump to command handler
* Command processor
L36F2 TXA
 JSR L4EB8                    ; Set parameter
 JSR L2AB2                    ; Set cursor position
 LDA #$05                     ; Parameter
 JSR L2892                    ; Set parameter
 JSR L2905                    ; Output string
 ASC ',S'
 DB $80
 LDA #$40                     ; Parameter
 STA $7654                    ; Store parameter
 JMP L3718                    ; Jump to command handler
* Command initialization
L370C LDA #$40                ; Parameter
L370E STA $7654               ; Store parameter
 TXA
 JSR L4EB8                    ; Set parameter
 JSR L2AB2                    ; Set cursor position
L3718 JSR L4E4A               ; Get input
 BCC L3720                    ; Branch if successful
 LDA #$03                     ; Error code 3
 RTS
L3720 LDA L68E9               ; Get input character
 PHA                          ; Save character
 JSR L0E57                    ; Get input
 PLA                          ; Restore character
 CMP #$08                     ; Compare with backspace
 BNE L372F                    ; Branch if not backspace
 JMP L3718                    ; Continue input
* Command processing
L372F JSR L38D4               ; Process command
 LDA $7654                    ; Get parameter
 CMP #$40                     ; Compare with $40
 BNE L3748                    ; Branch if not equal
 STA $7659                    ; Store parameter
 JSR L3775                    ; Process command
 BCC L3742                    ; Branch if successful
 RTS
L3742 LDA $7659               ; Get parameter
 STA $7654                    ; Restore parameter
L3748 LDX #$2E                ; Parameter low byte
 LDY #$6E                     ; Parameter high byte
 JSR L08B9                    ; Save state
 JSR L1119                    ; Process command
 PHP
 JSR L08BD                    ; Restore state
 PLP
 BCS L375A                    ; Branch if error
 RTS
* Command error handling
L375A CMP #$10                ; Compare with error code 16
 BNE L3773                    ; Branch if not equal
 LDX #$E9                     ; Parameter low byte
 LDY #$37                     ; Parameter high byte
 LDA $7654                    ; Get parameter
 JSR L08B9                    ; Save state
 JSR L12C0                    ; Process command
 PHP
 JSR L08BD                    ; Restore state
 PLP
 BCS L3773                    ; Branch if error
 RTS
L3773 SEC
 RTS
* Command validation
L3775 LDX #$2E                ; Parameter low byte
 LDY #$6E                     ; Parameter high byte
 JSR L08B9                    ; Save state
 JSR L10FE                    ; Validate command
 PHP
 JSR L08BD                    ; Restore state
 PLP
 BCC L3788                    ; Branch if error
 CLC
 RTS
* Command error
L3788 LDA #$1F                ; Command count
 JSR L63B6                    ; Call command handler
 DB $59                       ; Command table
 DB $9A                       ; Command table entry
 DB $37                       ; Command table entry
 DB $FF                       ; End of table marker
 JSR L0E57                    ; Get input
 JSR L5DC3                    ; Process error
 LDA #$03                     ; Error code 3
 SEC
 RTS
 CLC
 RTS
* Error handler
L379D PHA                     ; Save error code
 JSR L5CE4                    ; Clean up
 PLA                          ; Restore error code
L37A2 CMP #$03                ; Compare with error code 3
 BNE L37A7                    ; Branch if not equal
 RTS
* Display error message
L37A7 TAX                     ; Transfer error code to X
 LDA |$00A9                   ; Get parameter
 PHA                          ; Save parameter
 LDA |$00A8                   ; Get parameter
 PHA                          ; Save parameter
 TXA
 PHA                          ; Save error code
 LDA #$05                     ; Parameter
 JSR L2892                    ; Set parameter
 JSR L2905                    ; Output string
 ASC ' '
 DB $80
 SEC
 ROR L6E23                    ; Set error flag
 JSR L2905                    ; Output string
 ASC 'ERROR: '
 DB $80
 PLA                          ; Restore error code
 LDX #$D8                     ; Error table low byte
 LDY #$38                     ; Error table high byte
 JSR L2935                    ; Look up error message
 PLA                          ; Restore parameter
 STA |$00A8                   ; Store parameter
 PLA                          ; Restore parameter
 STA |$00A9
 JSR L0DAF
 JSR L5DC3
 JSR L0F8E
 JSR L2A87
 SEC
 RTS
 STX $AA
 STY |$00AB
 JSR L2A87
 LDY #$27
L37F3 LDA ($AA),Y             ; Get character from message
 CMP #$20                     ; Compare with space
 BNE L37FC                    ; Branch if not space
 DEY                          ; Decrement length
 BNE L37F3                    ; Continue search
L37FC INY                     ; Increment length
 STY $7653                    ; Store message length
 LDY #$00                     ; Zero index
L3802 LDA ($AA),Y             ; Get character from message
 JSR L28ED                    ; Output character
 INY
 CPY $7653                    ; Compare with length
 BCC L3802                    ; Continue output
 JSR L63B9                    ; Output string
 DB $15                       ; String data
 DB $35                       ; String data
 DB $38                       ; String data
 DB $08                       ; String data
 DB $35                       ; String data
 DB $38                       ; String data
 DB $FF                       ; End of string
 BIT L68F1                    ; Check abort flag
 BPL L3820                    ; Branch if not set
 LDA #$02                     ; Error code 2
 SEC
 RTS
* Command input
L3820 JSR L3718               ; Get command
 BCC L3833                    ; Branch if successful
 CMP #$03                     ; Compare with error code 3
 BNE L382E                    ; Branch if not equal
 LDA #$02                     ; Error code 2
 JMP L3831                    ; Jump to error return
L382E TAX                     ; Transfer error code to X
 LDA #$03                     ; Error code 3
L3831 SEC
 RTS
L3833 LDA #$04                ; Error code 4
 RTS
 LDA #$05                     ; Error code 5
 SEC
 RTS
* Character output
L383A STA $7657               ; Store character
 JSR L0E0C                    ; Check keyboard
 BIT $7655                    ; Check flag
 BPL L384B                    ; Branch if not set
 JSR L3869                    ; Process character
 LDA $7657                    ; Restore character
L384B JSR L08B9               ; Save state
 JSR L14FF                    ; Output character
 PHP
 JSR L08BD                    ; Restore state
 PLP
 BCC L3865                    ; Branch if successful
 JSR L379D                    ; Handle error
 SEC
 ROR L68F1                    ; Set abort flag
 LDA #$04                     ; Parameter
 JSR L2892                    ; Set parameter
 SEC
L3865 LDA $7657               ; Restore character
 RTS
* Character processing
L3869 CMP #$20                ; Compare with space
 BNE L3874                    ; Branch if not space
 INC $7656                    ; Increment space counter
 PLA                          ; Pop return address
 PLA                          ; Pop return address
 CLC
 RTS
L3874 CMP #$0D                ; Compare with carriage return
 BEQ L3883                    ; Branch if equal
 JSR L389E                    ; Process character
 BCC L3880                    ; Branch if successful
 PLA                          ; Pop return address
 PLA                          ; Pop return address
 RTS
L3880 JMP L3898               ; Jump ahead
L3883 BIT $7658               ; Check flag
 BMI L3895                    ; Branch if set
 LDA #$01                     ; Value 1
 STA $7656                    ; Set space counter
 JSR L389E                    ; Process character
 BCC L3895                    ; Branch if successful
 PLA                          ; Pop return address
 PLA                          ; Pop return address
 RTS
L3895 LSR $7658               ; Clear flag
L3898 LDA #$00                ; Zero value
 STA $7656                    ; Clear space counter
 RTS
* Character output with spacing
L389E SEC
 ROR $7658                    ; Set flag
 LSR $7655                    ; Clear flag
 CLC
 LDA $7656                    ; Get space counter
 BEQ L38BF                    ; Branch if zero
L38AB LDA $7657               ; Get character
 PHA                          ; Save character
 LDA #$20                     ; Space character
 JSR L383A                    ; Output space
 PLA                          ; Restore character
 STA $7657                    ; Store character
 BCS L38BF                    ; Branch if error
 DEC $7656                    ; Decrement space counter
 BNE L38AB                    ; Continue spacing
L38BF PHP
 ASL $7655                    ; Set flag
 PLP
 RTS
* Initialize character output
L38C5 PHP
 SEC
 ROR $7655                    ; Set flag
 LSR $7658                    ; Clear flag
 LDA #$00                     ; Zero value
 STA $7656                    ; Clear space counter
 PLP
 RTS
* Reset character output
L38D4 LSR $7655               ; Clear flag
 RTS
 DB $07
 DB $F6
 DB $38
 DB $12
 DB $06
 DB $39
 DB $01
 DB $14
 DB $39
 DB $04
 DB $1E
 DB $39
 DB $0C
 DB $31
 DB $39
 DB $0E
 DB $36
 DB $39
 DB $05
 DB $46
 DB $39
 DB $0B
 DB $50
 DB $39
 DB $06
 DB $5C
 DB $39
 DB $FF
 DB $64
 DB $39
 ASC 'Bad name syntax'
 DB $80
 ASC 'Name too long'
 DB $80
 ASC 'Not found'
 DB $80
 ASC 'File type mismatch'
 DB $80
 ASC 'Read'
 DB $80
 ASC 'Write protected'
 DB $80
 ASC 'Disk full'
 DB $80
 ASC 'File locked'
 DB $80
 ASC 'Too big'
 DB $80
 ASC 'I/O'
 DB $80
* Display update
L3968 JSR L396E               ; Update display
 JMP L5E0E                    ; Jump to display handler
* Display refresh
L396E JSR L4EA6               ; Get command
 JSR L4EA0                    ; Process command
 JSR L4EAC                    ; Set command
 JSR L5DD2                    ; Update display
 JSR L08F0                    ; Clear display
 JSR L3B7D                    ; Update display
 JSR L39CA                    ; Process display
 LSR L6E0E                    ; Clear flag
L3986 JSR L399A               ; Update display
 LDA L6E01                    ; Get display parameter
 BEQ L3997                    ; Branch if zero
 JSR L6217                    ; Update display
 JSR L399A                    ; Update display
 JSR L6217                    ; Update display
L3997 JMP L5E2F               ; Jump to display handler
* Display update
L399A LSR L6E0F               ; Clear flag
 JSR L5DD2                    ; Update display
 JSR L5E4A                    ; Process display
 LDY #$00                     ; Zero row index
 STY $73                      ; Store row index
L39A7 LDY #$00                ; Zero column index
 STY $74                      ; Store column index
L39AB JSR L3A09               ; Update cell
 INC $74                      ; Increment column
 LDA $74                      ; Get column
 CMP $7A                      ; Compare with limit
 BCC L39AB                    ; Continue row
 INC $73                      ; Increment row
 LDA $73                      ; Get row
 CMP $79
 BCC L39A7
 JSR L5E57
 JMP L5E8A
* Toggle row/column mode
L39C4 LDA $93                 ; Get mode flag
 EOR #$80                     ; Toggle high bit
L39C8 STA $93                 ; Store updated flag
* Update display header
L39CA LDA #$21                ; '!' character
 BIT $93                      ; Check mode flag
 BMI L39D2                    ; Branch if negative
 LDA #$2D                     ; '-' character
L39D2 LDX #$27                ; Position X
 LDY #$00                     ; Position Y
 JSR L0A78                    ; Set cursor and output
 LDA L6E0B                    ; Get row/column indicator
 LDX #$26                     ; Position X
 LDY #$00                     ; Position Y
 JSR L0A78                    ; Set cursor and output
 JMP L4F0F                    ; Jump to display update
* Display refresh
L39E6 JSR L5E8A               ; Update display
 BCS L39EE                    ; Branch if error
 JSR L3A22                    ; Update cursor
L39EE LDA L6E01               ; Get window parameter
 BEQ L39FC                    ; Branch if zero
 JSR L6217                    ; Update window
 JSR L3A22                    ; Update cursor
 JSR L6217                    ; Update window
L39FC RTS
* Update cell display
L39FD LDA L6E0A               ; Get display mode
 PHA                          ; Save mode
 JSR L3A09                    ; Update cell
 PLA                          ; Restore mode
 STA L6E0A                    ; Store mode
 RTS
* Update cell
L3A09 JSR L5DE2               ; Check cell position
 BCC L3A22                    ; Branch if invalid
 LDA L6E12                    ; Get display parameter
 PHA                          ; Save parameter
 JSR L5EC0                    ; Update display
 LDA #$00                     ; Zero parameter
 JSR L2892                    ; Set parameter
 JSR L2AF7                    ; Update display
 PLA                          ; Restore parameter
 JSR L286F                    ; Set parameter
 RTS
* Update cursor
L3A22 BIT L6E0E               ; Check display flag
 BPL L3A28                    ; Branch if not set
 RTS
L3A28 JSR L5E8A               ; Update display
 BCC L3A2E                    ; Branch if valid
 RTS
L3A2E LDA L6E12               ; Get display parameter
 PHA                          ; Save parameter
 LDA #$00                     ; Zero parameter
 JSR L2892                    ; Set parameter
 JSR L3A3E                    ; Update cursor
 PLA                          ; Restore parameter
 JMP L286F                    ; Jump to parameter setting
* Cursor display
L3A3E JSR L2AF7               ; Update display
L3A41 JSR L1BFE               ; Clear numeric buffer
 JSR L4B69                    ; Update cell
 JSR L5DD2                    ; Update display
 LDA $96                      ; Get row position
 BEQ L3A50                    ; Branch if zero
 LDA $95                      ; Get column position
L3A50 ORA $6C                 ; Combine with flag
 BNE L3A57                    ; Branch if not zero
 JMP L3ADF                    ; Jump to cursor positioning
L3A57 LDA $714C               ; Get cell type
 BMI L3A89                    ; Branch if negative (special type)
 JSR L1C04                    ; Prepare buffer
 LDY #$01                     ; Start at position 1
 LDA $714C,Y                  ; Get cell character
 BMI L3A7D                    ; Branch if negative (end of cell)
 JSR L4FE7                    ; Process character
 LDX #$05                     ; Destination index
 INY                          ; Increment source index
L3A6C LDA $714C,Y             ; Get cell character
 PHP
 AND #$7F                     ; Mask high bit
 STA $7583,X                  ; Store in buffer
 DEX                          ; Decrement destination index
 INY                          ; Increment source index
 PLP
 BPL L3A6C                    ; Continue if not end
 STY $714B                    ; Store position
L3A7D LDX L6E0A               ; Get display mode
 JSR L5DC8                    ; Update display
 DEY                          ; Decrement position
 LDA #$00                     ; Zero parameter
 JMP L3C11                    ; Jump to display formatter
* Special cell type handling
L3A89 CMP #$F0                ; Compare with $F0 (error)
 BEQ L3ACC                    ; Branch if error
 CMP #$80                     ; Compare with $80 (label)
 BNE L3AB0                    ; Branch if not label
 LDA L6E0A                    ; Get display mode
 BNE L3A98                    ; Branch if not zero
 LDA $94                      ; Get parameter
L3A98 CMP #$05                ; Compare with 5
 BNE L3AAD                    ; Branch if not equal
 LDX #$00                     ; Zero index
L3A9E INX                     ; Increment index
 LDA $714C,X                  ; Get cell character
 CMP #$FF                     ; Compare with end marker
 BNE L3A9E                    ; Continue if not end
 TXA                          ; Transfer count to A
 SEC
 SBC #$01                     ; Subtract 1
 JSR L2966                    ; Set display width
L3AAD JMP L3ACD               ; Jump to character output
* Handle other cell types
L3AB0 CMP #$90                ; Compare with $90 (repeating)
 BNE L3AC9                    ; Branch if not repeating
 BIT L6E22                    ; Check display flag
 BMI L3ABC                    ; Branch if set
 JMP L3ACD                    ; Jump to character output
L3ABC LDA $714D               ; Get first character
 CMP #$FF                     ; Compare with end marker
 BEQ L3AC8                    ; Branch if end
L3AC3 JSR L3ACD               ; Output character
 BEQ L3AC3                    ; Continue output
L3AC8 RTS
L3AC9 JSR L5DBE               ; Update display
L3ACC RTS
* Character output
L3ACD LDX #$01                ; Start at position 1
L3ACF LDA $714C,X             ; Get character
 INX                          ; Increment position
 CMP #$FF                     ; Compare with end marker
 BNE L3AD9                    ; Branch if not end
 CLC
 RTS
L3AD9 JSR L28ED               ; Output character
 BCC L3ACF                    ; Continue if successful
 RTS
* Cursor positioning
L3ADF JSR L2A24               ; Set cursor position
 JMP L3AE5                    ; Jump ahead
L3AE5 LDA $96                 ; Get row position
 BEQ L3B22                    ; Branch if zero
 LDA $95                      ; Get column position
 BNE L3AFA                    ; Branch if not zero
 BIT L6E22                    ; Check display flag
 BPL L3AFA                    ; Branch if not set
 LDA L6E15                    ; Get parameter
 LSR
 TAY                          ; Transfer to Y
 JSR L2970                    ; Set cursor position
* Display row/column coordinates
L3AFA LDY #$00                ; Zero Y position
 LDA $96                      ; Get row position
 LDX #$1A                     ; Value 26 (for division)
 STX $97                      ; Store divisor
 LDX #$FF                     ; Start at -1
L3B04 INX                     ; Increment quotient
 SEC
 SBC $97                      ; Subtract divisor
 BPL L3B04                    ; Continue if positive
 ADC $97                      ; Add back divisor
 CMP #$00                     ; Compare with zero
 BNE L3B13                    ; Branch if not zero
 DEX                          ; Decrement quotient
 LDA #$1A                     ; Value 26
L3B13 PHA                     ; Save remainder
 TXA                          ; Transfer quotient to A
 BEQ L3B1C                    ; Branch if zero
 ORA #$40                     ; Convert to letter (A-Z)
 JSR L28ED                    ; Output character
L3B1C PLA                     ; Restore remainder
 ORA #$40                     ; Convert to letter (A-Z)
 JSR L28ED                    ; Output character
* Display column number
L3B22 LDA $95                 ; Get column position
 BEQ L3B38                    ; Branch if zero
 JSR L1C7B                    ; Convert to decimal
 LDA #$80                     ; Format parameter
 LDX $96                      ; Get row position
 BEQ L3B31                    ; Branch if zero
 LDA #$C0                     ; Format parameter
L3B31 LDX #$02                ; Parameter
 LDY #$03                     ; Parameter
 JSR L3C11                    ; Format and display
L3B38 RTS
* Update cursor position
L3B39 JSR L5DD2               ; Update display
 LDX #$01                     ; Start at index 1
L3B3E LDA L6E29,X             ; Get saved position
 CMP $95,X                    ; Compare with current
 BNE L3B49                    ; Branch if changed
 DEX                          ; Decrement index
 BPL L3B3E                    ; Continue check
 RTS
* Save cursor position
L3B49 LDA $95                 ; Get column position
 STA L6E29                    ; Save column
 LDA $96                      ; Get row position
 STA L6E2A                    ; Save row
 LDA L6E12                    ; Get display parameter
 PHA                          ; Save parameter
 LDA #$02                     ; Parameter value
 JSR L2892                    ; Set parameter
 JSR L3AE5                    ; Update cursor display
 JSR L3B83                    ; Update cursor
 PLA                          ; Restore parameter
 JMP L286F                    ; Jump to parameter setting
* Update display
L3B66 JSR L5DD2               ; Update display
 LDA L6E12                    ; Get display parameter
 PHA
 LDA #$05
 JSR L2892
 JSR L3B83
 PLA
 JSR L286F
 LDA $714C
 RTS
* Initialize cursor position
L3B7D LDA #$41                ; 'A' character
 STA L6E2A                    ; Set row position
 RTS
* Display cell contents
L3B83 LDA L6E12               ; Get display parameter
 CMP #$05                     ; Compare with 5
 BEQ L3B9E                    ; Branch if equal
 LDA L6E0A                    ; Get display mode
 BEQ L3B92                    ; Branch if zero
 JSR L317F                    ; Process display
L3B92 LDA L6E12               ; Get display parameter
 CMP #$02                     ; Compare with 2
 BNE L3B9E                    ; Branch if not equal
 LDA #$20                     ; Space character
 JSR L28ED                    ; Output character
L3B9E LDA $714C               ; Get cell type
 BMI L3BA6                    ; Branch if negative (special type)
 JMP L3BEF                    ; Jump to value display
L3BA6 CMP #$80                ; Compare with $80 (label)
 BNE L3BC9                    ; Branch if not label
 LDA L6E12                    ; Get display parameter
 CMP #$05                     ; Compare with 5
 BEQ L3BC6                    ; Branch if equal
 CMP #$02                     ; Compare with 2
 BNE L3BC1                    ; Branch if not equal
 JSR L2905                    ; Output string
 ASC ' (L) '
 DB $80
 JMP L3BC6                    ; Jump ahead
L3BC1 JSR L2905               ; Output string
 ASC '"'
 DB $80
L3BC6 JMP L3ACD               ; Jump to character output
L3BC9 CMP #$90                ; Compare with $90 (repeating)
 BNE L3BEE                    ; Branch if not repeating
 LDA L6E12                    ; Get display parameter
 CMP #$05                     ; Compare with 5
 BEQ L3BEB                    ; Branch if equal
 CMP #$02                     ; Compare with 2
 BNE L3BE5                    ; Branch if not equal
 JSR L2905                    ; Output string
 ASC ' (/-) '
 DB $80
 JMP L3BEB                    ; Jump ahead
L3BE5 JSR L2905               ; Output string
 ASC '/-'
 DB $80
L3BEB JMP L3ACD               ; Jump to character output
L3BEE RTS
* Value display
L3BEF LDA L6E12               ; Get display parameter
 CMP #$02                     ; Compare with 2
 BNE L3BFF                    ; Branch if not equal
 JSR L2905                    ; Output string
 ASC ' (V) '
 DB $80
L3BFF JSR L4BC9               ; Process value
 JMP L3F62                    ; Jump to display formatter
* Output numeric value
L3C05 JSR L1C7B               ; Convert to decimal
 LDA #$C0                     ; Format parameter
 LDX #$02                     ; Parameter
 LDY #$03                     ; Parameter
 JMP L3C11                    ; Jump to formatter
* Format and display numeric value
L3C11 JSR L3C17               ; Format value
 JMP L1C32                    ; Jump to buffer cleanup
* Numeric value formatter
L3C17 STX $762B               ; Store format parameter
 STY $762C                    ; Store decimal places
 STA $762D                    ; Store format flags
 JSR L5DD2                    ; Update display
 JSR L44D0                    ; Process value
 JSR L4552                    ; Format value
 BIT L6E22                    ; Check display flag
 BPL L3C38                    ; Branch if not set
 BIT $762D                    ; Check format flags
 BMI L3C38                    ; Branch if negative
 LDA #$20                     ; Space character
 JSR L28ED                    ; Output character
L3C38 LDA $762B               ; Get format parameter
 BNE L3C42                    ; Branch if not zero
 LDA $94                      ; Get default format
 STA $762B                    ; Store format parameter
L3C42 CMP #$06                ; Compare with 6
 BNE L3C4E                    ; Branch if not equal
 LDA $762D                    ; Get format flags
 ORA #$40                     ; Set bit 6
 STA $762D                    ; Store updated flags
* Handle special value types
L3C4E LDA $7588               ; Get value type
 CMP #$70                     ; Compare with minimum
 BCC L3C8D                    ; Branch if less (numeric)
 BIT L6E22                    ; Check display flag
 BMI L3C5F                    ; Branch if set
 JSR L2905                    ; Output string
 ASC '@'
 DB $80
L3C5F LDA $7588               ; Get value type
 TAX                          ; Transfer to X
 LDA #$01                     ; Default format
 LDY #$06                     ; Default width
 CPX #$71                     ; Compare with NA
 BNE L3C6F                    ; Branch if not NA
 LDA #$00                     ; NA format
 LDY #$03                     ; NA width
L3C6F CPX #$73                ; Compare with TRUE
 BNE L3C77                    ; Branch if not TRUE
 LDA #$16                     ; TRUE format
 LDY #$05                     ; TRUE width
L3C77 CPX #$74                ; Compare with FALSE
 BNE L3C7F                    ; Branch if not FALSE
 LDA #$17                     ; FALSE format
 LDY #$06                     ; FALSE width
L3C7F BIT $762D               ; Check format flags
 BVS L3C8A                    ; Branch if bit 6 set
 PHA                          ; Save format
 TYA                          ; Transfer width to A
 JSR L2966                    ; Set display width
 PLA                          ; Restore format
L3C8A JMP L3F36               ; Jump to display formatter
* Numeric value display
L3C8D LDA $762B               ; Get format parameter
 CMP #$03                     ; Compare with 3
 BNE L3C97                    ; Branch if not equal
 JMP L3F11                    ; Jump to integer formatter
L3C97 LDY #$0C                ; Maximum index
L3C99 LDA $762D,Y             ; Get format byte
 BNE L3CA1                    ; Branch if not zero
 DEY
 BNE L3C99                    ; Continue search
L3CA1 STY $7644               ; Store highest digit position
 DEY
 BPL L3CAA                    ; Branch if positive
 INC $763A                    ; Increment decimal position
L3CAA BIT $758B               ; Check sign
 BPL L3CB4                    ; Branch if positive
 LDA #$FF                     ; Negative indicator
 STA $763E                    ; Store sign flag
* Calculate display width
L3CB4 LDX #$FE                ; Initial width
 LDA $763A                    ; Get decimal position
 STA $7647                    ; Store position
 BPL L3CC4                    ; Branch if positive
 DEX                          ; Decrement width
 EOR #$FF                     ; Invert bits
 CLC
 ADC #$03                     ; Add 3
L3CC4 STA $7646               ; Store adjusted position
 DEC $7646                    ; Decrement position
 CMP #$0B                     ; Compare with 11
 BCC L3CCF                    ; Branch if less
 DEX                          ; Decrement width
L3CCF TXA                     ; Transfer width to A
 CLC
 ADC $762C                    ; Add decimal places
 STA $7648                    ; Store total width
* Format decimal places
L3CD7 LDA $763A               ; Get decimal position
 BMI L3CE1                    ; Branch if negative
 STA $763F                    ; Store position
 LDA #$00                     ; Zero value
L3CE1 STA $7640               ; Store adjusted position
 LDA $762B                    ; Get format parameter
 CMP #$01                     ; Compare with 1 (fixed)
 BNE L3CF0                    ; Branch if not fixed
 LDA #$02                     ; Value 2
 SEC
 BCS L3D01                    ; Jump ahead
L3CF0 CMP #$02                ; Compare with 2 (scientific)
 BNE L3CF9                    ; Branch if not scientific
 LDA #$00                     ; Zero value
 SEC
 BCS L3D01                    ; Jump ahead
L3CF9 SEC
 LDA $7644                    ; Get highest digit
 SBC $763A                    ; Subtract decimal position
 CLC
L3D01 BPL L3D05               ; Branch if positive
 LDA #$00                     ; Zero value
L3D05 ROR $7643               ; Rotate into flag
 STA $7642                    ; Store value
 CMP #$01                     ; Compare with 1
 BCC L3D14                    ; Branch if less
 LDX #$FF                     ; Maximum value
 STX $7641                    ; Store value
L3D14 LDA $762C               ; Get decimal places
 CLC
 ADC $763E                    ; Add sign flag
 SEC
 SBC $763F                    ; Subtract decimal position
 BPL L3D24                    ; Branch if positive
 JMP L3EC2                    ; Jump to error handler
L3D24 BNE L3D39               ; Branch if not zero
 BIT $7643                    ; Check flag
 BPL L3D33                    ; Branch if not set
 BIT $7641                    ; Check flag
 BPL L3D33                    ; Branch if not set
 JMP L3F0C                    ; Jump to zero handler
L3D33 STA $7641               ; Clear flag
 STA $7642                    ; Clear flag
L3D39 CLC
 ADC $7641                    ; Add flag
 TAX                          ; Transfer to X
 BIT $7643                    ; Check flag
 BMI L3D6E                    ; Branch if negative
 CLC
 ADC $7640
 BPL L3D4C
 JMP L3EC2
L3D4C STA $99                 ; Store position
 BIT $7645                    ; Check flag
 BMI L3D6E                    ; Branch if negative
 BIT $7640                    ; Check decimal position
 BPL L3D6E                    ; Branch if positive
 CMP $7644                    ; Compare with highest digit
 BCS L3D6E                    ; Branch if >= highest digit
 LDA $7648                    ; Get total width
 CLC
 ADC $763E                    ; Add sign flag
 SEC
 SBC #$01                     ; Subtract 1
 CMP $99                      ; Compare with position
 BCC L3D6E                    ; Branch if less
 JMP L3EC2                    ; Jump to scientific notation handler
* Format decimal digits
L3D6E TXA
 CMP $7642                    ; Compare with decimal count
 BCS L3D7F                    ; Branch if >= decimal count
 BIT $7643                    ; Check flag
 BPL L3D7C                    ; Branch if not set
 JMP L3F0C                    ; Jump to zero handler
L3D7C STA $7642               ; Store decimal count
L3D7F SEC
 SBC $7642                    ; Subtract decimal count
 BPL L3D88                    ; Branch if positive
 JMP L3F0C                    ; Jump to zero handler
L3D88 LSR $7649               ; Clear flag
 BIT $7643                    ; Check flag
 BPL L3D9F                    ; Branch if not set
 LDX $763F                    ; Get decimal position
 BNE L3D9F                    ; Branch if not zero
 TAX
 BEQ L3D9F                    ; Branch if zero
 SEC
 ROR $7649                    ; Set flag
 SEC
 SBC #$01                     ; Subtract 1
* Format display width
L3D9F BIT $762D               ; Check format flags
 BVS L3DA7                    ; Branch if bit 6 set
 STA $763D                    ; Store width
L3DA7 CLC
 LDA $763F                    ; Get decimal position
 ADC $7642                    ; Add decimal count
 CLC
 ADC $7640                    ; Add decimal position
 CMP #$0C                     ; Compare with 12
 BCS L3E07                    ; Branch if >= 12
 PHA                          ; Save position
 TAX                          ; Transfer to X
 LDA #$00                     ; Zero value
L3DBA INX                     ; Increment position
 CPX #$0C                     ; Compare with 12
 BCS L3DC4                    ; Branch if >= 12
 STA $762E,X                  ; Clear digit
 BCC L3DBA                    ; Continue clearing
* Round numeric value
L3DC4 PLA                     ; Restore position
 PHA                          ; Save position again
 TAX                          ; Transfer to X
 LDA #$05                     ; Rounding value (5)
 CLC
L3DCA ADC $762E,X             ; Add digit
 CMP #$0A                     ; Compare with 10
 PHP
 BCC L3DD4                    ; Branch if < 10
 SBC #$0A                     ; Subtract 10
L3DD4 STA $762E,X             ; Store rounded digit
 LDA #$00                     ; Zero value
 PLP
 DEX                          ; Decrement position
 BPL L3DCA                    ; Continue rounding
 PLA                          ; Restore position
 TAX                          ; Transfer to X
 LDA #$00                     ; Zero value
 STA $762E,X                  ; Clear digit
 BCC L3E07                    ; Branch if no carry
 LDX #$0A
L3DE8 LDA $762E,X             ; Get digit
 STA $762F,X                  ; Shift right
 DEX                          ; Decrement position
 BPL L3DE8                    ; Continue shifting
 LDA #$01                     ; Value 1
 STA $762E                    ; Set first digit to 1
 INC $763A                    ; Increment decimal position
 BIT $7645                    ; Check flag
 BPL L3E04                    ; Branch if not set
 INC $7644                    ; Increment highest digit
 JMP L3CD7                    ; Jump to decimal formatter
L3E04 JMP L3C97               ; Jump to numeric formatter
* Output numeric value
L3E07 LDA #$00                ; Zero value
 STA $763B                    ; Clear counter
 LDA #$20                     ; Space character
L3E0E DEC $763D               ; Decrement width
 BMI L3E19                    ; Branch if negative
 JSR L28ED                    ; Output space
 JMP L3E0E                    ; Continue padding
* Output sign and first digit
L3E19 BIT $763E               ; Check sign flag
 BPL L3E2A                    ; Branch if positive
 LDA #$2D                     ; Minus sign
 LDX $762E                    ; Get first digit
 BNE L3E27                    ; Branch if not zero
 LDA #$30                     ; Zero digit
L3E27 JSR L28ED               ; Output character
L3E2A BIT $7649               ; Check flag
 BPL L3E34                    ; Branch if not set
 LDA #$30                     ; Zero digit
 JSR L28ED                    ; Output character
* Output integer part
L3E34 LDY $763F               ; Get decimal position
 JSR L3EA0                    ; Output digits
 BIT $7641                    ; Check flag
 BPL L3E44                    ; Branch if not set
 LDA #$2E                     ; Decimal point
 JSR L28ED                    ; Output character
* Output decimal part
L3E44 LDA #$00                ; Zero value
L3E46 INC $7640               ; Increment decimal position
 BMI L3E4D                    ; Branch if negative
 BNE L3E56                    ; Branch if not zero
L3E4D JSR L295B               ; Output zero
 DEC $7642                    ; Decrement decimal count
 JMP L3E46                    ; Continue output
* Output remaining digits
L3E56 LDY $7642               ; Get decimal count
 JSR L3EA0                    ; Output digits
 BIT L6E22                    ; Check display flag
 BPL L3E9F                    ; Branch if not set
 LDX #$00                     ; Zero index
 JSR L5DC8                    ; Update display
 STY $67                      ; Store position
* Clean up trailing zeros
L3E68 DEY                     ; Decrement position
 BMI L3E7F                    ; Branch if negative
 LDA L65C7+2,Y                ; Get character
 CMP #$30                     ; Compare with '0'
 BEQ L3E68                    ; Skip trailing zeros
 CMP #$2E                     ; Compare with decimal point
 BEQ L3E68                    ; Skip decimal point
 CMP #$2D                     ; Compare with minus sign
 BNE L3E7F                    ; Branch if not minus sign
 LDA #$20                     ; Space character
 STA L65C7+2,Y                ; Replace minus sign with space
L3E7F AND #$7F                ; Mask high bit
 CMP #$20                     ; Compare with space
 BNE L3E9F                    ; Branch if not space
 INY                          ; Increment position
 LDA L65C7+2,Y                ; Get character
 CMP #$30                     ; Compare with '0'
 BNE L3E9F                    ; Branch if not zero
 INY                          ; Increment position
 CPY $67                      ; Compare with saved position
 BCS L3E9F                    ; Branch if >= saved position
 LDA L65C7+2,Y                ; Get character
 CMP #$30                     ; Compare with '0'
 BNE L3E9F                    ; Branch if not zero
 DEY                          ; Decrement position
 LDA #$20                     ; Space character
 STA L65C7+2,Y                ; Replace with space
L3E9F RTS
* Output multiple digits
L3EA0 DEY                     ; Decrement count
 BMI L3EA9                    ; Branch if negative
 JSR L3EAA                    ; Output digit
 JMP L3EA0                    ; Continue output
L3EA9 RTS
* Output single digit
L3EAA TYA
 PHA                          ; Save Y
 LDA #$00                     ; Zero value
 LDY $763B                    ; Get digit position
 CPY #$0C                     ; Compare with 12
 BCS L3EBC                    ; Branch if >= 12
 LDA $762E,Y                  ; Get digit
 INY                          ; Increment position
 STY $763B                    ; Store updated position
L3EBC JSR L295B               ; Output digit
 PLA                          ; Restore Y
 TAY
 RTS
* Scientific notation handler
L3EC2 BIT $7643               ; Check flag
 BPL L3ECA                    ; Branch if not set
 JMP L3F0C                    ; Jump to zero handler
L3ECA BIT $7645               ; Check flag
 BPL L3ED2                    ; Branch if not set
 JMP L3F0C                    ; Jump to zero handler
L3ED2 SEC
 ROR $7645                    ; Set flag
 LDA $7648                    ; Get total width
 STA $762C                    ; Store as decimal places
 LDA #$01                     ; Value 1
 STA $763A                    ; Set decimal position
 JSR L3CD7                    ; Format decimal
 LDA #$45                     ; 'E' character
 JSR L28ED                    ; Output character
 BIT $7647                    ; Check exponent sign
 BPL L3EF3                    ; Branch if positive
 LDA #$2D                     ; Minus sign
 JSR L28ED                    ; Output character
L3EF3 LDA #$00                ; Zero value
 STA $763B                    ; Clear counter
 LDA $7646                    ; Get exponent
 JSR L4590                    ; Output exponent
 LDA $762E                    ; Get first digit
 BEQ L3F06                    ; Branch if zero
 JSR L295B
L3F06 LDA $762F               ; Get next digit
 JMP L295B                    ; Jump to output digit
* Zero value handler
L3F0C LDA #$3E                ; '>' character
 JMP L2960                    ; Jump to output character
* Integer formatter
L3F11 BIT $758B               ; Check sign
 BMI L3F2B                    ; Branch if negative
 LDY #$7F                     ; Maximum value
 LDX $758C                    ; Get decimal places
 BMI L3F2B                    ; Branch if negative
 BEQ L3F2B                    ; Branch if zero
 CPX #$01                     ; Compare with 1
 BNE L3F26                    ; Branch if not equal
 LDY $7588                    ; Get value
L3F26 LDA #$2A                ; '*' character
 JSR L2972                    ; Output character
L3F2B RTS
* Error value display
L3F2C LDA #$40                ; '@' character
 JSR L28ED                    ; Output character
 LDA $70AC,X                  ; Get error code
 AND #$1F                     ; Mask to 5 bits
* Display error message
L3F36 PHA                     ; Save error code
 TAX                          ; Transfer to X
 LDY #$00                     ; Zero index
L3F3A DEX                     ; Decrement error code
 BMI L3F46                    ; Branch if negative
L3F3D LDA L53E6,Y             ; Get character from table
 ASL
 INY
 BCC L3F3D                    ; Continue if not end
 BCS L3F3A                    ; Continue to next error
* Output error message
L3F46 LDA L53E6,Y             ; Get character from table
 PHA                          ; Save character
 AND #$7F                     ; Mask high bit
 JSR L28ED                    ; Output character
 INY
 PLA                          ; Restore character
 BPL L3F46                    ; Continue if not end
 PLA                          ; Restore error code
 TAX                          ; Transfer to X
 LDA L546C,X                  ; Get error flag
 AND #$80                     ; Check high bit
 BEQ L3F61                    ; Branch if not set
 JSR L2905                    ; Output string
 ASC '('
 DB $80
L3F61 RTS
* Value display formatter
L3F62 JSR L3F93               ; Check for sign
 LDX #$00                     ; Zero index
 STX $9B                      ; Clear buffer index
 STX $70A9                    ; Clear position
 LDA L6E2D                    ; Get buffer length
 STA L6FAB                    ; Store length
L3F72 LDX $9B                 ; Get buffer index
 LDA $70A9                    ; Get position
 STA L6F2C,X                  ; Store position
 LDA L6E2D                    ; Get buffer length
 STA L6FAB,X                  ; Store length
 JSR L3FA2                    ; Format value
 INC $9B                      ; Increment buffer index
 STX $70A9                    ; Store position
 BCC L3F72                    ; Continue if not done
 LDX $9B                      ; Get buffer index
 LDA L6E2D                    ; Get buffer length
 STA L6FAB,X                  ; Store length
 RTS
* Check for sign
L3F93 LDA $70AC               ; Get first character
 AND #$C0                     ; Mask to high bits
 CMP #$80                     ; Compare with $80
 BNE L3FA1                    ; Branch if not equal
 JSR L2905                    ; Output string
 ASC '+'
 DB $80
L3FA1 RTS
* Format cell value
L3FA2 JSR L5DD2               ; Update display
 LDY $9B                      ; Get buffer index
 LDA L6E2D                    ; Get buffer length
 STA L6FAB,Y                  ; Store length
 JSR L2CB7                    ; Get cell type
 BMI L3FC4                    ; Branch if special type
 JSR L4035                    ; Process numeric value
 TXA
 PHA                          ; Save X
 LDX #$04                     ; Format parameter
 LDY #$12                     ; Format parameter
 LDA #$40                     ; Format parameter
 JSR L3C11                    ; Format value
 PLA                          ; Restore X
 TAX
 CLC
 RTS
* Special cell type handling
L3FC4 TAY
 ASL
 BMI L3FCB                    ; Branch if negative
 JMP L4072                    ; Jump to string handler
L3FCB TYA
 CMP #$FF                     ; Compare with end marker
 BNE L3FD1                    ; Branch if not end
 RTS
L3FD1 CMP #$F1                ; Compare with $F1
 BNE L3FD8                    ; Branch if not equal
 INX                          ; Increment position
 CLC
 RTS
* Handle ellipsis
L3FD8 CMP #$F0                ; Compare with $F0
 BNE L3FE6                    ; Branch if not equal
 JSR L2905                    ; Output string
 ASC '...'
 DB $80
 INX                          ; Increment position
 CLC
 RTS
* Handle special characters
L3FE6 AND #$F0                ; Mask to high nibble
 CMP #$E0                     ; Compare with $E0
 BNE L401C                    ; Branch if not equal
 JSR L43D0                    ; Get character
 TAY                          ; Transfer to Y
 CPY #$0B                     ; Compare with 11
 BCC L4013                    ; Branch if less
 CPY #$0E                     ; Compare with 14
 BCS L4013                    ; Branch if >= 14
 TYA
 PHA
 LDA L53D5,Y                  ; Get character from table
 JSR L28ED                    ; Output character
 PLA
 TAY                          ; Transfer to Y
 CMP #$0B                     ; Compare with 11
 BNE L400B                    ; Branch if not equal
 LDA #$3E                     ; '>' character
 JMP L400D                    ; Jump ahead
L400B LDA #$3D                ; '=' character
L400D JSR L28ED               ; Output character
 JMP L4019                    ; Jump ahead
L4013 LDA L53D5,Y             ; Get character from table
 JSR L28ED                    ; Output character
L4019 CLC
 INX                          ; Increment position
 RTS
* Handle error values
L401C AND #$E0                ; Mask to high 3 bits
 CMP #$C0                     ; Compare with $C0
 BNE L402C                    ; Branch if not equal
 TXA
 PHA                          ; Save X
 JSR L3F2C                    ; Display error
 PLA                          ; Restore X
 TAX
 INX                          ; Increment position
 CLC
 RTS
* Handle unknown values
L402C JSR L2905               ; Output string
 ASC '??'
 DB $80
 SEC
 INX                          ; Increment position
 RTS
* Process numeric value
L4035 TXA
 PHA                          ; Save X
 JSR L1C04                    ; Prepare buffer
 PLA                          ; Restore X
 TAX
 LDA $70AC,X                  ; Get character
 JSR L4FE7                    ; Process character
 LDY #$00                     ; Zero index
L4044 INX                     ; Increment position
 LDA $70AC,X                  ; Get character
 CMP #$A0                     ; Compare with $A0
 BCS L4053                    ; Branch if >= $A0
 STA $7583,Y                  ; Store in buffer
 INY
 JMP L4044                    ; Continue processing
* Format numeric buffer
L4053 TXA
 PHA                          ; Save X
 LDX #$05                     ; Destination index
L4057 DEY                     ; Decrement source index
 BMI L4064                    ; Branch if negative
 LDA $7583,Y                  ; Get character from buffer
 STA $7583,X                  ; Store at destination
 DEX                          ; Decrement destination index
 JMP L4057                    ; Continue copying
L4064 TXA
 BMI L406F                    ; Branch if negative
 LDA #$00                     ; Zero value
L4069 STA $7583,X             ; Clear buffer
 DEX                          ; Decrement index
 BPL L4069                    ; Continue clearing
L406F PLA                     ; Restore X
 TAX
 RTS
* String value handler
L4072 TXA
 PHA                          ; Save X
 JSR L5EDA                    ; Process string
 JSR L3AE5                    ; Update display
 LDA L6E06                    ; Get column width
 STA $95                      ; Set column position
 LDA L6E07                    ; Get row height
 STA $96                      ; Set row position
 PLA                          ; Restore X
 TAX
 INX                          ; Increment position
 INX                          ; Increment position
 CLC
 RTS
 JSR L2CB7
L408D JSR L5EDA               ; Process string
L4090 JSR L1C04               ; Prepare buffer
 JSR L5F6B                    ; Get cell reference
 BNE L409A                    ; Branch if valid
 SEC
 RTS
L409A LDY #$02                ; Offset 2
 LDA ($6B),Y                  ; Get cell type
 BPL L40A2                    ; Branch if positive
 SEC
 RTS
L40A2 LDY #$03                ; Offset 3
 LDA ($6B),Y                  ; Get cell value
 BPL L40AA                    ; Branch if positive
 CLC
 RTS
* Process cell value
L40AA JSR L4FE7               ; Process value
 LDX #$05                     ; Destination index
L40AF INY                     ; Increment source index
 CPY #$08                     ; Compare with 8
 BCC L40BF                    ; Branch if < 8
 STX $7667                    ; Store index
 JSR L4791                    ; Process value
 LDY #$02                     ; Reset to offset 2
 LDX $7667                    ; Restore index
L40BF LDA ($6B),Y             ; Get value byte
 PHP
 AND #$7F                     ; Mask high bit
 STA $7583,X                  ; Store in buffer
 DEX                          ; Decrement destination index
 PLP
 BPL L40AF                    ; Continue if not end
 CLC
 RTS
 LDX #$32
 LDY #$1C
 JSR $035E
 JSR L1C32
 LDA $7662
 JMP L1C7B
 LDX #$43
 LDY #$1D
 JSR $035E
 LDA $7662
 JSR L1C7B
 JMP L1FA4
 LDX #$B1
 LDY #$1E
 LDA #$00
L40F3 STX $7664               ; Store parameter low byte
 STY $7665                    ; Store parameter high byte
 PHA                          ; Save sign
 JSR L1C04                    ; Prepare buffer
 PLA                          ; Restore sign
 STA $758B                    ; Store sign
 LDX #$05                     ; Buffer index
 LDA #$63                     ; Maximum value (99)
L4105 STA $7583,X             ; Store in buffer
 DEX                          ; Decrement index
 BPL L4105                    ; Continue initialization
 LDA #$3F                     ; Value $3F
 STA $758C                    ; Set decimal places
 JMP $0367                    ; Jump to helper routine
 LDX #$BF
 LDY #$1E
 LDA #$FF
 JMP L40F3
 LDA #$01
 JSR L1C7B
 JSR L1C7B
 JSR $026E
 JSR L1D43
 JSR L1FA4
 JSR L1D07
 JSR L1BE0
 JSR L4378
 BCC L413B
 JMP L4341
L413B JSR L42DC               ; Process formula
 BCC L4141                    ; Branch if successful
 RTS
L4141 JSR L4391               ; Process formula
L4144 JSR L4344               ; Process formula
 BCS L4155                    ; Branch if error
 JSR L1D43                    ; Addition operation
 JSR L1D1D                    ; Format number
 JSR L1ECD                    ; Multiplication operation
 JMP L4144                    ; Continue processing
L4155 JSR L4378               ; Process formula
 BCS L415D                    ; Branch if error
 JMP L4341                    ; Jump to error handler
L415D RTS
 JSR $026E
 JSR L4378
 BCS L41BC
 JSR L42DC
 BCS L41BC
 JSR L4378
 BCC L41BC
 BIT $7660
 BMI L41BC
 JSR L218E
 BCC L417B
 RTS
L417B LSR $7661               ; Clear flag
L417E JSR L4344               ; Process formula
 BCS L419E                    ; Branch if error
 JSR L1DE8                    ; Compare values
 PHP
 JSR L1C32                    ; Clean up buffer
 PLP
 BCC L4197                    ; Branch if less
 BEQ L4197                    ; Branch if equal
 LDX $765E                    ; Get parameter
 DEC $95,X                    ; Decrement position
 JMP L419E                    ; Jump ahead
L4197 SEC
 ROR $7661                    ; Set flag
 JMP L417E                    ; Continue search
L419E JSR L1C32               ; Clean up buffer
 BIT $7661                    ; Check flag
 BMI L41AF                    ; Branch if negative
 JSR L1C04                    ; Prepare buffer
 LDA #$71                     ; NA value
 STA $7588                    ; Store result
 RTS
L41AF LDX $765E               ; Get parameter
 DEC $95,X                    ; Decrement position
 LDX $765F                    ; Get parameter
 INC $95,X                    ; Increment position
 JMP L4090                    ; Jump to value processor
L41BC JMP L4341               ; Jump to error handler
 JSR L21AE
 LDX #$CD
 LDY #$21
 STX $7664
 STY $7665
 JSR $0367
 RTS
 JSR L21A5
 LDX #$E4
 LDY #$21
 STX $7664
 STY $7665
 JSR $0367
 RTS
 JSR $026E
 JSR L4378
 BCC L41F0
 LDA #$72
 STA $7588
 SEC
 RTS
L41F0 JSR L4239               ; Check for FALSE
 BCC L41FA                    ; Branch if not FALSE
 JSR L42C4                    ; Process formula
 SEC
 RTS
L41FA LDA $7588               ; Get value
 PHA                          ; Save value
 JSR L1C32                    ; Clean up buffer
 PLA                          ; Restore value
 CMP #$73                     ; Compare with TRUE
 BNE L4220                    ; Branch if not TRUE
 JSR $026E                    ; Call helper routine
 JSR L4378                    ; Process formula
 BCC L4213                    ; Branch if successful
 JSR $034F                    ; Call helper routine
 SEC
 RTS
L4213 JSR L42D3               ; Skip formula
 BCS L421D                    ; Branch if successful
 JSR $034F                    ; Call helper routine
 SEC
 RTS
L421D JMP L4237               ; Jump to success return
L4220 JSR L42D3               ; Skip formula
 BCC L422A                    ; Branch if not successful
 JSR $034F                    ; Call helper routine
 SEC
 RTS
L422A JSR $026E               ; Call helper routine
 JSR L4378                    ; Process formula
 BCS L4237                    ; Branch if error
 JSR $034F                    ; Call helper routine
 SEC
 RTS
L4237 CLC
 RTS
* Check for FALSE value
L4239 JSR L20CB               ; Check for FALSE
 RTS
 JSR $026E
 JSR L4378
 BCC L424D
 JSR L1C32
 JSR $034F
 SEC
 RTS
L424D JSR L42C0               ; Check for NA
 BCC L4257                    ; Branch if not NA
 JSR L42C4
 SEC
 RTS
L4257 LDA $758B               ; Get sign
 STA $766A                    ; Store sign
 JSR L1CCF                    ; Convert numeric format
 BCC L426A                    ; Branch if successful
 JSR $034B                    ; Call helper routine
 JSR L42C4                    ; Process TRUE result
 SEC
 RTS
L426A CMP #$00                ; Compare with zero
 BEQ L4276                    ; Branch if zero
 BIT $766A                    ; Check sign
 BMI L4276                    ; Branch if negative
 JMP L427E                    ; Jump ahead
L4276 JSR $034B               ; Call helper routine
 JSR L42C4                    ; Process TRUE result
 SEC
 RTS
* Process result
L427E TAY
 LDA $7668                    ; Get parameter
 PHA                          ; Save parameter
 LDA $7669                    ; Get parameter
 PHA                          ; Save parameter
 STY $7668                    ; Store result
 LSR $7669                    ; Clear flag
 LDX #$AB                     ; Parameter low byte
 LDY #$42                     ; Parameter high byte
 STX $7664                    ; Store parameter
 STY $7665                    ; Store parameter
 JSR $0367                    ; Call helper routine
 BIT $7669                    ; Check flag
 BMI L42A2                    ; Branch if negative
 JSR $034B                    ; Call helper routine
L42A2 PLA                     ; Restore parameter
 STA $7669                    ; Store parameter
 PLA                          ; Restore parameter
 STA $7668                    ; Store parameter
 RTS
 BIT $7669
 BPL L42B3
 JMP L1C32
L42B3 DEC $7668               ; Decrement parameter
 BEQ L42BB                    ; Branch if zero
 JMP L1C32                    ; Jump to buffer cleanup
L42BB SEC
 ROR $7669                    ; Set flag
 RTS
* Check for NA value
L42C0 JSR L20AE               ; Check for TRUE value
 RTS
* Process TRUE result
L42C4 LDX #$32                ; Parameter low byte
 LDY #$1C                     ; Parameter high byte
 STX $7664                    ; Store parameter
 STY $7665                    ; Store parameter
 JSR $0367                    ; Call helper routine
 CLC
 RTS
* Skip formula
L42D3 JSR $026E               ; Call helper routine
 JSR L1C32                    ; Clean up buffer
 JMP L4378                    ; Jump to formula processor
* Process range
L42DC JSR L2CB7               ; Get cell type
 JSR L5EDA                    ; Process string
 BCS L4341                    ; Branch if error
 LDA $95                      ; Get column position
 STA $765A                    ; Store start column
 LDA $96                      ; Get row position
 STA $765B                    ; Store start row
 LDY $9B                      ; Get buffer index
 INY
 LDX L6F2C,Y                  ; Get position
 LDA $70AC,X                  ; Get character
 CMP #$F0                     ; Compare with $F0
 BNE L4341                    ; Branch if not equal
 INY
 LDX L6F2C,Y                  ; Get position
 INY
 STY $9B                      ; Store buffer index
 JSR L5EDA                    ; Process string
 BCS L4341                    ; Branch if error
 LDA $95                      ; Get column position
 STA $765C                    ; Store end column
 LDA $96                      ; Get row position
 STA $765D                    ; Store end row
* Initialize range processing
L4311 LDX #$00                ; Zero index (column)
 LDA $765C                    ; Get end column
 CMP $765A                    ; Compare with start column
 BNE L431D                    ; Branch if not equal
 LDX #$01                     ; Index 1 (row)
L431D STX $765E               ; Store primary index
 TXA
 EOR #$01                     ; Flip bit 0
 STA $765F                    ; Store secondary index
 LDY #$01                     ; Value 1 (forward)
 LDA $765A,X                  ; Get start position
 CMP $765C,X                  ; Compare with end position
 BCC L4332                    ; Branch if less
 LDY #$FF                     ; Value -1 (backward)
L4332 STY $7660               ; Store direction
 LDA $765A                    ; Get start column
 STA $95                      ; Set column position
 LDA $765B                    ; Get start row
 STA $96                      ; Set row position
 CLC
 RTS
* Error handler
L4341 JMP $02A3               ; Jump to error handler
* Process next cell in range
L4344 LDX $765E               ; Get primary index
 LDA $95,X                    ; Get position
 BIT $7660                    ; Check direction
 BPL L435A                    ; Branch if forward
 CMP $765C,X                  ; Compare with end position
 BCS L4355                    ; Branch if >= end
 SEC
 RTS
L4355 LDA #$FF                ; Value -1
 JMP L4364                    ; Jump ahead
L435A CMP $765C,X             ; Compare with end position
 BCC L4362                    ; Branch if < end
 BEQ L4362                    ; Branch if equal
 RTS
L4362 LDA #$01                ; Value 1
L4364 PHA                     ; Save increment
 JSR L4090                    ; Process cell value
 BCS L436D                    ; Branch if error
 INC $7662                    ; Increment cell count
L436D PLA                     ; Restore increment
 LDX $765E                    ; Get primary index
 CLC
 ADC $95,X                    ; Add to position
 STA $95,X                    ; Store updated position
 CLC
 RTS
* Process formula
L4378 JSR L2CB7               ; Get cell type
 JSR L43D0                    ; Get character
 BCC L4381                    ; Branch if valid
 RTS
L4381 CMP #$0A                ; Compare with 10
 BNE L4389                    ; Branch if not equal
 INC $9B                      ; Increment buffer index
 CLC
 RTS
L4389 CMP #$09                ; Compare with 9
 BNE L438F                    ; Branch if not equal
 INC $9B                      ; Increment buffer index
L438F SEC
 RTS
* Swap range endpoints
L4391 LDX #$01                ; Start at index 1
L4393 LDA $765A,X             ; Get start position
 LDY $765C,X                  ; Get end position
 STA $765C,X                  ; Store end position
 TYA
 STA $765A,X                  ; Store start position
 DEX                          ; Decrement index
 BPL L4393                    ; Continue swap
 JMP L4311                    ; Jump to range initialization
* Check for automatic recalculation
L43A6 BIT L6E0C               ; Check auto recalc flag
 BPL L43AC                    ; Branch if not set
 RTS
* Update display
L43AC JSR L5DD2               ; Update display
 LDA L6E0B                    ; Get row/column indicator
 LDY #$00                     ; Zero Y position
 LDX #$26                     ; Position X
 JSR L0A8B                    ; Set cursor and output
 JSR L39E6                    ; Update display
 JSR L08E4                    ; Clear carry
 LDA #$40                     ; Parameter
 JSR L4F4D                    ; Process parameter
 JMP L39CA                    ; Jump to display update
* Update cell display
L43C7 JSR L4B69               ; Get cell data
 JSR L4BC9                    ; Process value
 JMP L2CDC                    ; Jump to display update
* Get character
L43D0 LDA $70AC,X             ; Get character
 JSR L43E5                    ; Check if special
 BCC L43D9                    ; Branch if not special
 RTS
L43D9 AND #$0F                ; Mask to low nibble
 CMP #$0F                     ; Compare with $0F
 BNE L43E3                    ; Branch if not equal
 INX                          ; Increment index
 LDA $70AC,X                  ; Get next character
L43E3 CLC
 RTS
* Check for special character
L43E5 PHA                     ; Save character
 AND #$E0                     ; Mask to high 3 bits
 CMP #$E0                     ; Compare with $E0
 SEC
 BNE L43EE                    ; Branch if not equal
 CLC
L43EE PLA                     ; Restore character
 RTS
* Get format parameter
L43F0 JSR L2A87               ; Update display
 JSR L44BE                    ; Get parameter
 BCC L43F9                    ; Branch if successful
 RTS
L43F9 STA $7628               ; Store parameter
 JSR L63B9                    ; Output string
 DB $0D                       ; Carriage return
 DB $0A                       ; Line feed
 DB $44                       ; 'D' character
 DB $3A                       ; ':' character
 DB $0A
 DB $44
 DB $FF
 JSR L2A87
 SEC
 RTS
 LDA $7628
 PHA
 JSR L2A87
 PLA
 CLC
 RTS
 JSR L4425
 JMP L1EA3
* Get numeric input
L441B JSR L63B9               ; Output string
 DB $2D                       ; '-' character
 DB $14                       ; String data
 DB $44                       ; String data
 DB $2B                       ; '+' character
 DB $24                       ; String data
 DB $44                       ; String data
 DB $FF                       ; End of string
* Process numeric input
L4425 JSR L4477               ; Get numeric value
 BCC L442B                    ; Branch if successful
 RTS
L442B JSR L0F8E               ; Get input
 CMP #$45                     ; Compare with 'E' character
 BNE L4475                    ; Branch if not 'E'
 JSR L28ED                    ; Output character
 JSR L0E57                    ; Get input
 JSR L63B9                    ; Output string
 DB $2D                       ; '-' character
 DB $4F                       ; 'O' character
 DB $44                       ; 'D' character
 DB $2B                       ; '+' character
 DB $5C                       ; '\' character
 DB $44                       ; 'D' character
 DB $82                       ; String data
 DB $5F                       ; '_' character
 DB $44                       ; 'D' character
 DB $1B                       ; Escape character
 DB $4A                       ; 'J' character
 DB $44                       ; 'D' character
 DB $FF                       ; End of string
 JSR L5DB6                    ; Clear buffer
* Error handling
L444B JSR L1C32               ; Clean up buffer
 SEC
 RTS
 JSR L28ED
 JSR L44BE
 BCS L444B
 EOR #$FF
 SEC
 BCS L4465
 JSR L28ED
 JSR L44BE
 BCS L444B
L4465 PHP
 PHA                          ; Save value
 JSR L4552                    ; Format value
 PLA                          ; Restore value
 PLP
 ADC $763A                    ; Add exponent
 STA $763A                    ; Store exponent
 JSR L44EE                    ; Process value
L4475 CLC
 RTS
* Get numeric value
L4477 LDX #$1A                ; Parameter low byte
 LDY #$50                     ; Parameter high byte
L447B JSR L6428               ; Look up parameter
 BCC L4481                    ; Branch if found
 RTS
L4481 JSR L1C04               ; Prepare buffer
 JSR L44D0                    ; Initialize buffer
L4487 JSR L6486               ; Get character
 BCS L44B9                    ; Branch if end
 CMP #$2E                     ; Compare with decimal point
 BNE L4497                    ; Branch if not decimal point
 SEC
 ROR $763C                    ; Set decimal flag
 JMP L4487                    ; Continue processing
* Process digit
L4497 AND #$0F                ; Mask to digit
 BNE L44AB                    ; Branch if not zero
 LDY $763B                    ; Get digit count
 BNE L44AB                    ; Branch if not zero
 BIT $763C                    ; Check decimal flag
 BPL L44A8                    ; Branch if not set
 DEC $763A                    ; Decrement exponent
L44A8 JMP L4487               ; Continue processing
* Store digit
L44AB BIT $763C               ; Check decimal flag
 BMI L44B3                    ; Branch if set
 INC $763A                    ; Increment exponent
L44B3 JSR L44DB               ; Store digit
 JMP L4487                    ; Continue processing
* Finalize numeric input
L44B9 JSR L44EE               ; Process value
 CLC
 RTS
* Get numeric parameter
L44BE LDX #$1D                ; Parameter low byte
 LDY #$50                     ; Parameter high byte
 JSR L447B                    ; Get numeric value
 BCC L44C8                    ; Branch if successful
 RTS
L44C8 JSR L1CCF               ; Convert numeric format
 RTS
* Initialize buffer
L44CC LDY #$10                ; Buffer size 16
 BNE L44D2                    ; Jump ahead
L44D0 LDY #$1B                ; Buffer size 27
L44D2 LDA #$00                ; Zero value
L44D4 STA $762E,Y             ; Clear buffer byte
 DEY
 BPL L44D4                    ; Continue clearing
 RTS
* Store digit in buffer
L44DB STY $98                 ; Save Y register
 LDY $763B                    ; Get digit count
 CPY #$0C                     ; Compare with 12
 BCS L44EB                    ; Branch if >= 12
 STA $762E,Y                  ; Store digit
 INY                          ; Increment count
 STY $763B                    ; Store updated count
L44EB LDY $98                 ; Restore Y register
 RTS
* Process numeric value
L44EE JSR L1BE0               ; Clear buffer
 LDA #$01                     ; Value 1
 BIT $763A                    ; Check exponent
 BEQ L4523                    ; Branch if zero
 LDA $762E                    ; Get first digit
 BNE L4510                    ; Branch if not zero
 DEC $763A                    ; Decrement exponent
 LDY #$00                     ; Zero index
L4502 LDA $762F,Y             ; Get digit
 STA $762E,Y                  ; Shift left
 INY
 CPY #$0B                     ; Compare with 11
 BCC L4502                    ; Continue shifting
 JMP L451E                    ; Jump ahead
L4510 INC $763A               ; Increment exponent
 LDY #$0B                     ; Maximum index
L4515 LDA $762D,Y             ; Get digit
 STA $762E,Y                  ; Shift right
 DEY
 BNE L4515                    ; Continue shifting
L451E LDA #$00                ; Zero value
 STA $762E,Y                  ; Clear digit
L4523 LDA $763A               ; Get exponent
 PHA                          ; Save exponent
 ASL
 PLA                          ; Restore exponent
 ROR
 STA $758C                    ; Store decimal places
 LDA #$05                     ; Destination index
 STA $756B                    ; Store index
 LDY #$00                     ; Source index
L4534 LDA $762E,Y             ; Get digit
 TAX                          ; Transfer to X
 LDA L2095,X                  ; Get value from table
 CLC
 ADC $762F,Y                  ; Add next digit
 LDX $756B                    ; Get destination index
 STA $7583,X                  ; Store in buffer
 DEC $756B                    ; Decrement destination index
 INY                          ; Increment source index
 INY                          ; Increment source index
 CPY #$0C                     ; Compare with 12
 BCC L4534                    ; Continue conversion
 JSR L1E3C                    ; Format number
 RTS
* Format numeric value
L4552 JSR L44CC               ; Initialize buffer
 LDY #$05                     ; Start index
 STY $756B                    ; Store index
L455A LDY $756B               ; Get index
 LDA $7583,Y                  ; Get digit
 JSR L4590                    ; Convert to decimal
 DEC $756B                    ; Decrement index
 BPL L455A                    ; Continue conversion
 LDA $758C                    ; Get decimal places
 CLC
 ADC $758C                    ; Double it
 STA $763A                    ; Store as exponent
 LDY $762E                    ; Get first digit
 BNE L458F                    ; Branch if not zero
 LDA $762F                    ; Get second digit
 BEQ L458F                    ; Branch if zero
 LDX #$00                     ; Zero index
L457E LDA $762F,X             ; Get digit
 STA $762E,X                  ; Shift left
 INX                          ; Increment index
 CPX #$0B                     ; Compare with 11
 BCC L457E                    ; Continue shifting
 STY $7639                    ; Store first digit
 DEC $763A                    ; Decrement exponent
L458F RTS
* Convert digit to decimal
L4590 PHA                     ; Save digit
 LDY #$FF                     ; Start at -1
L4593 INY                     ; Increment quotient
 SEC
 SBC #$0A                     ; Subtract 10
 BPL L4593                    ; Continue division
 TYA                          ; Transfer quotient to A
 JSR L44DB                    ; Store quotient
 PLA                          ; Restore digit
 SEC
 SBC L2095,Y
 JSR L44DB
 RTS
* Load file
L45A6 JSR L2AB2               ; Set cursor position
 JSR L2C68                    ; Process input
 JSR L45C8                    ; Validate filename
 BCS L45BE                    ; Branch if error
 JSR L63B9                    ; Output string
 DB $0D                       ; Carriage return
 DB $C2                       ; String data
 DB $45                       ; String data
 DB $3A                       ; ':' character
 DB $C2                       ; String data
 DB $45                       ; String data
 DB $FF                       ; End of string
 JSR L5DB6                    ; Clear buffer
L45BE JSR L2A87               ; Update display
 SEC
 RTS
 JSR L2A87
 CLC
 RTS
* Validate filename
L45C8 JSR L5E2F               ; Compare strings
 JSR L45E6                    ; Process filename
 PHP
 LDA $95                      ; Get column position
 STA $70AA                    ; Store position
 LDA $96                      ; Get row position
 STA $70AB                    ; Store position
 JSR L5E2F                    ; Compare strings
 JSR L4B69                    ; Get cell data
 PLP
 BCC L45E5                    ; Branch if successful
 JSR L5DC3                    ; Process error
L45E5 RTS
* Process filename
L45E6 JSR L63B9               ; Output string
 DB $80                       ; String data
 DB $59                       ; 'Y' character
 DB $46                       ; 'F' character
 DB $81                       ; String data
 DB $FD                       ; String data
 DB $45                       ; 'E' character
 DB $3E                       ; '>' character
 DB $E5                       ; String data
 DB $45                       ; 'E' character
 DB $FD                       ; String data
 DB $20                       ; Space character
 DB $59                       ; 'Y' character
 DB $46                       ; 'F' character
 DB $FD                       ; String data
 DB $3B                       ; ';' character
 DB $59                       ; 'Y' character
 DB $46                       ; 'F' character
 DB $1B                       ; Escape character
 DB $BB                       ; String data
 DB $5D                       ; ']' character
 DB $FE                       ; End of table marker
 JSR L0F8E
 JSR L28ED
 SEC
 SBC #$40
 STA $96
 JSR L0E51
 BIT L68EC
 BPL L4633
 JSR L28ED
 LDX $96
 CPX #$03
 BCC L461D
 JMP L5DB9
L461D LDA L4654,X             ; Get value from table
 CLC
 ADC L68EA                    ; Add parameter
 SEC
 SBC #$40                     ; Convert to row number
 CMP #$40                     ; Compare with maximum
 BCC L462E                    ; Branch if < maximum
 JMP L5DB9                    ; Jump to error handler
L462E STA $96                 ; Store row
 JSR L0E51                    ; Get keyboard status
* Get column coordinate
L4633 JSR L44BE               ; Get numeric value
 BCC L463B                    ; Branch if successful
 JMP L5DB9                    ; Jump to error handler
L463B STA $95                 ; Store column
 TAX                          ; Transfer to X
 BNE L4643                    ; Branch if not zero
 JMP L5DB9                    ; Jump to error handler
L4643 CMP #$FF                ; Compare with maximum
 BCC L4648                    ; Branch if < maximum
 RTS
L4648 LDA L68EA               ; Get parameter
 CMP #$1B                     ; Compare with 27
 BNE L4652                    ; Branch if not equal
 JMP L5DB9                    ; Jump to error handler
L4652 CLC
 RTS
* Row offset table
L4654 DB $00                  ; Row 0 offset
 DB $1A                       ; Row 1 offset
 DB $34                       ; Row 2 offset
 DB $4E                       ; Row 3 offset
 DB $68                       ; Row 4 offset
 DB $82                       ; Row 5 offset
 DB $38                       ; Row 6 offset
 DB $6E                       ; Row 7 offset
 DB $23                       ; Row 8 offset
 DB $6E                       ; Row 9 offset
* Command processing
L465E JSR L2B1F               ; Update display
 JSR L2EB1                    ; Initialize input buffer
 JSR L3AE5                    ; Update cursor display
 JSR L0F8E                    ; Get input
 JSR L39FD                    ; Update cell display
 JSR L63B9                    ; Output string
 DB $3B                       ; ';' character
 DB $83                       ; String data
 DB $46                       ; 'F' character
 DB $80                       ; String data
 DB $89                       ; String data
 DB $46                       ; 'F' character
 DB $20                       ; Space character
 DB $8F                       ; String data
 DB $46                       ; 'F' character
 DB $1B                       ; Escape character
 DB $7E                       ; '~' character
 DB $46                       ; 'F' character
 DB $FF                       ; End of string
 CLC
 RTS
 JSR L2EE4
 SEC
 RTS
 JSR L61ED
 JMP L4693
 JSR L3229
 JMP L4693
 JSR L39C4
L4693 JMP L465E               ; Jump to command processor
* Process input
L4696 JSR L2C68               ; Process input
L4699 JSR L63B9               ; Output string
 DB $1B                       ; Escape character
 DB $BB                       ; String data
 DB $5D                       ; ']' character
 DB $FF                       ; End of string
 JSR L2F40                    ; Validate input
 BCC L46AB                    ; Branch if valid
 JSR L2EB1                    ; Initialize buffer
 JMP L4699                    ; Continue processing
L46AB JSR L2FB5               ; Process string
 LDA $95                      ; Get column position
 STA $760B                    ; Store position
 LDA $96                      ; Get row position
 STA $760C                    ; Store position
 JSR L63B9                    ; Output string
 DB $0D                       ; Carriage return
 DB $ED                       ; String data
 DB $46                       ; 'F' character
 DB $3A                       ; ':' character
 DB $ED                       ; String data
 DB $46                       ; 'F' character
 DB $2E                       ; '.' character
 DB $C7                       ; String data
 DB $46                       ; 'F' character
 DB $1B                       ; Escape character
 DB $0C                       ; Form feed
 DB $47                       ; 'G' character
 DB $FF                       ; End of string
 JSR L2FBB                    ; Process string
 BCC L46D3                    ; Branch if successful
 JSR L2ECD                    ; Decrement buffer index
 JMP L46AB                    ; Continue processing
L46D3 JSR L63B9               ; Output string
 DB $0D                       ; Carriage return
 DB $DF                       ; String data
 DB $46                       ; 'F' character
 DB $3A                       ; ':' character
 DB $DF                       ; String data
 DB $46                       ; 'F' character
 DB $1B                       ; Escape character
 DB $E4                       ; String data
 DB $46                       ; 'F' character
 DB $FF                       ; End of string
L46E0 JSR L5E2F               ; Compare strings
 CLC
 RTS
 JSR L2ECD
 JSR L2ECD
 JMP L46AB
 LDA #$F0
 JSR L2C90
 JSR L2F13
 LDX #$01
L46F8 LDA $760B,X             ; Get position
 STA $70AA,X                  ; Store position
 STA $760D,X                  ; Store position
 DEX                          ; Decrement index
 BPL L46F8                    ; Continue copying
 JSR L2F49                    ; Process input
 JSR L472B                    ; Process string
 JMP L46E0                    ; Jump to string comparison
 JSR L2ECD
 JMP L4699
* Process cell input
L4713 JSR L2C68               ; Process input
 LDA $95                      ; Get column position
 STA $70AA                    ; Store position
 LDA $96                      ; Get row position
 STA $70AB                    ; Store position
 LDA $9B                      ; Get buffer index
 STA $7610                    ; Store index
 JSR L2F49                    ; Process input
 JMP L46AB                    ; Jump to string processing
* Process cell range
L472B LSR $7615               ; Clear flag
 LDX #$01                     ; Start at index 1 (row)
L4730 LDA $760B,X             ; Get start position
 CMP $760D,X                  ; Compare with end position
 BNE L4757                    ; Branch if not equal
 TXA
 EOR #$01                     ; Flip bit 0
 STA $760F                    ; Store index
 TAX
 LDA $760B,X                  ; Get start position
 CMP $760D,X                  ; Compare with end position
 BCC L4755                    ; Branch if less
 LDY $760D,X                  ; Get end position
 STA $760D,X                  ; Store start as end
 TYA
 STA $760B,X                  ; Store end as start
 SEC
 ROR $7615                    ; Set flag
L4755 CLC
 RTS
L4757 DEX                     ; Decrement index
 BPL L4730                    ; Continue checking
 SEC
 RTS
* Check cell allocation
L475C LDA |$006C              ; Get cell pointer high byte
 BNE L4763                    ; Branch if not zero
 SEC
 RTS
* Allocate cell memory
L4763 LDY #$00                ; Zero index
 LDA ($6B),Y                  ; Get cell type
 PHA                          ; Save cell type
 LDA $69                      ; Get pointer low byte
 ORA #$01                     ; Set bit 0
 STA ($6B),Y                  ; Store updated type
 INY
 LDA ($6B),Y                  ; Get cell value
 PHA                          ; Save cell value
 LDA |$006A                   ; Get pointer high byte
 STA ($6B),Y                  ; Store in cell
L4777 LDA $766B,Y             ; Get saved value
 STA |$0069,Y                 ; Store in pointer
 PLA                          ; Restore saved value
 STA |$006B,Y                 ; Store in cell pointer
 DEY
 BPL L4777                    ; Continue copying
 JSR L47A0                    ; Update memory pointer
L4787 INC L6E2B               ; Increment memory counter low byte
 BNE L478F                    ; Branch if no overflow
 INC L6E2C                    ; Increment memory counter high byte
L478F CLC
 RTS
* Get cell data
L4791 LDY #$00                ; Zero index
 LDA ($6B),Y                  ; Get cell type
 PHA                          ; Save cell type
 INY
 LDA ($6B),Y                  ; Get cell value
 STA |$006C                   ; Store cell value
 PLA                          ; Restore cell type
 STA $6B                      ; Store cell type
 INY
* Update memory pointer
L47A0 LDA $6B                 ; Get pointer low byte
 AND #$FE                     ; Clear bit 0
 STA $766B                    ; Store pointer
 LDA |$006C                   ; Get pointer high byte
 STA $766C                    ; Store pointer
 JSR L47B4                    ; Adjust memory bank
 STA |$006C                   ; Store updated pointer
 RTS
* Memory bank switching
L47B4 CMP #$C0                ; Compare with $C0
 BCC L47C7                    ; Branch if less
 CMP #$D0                     ; Compare with $D0
 BCS L47C4                    ; Branch if >= $D0
 ADC #$10                     ; Add 16
 JSR L08C3                    ; Switch memory bank
 JMP L47C7                    ; Jump ahead
L47C4 JSR L08C8               ; Switch memory bank
L47C7 RTS
* Free cell memory
L47C8 LDA |$006A              ; Get pointer high byte
 BNE L47D3                    ; Branch if not zero
 JSR L4801                    ; Find free memory
 BCC L47D3                    ; Branch if successful
 RTS
L47D3 LDA $69                 ; Get pointer low byte
 STA $6B                      ; Store in cell pointer
 LDA |$006A                   ; Get pointer high byte
 STA |$006C                   ; Store in cell pointer
 JSR L47A0                    ; Update memory pointer
 LDY #$01                     ; Start at index 1
L47E2 LDA ($6B),Y             ; Get cell value
 CPY #$00                     ; Compare with zero
 BNE L47EA                    ; Branch if not zero
 AND #$FE                     ; Clear bit 0
L47EA STA |$0069,Y            ; Store in pointer
 LDA #$00                     ; Zero value
 STA ($6B),Y                  ; Clear cell value
 DEY
 BPL L47E2                    ; Continue clearing
 LDA L6E2B                    ; Get memory counter low byte
 BNE L47FC                    ; Branch if not zero
 DEC L6E2C                    ; Decrement memory counter high byte
L47FC DEC L6E2B               ; Decrement memory counter low byte
 CLC
 RTS
* Find free memory
L4801 JSR L4846               ; Check memory bounds
 BNE L4808                    ; Branch if not at bounds
 SEC
 RTS
L4808 LDA $7671               ; Get memory pointer low byte
 SBC #$08                     ; Subtract 8
 STA $7671                    ; Store updated pointer
 LDA $7672                    ; Get memory pointer high byte
 SBC #$00                     ; Subtract carry
 STA $7672                    ; Store updated pointer
 LDA $7671                    ; Get memory pointer low byte
 STA $6B                      ; Store in cell pointer
 LDA $7672                    ; Get memory pointer high byte
 JSR L47B4                    ; Adjust memory bank
 STA |$006C                   ; Store in cell pointer
 JSR L0E0C                    ; Check keyboard
 LDY #$00                     ; Zero index
 LDA ($6B),Y                  ; Get cell type
 AND #$01                     ; Check bit 0
 BEQ L4801                    ; Continue search if not set
 LDA #$00                     ; Zero value
 TAY                          ; Zero index
 STA ($6B),Y                  ; Clear cell type
 INY
 STA ($6B),Y                  ; Clear cell value
 LDA $7671                    ; Get memory pointer low byte
 STA $69                      ; Store in pointer
 LDA $7672                    ; Get memory pointer high byte
 STA |$006A                   ; Store in pointer
 CLC
 RTS
* Check memory bounds
L4846 LDA $7672               ; Get memory pointer high byte
 CMP $7670                    ; Compare with limit
 BNE L4854                    ; Branch if not equal
 LDA $7671                    ; Get memory pointer low byte
 CMP $766F                    ; Compare with limit
L4854 RTS
* Initialize memory
L4855 CLC
 LDA L6E20                    ; Get memory size low byte
 ADC #$07                     ; Add 7
 AND #$F8                     ; Align to 8-byte boundary
 STA $766F                    ; Store memory start
 LDA #$00                     ; Zero value
 ADC L6E21                    ; Add memory size high byte
 STA $7670                    ; Store memory start
 LDA $9E                      ; Get memory limit low byte
 STA $766D                    ; Store memory limit
 LDA |$009F                   ; Get memory limit high byte
 STA $766E                    ; Store memory limit
 LDA $766F                    ; Get memory start low byte
 TAY                          ; Transfer to Y
 LDA #$00                     ; Zero value
 STA $67                      ; Clear pointer
 LDA $7670                    ; Get memory start high byte
 STA |$009A                   ; Store pointer
* Initialize memory blocks
L4881 JSR L0E0C               ; Check keyboard
 LDA |$009A                   ; Get pointer high byte
 CMP $766E                    ; Compare with limit
 BNE L488F                    ; Branch if not equal
 CPY $766D                    ; Compare with limit
L488F BCS L48AD               ; Branch if >= limit
 LDA |$009A                   ; Get pointer high byte
 JSR L47B4                    ; Adjust memory bank
 STA |$0068                   ; Store pointer
 JSR L4787                    ; Update memory counter
 LDA #$01                     ; Value 1
 STA ($67),Y                  ; Mark memory block
 TYA
 CLC
 ADC #$08                     ; Add 8 bytes
 TAY                          ; Transfer to Y
 BCC L48AB                    ; Branch if no carry
 INC |$009A                   ; Increment pointer high byte
L48AB BNE L4881               ; Continue initialization
* Set memory pointers
L48AD CLC
 LDA $766F                    ; Get memory start low byte
 ADC #$07                     ; Add 7
 AND #$F8                     ; Align to 8-byte boundary
 STA $766F                    ; Store memory start
 LDA $7670                    ; Get memory start high byte
 ADC #$00                     ; Add carry
 STA $7670                    ; Store memory start
 LDA $766D                    ; Get memory limit low byte
 STA $7671                    ; Store current pointer
 LDA $766E                    ; Get memory limit high byte
 STA $7672                    ; Store current pointer
 LDA #$00                     ; Zero value
 STA $69
 STA |$006A
 CLC
 RTS
 LDA |$009A
 JSR L47B4
 RTS
* Clear memory block
L48DC LDY #$00                ; Zero index
 TYA
L48DF STA ($67),Y             ; Clear memory byte
 LDX |$0068                   ; Get pointer high byte
 INC $67                      ; Increment pointer low byte
 BNE L48EC                    ; Branch if no overflow
 INX                          ; Increment pointer high byte
 STX |$0068                   ; Store updated pointer
L48EC CPX |$009A              ; Compare with limit
 BNE L48F5                    ; Branch if not equal
 LDX $67                      ; Get pointer low byte
 CPX $99                      ; Compare with limit
L48F5 BCC L48DF               ; Continue clearing if less
 RTS
* Check cursor bounds
L48F8 LDX #$01                ; Start at index 1 (row)
L48FA LDA $95,X               ; Get cursor position
 CMP L6E1C,X                  ; Compare with limit
 BCC L4904                    ; Branch if less
 JMP L4908                    ; Jump to cursor adjustment
L4904 DEX                     ; Decrement index
 BPL L48FA                    ; Continue checking
 RTS
* Adjust cursor position
L4908 JSR L5E4A               ; Process display
 LDA L6E1C                    ; Get column limit
 PHA                          ; Save column limit
 LDA L6E1D                    ; Get row limit
 PHA                          ; Save row limit
 JSR L4934                    ; Adjust cursor
 PLA                          ; Restore row limit
 TAX                          ; Transfer to X
 PLA                          ; Restore column limit
 TAY                          ; Transfer to Y
 PHP
 BCC L4926                    ; Branch if successful
 STX L6E1D                    ; Store row limit
 STY L6E1C                    ; Store column limit
 JSR L5DC3                    ; Process error
L4926 PLP
 ROR $7673                    ; Rotate flag
 JSR L5E57                    ; Update display
 JSR L4F0F                    ; Update cursor
 ASL $7673                    ; Rotate flag
 RTS
* Increment cursor position
L4934 LDX #$01                ; Start at index 1 (row)
L4936 INC $95,X               ; Increment cursor position
 BNE L493C                    ; Branch if not zero
 SEC
 RTS
L493C LDA L6E1C,X             ; Get cursor limit
 CMP $95,X                    ; Compare with position
 BCS L4945                    ; Branch if >= position
 LDA $95,X                    ; Get cursor position
L4945 CMP L5022,X             ; Compare with maximum
 BCC L494D                    ; Branch if < maximum
 BEQ L494D                    ; Branch if equal
 RTS
L494D STA $95,X               ; Store cursor position
 STA $7673,X                  ; Store position
 DEX                          ; Decrement index
 BPL L4936                    ; Continue adjustment
 LDA $9C                      ; Get memory pointer low byte
 STA $7675                    ; Store pointer
 LDA |$009D                   ; Get memory pointer high byte
 STA $7676                    ; Store pointer
 INC |$0096                   ; Increment row
 LDA |$0096                   ; Get row
 ASL
 STA |$0096                   ; Store row
 LDA #$00                     ; Zero value
 ROL                          ; Rotate carry into A
 STA $67                      ; Store high byte
* Calculate memory address
L496F LSR |$0095              ; Shift column right
 BCC L4989                    ; Branch if bit clear
 CLC
 LDA $7675                    ; Get pointer low byte
 ADC |$0096                   ; Add row offset
 STA $7675                    ; Store updated pointer
 LDA $7676                    ; Get pointer high byte
 ADC $67                      ; Add high byte
 BCC L4986                    ; Branch if no carry
 RTS
L4986 STA $7676               ; Store updated pointer
L4989 ASL |$0096              ; Shift row left
 ROL $67                      ; Rotate carry into high byte
 LDA |$0095                   ; Get column
 BNE L496F                    ; Continue calculation if not zero
 LDA $7676                    ; Get pointer high byte
 CMP #$C0                     ; Compare with $C0
 BCC L499B                    ; Branch if < $C0
 RTS
L499B CMP $766E               ; Compare with memory limit
 BNE L49A6                    ; Branch if not equal
 LDA $7675                    ; Get pointer low byte
 CMP $766D                    ; Compare with memory limit
L49A6 BCC L49A9               ; Branch if < limit
 RTS
* Update memory pointers
L49A9 LDA $7675               ; Get pointer low byte
 STA $766F                    ; Store memory start
 LDA $7676                    ; Get pointer high byte
 STA $7670                    ; Store memory start
 JSR L48AD                    ; Set memory pointers
 LDA #$00                     ; Zero value
 STA $95                      ; Clear column
 STA |$0096                   ; Clear row
 JSR L5F4C                    ; Update cell
* Process cell
L49C2 JSR L4A99               ; Process cell
 BCC L49C8                    ; Branch if successful
 RTS
L49C8 LDA $71                 ; Get pointer low byte
 CLC
 ADC #$02                     ; Add 2
 STA $71                      ; Store updated pointer
 TAX                          ; Transfer to X
 LDA |$0072                   ; Get pointer high byte
* Disassembled region: $49D3-$57B3
 ADC #$00
 STA |$72
 CMP $6E21
 BNE L49E0
 CPX $6E20
L49E0 BCC L49C2
 LDX #$01
L49E4 LDA $7673,X
 STA $95,X
 LDA $6E20,X
 STA $71,X
 STA $67,X
 STA $7677,X
 LDA $7675,X
 STA $99,X
 STA $6E20,X
 DEX
 BPL L49E4
 JSR L48DC
L4A01 LDA |$95
 BEQ L4A58
 DEC |$95
L4A09 LDA |$96
 BEQ L4A4F
 DEC |$96
 LDA $99
 SEC
 SBC #$02
 STA $99
 LDA |$9A
 SBC #$00
 STA |$9A
 LDA |$96
 CMP $6E1D
 BCS L4A4C
 LDA |$95
 CMP $6E1C
 BCS L4A4C
 LDA $71
 SEC
 SBC #$02
 STA $71
 LDA |$72
 SBC #$00
 STA |$72
 LDY #$01
L4A41 LDA ($71),Y
 STA ($99),Y
 LDA #$00
 STA ($71),Y
 DEY
 BPL L4A41
L4A4C JMP L4A09
L4A4F LDA $7674
 STA |$96
 JMP L4A01
L4A58 LDX $7673
 LDY $7674
 JSR L4D7D
 CLC
 LDA $7675
 ADC #$07
 BCC L4A6C
 INC $7676
L4A6C AND #$F8
 SEC
 SBC $7677
 STA $67
 LDA $7676
 SBC $7678
 LDX #$03
L4A7C LSR
 ROR $67
 DEX
 BNE L4A7C
 STA |$68
 SEC
 LDA $6E2B
 SBC $67
 STA $6E2B
 LDA $6E2C
 SBC |$68
 STA $6E2C
 CLC
 RTS
L4A99 LDA $71
 STA $AC
 LDA |$72
 STA |$AD
 LDA #$00
 STA $7682
L4AA8 LDY #$00
 LDA ($AC),Y
 STA $6B
 INY
 LDA ($AC),Y
 STA |$6C
 BNE L4AB8
 CLC
 RTS
L4AB8 JSR L47A0
 LDA |$6C
 CMP $7670
 BNE L4AC8
 LDA $6B
 CMP $766F
L4AC8 BCS L4B42
 LDY #$07
L4ACC LDA ($6B),Y
 STA $7679,Y
 LDA #$01
 STA ($6B),Y
 DEY
 BPL L4ACC
 LDA $766B
 STA $7683
 LDA $766C
 STA $7684
 JSR L47C8
 BCC L4B12
 LDA $7683
 STA $6B
 LDA $7684
 STA |$6C
 JSR L47A0
 LDY #$07
L4AF9 LDA $7679,Y
 STA ($6B),Y
 DEY
 BPL L4AF9
 LDA $6E20
 STA $766F
 LDA $6E21
 STA $7670
 JSR L48AD
 SEC
 RTS
L4B12 LDY #$07
L4B14 LDA $7679,Y
 STA ($6B),Y
 DEY
 BPL L4B14
 JSR L4787
 LDA $766B
 PHA
 LDA $766C
 PHA
 LDA $7682
 BEQ L4B37
 STA |$6C
 LDA $7681
 STA $6B
 JSR L47A0
L4B37 LDY #$01
L4B39 PLA
 STA ($AC),Y
 STA $766B,Y
 DEY
 BPL L4B39
L4B42 LDA $766B
 STA $6B
 LDA $766C
 STA |$6C
 JSR L47A0
 LDA $6B
 STA $AC
 LDA |$6C
 STA |$AD
 LDA $766B
 STA $7681
 LDA $766C
 STA $7682
 JMP L4AA8
L4B69 JSR L5F6B
 BNE L4B7B
 LDA $6B
 AND #$0F
 STA $6E0A
 LDA #$F0
 STA $714C
 RTS
L4B7B LDX #$00
 STX $99
L4B7F LDY #$02
 LDX $99
L4B83 LDA ($6B),Y
 STA $714C,X
 INX
 CMP #$FF
 BEQ L4B92
 INY
 CPY #$08
 BCC L4B83
L4B92 STX $99
 JSR L4791
 LDA |$6C
 BNE L4B7F
 LDA $714C
 TAY
 AND #$0F
 STA $6E0A
 TYA
 AND #$F0
 STA $714C
 LDX $99
 CPX #$8C
 BCS L4BB6
 LDA #$FF
 STA $714C,X
L4BB6 JMP L5F6B
L4BB9 LDY #$8C
 LDA #$FF
L4BBD STA $714B,Y
 DEY
 BNE L4BBD
 LDA #$F0
 STA $714C
 RTS
L4BC9 JSR L2C68
 LDA $714C
 CMP #$10
 BNE L4BFB
 LDA $714D
 AND #$7F
 STA $70AC
 LDY #$00
L4BDD INY
 LDA $714C,Y
 BPL L4BDD
 LDX #$01
 CPY #$01
 BEQ L4BF7
L4BE9 LDA $714C,Y
 AND #$7F
 STA $70AC,X
 DEY
 INX
 CPY #$02
 BCS L4BE9
L4BF7 STX $6F2D
 RTS
L4BFB LDY #$01
L4BFD INY
 LDA $714B,Y
 BPL L4BFD
 STY $714B
L4C06 LDA $70A9
 LDX $9B
 INC $9B
 STA $6F2C,X
 LDA $714C,Y
 BMI L4C21
L4C15 JSR L2C90
 INY
 LDA $714C,Y
 BPL L4C15
 JMP L4C3E
L4C21 CMP #$FF
 BEQ L4C41
 LDX #$01
 CMP #$EF
 BNE L4C2F
 INX
 JMP L4C34
L4C2F ASL
 BMI L4C34
 LDX #$02
L4C34 LDA $714C,Y
 JSR L2C90
 INY
 DEX
 BNE L4C34
L4C3E JMP L4C06
L4C41 LDA #$00
 STA $70A9
 STA $9B
 RTS
L4C49 JSR L3B7D
L4C4C JSR L5F6B
 LDA |$72
 BNE L4C5C
 JSR L4908
 BCC L4C5A
 RTS
L4C5A BCC L4C4C
L4C5C JSR L4CC4
 JSR L4CD2
 PHP
 BCC L4CB7
 LDA |$72
 PHA
 LDA $71
 PHA
 JSR L4CC4
 PLA
 STA $71
 PLA
 STA |$72
 LDA $714C
 AND #$F0
 CMP #$00
 BEQ L4C8C
 CMP #$10
 BEQ L4C8C
 JSR L4CC4
 JSR L4BB9
 JMP L4CA9
L4C8C PHA
 JSR L034F
 JSR L2CF6
 PLA
 CMP #$00
 BNE L4C9E
 STA $714C
 JSR L2D3A
L4C9E JSR L4CD2
 BCC L4CA9
 JSR L4CC4
 JSR L4BB9
L4CA9 LDA $95
 STA $6E06
 LDA |$96
 STA $6E07
 JSR L5DC3
L4CB7 LDA $714C
 AND #$F0
 STA $714C
 JSR L39E6
 PLP
 RTS
L4CC4 LDY #$00
 TYA
 STA ($71),Y
 INY
 STA ($71),Y
L4CCC JSR L475C
 BCC L4CCC
 RTS
L4CD2 LDA $714C
 CMP #$F0
 PHP
 AND #$F0
 ORA $6E0A
 STA $714C
 LDA #$00
 TAY
 STA ($71),Y
 INY
 STA ($71),Y
 PLP
 BNE L4CF4
 LDA $714C
 LDY #$00
 STA ($71),Y
 CLC
 RTS
L4CF4 LDA $71
 STA $AC
 LDA |$72
 STA |$AD
 LDX #$00
 STX $99
L4D02 LDA $99
 PHA
 LDA $766B
 STA $7683
 LDA $766C
 STA $7684
 JSR L47C8
 PLA
 STA $99
 BCC L4D2C
 LDA $7683
 STA $6B
 LDA $7684
 STA |$6C
 JSR L47A0
 JSR L0DA9
 SEC
 RTS
L4D2C LDY #$02
L4D2E LDX $99
 LDA $714C,X
 CMP #$FF
 STA ($6B),Y
 BEQ L4D40
 INC $99
 INY
 CPY #$08
 BCC L4D2E
L4D40 LDA $766C
 PHA
 LDA $766B
 PHA
 LDA $AC
 STA $6B
 LDA |$AD
 STA |$6C
 JSR L47A0
 PLA
 LDY #$00
 STA ($6B),Y
 TAX
 INY
 PLA
 STA ($6B),Y
 STA |$6C
 STX $6B
 JSR L47A0
 LDA $766B
 STA $AC
 LDA $766C
 STA |$AD
 LDX $99
 LDA $714C,X
 CMP #$FF
 BNE L4D02
 CLC
 RTS
L4D7D STX $6E1C
L4D80 STY $6E1D
 TYA
 ASL
 STA $99
 CLC
 LDA $6D
 ADC $6E1C
 STA $6F
 PHA
 LDA |$6E
 ADC #$00
 STA |$70
 TAX
 PLA
 CLC
 ADC $6E1C
 STA $6E1E
 TAY
 TXA
 ADC #$00
 STA $6E1F
 TAX
 TYA
 LDY #$00
L4DAC STA ($6D),Y
 ADC $99
 PHA
 TXA
 STA ($6F),Y
 ADC #$00
 TAX
 PLA
 INY
 CPY $6E1C
 BCC L4DAC
 RTS
 LDA #$00
 STA $7685
 STA $7686
 LDA $69
 STA $6B
 LDA |$6A
 STA |$6C
 JSR L47A0
L4DD4 LDA |$6C
 BEQ L4DE1
 JSR L4E31
 JSR L4791
 BNE L4DD4
L4DE1 LDA $7671
 STA $AE
 LDA $7672
 STA |$AF
L4DEC SEC
 LDA $AE
 SBC #$08
 STA $AE
 LDA |$AF
 SBC #$00
 STA |$AF
 LDA |$AF
 CMP $7670
 BNE L4E08
 LDA $AE
 CMP $766F
L4E08 BCC L4E18
 LDY #$00
 LDA ($B0),Y
 AND #$01
 BEQ L4E15
 JSR L4E31
L4E15 JMP L4DEC
L4E18 LDA $7686
 CMP $6E2C
 BNE L4E26
 LDA $7685
 CMP $6E2B
L4E26 BNE L4E29
 RTS
L4E29 BCS L4E2E
 JSR L5DBE
L4E2E JSR L5DBE
L4E31 INC $7685
 BNE L4E39
 INC $7686
L4E39 RTS
 LDA $AE
 AND #$F8
 STA $B0
 LDA |$AF
 JSR L47B4
 STA |$B1
 RTS
L4E4A JSR L63B9
 DB $05,$7D,$4E,$1B,$6E,$4E,$FD,$0D,$7B,$4E,$80,$7B,$4E,$FF,$20
 DB $57
 ASL $E9AD
 PLA
 CMP #$20
 BCC L4E6C
 CMP #$7F
 BCS L4E6C
 JSR L28ED
L4E6C JMP L4E4A
 JSR L297C
 BCC L4E79
 JSR L2A87
 SEC
 RTS
L4E79 JMP L4E4A
 CLC
 RTS
 LDA #$04
 JSR L2892
 JSR L0B97
 RTS
L4E87 JSR L4E4A
 BCC L4E8D
 RTS
L4E8D JSR L63B9
 DB $FD,$0D,$9D,$4E,$FF,$20
 DB $C3
 EOR L5720,X
 ASL $874C
 LSR $6018
L4EA0 LDA #$FF
L4EA2 STA $7689
 RTS
L4EA6 LDA #$FF
L4EA8 STA $7688
 RTS
L4EAC LDA #$FF
 STA $7687
 RTS
L4EB2 LDA $7687
 JMP L4EC0
L4EB8 JSR L5DD2
 CMP $7687
 BEQ L4F0F
L4EC0 STA $7687
 LDA $6E12
 PHA
 LDA #$01
 JSR L2892
 LDX $7689
 CPX #$FF
 DB $F0,$10
 LDY L507C,X
 LDA L5026,X
 TAX
 JSR L2919
 JSR L2905
 DB $3A
 JSR LAE80
 DEY
 ROR $E0,X
 DB $FF
 DB $F0,$10
 LDY L507C,X
 LDA L5026,X
 TAX
 JSR L2919
 JSR L2905
 DB $3A
 JSR LAE80
 DB $87
 ROR $E0,X
 DB $FF
 BEQ L4F0B
 LDY L507C,X
 LDA L5026,X
 TAX
 JSR L2919
L4F0B PLA
 JSR L286F
L4F0F LDA $6E2B
 TAX
 ASL
 LDA $6E2C
 ROL
 BNE L4F31
 CPX #$12
 BCS L4F31
 LDY #$26
L4F20 LDA #$20
 JSR L2A42
 LDX #$27
 LDA #$4D
 LDY #$01
 JSR L0A8B
 JMP L4F4C
L4F31 LDX #$00
L4F33 CMP #$0A
 BCC L4F3C
 SBC #$0A
 INX
 BNE L4F33
L4F3C PHA
 TXA
 ORA #$30
 LDY #$26
 JSR L2A42
 PLA
 ORA #$30
 INY
 JSR L2A42
L4F4C RTS
L4F4D
 STA $7619
 JSR L1BFE
 LDX $6E0B
 LDA #$00
 CPX #$43
 BNE L4F5E
 LDA #$01
L4F5E STA $761A
 TAX
 EOR #$01
 STA $761B
 LDA #$00
 STA $95,X
L4F6B LDX $761B
 LDA #$00
 STA $95,X
L4F72 JSR L0E0C
 JSR L5F6B
 BEQ L4FA5
 LDY #$02
 LDA ($6B),Y
 AND #$F0
 CMP #$00
 BNE L4FA5
 JSR L5E4A
 BIT $7619
 BPL L4F8F
 JSR L5822
L4F8F BIT $7619
 BVC L4FA2
 JSR L43C7
 BCC L4FA2
 JSR L5E57
 JSR L5DC3
 JMP L5E0E
L4FA2 JSR L5E57
L4FA5 LDX $761B
 INC $95,X
 LDA $95,X
 CMP $6E1C,X
 BCC L4F72
 LDX $761A
 INC $95,X
 LDA $95,X
 CMP $6E1C,X
 BCC L4F6B
 JMP L5E0E
L4FC0 LDA $7588
 CMP #$70
 BCC L4FCB
 LDA #$00
 CLC
 RTS
L4FCB LDA $758C
 CLC
 ADC #$20
 CMP #$40
 BCC L4FDF
 JSR L1BE0
 LDA #$72
 STA $7588
 LDA #$00
L4FDF BIT $758B
 BPL L4FE6
 ORA #$40
L4FE6 RTS
L4FE7 AND #$7F
 STA $758B
 ASL $758B
 AND #$3F
 CLC
 ADC #$E0
 STA $758C
 RTS
 LDA $A35D,X
 ASL |$FF,X
 DB $FC
 BRK
 DB $43
 ORA $1DE2,X
 CMP $A41E
 DB $1F
L5008 DB $03
 AND $FE
 BRK
 SBC $3E00,X
 DB $22
 DB $5A
 DB $22
 SEI
 DB $22
 DB $47
 DB $22
 DB $63
 DB $22
 DB $04
 DB $22
 DB $82
 ROL $82FF
 DB $FF
 STA ($82,X)
 DB $FF
L5022 DB $FF
 RTI
L5024 PHA
 LSR $D2,X
 DB $D3
 CMP $F0EA,Y
 ORA #$1A
 JSR L2D26
 DB $3F
 ADC ($79,X)
 DB $9C
 LDY $CBB9
 DB $D7
 SBC #$F9
 DB $03
 DB $1C
 BIT $4036
 JMP L6159
 DB $6B
 DB $7B
 TXA
 STX $B0,Y
 CLV
 CMP $CA
 CMP ($D8),Y
 DB $DF
 DB $E3
 DB $F2
 DB $02
 CLC
 ASL $3624,X
 DB $5B
 DB $63
 DB $6B
 ADC ($8B),Y
 LDX $B9
 CMP #$D3
 HEX 4B4F5A1CED135ECDDDB1D09F262F4CDF
 HEX EBC03740833EA5AEB78199D0BFE13D
L507C
 HEX 50505050505151515151515151515151
 HEX 51515151525252525252525252525252
 HEX 52525252525252525253535353535353
 HEX 53535353535353
L50B3
 HEX 03030341404141404022222526262626
 HEX 2623242423262121212222
L50CE
 HEX 4141
L50D0
 HEX 4142
 DB $80
L50D3
 ASC 'Label'
 DB $80
 ASC 'Label: Repeating'
 DB $80
 ASC 'Value'
 DB $80
 ASC 'Command: BCDEFGIMPRSTVW-'
 DB $80
 ASC 'Label: Repeating'
 DB $80
 ASC 'Label'
 DB $80
 ASC 'Value'
 DB $80
 ASC '[Edit]'
 DB $80
 ASC 'Go to: Coordinate'
 DB $80
 ASC 'Replicate:'
L5149
 ASC ' Source rang'
L5155
 ASC 'e or RETURN'
 DB $80
 ASC 'Replicate: Target range'
 DB $80
L5179
 ASC 'Replicate: N=No change, R=Relative'
 DB $80
 ASC 'Global: C O R F'
 DB $80
 ASC 'Column width'
 DB $80
 ASC 'Reeval Order: R C'
 DB $80
 ASC 'Recalc: A M'
 DB $80
 ASC 'Window: H V 1 S U'
 DB $80
 ASC 'Titles: H V B N'
 DB $80
 ASC 'Init Disk'
 DB $80
 ASC 'Type RETURN. Erases disk'
 DB $80
 ASC 'Data'
L5220
 ASC ': Save Load'
 DB $80
 ASC 'Data load'
 DB $80
 ASC 'Data save'
 DB $80
 ASC 'Lower right'
 DB $80
 ASC 'File to Load'
 DB $80
 ASC 'Loading'
 DB $80
 ASC 'Loading *'
 DB $80
 ASC 'File for Saving'
 DB $80
 ASC 'File '
L5280
 ASC 'to Delete'
 DB $80
 ASC 'Delete File'
 DB $80
 ASC 'File exists. Y to replace'
 DB $80
 ASC 'Storage'
 DB $80
 ASC 'L S D I Q # '
 DB $80
 ASC 'Quit'
 DB $80
 ASC 'Slot #'
 DB $80
 ASC 'Insert'
 DB $80
 ASC 'Delete'
 DB $80
 ASC 'R C'
 DB $80
 ASC 'R, C or RETURN'
 DB $80
 ASC 'Move: From...To'
 DB $80
 ASC 'Format: D G I L R $ *'
 DB $80
L5318
 ASC 'Blank'
 DB $80
 ASC 'Cl'
L5320
 ASC 'ear'
 DB $80
 ASC 'Type Y to confirm'
 DB $80
L5336
 ASC '(C) 1979,1981 Software Arts, Inc.   '
 DB $80
 ASC 'Reading'
 DB $80
 ASC 'Writing'
 DB $80
 ASC 'Print'
 DB $80
 ASC 'Lower right, "setup, -, &'
 DB $80
 ASC 'File, Printer, # (of slot)'
 DB $80
 ASC 'RETURN to continue'
 DB $80
 ASC 'setup or RETURN'
 DB $80
 ASC 'File name'
 DB $80
 ASC 'X'
 DB $80
L53D5
 DB $2B,$2D,$28,$00,$2B,$2D,$2A,$2F,$5E,$29,$2C,$3C,$3C,$3E,$3E,$3C,$3D
L53E6
 DCI 'NA'
 DCI 'ERROR'
 DCI 'SUM'
 DCI 'NPV'
 DCI 'MIN'
 DCI 'MAX'
 DCI 'LOOKUP'
 DCI 'COUNT'
 DCI 'AVERAGE'
 DCI 'INT'
 DCI 'ABS'
 DCI 'SIN'
 DCI 'COS'
 DCI 'TAN'
 DCI 'ASIN'
 DCI 'ACOS'
 DCI 'ATAN'
 DCI 'LOG10'
 DCI 'LN'
 DCI 'EXP'
 DCI 'PI'
 DCI 'SQRT'
 DCI 'TRUE'
 DCI 'FALSE'
 DCI 'NOT'
 DCI 'ISNA'
 DCI 'ISERROR'
 DCI 'AND'
 DCI 'OR'
 DCI 'IF'
 DCI 'CHOOSE'
 HEX FF
 DB $80
 DB $80
 DB $80
 DB $80
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
L546C BRK
 BRK
 DB $80
 DB $80
 DB $80
 DB $80
 DB $80
 DB $80
 DB $80
 LDY #$A0
 LDY #$A0
 LDY #$A0
 LDY #$A0
 LDY #$A0
 LDY #$00
L5481 LDY #$00
 BRK
 LDY #$A0
 LDY #$80
 DB $80
 DB $80
 DB $80
 JSR L5520
 SEC
 ROR $7627
 LDA #$28
 JSR L4EB8
 JSR L2A87
 JSR L4713
 BCC L54A0
 RTS
L54A0 LDA $760F
 STA $761C
 EOR #$01
 STA $761D
 LDA $760D
 STA $95
 LDA $760E
 STA $96
 JSR L48F8
 BCC L54BB
 RTS
L54BB LDA #$FF
 LDX $761C
 BIT $7615
 BPL L54CA
 LDA #$01
 JMP L54CD
L54CA DEC $760D,X
L54CD STA $7624
 LDA $760B,X
 STA $7622
 LDA $760D,X
 STA $7623
 JMP L5571
 LDA #$25
 JSR L54EF
 BCC L54E7
 RTS
L54E7 LDA #$FF
 STA $7625
 JMP L555C
L54EF JSR L4EA8
 JSR L5520
 LDA #$26
 JSR L63B6
 DB $43
 DB $0F
 EOR $52,X
 DB $13
 EOR $FE,X
L5501 LDA #$27
 JSR L63B6
 DB $43
 DB $0F
 EOR $52,X
 DB $13
 EOR $0D,X
 DB $13
 EOR $FE,X
 LDA #$01
 BNE L5516
 LDA #$00
L5516 STA $761C
 EOR #$01
 STA $761D
 CLC
 RTS
L5520 LSR $7625
 LSR $7626
 LSR $7627
 RTS
 LSR $7625
 LDA #$24
 JSR L54EF
 BCC L5535
 RTS
L5535 LDX $761C
 LDA $6E06,X
 CMP $6E1C,X
 BCC L5541
 RTS
L5541 LDA $6E1C
 STA $95
 LDA $6E1D
 STA $96
 LDX $761D
 DEC $95,X
 JSR L4908
 BCC L5556
 RTS
L5556 SEC
 ROR $7626
 LDA #$01
L555C STA $7624
 LDX $761C
 LDA $6E06,X
 STA $7622
 LDA $6E1C,X
 STA $7623
 DEC $7623
L5571 LDX $761D
 LDA #$00
 STA $95,X
L5578 JSR L0E0C
 SEC
 LDA $7623
 SBC $7622
 STA $768A
 INC $768A
 BNE L558D
 JMP L5E0E
L558D LDX $761C
 BIT $7624
 BPL L559B
 LDA $7622
 JMP L559E
L559B LDA $7623
L559E STA $95,X
 JSR L5F6B
 LDA $72
 BNE L55AA
 JMP L5E0E
L55AA BIT $7625
 BPL L55B2
 JSR L4CC4
L55B2 LDY #$01
L55B4 LDA ($71),Y
 BIT $7625
 BPL L55BF
 LDA #$00
 STA ($71),Y
L55BF STA $7620,Y
 LDA $71,Y
 STA $761E,Y
 DEY
 BPL L55B4
L55CB JSR L0E0C
 JSR L5F4C
 LDA $761E
 STA $67
 LDA $761F
 STA $68
 LDY #$01
L55DD LDA ($71),Y
 STA ($67),Y
 LDA $7620,Y
 STA ($71),Y
 DEY
 BPL L55DD
 LDA $71
 STA $761E
 LDA $72
 STA $761F
 LDX $761C
 SEC
 LDA $95,X
 SBC $7624
 STA $95,X
 DEC $768A
 BNE L55CB
 LDX $761D
 INC $95,X
 LDA $95,X
 CMP $6E1C,X
 BCS L5612
 JMP L5578
L5612 LDA $6E0E
 PHA
 SEC
 ROR $6E0E
 LDA #$80
 BIT $7626
 BMI L5628
 BIT $6E0C
 BMI L5628
 ORA #$40
L5628 JSR L4F4D
 PLA
 STA $6E0E
 JSR L3B7D
 JMP L3986
 LDA #$0A
 JSR L4EB8
 JSR L5643
 BCS L5642
 JSR L43A6
L5642 RTS
L5643 JSR L2A87
 JSR L4713
 BCC L564C
 RTS
L564C JSR L2905
 DB $3A
 JSR LA980
 DB $0B
 JSR L4EB8
 LDA $760B
 STA $7616
 LDA $760C
 STA $7617
 LDX $760F
 STX $7618
 LDA $760D,X
 STA $7612
 JSR L4696
 BCC L5675
 RTS
L5675 LDA $760D
 STA $95
 LDA $760E
 STA $96
 JSR L48F8
 BCC L5685
 RTS
L5685 JSR L56AD
 BCC L568C
 CLC
 RTS
L568C LDX $7618
 INC $760B,X
 INC $760D,X
 LDA $760D,X
 CMP L5022,X
 BNE L56A0
 DEC $760D,X
L56A0 LDA $7616,X
 INC $7616,X
 CMP $7612
 BCC L5685
 CLC
 RTS
L56AD JSR L2A87
 LDA $7616
 STA $95
 LDA $7617
 STA $96
 JSR L3AE5
 JSR L2905
 DB $3A
 JSR LAD80
 DB $0B
 ROR $85,X
 STA $AD,X
 DB $0C
 ROR $85,X
 STX $20,Y
 SBC $3A
 JSR L2905
 ROL $2E2E
 DB $80
 LDA $760D
 STA $95
 LDA $760E
 STA $96
 JSR L3AE5
 JSR L2905
 DB $3A
 JSR L2080
 DB $5B
 ASL $16AD
 ROR $85,X
 STA $AD,X
 DB $17
 ROR $85,X
 STX $20,Y
 ADC #$4B
 LDA $714C
 STA $7611
 BMI L5708
 JSR L571F
 JMP L5714
L5708 LDY #$7E
L570A LDA $714C,Y
 STA $70AC,Y
 DEY
 BPL L570A
 CLC
L5714 PHP
 JSR L39FD
 PLP
 BCC L571C
 RTS
L571C JMP L578D
L571F
 JSR L3B7D
 JSR L3B39
 LDA #$00
 LDY #$7F
L5729 STA $7029,Y
 DEY
 BNE L5729
 JSR L3F93
 LDA #$00
 STA $9B
 LDA $6E2D
 STA $6FAB
 SEC
 ROR $6E24
 SEC
 ROR $6E25
L5744 JSR L2CB7
 CMP #$FF
 BEQ L578B
 AND #$C0
 CMP #$80
 BNE L5784
 JSR L0F32
 SEC
 ROR $6E23
 JSR L3FA2
 JSR L0E5B
L575E LDA #$0C
 JSR L63B6
 LSR L5778
 DB $52
 DB $72
 DB $57
 DB $1B
 DB $BB
 EOR $20FF,X
 LDX $5D,Y
 JMP L575E
 LDX $9B
 SEC
 ROR $702A,X
 LSR $6E23
 LDX $9B
 LDA $6FAB,X
 JSR L2AB8
L5784 JSR L3FA2
 INC $9B
 BNE L5744
L578B CLC
 RTS
L578D LDX #$01
L578F LDA $760B,X
 STA $95,X
 CMP L5022,X
 BCC L579A
 RTS
L579A SEC
 SBC $7616,X
 STA $7613,X
 DEX
 BPL L578F
 BIT $7611
 BMI L57B4
 LDA #$00
 STA $7629
 STA $762A
 JSR L57FC


* Initialize cell range processing
L57B4 LDA #$00                ; Zero value
 STA $7613                    ; Clear column counter
 STA $7614                    ; Clear row counter
 LDX $760F                    ; Get primary index
 LDA #$01                     ; Value 1
 STA $7613,X                  ; Set counter
* Process cell range
L57C4 JSR L0E0C               ; Check keyboard
 BIT $7611                    ; Check flag
 BMI L57D8                    ; Branch if negative
 JSR L2CD2                    ; Process cell
 BCC L57D2                    ; Branch if successful
 RTS
L57D2 JSR L57FC               ; Update cell
 JMP L57EC                    ; Jump ahead
L57D8 JSR L4BB9               ; Update cell
 LDY #$7E                     ; Maximum index
L57DD LDA $70AC,Y             ; Get cell data
 STA $714C,Y                  ; Store in buffer
 DEY
 BPL L57DD                    ; Continue copying
 JSR L4C49                    ; Update display
 BCC L57EC                    ; Branch if successful
 RTS
* Move to next cell in range
L57EC LDX $760F               ; Get primary index
 INC $95,X                    ; Increment position
 LDA $95,X                    ; Get position
 CMP $760D,X                  ; Compare with limit
 BCC L57C4                    ; Continue if < limit
 BEQ L57C4                    ; Continue if equal
 CLC
 RTS
* Update cell counters
L57FC LDX #$01                ; Start at index 1
L57FE CLC
 LDA $7613,X                  ; Get counter
 ADC $7629,X                  ; Add to total
 STA $7629,X                  ; Store updated total
 DEX                          ; Decrement index
 BPL L57FE                    ; Continue updating
 JSR L5E4A                    ; Process display
 LDA $7616                    ; Get column
 STA $95                      ; Set column position
 LDA $7617                    ; Get row
 STA $96                      ; Set row position
 JSR L4B69                    ; Get cell data
 JSR L4BC9                    ; Process value
 JSR L5E57                    ; Update display
 RTS
* Update cell display
L5822 JSR L4B69               ; Get cell data
 LDA $714C                    ; Get cell type
 BMI L582D                    ; Branch if negative
 JSR L5833                    ; Process cell
L582D JSR L0E0C               ; Check keyboard
 JMP L4C49                    ; Jump to display update
* Process cell value
L5833 JSR L4BC9               ; Process value
 JSR L5E4A                    ; Process display
L5839 JSR L2CB7               ; Get cell type
 CMP #$FF                     ; Compare with end marker
 BEQ L58B2                    ; Branch if equal
 AND #$C0                     ; Mask to high bits
 CMP #$80                     ; Compare with $80
 BNE L58AD                    ; Branch if not equal
 JSR L5EDA                    ; Process string
 LDX $761C                    ; Get column parameter
 LDA $95,X                    ; Get position
 CMP $7622                    ; Compare with limit
 BCC L58AD                    ; Branch if < limit
 BNE L5874                    ; Branch if not equal
 BIT $7624                    ; Check flag
 BPL L5874                    ; Branch if not set
 BIT $7625                    ; Check flag
 BPL L586E                    ; Branch if not set
 JSR L2CB7                    ; Get cell type
 LDA #$C1                     ; Error code
 STA $70AC,X                  ; Store error code
 LDA #$F1                     ; Error code
 STA $70AD,X                  ; Store error code
 BNE L58AD                    ; Jump ahead
L586E LDA $7623               ; Get parameter
 JMP L5899                    ; Jump ahead
L5874 CMP $7623               ; Compare with parameter
 BCC L5880                    ; Branch if less
 BEQ L5880                    ; Branch if equal
 BIT $7627                    ; Check flag
 BMI L58AD                    ; Branch if negative
L5880 CMP $7623               ; Compare with parameter
 BNE L5895                    ; Branch if not equal
 BIT $7624                    ; Check flag
 BMI L5895                    ; Branch if negative
 BIT $7626                    ; Check flag
 BMI L5892                    ; Branch if negative
 LDA $7622                    ; Get parameter
L5892 JMP L5899               ; Jump to position update
L5895 CLC
 ADC $7624                    ; Add parameter
L5899 STA $95,X               ; Store position
 LDA $95                      ; Get column position
 STA $70AA                    ; Store position
 LDA $96                      ; Get row position
 STA $70AB                    ; Store position
 LDY $9B                      ; Get buffer index
 LDX L6F2C,Y                  ; Get position
 JSR L5EFF                    ; Process input
L58AD INC $9B                 ; Increment buffer index
 JMP L5839                    ; Continue processing
* Update display
L58B2 JSR L5E57               ; Update display
 JMP L2D3A                    ; Jump to display handler
 LDA #$30
 JSR L4EA8
 LDA #$32
 JSR L63B6
 DB $46
 DB $E2
 DB $58
 DB $44
 DB $E2
 DB $58
 DB $50
 DB $D4
 DB $58
 DB $0D
 DB $D4
 DB $58
 DB $82
 DB $DA
 DB $58
 DB $FF
 JMP L5941
 JSR L36E0
 JMP L58E8
 LDX #$33
 JSR L36F2
 JMP L58E8
 LDX #$35
 JSR L370C
L58E8 BCC L58ED               ; Branch if successful
 JMP L37A2                    ; Jump to error handler
L58ED JSR L2AB2               ; Set cursor position
 JSR L38C5                    ; Initialize output
* Save command processing
L58F3 LDA #$31                ; Command count
 JSR L63B6                    ; Call command handler
 DB $22                       ; Command table
 DB $53                       ; Command table entry
 DB $59                       ; Command table entry
 DB $2D                       ; Command table entry
 DB $F2                       ; Command table entry
 DB $59                       ; Command table entry
 DB $26                       ; Command table entry
 DB $00                       ; Command table entry
 DB $5A                       ; Command table entry
 DB $FF                       ; End of table marker
 JSR L5A12                    ; Process command
 BCC L590A                    ; Branch if successful
 JMP L5941                    ; Jump to error handler
L590A LDA #$06                ; Parameter
 JSR L2892                    ; Set parameter
* Save spreadsheet
L590F LDA $760D               ; Get column limit
 CMP $95                      ; Compare with position
 BCC L593E                    ; Branch if less
 LDA L6E07                    ; Get row height
 STA $96                      ; Set row position
L591B JSR L59E6               ; Check for abort
 BCC L5921                    ; Branch if not aborted
 RTS
L5921 LDA $760E               ; Get row limit
 CMP $96                      ; Compare with position
 BCC L5935                    ; Branch if less
 JSR L5F6B                    ; Get cell reference
 JSR L29D3                    ; Process result
 JSR L3A3E                    ; Update cursor
 INC $96                      ; Increment row
 BNE L591B                    ; Continue row
L5935 JSR L2905               ; Output string
 ASC 0D
 DB $80
 INC $95                      ; Increment column
 BNE L590F                    ; Continue column
L593E JMP L594A               ; Jump to cleanup
* Error handling
L5941 JSR L594A               ; Clean up
 JSR L0E57                    ; Get input
 JMP L5DC3                    ; Jump to error handler
* Command cleanup
L594A LDA #$04                ; Parameter
 JSR L2892                    ; Set parameter
 JSR L5CEA                    ; Clean up
 SEC
 RTS
 LDA #$34
 JSR L4EB8
 JSR L2AB2
 JSR L4E4A
 BIT L68F1
 BPL L5967
 JMP L594A
L5967 JSR L0E57               ; Get input
 LDX #$00                     ; Zero index
 STX $768B                    ; Clear buffer index
* Process print output
L596F JSR L5985               ; Get character
 BCS L597A                    ; Branch if end
 JSR L383A                    ; Output character
 JMP L596F                    ; Continue output
L597A JSR L3968               ; Update display
 LDA #$30                     ; Command code
 JSR L4EA8                    ; Set command
 JMP L58F3                    ; Jump to save command
* Get character from buffer
L5985 JSR L59D3               ; Get character
 CMP #$5E                     ; Compare with '^'
 BNE L59B2                    ; Branch if not equal
 JSR L59D3                    ; Get next character
 AND #$7F                     ; Mask high bit
 CMP #$61                     ; Compare with 'a'
 BCC L5997                    ; Branch if < 'a'
 AND #$DF                     ; Convert to uppercase
L5997 JSR L6498               ; Process character
 DB $43                       ; Command table
 DB $B4                       ; Command table entry
 DB $59                       ; Command table entry
 DB $48                       ; Command table entry
 DB $C3                       ; Command table entry
 DB $59                       ; Command table entry
 DB $4C                       ; Command table entry
 DB $BA                       ; Command table entry
 DB $59                       ; Command table entry
 DB $52                       ; Command table entry
 DB $BD                       ; Command table entry
 DB $59                       ; Command table entry
 DB $45                       ; Command table entry
 DB $C0                       ; Command table entry
 DB $59                       ; Command table entry
 DB $5E                       ; Command table entry
 DB $B9                       ; Command table entry
 DB $59                       ; Command table entry
 DB $80                       ; End of table marker
 DEC $768B                    ; Decrement buffer index
 LDA #$5E                     ; '^' character
L59B2 CLC
 RTS
 JSR L59D3
 AND #$1F
 RTS
 LDA #$0A
 RTS
 LDA #$0D
 RTS
 LDA #$1B
 RTS
 JSR L59D3
 STA $768C
 JSR L59D3
 TAX
 LDY $768C
 JMP L64D8
* Get character from buffer
L59D3 LDX $768B               ; Get buffer index
 CPX L6E2D                    ; Compare with buffer length
 BNE L59DE                    ; Branch if not equal
 PLA                          ; Pop return address
 PLA                          ; Pop return address
 RTS
L59DE INC $768B               ; Increment buffer index
 LDA L6E2E,X                  ; Get character from buffer
 CLC
 RTS
* Check for abort
L59E6 JSR L0E0C               ; Check keyboard
 BIT L68F1                    ; Check abort flag
 BPL L59F1                    ; Branch if not set
 JMP L594A                    ; Jump to cleanup
L59F1 CLC
 RTS
 JSR L08B9
 JSR L1953
 PHP
 JSR L08BD
 PLP
 JMP L58F3
 JSR L08B9
 JSR L1957
 PHP
 JSR L08BD
 PLP
 JMP L58F3
* Set command
L5A0F JSR L4EB8               ; Set command
* Process command (continued)
L5A12 JSR L45A6               ; Load file
 BCC L5A18                    ; Branch if successful
 RTS
L5A18 LDA $70AA               ; Get column position
 STA $760D                    ; Store column limit
 LDA $70AB                    ; Get row position
 STA $760E                    ; Store row limit
 JSR L5E2F                    ; Compare strings
 LDX #$01                     ; Start at index 1
L5A29 LDA $760D,X             ; Get limit
 CMP $95,X                    ; Compare with position
 BCS L5A32                    ; Branch if >= position
 SEC
 RTS
L5A32 DEX                     ; Decrement index
 BPL L5A29                    ; Continue checking
 CLC
 RTS
 JSR L0881
 JSR L08E6
 JSR L5AF0
 CLD
 JSR L0D89
 JSR L08B9
 JSR L10AF
 PHP
 JSR L08BD
 PLP
 JSR L5A55
 JMP L5AD6
* Initialize memory
L5A55 JSR L08B9               ; Save state
 JSR L1098                    ; Initialize memory
 PHP
 JSR L08BD                    ; Restore state
 PLP
 JSR L08F0                    ; Clear display
 LDX #$33                     ; Initialize 52 bytes
 LDA #$00                     ; Zero value
L5A67 STA $67,X               ; Clear memory
 DEX                          ; Decrement index
 BPL L5A67                    ; Continue clearing
 LDA #$DF                     ; Memory pointer low byte
 STA $67                      ; Store pointer
 LDA #$6D                     ; Memory pointer high byte
 STA $68                      ; Store pointer
 LDA #$2D                     ; Memory pointer low byte
 STA $99                      ; Store pointer
 LDA #$6E                     ; Memory pointer high byte
 STA $9A                      ; Store pointer
 JSR L48DC                    ; Clear memory block
 LDY #$00                     ; Zero index
 LDA #$00                     ; Zero value
L5A83 STA ($9C),Y             ; Clear memory
 INY
 BNE L5A83                    ; Continue clearing
 JSR L4BB9                    ; Update cell
 LDA $9C                      ; Get pointer low byte
 STA $6D                      ; Store pointer
 LDA $9D                      ; Get pointer high byte
 STA $6E                      ; Store pointer
 LDX #$01                     ; Value 1
 LDY #$01                     ; Value 1
 JSR L4D7D                    ; Process memory
 LDY L6E1C                    ; Get column limit
 DEY                          ; Decrement limit
 CLC
 LDA $99                      ; Get pointer low byte
 ADC ($6D),Y                  ; Add offset
 STA L6E20                    ; Store memory size
 TAX                          ; Transfer to X
 LDA ($6F),Y                  ; Get high byte
 ADC #$00                     ; Add carry
 STA L6E21                    ; Store memory size
 JSR L4855                    ; Initialize memory
 BCC L5AB8                    ; Branch if successful
L5AB3 JSR L5DC3               ; Process error
 BCS L5AB3                    ; Continue if error
L5AB8 JSR L5F4C               ; Update cell
 LDA #$00                     ; Zero value
 TAY                          ; Zero index
 STA ($71),Y                  ; Clear cell type
 INY
 STA ($71),Y                  ; Clear cell value
 LDA #$09                     ; Command code
 JSR L60EC                    ; Process command
 LDA #$43                     ; 'C' character
 STA L6E0B                    ; Set column mode
 LDA #$01                     ; Value 1
 STA L6E06                    ; Set column width
 STA L6E07                    ; Set row height
 RTS
* Main program loop
L5AD6 CLD
 JSR L5ADD                    ; Update display
 JMP L3044                    ; Jump to command loop
L5ADD JSR L0D89               ; Initialize display
 JMP L3968                    ; Jump to display update
* Restart program
L5AE3 CLD
 JSR L5ADD                    ; Update display
L5AE7 JSR L0DF0               ; Clear input flag
 JSR L5B43                    ; Process command
 JMP L5AE7                    ; Continue loop
* Detect memory size
L5AF0 LDA #$A8                ; Memory pointer low byte
 STA $9C                      ; Store pointer
 LDA #$76                     ; Memory pointer high byte
 STA $9D                      ; Store pointer
 JSR L08C3                    ; Switch memory bank
 LDA #$00                     ; Zero value
 AND #$F8                     ; Align to 8-byte boundary
 STA $9E                      ; Store pointer
 LDA #$76                     ; Memory pointer high byte
 STA $9F                      ; Store pointer
L5B05 LDY $9F                 ; Get pointer high byte
 INY                          ; Increment high byte
 BEQ L5B26                    ; Branch if wrapped to zero
 CPY #$C0                     ; Compare with $C0
 BNE L5B10                    ; Branch if not equal
 LDY #$D0                     ; Skip I/O area
L5B10 STY $9F                 ; Store updated pointer
 LDY #$00                     ; Zero index
 LDA ($9E),Y                  ; Get memory value
 EOR #$FF                     ; Invert bits
 STA ($9E),Y                  ; Store inverted value
 CMP ($9E),Y                  ; Compare with read back
 BNE L5B26                    ; Branch if not equal (no RAM)
 EOR #$FF                     ; Restore original value
 STA ($9E),Y                  ; Store original value
 CMP ($9E),Y                  ; Compare with read back
 BEQ L5B05                    ; Continue memory test if equal
L5B26 LDA $9F                 ; Get pointer high byte
 CMP #$D0                     ; Compare with $D0
 BNE L5B30                    ; Branch if not equal
 LDA #$C0                     ; Value $C0
 STA $9F                      ; Store pointer
L5B30 CMP #$FF                ; Compare with $FF
 BNE L5B42                    ; Branch if not equal
 LDA #$F8                     ; Value $F8
 STA $9E                      ; Store pointer
 LDA #$E3                     ; Reset vector low byte
 STA RESETV                   ; Store reset vector
 LDA #$5A                     ; Reset vector high byte
 STA RESETV+1                 ; Store reset vector
L5B42 RTS
* Process command
L5B43 LDA #$21                ; Command count
 LDX #$20                     ; Parameter
 JSR L63B0                    ; Call command handler
 DB $53                       ; Command table
 DB $07                       ; Command table entry
 DB $5C                       ; Command table entry
 DB $44                       ; Command table entry
 DB $77                       ; Command table entry
 DB $5B                       ; Command table entry
 DB $49                       ; Command table entry
 DB $7B                       ; Command table entry
 DB $36                       ; Command table entry
 DB $51                       ; Command table entry
 DB $BE                       ; Command table entry
 DB $5B                       ; Command table entry
 DB $FE                       ; End of table marker
 LDA #$FF                     ; Value $FF
 STA L6E16                    ; Set window parameter
 LDA #$21                     ; Command count
 LDA #$21                     ; Command count
 LDX #$20                     ; Parameter
 JSR L63B0                    ; Call command handler
 DB $4C                       ; Command table
 DB $A0                       ; Command table entry
 DB $5D                       ; Command table entry
 DB $53                       ; Command table entry
 DB $07                       ; Command table entry
 DB $5C                       ; Command table entry
 DB $44                       ; Command table entry
 DB $77                       ; Command table entry
 DB $5B                       ; Command table entry
 DB $49                       ; Command table entry
 DB $7B                       ; Command table entry
 DB $36                       ; Command table entry
 DB $23                       ; Command table entry
 DB $6C                       ; Command table entry
 DB $33                       ; Command table entry
 DB $51                       ; Command table entry
 DB $BE                       ; Command table entry
 DB $5B                       ; Command table entry
 DB $FE                       ; End of table marker
 LDX #$1D                     ; Parameter
 JSR L36DB                    ; Process command
 BCC L5B82                    ; Branch if successful
 JMP L37A2                    ; Jump to error handler
L5B82 LDA #$2C                ; Command count
 LDX #$1E                     ; Parameter
 JSR L63B0                    ; Call command handler
 DB $59                       ; Command table
 DB $9B                       ; Command table entry
 DB $5B                       ; Command table entry
 DB $FE                       ; End of table marker
 JSR L5DC3                    ; Process error
 JSR L08B9                    ; Save state
 JSR L15DA                    ; Initialize
 PHP
 JSR L08BD                    ; Restore state
 PLP
 RTS
 LDA #$60
 JSR L08B9
 JSR L1113
 PHP
 JSR L08BD
 PLP
 BCC L5BAE
 JMP L379D
L5BAE JSR L08B9               ; Save state
 JSR L1649                    ; Process storage
 PHP
 JSR L08BD                    ; Restore state
 PLP
 BCC L5BBE                    ; Branch if successful
 JSR L379D                    ; Handle error
L5BBE RTS
 LDA #$23
 LDX #$22
 JSR L63B0
 DB $FF
 JSR L43F0
 BCS L5BD7
 CMP #$01
 BCC L5BD7
 CMP #$08
 BCS L5BD7
 JMP L6596
L5BD7 JMP L5DC3               ; Jump to error handler
* Update display
L5BDA DEC $768F               ; Decrement counter
 BNE L5C07                    ; Branch if not zero
 LDA #$0A                     ; Value 10
 STA $768F                    ; Reset counter
 BIT $768E                    ; Check flag
 BPL L5BF9                    ; Branch if not set
 LSR $768E                    ; Clear flag
 LDA #$20                     ; Command code
 JSR L4EA8                    ; Set command
 LDA #$1A                     ; Parameter
 JSR L4EC0                    ; Process command
 JMP L5C07                    ; Jump ahead
L5BF9 SEC
 ROR $768E                    ; Set flag
 LDA #$20                     ; Command code
 JSR L4EA8                    ; Set command
 LDA #$1B                     ; Parameter
 JSR L4EC0                    ; Process command
L5C07 RTS
 LDX #$1C
 JSR L370C
 BCC L5C12
 JMP L37A2
L5C12 LDA #$07                ; Parameter
 JSR L2892                    ; Set parameter
 LDA L6E1C                    ; Get column limit
 STA $95                      ; Set column position
* Print spreadsheet rows
L5C1C LDA L6E1D               ; Get row limit
 STA $96                      ; Set row position
L5C21 JSR L0E0C               ; Check keyboard
 BIT L68F1                    ; Check abort flag
 BPL L5C2C                    ; Branch if not set
 JMP L5CEA                    ; Jump to cleanup
L5C2C JSR L5E4A               ; Process display
 JSR L4B69                    ; Get cell data
 LDA $714C                    ; Get cell type
 CMP #$F0                     ; Compare with $F0
 BNE L5C3E                    ; Branch if not equal
 LDA L6E0A                    ; Get display mode
 BEQ L5C4C                    ; Branch if zero
L5C3E JSR L5D8F               ; Update display
 JSR L3B83                    ; Display cell contents
 LDA #$0D                     ; Carriage return
 JSR L28ED                    ; Output character
 JSR L0E0C                    ; Check keyboard
L5C4C JSR L5E57               ; Update display
 DEC $96                      ; Decrement row
 BNE L5C21                    ; Continue row
 DEC $95                      ; Decrement column
 BNE L5C1C                    ; Continue column
 JSR L2905
 ASC '/W1'0D'/GO'
 DB $80
 LDA L6E0B
 JSR L28ED
 JSR L2905
 ASC 0D'/GR'
 DB $80
 LDA #$41
 BIT L6E0C
 BPL L5C79
 LDA #$4D
L5C79 JSR L28ED               ; Output character
 JSR L2905                    ; Output string
 ASC 0D
 DB $80
 LDA L6E02                    ; Get window parameter
 BEQ L5C89                    ; Branch if zero
 JSR L6217                    ; Update window
L5C89 LDA L6E01               ; Get window parameter
 BEQ L5CD9                    ; Branch if zero
 JSR L2905
 ASC '/X'
 DB $80
 LDX L6E03
 LDA $7D,X
 SEC
 SBC $7B,X
 PHA
 LDA #$56
 CPX #$00
 BNE L5CA5
 LDA #$48
L5CA5 JSR L28ED               ; Output character
 PLA                          ; Restore result
 JSR L3C05                    ; Output value
 JSR L2905                    ; Output string
 ASC 0D
 DB $80
 JSR L5D07                    ; Output format settings
 JSR L2905                    ; Output string
 ASC ';'
 DB $80
 JSR L6217                    ; Update window
 JSR L5D07                    ; Output format settings
 LDA L6E08                    ; Get parameter
 BNE L5CC9                    ; Branch if not zero
 JSR L2905                    ; Output string
 ASC ';'
 DB $80
L5CC9 BIT L6E05               ; Check flag
 BPL L5CD6                    ; Branch if not set
 JSR L2905                    ; Output string
 ASC '/WS'0D
 DB $80
L5CD6 JMP L5CDC               ; Jump ahead
L5CD9 JSR L5D07               ; Output format settings
L5CDC LDA #$0D                ; Carriage return
 JSR L28ED                    ; Output character
 JMP L5CEA                    ; Jump to cleanup
* Cleanup routines
L5CE4 LSR $768D               ; Clear flag
 JMP L5CF1                    ; Jump ahead
L5CEA SEC
 ROR $768D                    ; Set flag
 JSR L3968                    ; Update display
L5CF1 JSR L08B9               ; Save state
 JSR L15DA                    ; Initialize
 PHP
 JSR L08BD                    ; Restore state
 PLP
 BCC L5D06                    ; Branch if successful
 BIT $768D                    ; Check flag
 BPL L5D06                    ; Branch if not set
 JSR L37A2                    ; Handle error
L5D06 RTS
* Output format settings
L5D07 LDX $94                 ; Get format parameter
 BEQ L5D1F                    ; Branch if zero
 LDA L319A,X                  ; Get format character
 PHA                          ; Save character
 JSR L2905                    ; Output string
 ASC '/GF'
 DB $80
 PLA                          ; Restore character
 JSR L28ED                    ; Output character
 JSR L2905                    ; Output string
 ASC 0D
 DB $80
L5D1F JSR L2905               ; Output string
 ASC '/GC'
 DB $80
 LDA $85                      ; Get column width
 JSR L3C05                    ; Output value
 JSR L2905                    ; Output string
 ASC 0D
 DB $80
 LDA $81                      ; Get row parameter
 ORA $82                      ; Combine with column parameter
 BEQ L5D5C                    ; Branch if zero
 LDX #$0C                     ; Parameter
 JSR L5D7D                    ; Set position
 LDX #$01                     ; Start at index 1
* Output titles
L5D3D LDA $81,X               ; Get parameter
 BEQ L5D59                    ; Branch if zero
 STA $95,X                    ; Set position
 DEC $95,X                    ; Decrement position
 JSR L5D8F                    ; Update display
 JSR L2905                    ; Output string
 ASC '/T'
 DB $80
 LDA L5024,X                  ; Get title character
 JSR L28ED                    ; Output character
 JSR L2905                    ; Output string
 ASC 0D
 DB $80
L5D59 DEX                     ; Decrement index
 BPL L5D3D                    ; Continue output
L5D5C JSR L2905               ; Output string
 ASC '/X'
 DB $80
 LDA #$21                     ; '!' character
 BIT $93                      ; Check mode flag
 BMI L5D6A                    ; Branch if negative
 LDA #$2D                     ; '-' character
L5D6A JSR L28ED               ; Output character
 LDX #$04                     ; Parameter
 JSR L5D7D                    ; Set position
 LDA $75                      ; Get column position
 STA $95                      ; Set column
 LDA $76                      ; Get row position
 STA $96                      ; Set row
 JMP L5D8F                    ; Jump to display update
* Set cursor position
L5D7D LDA $73,X               ; Get position
 STA $95                      ; Set column
 INC $95                      ; Increment column
 LDA $74,X                    ; Get position
 STA $96                      ; Set row
 INC $96                      ; Increment row
 JSR L2905
 ASC '/X'
 DB $80
L5D8F TXA
 PHA                          ; Save X
 JSR L2905                    ; Output string
 ASC '>'
 DB $80
 JSR L3AE5                    ; Update cursor display
 JSR L2905                    ; Output string
 ASC ':'
 DB $80
 PLA                          ; Restore X
 TAX
 RTS
 LDX #$19
 JSR L36D6
 BCC L5DAB
 JMP L37A2
L5DAB JSR L105D               ; Initialize
 LDA #$01                     ; Value 1
 STA $768F                    ; Set counter
 JMP L5BDA                    ; Jump to display update
* Clear buffer
L5DB6 JSR L5DC3               ; Process error
L5DB9 JSR L0E57               ; Get input
 SEC
 RTS
* Update display
L5DBE JSR L5DC3               ; Process error
L5DC1 BCS L5DC1               ; Loop if error
L5DC3 JSR L0854               ; Sound bell
 SEC
 RTS
* Get display width
L5DC8 LDY $96                 ; Get row position
 BNE L5DCF                    ; Branch if not zero
 LDY #$03                     ; Default width
 RTS
L5DCF LDY $85                 ; Get column width
 RTS
* Check display flag
L5DD2 BIT L6E0D               ; Check display flag
 BPL L5DD9                    ; Branch if not set
 PLA                          ; Pop return address
 PLA                          ; Pop return address
L5DD9 RTS
 TXA
 TAY
 LDY #$00
 JSR L0B54
 RTS
* Validate cursor position
L5DE2 LDX #$01                ; Start at index 1 (row)
L5DE4 LDA $73,X               ; Get position
 BEQ L5E04                    ; Branch if zero
 CMP $83,X                    ; Compare with maximum
 BCC L5DF4                    ; Branch if less
 BEQ L5DF4                    ; Branch if equal
 CLC
 ADC $77,X                    ; Add offset
 JMP L5DF7                    ; Jump ahead
L5DF4 CLC
 ADC $7F,X                    ; Add offset
L5DF7 BCC L5DFA               ; Branch if no carry
 RTS
L5DFA BNE L5DFE               ; Branch if not zero
 LDA #$01                     ; Value 1
L5DFE CMP L5022,X             ; Compare with maximum
 BCC L5E04                    ; Branch if less
 RTS
L5E04 STA $95,X               ; Store position
 DEX                          ; Decrement index
 BPL L5DE4                    ; Continue validation
 JSR L5F4C                    ; Update cell
 CLC
 RTS
* Update display
L5E0E JSR L5E2F               ; Compare strings
L5E11 LDX #$01                ; Start at index 1
L5E13 LDA $95,X               ; Get position
 STA L6E06,X                  ; Store position
 STA $75,X                    ; Store position
 DEX                          ; Decrement index
 BPL L5E13                    ; Continue copying
 LDA L6E02                    ; Get window parameter
 STA L6E08                    ; Store parameter
 JSR L2B11                    ; Update display
 JSR L2A87                    ; Update display
 JSR L4B69                    ; Get cell data
 JMP L3B39                    ; Jump to cursor update
* Compare strings
L5E2F LDA L6E08               ; Get window parameter
 CMP L6E02                    ; Compare with parameter
 BEQ L5E3D                    ; Branch if equal
 JSR L6217                    ; Update window
 JSR L39CA                    ; Process display
L5E3D LDA L6E06               ; Get column position
 STA $95                      ; Set column
 LDA L6E07                    ; Get row position
 STA $96                      ; Set row
 JMP L2B11                    ; Jump to display update
* Save cursor position
L5E4A PLA                     ; Pop return address
 TAY                          ; Transfer to Y
 PLA                          ; Pop return address
 TAX                          ; Transfer to X
 LDA $95                      ; Get column position
 PHA                          ; Save column
 LDA $96                      ; Get row position
 PHA                          ; Save row
 JMP L5E61                    ; Jump ahead
* Restore cursor position
L5E57 PLA                     ; Pop return address
 TAY                          ; Transfer to Y
 PLA                          ; Pop return address
 TAX                          ; Transfer to X
 PLA                          ; Pop row position
 STA $96                      ; Restore row
 PLA                          ; Pop column position
 STA $95                      ; Restore column
L5E61 TXA
 PHA                          ; Save X
 TYA
 PHA                          ; Save Y
 RTS
* Check display limits
L5E66 JSR L5E8A               ; Update display
 BIT L6E0D                    ; Check display flag
 BPL L5E70                    ; Branch if not set
 SEC
 RTS
L5E70 BCS L5E87               ; Branch if error
 LDX #$01                     ; Start at index 1
L5E74 LDA $95,X               ; Get position
 BEQ L5E82                    ; Branch if zero
 CMP $81,X                    ; Compare with limit
 BCS L5E82                    ; Branch if >= limit
 LDA $77,X                    ; Get offset
 CMP $7F,X                    ; Compare with offset
 BNE L5E87                    ; Branch if not equal
L5E82 DEX                     ; Decrement index
 BPL L5E74                    ; Continue checking
 CLC
 RTS
L5E87 JSR L5F86               ; Update display
* Update display window
L5E8A LDA #$FF                ; Value $FF
 STA L6E16                    ; Set window parameter
 LDX #$01                     ; Start at index 1
L5E91 LDA $95,X               ; Get position
 BEQ L5EB1                    ; Branch if zero
 CMP $81,X                    ; Compare with limit
 BCS L5EA6                    ; Branch if >= limit
 CMP $7F,X                    ; Compare with offset
 BCC L5E9F                    ; Branch if < offset
 BNE L5EA1                    ; Branch if not equal
L5E9F SEC
 RTS
L5EA1 SBC $7F,X               ; Subtract offset
 JMP L5EB1                    ; Jump ahead
L5EA6 SEC
 SBC $77,X                    ; Subtract offset
 CMP $83,X                    ; Compare with maximum
 BCC L5EAF                    ; Branch if < maximum
 BNE L5EB1                    ; Branch if not equal
L5EAF SEC
 RTS
L5EB1 CMP $79,X               ; Compare with limit
 BCC L5EB7                    ; Branch if < limit
 SEC
 RTS
L5EB7 STA $73,X               ; Store position
 DEX                          ; Decrement index
 BPL L5E91                    ; Continue checking
 SEC
 JSR L5DD2                    ; Check display flag
* Update cursor
L5EC0 JSR L29D3               ; Process result
 LDA $73                      ; Get column position
 CLC
 ADC $7B                      ; Add offset
 JSR L28E4                    ; Set column position
 LDX $74                      ; Get row position
 LDA $86,X                    ; Get row offset
 STA L6E17                    ; Store offset
 JSR L5DC8                    ; Get display width
 STY L6E15                    ; Store width
 CLC
 RTS
* Process string
L5EDA LDA $70AC,X             ; Get character
 TAY                          ; Transfer to Y
 AND #$C0                     ; Mask to high bits
 CMP #$80                     ; Compare with $80
 BNE L5EF0                    ; Branch if not equal
 TYA
 AND #$3F                     ; Mask to low 6 bits
 STA $96                      ; Store as row
 LDA $70AD,X                  ; Get next character
 STA $95                      ; Store as column
 CLC
 RTS
L5EF0 LDA #$01                ; Value 1
 STA $96                      ; Set row
 STA $95                      ; Set column
 SEC
 RTS
* Set input flag
L5EF8 SEC
 ROR $7690                    ; Set flag
 JMP L5F02                    ; Jump ahead
L5EFF LSR $7690               ; Clear flag
L5F02 BIT $7690               ; Check flag
 BPL L5F0C                    ; Branch if not set
 CPX #$89                     ; Compare with $89
 JMP L5F0E                    ; Jump ahead
L5F0C CPX #$7C                ; Compare with $7C
L5F0E BCC L5F13               ; Branch if < $7C
 JMP L5DC3                    ; Jump to error handler
L5F13 LDA $70AA               ; Get column position
 BNE L5F1A                    ; Branch if not zero
 LDA #$01                     ; Value 1
L5F1A CMP #$FF                ; Compare with maximum
 BCC L5F20                    ; Branch if < maximum
 LDA #$FE                     ; Maximum value
L5F20 INX                     ; Increment index
 JSR L5F3D                    ; Store value
 LDA $70AB                    ; Get row position
 BNE L5F2B                    ; Branch if not zero
 LDA #$01                     ; Value 1
L5F2B CMP #$40                ; Compare with maximum
 BCC L5F31                    ; Branch if < maximum
 LDA #$3F                     ; Maximum value
L5F31 AND #$3F                ; Mask to 6 bits
 ORA #$80                     ; Set high bit
 DEX                          ; Decrement index
 JSR L5F3D                    ; Store value
 INX                          ; Increment index
 INX                          ; Increment index
 CLC
 RTS
* Store value in buffer
L5F3D BIT $7690               ; Check flag
 BPL L5F48                    ; Branch if not set
 STA $714C,X                  ; Store in display buffer
 JMP L5F4B                    ; Jump ahead
L5F48 STA $70AC,X             ; Store in input buffer
L5F4B RTS
* Update cell reference
L5F4C LDY $95                 ; Get column position
 CPY L6E1C                    ; Compare with limit
 BCS L5F66                    ; Branch if >= limit
 LDA $96                      ; Get row position
 CMP L6E1D                    ; Compare with limit
 BCS L5F66                    ; Branch if >= limit
 ASL
 ADC ($6D),Y                  ; Add offset
 STA $71                      ; Store cell pointer low byte
 LDA ($6F),Y                  ; Get high byte
 ADC #$00                     ; Add carry
 STA $72                      ; Store cell pointer high byte
 RTS
L5F66 LDA #$00                ; Zero value
 STA $72                      ; Clear cell pointer
 RTS
* Get cell reference
L5F6B JSR L5F4C               ; Update cell reference
 BNE L5F75                    ; Branch if valid cell
 STA $6C                      ; Clear cell pointer high byte
 STA $6B                      ; Clear cell pointer low byte
 RTS
L5F75 LDY #$00                ; Zero index
 LDA ($71),Y                  ; Get cell type
 STA $6B                      ; Store cell type
 INY
 LDA ($71),Y                  ; Get cell value
 STA $6C                      ; Store cell value
 JSR L47A0                    ; Update memory pointer
 LDA $6C                      ; Get cell value
 RTS
* Update window display
L5F86 JSR L5FBE               ; Update window
 JSR L602A                    ; Process window
 BIT L6E05                    ; Check flag
 BPL L5FBD                    ; Branch if not set
 LDA L6DE3                    ; Get window parameter
 STA $99                      ; Store parameter
 LDA L6DE4                    ; Get window parameter
 STA $9A                      ; Store parameter
 LDX L6E04                    ; Get window parameter
 LDA $77,X                    ; Get offset
 CMP L6DE3,X                  ; Compare with parameter
 BEQ L5FBD                    ; Branch if equal
 STA L6DE3,X                  ; Store parameter
 JSR L6217                    ; Update window
 LDX L6E04                    ; Get window parameter
 LDA $77,X                    ; Get offset
 CMP $7F,X                    ; Compare with offset
 BCS L5FB7                    ; Branch if >= offset
 JSR L62B9                    ; Update window
L5FB7 JSR L602A               ; Process window
 JSR L6217                    ; Update window
L5FBD RTS
* Update window parameters
L5FBE LDX #$01                ; Start at index 1
L5FC0 LDA $77,X               ; Get offset
 STA $99,X                    ; Store offset
 LDA $95,X                    ; Get position
 BNE L5FCD                    ; Branch if not zero
 STA $77,X                    ; Clear offset
 JMP L6000                    ; Jump ahead
L5FCD CMP $81,X               ; Compare with limit
 BCS L5FD7                    ; Branch if >= limit
 LDA $7F,X                    ; Get offset
 STA $77,X                    ; Store offset
 LDA $95,X                    ; Get position
L5FD7 CMP $7F,X               ; Compare with offset
 BCC L5FDD                    ; Branch if < offset
 BNE L5FE0                    ; Branch if not equal
L5FDD JSR L62B9               ; Update window
L5FE0 SEC
 SBC $77,X                    ; Subtract offset
 BCS L5FEE                    ; Branch if >= 0
 LDA $95,X                    ; Get position
 STA $77,X                    ; Store as offset
 DEC $77,X                    ; Decrement offset
 JMP L5FFB                    ; Jump ahead
L5FEE CMP $79,X               ; Compare with limit
 BCC L5FFB                    ; Branch if < limit
 SEC
 LDA $95,X                    ; Get position
 SBC $79,X                    ; Subtract limit
 STA $77,X                    ; Store as offset
 INC $77,X                    ; Increment offset
L5FFB SEC
 LDA $95,X                    ; Get position
 SBC $77,X                    ; Subtract offset
L6000 STA $73,X               ; Store result
 LDA $95,X                    ; Get position
 BEQ L6026                    ; Branch if zero
 CMP $81,X                    ; Compare with limit
 BCC L6026                    ; Branch if < limit
L600A LDA $73,X               ; Get result
 CMP $79,X                    ; Compare with limit
 BCC L601A                    ; Branch if < limit
 JSR L62B9                    ; Update window
 DEC $73,X                    ; Decrement result
 INC $77,X                    ; Increment offset
 JMP L6026                    ; Jump ahead
L601A CMP $83,X               ; Compare with maximum
 BCC L6020                    ; Branch if < maximum
 BNE L6026                    ; Branch if not equal
L6020 DEC $77,X               ; Decrement offset
 INC $73,X                    ; Increment result
 BNE L600A                    ; Continue adjustment
L6026 DEX                     ; Decrement index
 BPL L5FC0                    ; Continue window update
 RTS
* Process window
L602A BIT L6E0F               ; Check flag
 BPL L6032                    ; Branch if not set
 JMP L399A                    ; Jump to display update
L6032 SEC
 LDA $99                      ; Get parameter
 SBC $77                      ; Subtract offset
 BNE L6052                    ; Branch if not zero
 SEC
 LDA $9A                      ; Get parameter
 SBC $78                      ; Subtract offset
 BNE L6041                    ; Branch if not zero
 RTS
L6041 CMP #$01                ; Compare with 1
 BNE L6048                    ; Branch if not equal
 JMP L633E                    ; Jump to window handler
L6048 CMP #$FF                ; Compare with $FF
 BNE L604F                    ; Branch if not equal
 JMP L6334                    ; Jump to window handler
L604F JMP L6066               ; Jump to display update
L6052 LDX $9A                 ; Get parameter
 CPX $78                      ; Compare with offset
 BNE L6066                    ; Branch if not equal
 CMP #$01                     ; Compare with 1
 BNE L605F                    ; Branch if not equal
 JMP L62C8                    ; Jump to window handler
L605F CMP #$FF                ; Compare with $FF
 BNE L6066                    ; Branch if not equal
 JMP L62CF                    ; Jump to window handler
L6066 JMP L399A               ; Jump to display update
* Command lookup
L6069 STX $67                 ; Store command table low byte
 STY $68                      ; Store command table high byte
 STA $9A                      ; Store command code
 LDY #$00                     ; Zero index
 STY $99                      ; Clear command index
L6073 LDX $9A                 ; Get command code
L6075 LDA ($67),Y             ; Get table entry
 CMP #$FF                     ; Compare with end marker
 BNE L607D                    ; Branch if not end
 SEC
 RTS
L607D AND #$7F                ; Mask high bit
 CMP L6E2E,X                  ; Compare with input character
 BEQ L608F                    ; Branch if equal
L6084 LDA ($67),Y             ; Get table entry
 ASL
 INY
 BCC L6084                    ; Continue if not end
 INC $99                      ; Increment command index
 JMP L6073                    ; Continue search
L608F LDA ($67),Y             ; Get table entry
 BPL L609F                    ; Branch if not end
 LDA $99                      ; Get command index
 INX                          ; Increment command code
 CPX L6E2D                    ; Compare with input length
 BNE L609D                    ; Branch if not equal
 CLC
 RTS
L609D SEC
 RTS
L609F INY
 INX                          ; Increment command code
 CPX L6E2D                    ; Compare with input length
 BCC L6075                    ; Continue comparison
 LDA $99
 INX
 CLC
 RTS
 LDA #$11
 JSR L63B6
 DB $48
 DB $0D
 DB $61
 DB $56
 DB $11
 DB $61
 DB $31
 DB $D5
 DB $60
 DB $53
 DB $BF
 DB $60
 DB $55
 DB $D1
 DB $60
 DB $FE
 LDA L6E01
 BNE L60C8
 JMP L5DC3
L60C8 SEC
 ROR L6E05                    ; Set window flag
 JSR L61ED                    ; Update window
 JMP L61ED                    ; Jump to window update
 LSR L6E05
 RTS
* Clear window
L60D6 LDA L6E01               ; Get window parameter
 BEQ L60EB                    ; Branch if zero
 LDA #$00                     ; Zero value
 STA L6E01                    ; Clear window parameter
 STA L6E08                    ; Clear window parameter
 LDA $85                      ; Get column width
 JSR L60EC                    ; Process command
 JMP L3968                    ; Jump to display update
L60EB RTS
* Initialize window
L60EC PHA                     ; Save parameter
 LDA #$03                     ; Value 3
 STA $7B                      ; Set column minimum
 LDA #$00                     ; Zero value
 STA $7C                      ; Clear row minimum
 STA L6E01                    ; Clear window parameter
 STA L6E02                    ; Clear window parameter
 STA L6E05                    ; Clear window flag
 LDA #$18                     ; Value 24
 STA $7D                      ; Set column maximum
 LDA #$28                     ; Value 40
 STA $7E                      ; Set row maximum
 LDA #$15                     ; Value 21
 STA $79                      ; Set column limit
 PLA                          ; Restore parameter
 JMP L6233                    ; Jump to format handler
 LDX #$00
 BEQ L6114
 LDX #$01
L6114 LDA L6E01               ; Get window parameter
 BEQ L611C                    ; Branch if zero
 JMP L5DC3                    ; Jump to error handler
L611C LDA $73,X               ; Get position
 CMP #$02                     ; Compare with 2
 BCS L6125                    ; Branch if >= 2
 JMP L5DC3                    ; Jump to error handler
L6125 STX L6E03               ; Store window parameter
 TXA
 EOR #$01                     ; Flip bit 0
 STA L6E04                    ; Store window parameter
 INC L6E01                    ; Increment window parameter
 LDY #$21                     ; Maximum index
L6133 LDA |$0073,Y            ; Get parameter
 STA L6DDF,Y                  ; Store parameter
 DEY
 BPL L6133                    ; Continue copying
 LDA $77,X                    ; Get offset
 CLC
 ADC $73,X                    ; Add position
 STA L6DE3,X                  ; Store window parameter
 DEC L6DE3,X                  ; Decrement parameter
 LDA $7D,X                    ; Get maximum
 STA L6DE9,X                  ; Store window parameter
 LDA $75                      ; Get column position
 STA L6DE1                    ; Store window parameter
 LDA $76                      ; Get row position
 STA L6DE2                    ; Store window parameter
 LDA $73,X                    ; Get position
 STA $79,X                    ; Store limit
 DEC L6E06,X                  ; Decrement width/height
 CPX #$01                     ; Compare with 1 (row)
 BNE L6168                    ; Branch if not row
 TAY
 LDA |$0086,Y                 ; Get row offset
 JMP L616B                    ; Jump ahead
L6168 CLC
 ADC $7B,X                    ; Add minimum
L616B STA $7D,X               ; Store maximum
 STA L6DE7,X                  ; Store window parameter
 LDA L6DE5,X                  ; Get window parameter
 SEC
 SBC $79,X                    ; Subtract limit
 STA L6DE5,X                  ; Store window parameter
 LDA L6DE9,X                  ; Get window parameter
 SEC
 SBC L6DE7,X                  ; Subtract parameter
 CPX #$01                     ; Compare with 1 (row)
 BNE L61BA                    ; Branch if not row
 CMP #$06                     ; Compare with 6
 BCS L618B                    ; Branch if >= 6
 JMP L61E1                    ; Jump to window clear
* Adjust window size
L618B JSR L6217               ; Update window
 INC $7A                      ; Increment parameter
 LDA $7A                      ; Get parameter
 PHA                          ; Save parameter
 JSR L6231                    ; Format column width
 PLA                          ; Restore parameter
 CMP $7A                      ; Compare with parameter
 BEQ L61B1                    ; Branch if equal
 LDX $85                      ; Get column width
 DEX                          ; Decrement width
 CPX #$03                     ; Compare with 3
 BCC L61B1                    ; Branch if < 3
 PHA                          ; Save parameter
 TXA
 JSR L6233                    ; Format column width
 PLA                          ; Restore parameter
 CMP $7A                      ; Compare with parameter
 BEQ L61B1                    ; Branch if equal
 INC $85                      ; Increment column width
 JSR L6231                    ; Format column width
L61B1 JSR L6217               ; Update window
 JSR L6231                    ; Format column width
 JMP L61C1                    ; Jump ahead
L61BA CMP #$02                ; Compare with 2
 BCS L61C1                    ; Branch if >= 2
 JMP L61E1                    ; Jump to window clear
* Update window display
L61C1 JSR L61D0               ; Adjust window
 JSR L6217                    ; Update window
 JSR L61D0                    ; Adjust window
 JSR L6217                    ; Update window
 JMP L3968                    ; Jump to display update
* Adjust window size
L61D0 LDX L6E03               ; Get window parameter
 LDA $79,X                    ; Get limit
 SEC
 SBC $83,X                    ; Subtract maximum
 SEC
 SBC #$02                     ; Subtract 2
 BPL L61E0                    ; Branch if positive
 JSR L62B9                    ; Update window
L61E0 RTS
* Clear window
L61E1 JSR L60D6               ; Clear window
 JMP L5DC3                    ; Jump to error handler
 JSR L61ED
 JMP L5E11
L61ED LDA L6E01               ; Get window parameter
 BNE L61F5                    ; Branch if not zero
 JMP L5DC3                    ; Jump to error handler
L61F5 JSR L39FD               ; Update cell display
 JSR L6217                    ; Update window
 LDX L6E04                    ; Get window parameter
 LDA $95,X                    ; Get position
 PHA                          ; Save position
 LDA $75                      ; Get column position
 STA $95                      ; Set column
 LDA $76                      ; Get row position
 STA $96                      ; Set row
 PLA                          ; Restore position
 BIT L6E05                    ; Check window flag
 BPL L6211                    ; Branch if not set
 STA $95,X                    ; Store position
L6211 JSR L39CA               ; Process display
 JMP L2B11                    ; Jump to display update
* Swap window parameters
L6217 LDX #$21                ; Maximum index
L6219 LDA $73,X               ; Get parameter
 TAY                          ; Transfer to Y
 LDA L6DDF,X                  ; Get window parameter
 STA $73,X                    ; Store parameter
 TYA
 STA L6DDF,X                  ; Store window parameter
 DEX                          ; Decrement index
 BPL L6219                    ; Continue swapping
 LDA L6E02                    ; Get window parameter
 EOR #$01                     ; Toggle bit 0
 STA L6E02                    ; Store window parameter
 RTS
* Format column width
L6231 LDA $85                 ; Get column width
L6233 CMP #$03                ; Compare with 3
 BCS L6239                    ; Branch if >= 3
 LDA #$03                     ; Minimum width
L6239 CMP #$80                ; Compare with maximum
 BCC L623F                    ; Branch if < maximum
 LDA #$7F                     ; Maximum width
L623F STA $85                 ; Store column width
 LDA $7C                      ; Get row minimum
 LDY #$00                     ; Zero index
 STA |$0086,Y                 ; Store row offset
 INY
 CLC
 ADC #$03                     ; Add 3
L624C STA |$0086,Y            ; Store row offset
 INY
 CLC
 ADC $85                      ; Add column width
 CMP $7E                      ; Compare with row maximum
 BCC L6262                    ; Branch if < maximum
 BEQ L625F                    ; Branch if equal
 DEY
 LDA #$00                     ; Zero value
 STA |$0086,Y                 ; Clear row offset
L625F JMP L6266               ; Jump ahead
L6262 CPY #$0D                ; Compare with 13
 BCC L624C                    ; Continue if < 13
L6266 STY $7A                 ; Store row count
 DEY
 BEQ L626D                    ; Branch if zero
 CLC
 RTS
L626D DEC $85                 ; Decrement column width
 LDA $85                      ; Get column width
 CMP #$03                     ; Compare with 3
 BCS L623F                    ; Branch if >= 3
 SEC
 RTS
 LDA #$12
 JSR L63B6
 DB $48
 DB $8B
 DB $62
 DB $56
 DB $90
 DB $62
 DB $4E
 DB $A8
 DB $62
 DB $42
 DB $88
 DB $62
 DB $FE
 JSR L6291
 LDX #$00
 JMP L6293
L6291 LDX #$01                ; Index 1 (row)
L6293 LDA $77,X               ; Get offset
 STA $7F,X                    ; Store as title offset
 LDA $95,X                    ; Get position
 STA $81,X                    ; Store as title position
 INC $81,X                    ; Increment title position
 SEC
 SBC $7F,X                    ; Subtract offset
 STA $83,X                    ; Store as title size
 SEC
 ROR L6E0F                    ; Set flag
 JMP L5E0E                    ; Jump to display update
 TXA
 PHA
 LDX #$01
L62AD JSR L62B9               ; Clear title
 DEX                          ; Decrement index
 BPL L62AD                    ; Continue clearing
 JSR L5E0E                    ; Update display
 PLA                          ; Restore X
 TAX
 RTS
* Clear title
L62B9 PHA
 SEC
 ROR L6E0F                    ; Set flag
 LDA #$00                     ; Zero value
 STA $81,X                    ; Clear title position
 STA $7F,X                    ; Clear title offset
 STA $83,X                    ; Clear title size
 PLA
 RTS
* Scroll window right
L62C8 LDX $83                 ; Get column size
 INX                          ; Increment size
 LDA #$01                     ; Value 1 (right)
 BNE L62D4                    ; Jump ahead
L62CF LDX $79                 ; Get column limit
 DEX                          ; Decrement limit
 LDA #$FF                     ; Value -1 (left)
L62D4 STX $73                 ; Store column position
 STA $7691                    ; Store scroll direction
 LDA $79                      ; Get column limit
 SEC
 SBC #$02                     ; Subtract 2
 SEC
 SBC $83                      ; Subtract column size
 STA $7698                    ; Store window parameter
 LDA $7B                      ; Get column minimum
 SEC
 ADC $83                      ; Add column size
 BIT $7691                    ; Check scroll direction
 BMI L62FB                    ; Branch if negative
 STA $7696                    ; Store window parameter
 CLC
 ADC $7691                    ; Add scroll direction
 STA $769A                    ; Store window parameter
 JMP L6305                    ; Jump ahead
L62FB STA $769A               ; Store window parameter
 SEC
 SBC $7691                    ; Subtract scroll direction
 STA $7696                    ; Store window parameter
L6305 LDA $7C                 ; Get row minimum
 STA $7695                    ; Store window parameter
 STA $7699                    ; Store window parameter
 LDA $7E                      ; Get row maximum
 SEC
 SBC $7695                    ; Subtract row minimum
 STA $7697                    ; Store window parameter
 LDX #$95                     ; Parameter low byte
 LDY #$76                     ; Parameter high byte
 JSR L08FD                    ; Set window parameters
 JSR L5E4A                    ; Process display
 LDA #$00                     ; Zero value
L6322 STA $74                 ; Set row index
 PHA                          ; Save row index
 JSR L3A09                    ; Update cell
 PLA                          ; Restore row index
 CLC
 ADC #$01                     ; Increment row index
 CMP $7A                      ; Compare with row count
 BCC L6322                    ; Continue update if < count
 JSR L5E57                    ; Update display
 RTS
* Scroll window up
L6334 LDA #$00                ; Zero value
 SEC
 SBC $85                      ; Subtract column width
 LDX $7A                      ; Get row count
 DEX                          ; Decrement count
 BNE L6343                    ; Branch if not zero
L633E LDX $84                 ; Get row index
 INX                          ; Increment index
 LDA $85                      ; Get column width
L6343 STX $74                 ; Store row index
 STA $7691                    ; Store scroll direction
 LDA $7B                      ; Get column minimum
 STA $7696                    ; Store window parameter
 STA $769A                    ; Store window parameter
 LDX $84                      ; Get row index
 LDA $87,X                    ; Get row offset
 BIT $7691                    ; Check scroll direction
 BMI L6366                    ; Branch if negative
 STA $7695                    ; Store window parameter
 CLC
 ADC $7691                    ; Add scroll direction
 STA $7699                    ; Store window parameter
 JMP L6370                    ; Jump ahead
L6366 STA $7699               ; Store window parameter
 SEC
 SBC $7691                    ; Subtract scroll direction
 STA $7695                    ; Store window parameter
L6370 LDA $79                 ; Get column limit
 STA $7698                    ; Store window parameter
 LDA $7A                      ; Get row count
 SEC
 SBC $84                      ; Subtract row index
 SEC
 SBC #$02                     ; Subtract 2
 BCC L639A                    ; Branch if < 0
 BEQ L639A                    ; Branch if zero
 STA $7697                    ; Store window parameter
 LDX $85                      ; Get column width
L6386 DEX                     ; Decrement width
 BEQ L6390                    ; Branch if zero
 CLC
 ADC $7697                    ; Add window parameter
 JMP L6386                    ; Continue adjustment
L6390 STA $7697               ; Store window parameter
 LDX #$95                     ; Parameter low byte
 LDY #$76                     ; Parameter high byte
 JSR L08FD                    ; Set window parameters
L639A JSR L5E4A               ; Process display
 LDA #$00                     ; Zero value
 STA $73                      ; Clear column index
L63A1 JSR L3A09               ; Update cell
 INC $73                      ; Increment column index
 LDA $73                      ; Get column index
 CMP $79                      ; Compare with column limit
 BCC L63A1                    ; Continue update if < limit
 JSR L5E57                    ; Update display
 RTS
* Command handler
L63B0 PHA
 TXA
 JSR L4EA8                    ; Set command
 PLA
L63B6 JSR L4EB8               ; Set parameter
L63B9 PLA                     ; Pop return address
 STA $B2                      ; Store low byte
 PLA                          ; Pop return address
 STA $B3                      ; Store high byte
 LSR $769B                    ; Clear flag
 JSR L0F8E                    ; Get input
 LDY #$01                     ; Start at index 1
L63C7 LDA ($B2),Y             ; Get command table entry
 BPL L6403                    ; Branch if not end
 CMP #$FE                     ; Compare with $FE
 BNE L63D2                    ; Branch if not equal
 JMP L5DB6                    ; Jump to buffer clear
L63D2 CMP #$FD                ; Compare with $FD
 BNE L63DE                    ; Branch if not equal
 SEC
 ROR $769B
 INY
 JMP L63C7
L63DE CMP #$FF                ; Compare with end marker
 BNE L63F2                    ; Branch if not end
 TYA
 CLC
 ADC $B2                      ; Add return address low byte
 TAX                          ; Transfer to X
 LDA $B3                      ; Get return address high byte
 ADC #$00                     ; Add carry
 PHA                          ; Save high byte
 TXA
 PHA                          ; Save low byte
 LDA L68EA                    ; Get input character
 RTS
L63F2 AND #$7F                ; Mask high bit
 TAX                          ; Transfer to X
 LDA L68EB,X                  ; Get character
 BPL L6400                    ; Branch if positive
 LDA L68EA                    ; Get input character
 JMP L641C                    ; Jump to command handler
L6400 JMP L6413               ; Jump ahead
L6403 CMP L68EA               ; Compare with input character
 BNE L6413                    ; Branch if not equal
 BIT $769B                    ; Check flag
 BMI L6410                    ; Branch if negative
 JSR L0E57                    ; Get input
L6410 JMP L641C               ; Jump to command handler
L6413 INY
 INY
 INY
 LSR $769B                    ; Clear flag
 JMP L63C7                    ; Continue command processing
L641C TAX
 INY
 INY
 LDA ($B2),Y                  ; Get command address high byte
 PHA                          ; Save high byte
 DEY
 LDA ($B2),Y                  ; Get command address low byte
 PHA                          ; Save low byte
 TXA
 RTS
* Get input character
L6428 LDA L6E2D               ; Get buffer length
 STA $769C                    ; Store buffer index
 STX $B2                      ; Store parameter low byte
 STY $B3                      ; Store parameter high byte
L6432 JSR L0F8E               ; Get input
 CMP #$1B                     ; Compare with escape
 BNE L644C                    ; Branch if not escape
 JSR L0E57                    ; Get input
 LDA L6E2D                    ; Get buffer length
 CMP $769C                    ; Compare with buffer index
 BNE L6446                    ; Branch if not equal
 SEC
 RTS
L6446 JSR L2AD1               ; Clear input
 JMP L645C                    ; Jump ahead
L644C JSR L6462               ; Check character
 BCC L6456                    ; Branch if valid
 LDA L68EA                    ; Get input character
 CLC
 RTS
L6456 LDA L68EA               ; Get input character
 JSR L28ED                    ; Output character
L645C JSR L0E57               ; Get input
 JMP L6432                    ; Continue input
* Check character
L6462 LDY #$00                ; Zero index
L6464 LDA ($B2),Y             ; Get character from table
 BPL L6479                    ; Branch if positive
 CMP #$FF                     ; Compare with end marker
 BEQ L6484                    ; Branch if end
 AND #$7F                     ; Mask high bit
 TAX                          ; Transfer to X
 LDA L68EB,X                  ; Get character
 BPL L6476                    ; Branch if positive
 CLC
 RTS
L6476 JMP L6480               ; Jump ahead
L6479 CMP L68EA               ; Compare with input character
 BNE L6480                    ; Branch if not equal
 CLC
 RTS
L6480 INY
 JMP L6464                    ; Continue checking
L6484 SEC
 RTS
* Get character from buffer
L6486 LDY $769C               ; Get buffer index
 CPY L6E2D                    ; Compare with buffer length
 BCC L6490                    ; Branch if < length
 SEC
 RTS
L6490 LDA L6E2E,Y             ; Get character from buffer
 INC $769C                    ; Increment buffer index
 CLC
 RTS
* Process command character
L6498 STA $769D               ; Store character
 PLA                          ; Pop return address
 STA $B2                      ; Store low byte
 PLA                          ; Pop return address
 STA $B3                      ; Store high byte
 TYA
 PHA                          ; Save Y
 LDY #$01                     ; Start at index 1
L64A5 LDA ($B2),Y             ; Get command table entry
 CMP #$80                     ; Compare with $80
 BNE L64B7                    ; Branch if not equal
 TYA
 ADC $B2                      ; Add to low byte
 STA $B2                      ; Store updated low byte
 BCC L64B4                    ; Branch if no carry
 INC $B3                      ; Increment high byte
L64B4 SEC
 BCS L64D0                    ; Jump ahead
L64B7 CMP $769D               ; Compare with character
 BNE L64CB                    ; Branch if not equal
 INY
 LDA ($B2),Y                  ; Get handler address low byte
 PHA                          ; Save low byte
 INY
 LDA ($B2),Y                  ; Get handler address high byte
 STA $B3                      ; Store high byte
 PLA                          ; Restore low byte
 STA $B2                      ; Store low byte
 CLC
 BCC L64D0                    ; Jump ahead
L64CB INY
 INY
 INY
 BNE L64A5                    ; Continue search
L64D0 PLA                     ; Restore Y
 TAY
 LDA $769D                    ; Get character
 JMP ($00B2)                  ; Jump to command handler
* Convert hex character pair
L64D8 TYA
 JSR L64EE                    ; Convert to hex
 BCC L64DF                    ; Branch if valid
 RTS
L64DF ASL
 ASL
 ASL
 ASL
 STA $769E                    ; Store high nibble
 TXA
 JSR L64EE                    ; Convert to hex
 ORA $769E                    ; Combine with high nibble
 RTS
* Convert character to hex
L64EE AND #$7F                ; Mask high bit
 CMP #$61                     ; Compare with 'a'
 BCC L64F6                    ; Branch if < 'a'
 AND #$DF                     ; Convert to uppercase
L64F6 CMP #$30                ; Compare with '0'
 BCS L64FC                    ; Branch if >= '0'
 SEC
 RTS
L64FC CMP #$3A                ; Compare with ':'
 BCC L650D                    ; Branch if < ':'
 CMP #$41                     ; Compare with 'A'
 BCS L6506                    ; Branch if >= 'A'
 SEC
 RTS
L6506 CMP #$47                ; Compare with 'G'
 BCC L650B                    ; Branch if < 'G'
 RTS
L650B SBC #$06                ; Subtract 6
L650D AND #$0F                ; Mask to low nibble
 CLC
 RTS
* Interrupt handling
L6511 SEI
 JSR L6600                    ; Handle interrupt
 CLI
 RTS
* Initialize system
L6517 JSR L651E               ; Initialize
 DB $23                       ; Parameter
 DB $FF                       ; Parameter
 DB $1E                       ; Parameter
 DB $AB                       ; Parameter
L651E LDA #$C7                ; Value $C7
 STA $0404                    ; Store in vector
 LDA #$CF                     ; Value $CF
 STA $0405                    ; Store in vector
 LDA #$2D                     ; Value $2D
 STA $28                      ; Store parameter
 LDA #$FF                     ; Value $FF
 STA $29                      ; Store parameter
* Self-modifying code
L6530 LDA L6530               ; Get instruction
 STA L655A                    ; Store in code
 EOR #$E0                     ; Modify instruction
 STA L6561                    ; Store in code
 LDA L656C+1                  ; Get instruction
 EOR L6568+1                  ; Modify instruction
 STA L656C+1                  ; Store in code
 LDA #$03                     ; Value 3
 CLC
 ADC #$01                     ; Add 1
 STA L655A+2                  ; Store in code
 STA L6561+2                  ; Store in code
 LDA #$00                     ; Zero value
 STA L655A+1
 STA L6561+1
 INC L6561+1
L655A STA L1234               ; Self-modified instruction
 EOR #$D6                     ; Exclusive OR
 BNE L6570                    ; Branch if not equal
L6561 STA L6561               ; Self-modified instruction
 EOR #$C3                     ; Exclusive OR
 BNE L6570                    ; Branch if not equal
L6568 EOR #$37                ; Exclusive OR
 STA $28                      ; Store in parameter
L656C EOR #$5A                ; Exclusive OR
 STA $29                      ; Store in parameter
L6570 LDX #$59                ; Loop count
L6572 LDA L6517,X             ; Get code byte
 ROL
 EOR L6517+2,X                ; Exclusive OR
 STA L6517,X                  ; Store modified code
 DEX                          ; Decrement index
 BPL L6572                    ; Continue loop
 LDA $03E4                    ; Get vector low byte
 EOR #$E4                     ; Exclusive OR
 EOR L5336+$22                ; Exclusive OR
 EOR $03E5                    ; Get vector high byte
 EOR #$E5                     ; Exclusive OR
 EOR L5336+$23                ; Exclusive OR
 EOR $28                      ; Exclusive OR
 STA $28                      ; Store result
 JMP ($0028)                  ; Jump to vector
* Format command handler
L6596 ORA #$C0                ; Set high bits
 STA L659E+2                  ; Store in code
 LDA RDROM1                   ; Read ROM
L659E JMP KBD                 ; Self-modified jump
* Version and data area
L65A1 DB $FF                  ; Flag
 ASC 'VC-208B0-AP2 '
 DB $80
 DS 5 ; padding: $65B0-$65B4
L65B5 DB $00                  ; Data area
L65B6 DB $00                  ; Data area
L65B7 DB $00                  ; Data area
L65B8 DB $00                  ; Data area
L65B9 DB $00                  ; Data area
L65BA DB $00                  ; Data area
L65BB DB $00                  ; Data area
L65BC DB $00                  ; Data area
L65BD DB $00                  ; Data area
L65BE DB $00                  ; Data area
L65BF DB $00                  ; Data area
L65C0 DB $C0                  ; Flag
* Self-modifying code
L65C1 STA L65C7+2             ; Store in code
L65C4 LDA RDROM1              ; Read ROM
L65C7 JMP KBD                 ; Self-modified jump
 ASC 'VC-208B0-AP2 '
 DB $80
 DB $00
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DB $FF
 DS 5 ; padding: $65EC-$65F0
L65F1 DB $FF                  ; Data area
L65F2 DB $FF                  ; Data area
L65F3 DB $FF                  ; Data area
L65F4 DB $FF                  ; Data area
L65F5 DB $FF                  ; Data area
L65F6 DB $FF                  ; Data area
L65F7 DB $FF                  ; Data area
L65F8 DB $FF                  ; Data area
L65F9 DB $FF                  ; Data area
L65FA DB $FF                  ; Data area
L65FB DB $FF                  ; Data area
L65FC DB $FF                  ; Data area
L65FD DB $FF                  ; Data area
 DB $FF                       ; Data area
L65FF DB $FF                  ; Data area
* Disk I/O handler
L6600 STY $B4                 ; Store parameter
 STA |$00B5                   ; Store parameter
 LDY #$02                     ; Value 2
 STY $76A0                    ; Store retry count
 LDY #$04                     ; Value 4
 STY $76A1                    ; Store retry count
 LDY #$01                     ; Index 1
 LDA ($B4),Y                  ; Get drive slot
 TAX                          ; Transfer to X
 LDY #$0F                     ; Index 15
 CMP ($B4),Y                  ; Compare with saved slot
 BEQ L6635                    ; Branch if equal
 TXA
 PHA                          ; Save slot
 LDA ($B4),Y                  ; Get saved slot
 TAX                          ; Transfer to X
 PLA                          ; Restore slot
 PHA                          ; Save slot
 STA ($B4),Y                  ; Store new slot
 LDA $C08E,X                  ; Deselect drive
L6626 LDA #$08                ; Value 8
 LDA $C08C,X                  ; Select drive
L662B CMP $C08C,X             ; Compare with drive status
 BNE L6626                    ; Branch if not ready
 DEY
 BNE L662B                    ; Continue checking
 PLA                          ; Restore slot
 TAX                          ; Transfer to X
L6635 LDA $C08E,X             ; Deselect drive
 LDA $C08C,X                  ; Select drive
 LDY #$08                     ; Loop count
L663D LDA $C08C,X             ; Read drive status
 PHA                          ; Save status
 PLA                          ; Restore status
 PHA                          ; Save status
 PLA                          ; Restore status
 STX $05F8                    ; Store slot
 CMP $C08C,X                  ; Compare with drive status
 BNE L664F                    ; Branch if not ready
 DEY                          ; Decrement loop count
 BNE L663D                    ; Continue checking
L664F PHP
 LDA $C089,X                  ; Select drive
 LDY #$06                     ; Start at index 6
L6655 LDA ($B4),Y             ; Get parameter
 STA |$00B0,Y                 ; Store parameter
 INY
 CPY #$0A                     ; Compare with 10
 BNE L6655                    ; Continue copying
 LDY #$03                     ; Index 3
 LDA ($B6),Y                  ; Get track
 STA $BF                      ; Store track
 LDY #$02                     ; Index 2
 LDA ($B4),Y                  ; Get command
 LDY #$10                     ; Index 16
 CMP ($B4),Y                  ; Compare with saved command
 BEQ L6675                    ; Branch if equal
 STA ($B4),Y                  ; Store new command
 PLP
 LDY #$00                     ; Zero index
 PHP
L6675 ROR
 BCC L667D                    ; Branch if bit 0 clear
 LDA $C08A,X                  ; Select drive 1
 BCS L6680                    ; Jump ahead
L667D LDA $C08B,X             ; Select drive 2
L6680 ROR $BA                 ; Rotate flag
 PLP
 PHP
 BNE L6691                    ; Branch if not zero
 LDY #$07                     ; Loop count
L6688 JSR L6B00               ; Recalibrate drive
 DEY                          ; Decrement loop count
 BNE L6688                    ; Continue recalibration
 LDX $05F8                    ; Restore slot
L6691 LDY #$04                ; Index 4
 LDA ($B4),Y                  ; Get volume
 JSR L675B                    ; Set volume
 PLP
 BNE L66AC                    ; Branch if not zero
 LDY $BF                      ; Get track
 BPL L66AC                    ; Branch if positive
L669F LDY #$12                ; Delay count
L66A1 DEY                     ; Decrement count
 BNE L66A1                    ; Continue delay
 INC $BE                      ; Increment sector
 BNE L669F                    ; Continue delay
 INC $BF                      ; Increment track
 BNE L669F                    ; Continue delay
L66AC LDY #$0C                ; Index 12
 LDA ($B4),Y                  ; Get parameter
 BEQ L670C                    ; Branch if zero
 CMP #$04                     ; Compare with 4
 BEQ L670E                    ; Branch if equal
 ROR
 PHP
 BCS L66BD                    ; Branch if bit 0 set
 JSR L6900                    ; Format disk
L66BD LDY #$30                ; Value 48
 STY $76A2                    ; Store retry count
L66C2 LDX $05F8               ; Get slot
 JSR L6A44                    ; Read/write sector
 BCC L66EE                    ; Branch if successful
L66CA DEC $76A2               ; Decrement retry count
 BPL L66C2                    ; Continue retry
L66CF LDA $0478               ; Get error code
 PHA                          ; Save error code
 LDA #$60                     ; Parameter
 JSR L6796                    ; Reset drive
 DEC $76A0                    ; Decrement retry count
 BEQ L6705                    ; Branch if zero
 LDA #$04                     ; Value 4
 STA $76A1                    ; Reset retry count
 LDA #$00                     ; Zero value
 JSR L675B
 PLA
L66E8 JSR L675B               ; Set volume
 JMP L66BD                    ; Jump to retry
L66EE LDY $2E                 ; Get volume
 CPY $0478                    ; Compare with read volume
 BEQ L6711                    ; Branch if equal
 LDA $0478                    ; Get read volume
 PHA                          ; Save volume
 TYA
 JSR L6796                    ; Reset drive
 PLA                          ; Restore volume
 DEC $76A1                    ; Decrement retry count
 BNE L66E8                    ; Continue retry
 BEQ L66CF                    ; Jump to error handler
L6705 PLA                     ; Pop error code
 LDA #$40                     ; Error code
L6708 PLP
 JMP L6748+1                  ; Jump to error return
L670C BEQ L6747               ; Branch if zero
L670E JMP L67B0               ; Jump to format disk
* Check volume
L6711 LDY #$03                ; Index 3
 LDA ($B4),Y                  ; Get track
 PHA                          ; Save track
 LDA $2F                      ; Get sector
 LDY #$0E                     ; Index 14
 STA ($B4),Y                  ; Store sector
 PLA                          ; Restore track
 BEQ L6727                    ; Branch if zero
 CMP $2F                      ; Compare with sector
 BEQ L6727                    ; Branch if equal
 LDA #$20                     ; Error code
 BNE L6708                    ; Jump to error return
L6727 LDY #$05                ; Index 5
 LDA ($B4),Y                  ; Get buffer address
 TAY                          ; Transfer to Y
 LDA L68B9,Y                  ; Get buffer size
 CMP $2D                      ; Compare with read size
 BNE L66CA                    ; Branch if not equal
 PLP
 BCC L6752                    ; Branch if carry clear
 JSR L69DC                    ; Verify data
 PHP
 BCS L66CA                    ; Branch if error
 PLP
 LDX #$00                     ; Zero value
 STX $C1                      ; Clear parameter
 JSR L69C2                    ; Process data
 LDX $05F8                    ; Get slot
L6747 CLC
L6748 BIT $38                 ; No operation
 LDY #$0D                     ; Index 13
 STA ($B4),Y                  ; Store error code
 LDA $C088,X                  ; Deselect drive
 RTS
* Read data
L6752 JSR L692A               ; Read data
 BCC L6747                    ; Branch if successful
 LDA #$10                     ; Error code
 BCS L6748+1                  ; Jump to error return
* Set volume
L675B PHA                     ; Save volume
 LDY #$01                     ; Index 1
 LDA ($B6),Y                  ; Get parameter
 ROR
 PLA                          ; Restore volume
 BCC L676C                    ; Branch if bit 0 clear
 ASL
 JSR L676C                    ; Set volume
 LSR $0478                    ; Shift volume
 RTS
L676C STA $2E                 ; Store volume
 JSR L678F                    ; Get drive index
 LDA $0478,Y                  ; Get volume
 BIT $BA                      ; Check flag
 BMI L677B                    ; Branch if negative
 LDA $04F8,Y                  ; Get volume
L677B STA $0478               ; Store volume
 LDA $2E                      ; Get volume
 BIT $BA                      ; Check flag
 BMI L6787                    ; Branch if negative
 STA $04F8,Y                  ; Store volume
L6787 BPL L678C               ; Branch if positive
 STA $0478,Y                  ; Store volume
L678C JMP L6AA0               ; Jump to drive handler
* Get drive index
L678F TXA
 LSR
 LSR
 LSR
 LSR
 TAY                          ; Transfer to Y
 RTS
* Reset drive
L6796 PHA                     ; Save parameter
 LDY #$02                     ; Index 2
 LDA ($B4),Y                  ; Get command
 ROR
 ROR $BA                      ; Rotate flag
 JSR L678F                    ; Get drive index
 PLA                          ; Restore parameter
 ASL
 BIT $BA                      ; Check flag
 BMI L67AA                    ; Branch if negative
 STA $04F8,Y                  ; Store parameter
L67AA BPL L67AF               ; Branch if positive
 STA $0478,Y                  ; Store parameter
L67AF RTS
* Format disk
L67B0 LDY #$03                ; Index 3
 LDA ($B4),Y                  ; Get track
 STA $BB                      ; Store track
 LDA #$AA                     ; Value $AA
 STA $B8                      ; Store pattern
 LDY #$56                     ; Value 86
 LDA #$00                     ; Zero value
 STA $BC                      ; Clear track counter
L67C0 STA L6C00+$FF,Y         ; Clear buffer
 DEY
 BNE L67C0                    ; Continue clearing
L67C6 STA L6C00,Y             ; Clear buffer
 DEY
 BNE L67C6                    ; Continue clearing
 LDA #$50                     ; Parameter
 JSR L6796                    ; Reset drive
 LDA #$28                     ; Value 40
 STA $BD                      ; Store sector count
L67D5 LDA $BC                 ; Get track
 JSR L675B                    ; Set volume
 JSR L680E                    ; Format track
 LDA #$08                     ; Error code
 BCS L6805                    ; Branch if error
 LDA #$30                     ; Value 48
 STA $76A2                    ; Store retry count
L67E6 SEC
 DEC $76A2                    ; Decrement retry count
 BEQ L6805                    ; Branch if zero
 JSR L6A44                    ; Read/write sector
 BCS L67E6                    ; Continue retry if error
 LDA $2D                      ; Get read size
 BNE L67E6                    ; Continue retry if not zero
 JSR L69DC                    ; Verify data
 BCS L67E6                    ; Continue retry if error
 INC $BC                      ; Increment track
 LDA $BC                      ; Get track
 CMP #$23                     ; Compare with 35
 BCC L67D5                    ; Continue if < 35
 CLC
 BCC L680A                    ; Jump ahead
L6805 LDY #$0D                ; Index 13
 STA ($B4),Y                  ; Store error code
 SEC
L680A LDA $C088,X             ; Deselect drive
 RTS
* Format track
L680E LDA #$00                ; Zero value
 STA $C0                      ; Clear sector counter
 LDY #$80                     ; Value 128
 BNE L6818                    ; Jump ahead
L6816 LDY $BD                 ; Get sector count
L6818 JSR L6D56               ; Write sector
 BCS L6888                    ; Branch if error
 JSR L692A                    ; Read data
 BCS L6888                    ; Branch if error
 INC $C0                      ; Increment sector counter
 LDA $C0                      ; Get sector counter
 CMP #$10                     ; Compare with 16
 BCC L6816                    ; Continue if < 16
 LDY #$0F                     ; Value 15
 STY $C0                      ; Store sector counter
 LDA #$30                     ; Value 48
 STA $76A2                    ; Store retry count
L6833 STA L68A9,Y             ; Store in buffer
 DEY
 BPL L6833                    ; Continue storing
 LDY $BD                      ; Get sector count
L683B JSR L6888               ; Format sector
 JSR L6888                    ; Format sector
 JSR L6888                    ; Format sector
 PHA
 PLA
 NOP
 DEY                          ; Decrement count
 BNE L683B                    ; Continue formatting
 JSR L6A44                    ; Read/write sector
 BCS L6872                    ; Branch if error
 LDA $2D                      ; Get read size
 BEQ L6868                    ; Branch if zero
 LDA #$10                     ; Value 16
 CMP $BD                      ; Compare with sector count
 LDA $BD                      ; Get sector count
 SBC #$01                     ; Subtract 1
 STA $BD                      ; Store updated count
 CMP #$05                     ; Compare with 5
 BCS L6872                    ; Branch if >= 5
 SEC
 RTS
L6863 JSR L6A44               ; Read/write sector
 BCS L686D                    ; Branch if error
L6868 JSR L69DC               ; Verify data
 BCC L6889                    ; Branch if successful
L686D DEC $76A2               ; Decrement retry count
 BNE L6863                    ; Continue retry
L6872 JSR L6A44               ; Read/write sector
 BCS L6882                    ; Branch if error
 LDA $2D                      ; Get read size
 CMP #$0F
 BNE L6882
 JSR L69DC
 BCC L680E
L6882 DEC $76A2               ; Decrement retry count
 BNE L6872                    ; Continue retry
 SEC
L6888 RTS
L6889 LDY $2D                 ; Get read size
 LDA L68A9,Y                  ; Get sector status
 BMI L686D                    ; Branch if negative
 LDA #$FF                     ; Value $FF
 STA L68A9,Y                  ; Mark sector as used
 DEC $C0                      ; Decrement sector counter
 BPL L6863                    ; Continue if positive
 LDA $BC                      ; Get track
 BNE L68A7                    ; Branch if not zero
 LDA $BD                      ; Get sector count
 CMP #$10                     ; Compare with 16
 BCC L6888                    ; Branch if < 16
 DEC $BD                      ; Decrement sector count
 DEC $BD                      ; Decrement sector count
L68A7 CLC
 RTS
* Sector status table
L68A9 HEX FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
* Sector mapping table
L68B9 HEX 000D0B09070503010E0C0A080604020F
* Data area
L68C9 DB $00                  ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $00                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
L68E8 DB $FF                  ; Input buffer
L68E9 DB $FF                  ; Input buffer
L68EA DB $FF                  ; Input buffer
L68EB DB $FF                  ; Input buffer
L68EC DB $FF                  ; Input buffer
L68ED DB $FF                  ; Input buffer
L68EE DB $FF                  ; Input buffer
L68EF DB $FF                  ; Input buffer
L68F0 DB $FF                  ; Input buffer
L68F1 DB $FF                  ; Input buffer
L68F2 DB $FF                  ; Input buffer
L68F3 DB $FF                  ; Input buffer
L68F4 DB $FF                  ; Input buffer
L68F5 DB $FF                  ; Input buffer
L68F6 DB $FF                  ; Input buffer
L68F7 DB $FF                  ; Input buffer
L68F8 DB $FF                  ; Input buffer
L68F9 DB $FF                  ; Input buffer
L68FA DB $FF                  ; Input buffer
L68FB DB $FF                  ; Input buffer
L68FC DB $FF                  ; Input buffer
L68FD DB $FF                  ; Input buffer
L68FE DB $FF                  ; Input buffer
L68FF DB $FF                  ; Input buffer
* Format disk
L6900 LDX #$02                ; Start at index 2
 LDY #$00                     ; Zero index
L6904 DEY
 LDA ($B8),Y                  ; Get data byte
 LSR
 ROL L6D00,X                  ; Rotate into address field
 LSR
 ROL L6D00,X                  ; Rotate into address field
 STA L6C00,Y                  ; Store in data field
 INX                          ; Increment index
 CPX #$56                     ; Compare with 86
 BCC L6904                    ; Continue if < 86
 LDX #$00                     ; Zero index
 TYA
 BNE L6904                    ; Continue if not zero
 LDX #$55                     ; Maximum index
L691E LDA L6D00,X             ; Get address field byte
 AND #$3F                     ; Mask to 6 bits
 STA L6D00,X                  ; Store updated byte
 DEX                          ; Decrement index
 BPL L691E                    ; Continue masking
 RTS
* Read data
L692A SEC
 STX $C2                      ; Store slot
 STX $76A4                    ; Store slot
 LDA $C08D,X                  ; Read data
 LDA $C08E,X                  ; Deselect drive
 BMI L69B4                    ; Branch if negative
 LDA L6D00                    ; Get address field byte
 STA $C1                      ; Store byte
 LDA #$FF                     ; Value $FF
 STA $C08F,X                  ; Write protect off
 ORA $C08C,X                  ; Select drive
 PHA
 PLA
 NOP
 LDY #$04                     ; Loop count
L694A PHA
 PLA
 JSR L69B9                    ; Write byte
 DEY                          ; Decrement loop count
 BNE L694A                    ; Continue loop
 LDA #$D5                     ; Value $D5
 JSR L69B8                    ; Write byte
 LDA #$AA                     ; Value $AA
 JSR L69B8                    ; Write byte
 LDA #$AD                     ; Value $AD
 JSR L69B8                    ; Write byte
 TYA
 LDY #$56                     ; Index 86
 BNE L6969                    ; Jump ahead
L6966 LDA L6D00,Y             ; Get address field byte
L6969 EOR L6C00+$FF,Y         ; XOR with data field
 TAX                          ; Transfer to X
 LDA L6B29,X                  ; Get encoded byte
 LDX $C2                      ; Get slot
 STA $C08D,X                  ; Write byte
 LDA $C08C,X                  ; Select drive
 DEY
 BNE L6966                    ; Continue writing
 LDA $C1                      ; Get byte
 NOP
L697E EOR L6C00,Y             ; XOR with data field
 TAX                          ; Transfer to X
 LDA L6B29,X                  ; Get encoded byte
 LDX $76A4                    ; Get slot
 STA $C08D,X                  ; Write byte
 LDA $C08C,X                  ; Select drive
 LDA L6C00,Y                  ; Get data field byte
 INY
 BNE L697E                    ; Continue writing
 TAX                          ; Transfer to X
 LDA L6B29,X                  ; Get encoded byte
 LDX $C2                      ; Get slot
 JSR L69BB                    ; Write byte
 LDA #$DE                     ; Value $DE
 JSR L69B8                    ; Write byte
 LDA #$AA                     ; Value $AA
 JSR L69B8                    ; Write byte
 LDA #$EB                     ; Value $EB
 JSR L69B8                    ; Write byte
 LDA #$FF                     ; Value $FF
 JSR L69B8                    ; Write byte
 LDA $C08E,X                  ; Deselect drive
L69B4 LDA $C08C,X             ; Select drive
 RTS
L69B8 CLC
L69B9 PHA
 PLA
L69BB STA $C08D,X             ; Write byte
 ORA $C08C,X                  ; Select drive
 RTS
* Process data
L69C2 LDY #$00                ; Zero index
L69C4 LDX #$56                ; Index 86
L69C6 DEX                     ; Decrement index
 BMI L69C4                    ; Branch if negative
 LDA L6C00,Y                  ; Get data field byte
 LSR L6D00,X                  ; Shift address field
 ROL                          ; Rotate into A
 LSR L6D00,X                  ; Shift address field
 ROL                          ; Rotate into A
 STA ($B8),Y                  ; Store in buffer
 INY
 CPY $C1                      ; Compare with count
 BNE L69C6                    ; Continue if not equal
 RTS
* Verify data
L69DC LDY #$20                ; Value 32
L69DE DEY
 BEQ L6A42                    ; Branch if zero
L69E1 LDA $C08C,X             ; Read data
 BPL L69E1                    ; Wait for data
L69E6 EOR #$D5                ; Compare with $D5
 BNE L69DE                    ; Branch if not equal
 NOP
L69EB LDA $C08C,X             ; Read data
 BPL L69EB                    ; Wait for data
 CMP #$AA                     ; Compare with $AA
 BNE L69E6                    ; Branch if not equal
 LDY #$56                     ; Index 86
L69F6 LDA $C08C,X             ; Read data
 BPL L69F6                    ; Wait for data
 CMP #$AD                     ; Compare with $AD
 BNE L69E6                    ; Branch if not equal
 LDA #$00                     ; Zero value
L6A01 DEY
 STY $C1                      ; Store index
L6A04 LDY $C08C,X             ; Read data
 BPL L6A04                    ; Wait for data
 EOR L6B00,Y                  ; XOR with decode table
 LDY $C1                      ; Get index
 STA L6D00,Y                  ; Store in address field
 BNE L6A01                    ; Continue if not zero
L6A13 STY $C1                 ; Store index
L6A15 LDY $C08C,X             ; Read data
 BPL L6A15                    ; Wait for data
 EOR L6B00,Y                  ; XOR with decode table
 LDY $C1                      ; Get index
 STA L6C00,Y                  ; Store in data field
 INY
 BNE L6A13                    ; Continue if not zero
L6A25 LDY $C08C,X             ; Read data
 BPL L6A25                    ; Wait for data
 CMP L6B00,Y                  ; Compare with decode table
 BNE L6A42                    ; Branch if not equal
L6A2F LDA $C08C,X             ; Read data
 BPL L6A2F                    ; Wait for data
 CMP #$DE                     ; Compare with $DE
 BNE L6A42                    ; Branch if not equal
 NOP
L6A39 LDA $C08C,X             ; Read data
 BPL L6A39                    ; Wait for data
 CMP #$AA                     ; Compare with $AA
 BEQ L6A9E                    ; Branch if equal
L6A42 SEC
 RTS
* Read/write sector
L6A44 LDY #$FC                ; Value -4
 STY $C1                      ; Store timeout
L6A48 INY
 BNE L6A4F                    ; Branch if not zero
 INC $C1                      ; Increment timeout
 BEQ L6A42                    ; Branch if zero (timeout)
L6A4F LDA $C08C,X             ; Read data
 BPL L6A4F                    ; Wait for data
L6A54 CMP #$D5                ; Compare with $D5
 BNE L6A48                    ; Branch if not equal
 NOP
L6A59 LDA $C08C,X             ; Read data
 BPL L6A59                    ; Wait for data
 CMP #$AA                     ; Compare with $AA
 BNE L6A54                    ; Branch if not equal
 LDY #$03                     ; Index 3
L6A64 LDA $C08C,X             ; Read data
 BPL L6A64                    ; Wait for data
 CMP #$96                     ; Compare with $96
 BNE L6A54                    ; Branch if not equal
 LDA #$00                     ; Zero value
L6A6F STA $C2                 ; Store checksum
L6A71 LDA $C08C,X             ; Read data
 BPL L6A71                    ; Wait for data
 ROL
 STA $C1                      ; Store value
L6A79 LDA $C08C,X             ; Read data
 BPL L6A79                    ; Wait for data
 AND $C1                      ; AND with value
 STA |$002C,Y                 ; Store in address
 EOR $C2                      ; XOR with checksum
 DEY
 BPL L6A6F                    ; Continue if positive
 TAY                          ; Transfer to Y
 BNE L6A42                    ; Branch if not zero
L6A8B LDA $C08C,X             ; Read data
 BPL L6A8B                    ; Wait for data
 CMP #$DE                     ; Compare with $DE
 BNE L6A42                    ; Branch if not equal
 NOP
L6A95 LDA $C08C,X             ; Read data
 BPL L6A95                    ; Wait for data
 CMP #$AA                     ; Compare with $AA
 BNE L6A42                    ; Branch if not equal
L6A9E CLC
 RTS
* Drive handler
L6AA0 STX $C4                 ; Store slot
 STA $C3                      ; Store volume
 CMP $0478                    ; Compare with current volume
 BEQ L6AFC                    ; Branch if equal
 LDA #$00                     ; Zero value
 STA $C1                      ; Clear counter
L6AAD LDA $0478               ; Get current volume
 STA $C2                      ; Store volume
 SEC
 SBC $C3                      ; Subtract target volume
 BEQ L6AEA                    ; Branch if equal
 BCS L6AC0                    ; Branch if >= target
 EOR #$FF                     ; Invert bits
 INC $0478                    ; Increment volume
 BCC L6AC5                    ; Jump ahead
L6AC0 ADC #$FE                ; Add -2
 DEC $0478                    ; Decrement volume
L6AC5 CMP $C1                 ; Compare with counter
 BCC L6ACB                    ; Branch if < counter
 LDA $C1                      ; Get counter
L6ACB CMP #$0C                ; Compare with 12
 BCS L6AD0                    ; Branch if >= 12
 TAY                          ; Transfer to Y
L6AD0 SEC
 JSR L6AEE                    ; Select drive
 LDA L6B11,Y                  ; Get delay value
 JSR L6B00                    ; Delay
 LDA $C2                      ; Get volume
 CLC
 JSR L6AF1                    ; Select drive
 LDA L6B1D,Y                  ; Get delay value
 JSR L6B00                    ; Delay
 INC $C1                      ; Increment counter
 BNE L6AAD                    ; Continue volume adjustment
L6AEA JSR L6B00               ; Delay
 CLC
L6AEE LDA $0478               ; Get current volume
L6AF1 AND #$03                ; Mask to 2 bits
 ROL
 ORA $C4                      ; Combine with slot
 TAX                          ; Transfer to X
 LDA $C080,X                  ; Select drive
 LDX $C4                      ; Restore slot
L6AFC RTS
 TAX
 LDY #$A0
L6B00 LDX #$11                ; Value 17
L6B02 DEX
 BNE L6B02                    ; Continue if not zero
 INC $BE                      ; Increment sector
 BNE L6B0B                    ; Branch if not zero
 INC $BF                      ; Increment track
L6B0B SEC
 SBC #$01                     ; Decrement A
 BNE L6B00                    ; Continue if not zero
 RTS
* Delay tables
L6B11 HEX 01302824201E1D1C1C1C1C1C
L6B1D HEX 702C26221F1E1D1C1C1C1C1C
* Disk data encoding/decoding tables
L6B29 HEX 96979A9B9D9E9FA6A7ABACADAEAFB2B3
 HEX B4B5B6B7B9BABBBCBDBEBFCBCDCECFD3
 HEX D6D7D9DADBDCDDDEDFE5E6E7E9EAEBEC
 HEX EDEEEFF2F3F4F5F6F7F9FAFBFCFDFEFF
 HEX B3B3A0E0B3C3C5B3A0E0B3C3C5B3A0E0
 HEX B3B3C5AAA082B3B3C5AAA082C5B3B3AA
 HEX 8882C5B3B3AA8882C5C4B3B088
 HEX 0001989902039C040506A0A1A2A3A4A5
 HEX 0708A8A9AA090A0B0C0DB0B10E0F1011
 HEX 1213B81415161718191AC0C1C2C3C4C5
 HEX C6C7C8C9CA1BCC1C1D1ED0D1D21FD4D5
 HEX 2021D822232425262728E0E1E2E3E429
 HEX 2A2BE82C2D2E2F303132F0F133343536
 HEX 3738F8393A3B3C3D3E3F
* Data buffers
L6C00 DS $100                 ; Data field buffer
L6D00 HEX 00000000000000000000000000000000
 HEX 00000000000000000000000000000000
 HEX 00000000000000000000000000000000
 HEX 00000000000000000000000000000000
 HEX 00000000000000000000000000000000
 HEX 000000000000
* Write sector
L6D56 SEC
 LDA $C08D,X                  ; Read data
 LDA $C08E,X                  ; Deselect drive
 BMI L6DBD                    ; Branch if negative
 LDA #$FF                     ; Value $FF
 STA $C08F,X                  ; Write protect off
 CMP $C08C,X                  ; Select drive
 PHA
 PLA
L6D69 JSR L6DC3               ; Write gap
 JSR L6DC3                    ; Write gap
 STA $C08D,X                  ; Write data
 CMP $C08C,X                  ; Select drive
 NOP
 DEY
 BNE L6D69                    ; Continue writing gap
 LDA #$D5                     ; Value $D5
 JSR L6DD5                    ; Write byte
 LDA #$AA                     ; Value $AA
 JSR L6DD5                    ; Write byte
 LDA #$96                     ; Value $96
 JSR L6DD5                    ; Write byte
 LDA $BB                      ; Get volume
 JSR L6DC4                    ; Write byte
 LDA $BC                      ; Get track
 JSR L6DC4                    ; Write byte
 LDA $C0                      ; Get sector
 JSR L6DC4                    ; Write byte
 LDA $BB                      ; Get volume
 EOR $BC                      ; XOR with track
 EOR $C0                      ; XOR with sector
 PHA                          ; Save checksum
 LSR
 ORA $B8                      ; OR with pattern
 STA $C08D,X                  ; Write data
 LDA $C08C,X                  ; Select drive
 PLA                          ; Restore checksum
 ORA #$AA                     ; OR with $AA
 JSR L6DD4                    ; Write byte
 LDA #$DE
 JSR L6DD5
 LDA #$AA
 JSR L6DD5
 LDA #$EB
 JSR L6DD5
 CLC
L6DBD LDA $C08E,X             ; Deselect drive
 LDA $C08C,X                  ; Select drive
L6DC3 RTS
* Write byte
L6DC4 PHA
 LSR
 ORA $B8                      ; OR with pattern
 STA $C08D,X                  ; Write data
 CMP $C08C,X                  ; Select drive
 PLA
 NOP
 NOP
 NOP
 ORA #$AA                     ; OR with $AA
L6DD4 NOP
L6DD5 NOP
 PHA
 PLA
 STA $C08D,X                  ; Write data
 CMP $C08C,X                  ; Select drive
 RTS
* Window parameters
L6DDF DB $00                  ; Window parameter
 DB $00                       ; Window parameter
L6DE1 DB $52                  ; Window parameter
L6DE2 DB $52                  ; Window parameter
L6DE3 DB $41                  ; Window parameter
L6DE4 DB $D9                  ; Window parameter
L6DE5 DB $44                  ; Window parameter
 DB $49                       ; Window parameter
L6DE7 DB $56                  ; Window parameter
 DB $49                       ; Window parameter
L6DE9 DB $53                  ; Window parameter
 DB $49                       ; Window parameter
 DB $4F                       ; Window parameter
 DB $4E                       ; Window parameter
 DB $20                       ; Window parameter
 DB $42                       ; Window parameter
 DB $59                       ; Window parameter
 DB $20                       ; Window parameter
 DB $5A                       ; Window parameter
 DB $45                       ; Window parameter
 DB $52                       ; Window parameter
 DB $CF                       ; Window parameter
 DB $49                       ; Window parameter
 DB $4C                       ; Window parameter
 DB $4C                       ; Window parameter
 DB $45                       ; Window parameter
 DB $47                       ; Window parameter
 DB $41                       ; Window parameter
 DB $4C                       ; Window parameter
 DB $20                       ; Window parameter
 DB $44                       ; Window parameter
 DB $49                       ; Window parameter
 DB $52                       ; Window parameter
 DB $D3                       ; Window parameter
* Program parameters
L6E01 DB $18                  ; Window mode
L6E02 DB $90                  ; Window parameter
L6E03 DB $05                  ; Window parameter
L6E04 DB $A0                  ; Window parameter
L6E05 DB $0D                  ; Window flag
L6E06 DB $91                  ; Column position
L6E07 DB $48                  ; Row position
L6E08 DB $38                  ; Window parameter
 DB $BD                       ; Window parameter
L6E0A DB $88                  ; Display mode
L6E0B DB $C0                  ; Row/column indicator
L6E0C DB $60                  ; Auto recalc flag
L6E0D DB $A9                  ; Display flag
L6E0E DB $00                  ; Parameter
L6E0F DB $85                  ; Flag
 DB $3F                       ; Parameter
L6E11 DB $A0                  ; Parameter
L6E12 DB $80                  ; Parameter
L6E13 DB $D0                  ; Parameter
L6E14 DB $02                  ; Parameter
L6E15 DB $A4                  ; Display width
L6E16 DB $45                  ; Window parameter
L6E17 DB $20                  ; Row offset
L6E18 DB $56                  ; Parameter
L6E19 DB $BC                  ; Parameter
L6E1A DB $B0                  ; Parameter
L6E1B DB $6B                  ; Parameter
L6E1C DB $20                  ; Column limit
L6E1D DB $2A                  ; Row limit
L6E1E DB $B8                  ; Parameter
L6E1F DB $B0                  ; Parameter
L6E20 DB $66                  ; Memory size low byte
L6E21 DB $E6                  ; Memory size high byte
L6E22 DB $3F                  ; Parameter
L6E23 DB $A5                  ; Parameter
L6E24 DB $3F                  ; Parameter
L6E25 DB $C9                  ; Parameter
 DB $10                       ; Parameter
 DB $90                       ; Parameter
 DB $EC                       ; Parameter
L6E29 DB $A0                  ; Parameter
L6E2A DB $0F                  ; Parameter
L6E2B DB $84                  ; Memory counter low byte
L6E2C DB $3F                  ; Memory counter high byte
L6E2D DB $A9                  ; Buffer length
L6E2E DB $30                  ; Input buffer
* Disk data verification code (embedded)
L6E2F DB $8D                  ; STA $0578
 DB $78
 DB $05
 DB $99                       ; STA $BFA8,Y
 DB $A8
 DB $BF
 DB $88                       ; DEY
 DB $10                       ; BPL -6
 DB $FA
 DB $A4                       ; LDY $45
 DB $45
 DB $20 ; BF87
 DB $87
 DB $BF
 DB $20                       ; JSR $BF87
 DB $87
 DB $BF
 DB $20                       ; JSR $BF87
 DB $87
 DB $BF
 DB $48                       ; PHA
 DB $68                       ; PLA
 DB $EA                       ; NOP
 DB $88                       ; DEY
 DB $D0                       ; BNE -15
 DB $F1
 DB $20                       ; JSR $B944
 DB $44
 DB $B9
 DB $B0                       ; BCS +35
 DB $23
 DB $A5                       ; LDA $2D
 DB $2D
 DB $F0                       ; BEQ +21
 DB $15
 DB $A9                       ; LDA #$10
 DB $10
 DB $C5                       ; CMP $45
 DB $45
 DB $A5                       ; LDA $45
 DB $45
 DB $E9                       ; SBC #$01
 DB $01
 DB $85                       ; STA $45
 DB $45
 DB $C9                       ; CMP #$05
 DB $05
 DB $B0                       ; BCS +17
 DB $11
 DB $38                       ; SEC
 DB $60                       ; RTS
 DB $20                       ; JSR $B944
 DB $44
 DB $B9
 DB $B0                       ; BCS +5
 DB $05
 DB $20                       ; JSR $B8DC
 DB $DC
 DB $B8
 DB $90                       ; BCC +28
 DB $1C
 DB $CE                       ; DEC $0578
 DB $78
 DB $05
 DB $D0                       ; BNE -15
 DB $F1
 DB $20                       ; JSR $B944
 DB $44
 DB $B9
 DB $B0                       ; BCS +11
 DB $0B
 DB $A5                       ; LDA $2D
 DB $2D
 DB $C9                       ; CMP #$0F
 DB $0F
 DB $D0                       ; BNE +5
 DB $05
 DB $20                       ; JSR $B8DC
 DB $DC
 DB $B8
 DB $90                       ; BCC -116
 DB $8C
 DB $CE                       ; DEC $0578
 DB $78
 DB $05
 DB $D0                       ; BNE -21
 DB $EB
 DB $38                       ; SEC
 DB $60                       ; RTS
 DB $A4                       ; LDY $2D
 DB $2D
 DB $B9                       ; LDA $BFA8,Y
 DB $A8
 DB $BF
 DB $30
 DB $DD
 DB $A9
 DB $FF
 DB $99
 DB $A8
 DB $BF
 DB $C6
 DB $3F
 DB $10
 DB $CA
 DB $A5
 DB $44
 DB $D0
 DB $0A
 DB $A5
 DB $45
 DB $C9
 DB $10
 DB $90
 DB $E5
 DB $C6
 DB $45
 DB $C6
 DB $45
 DB $18
 DB $60
 DB $FF
 DB $FF
L6EAA DB $FF                  ; Data area
L6EAB DB $FF                  ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $FF                       ; Data area
 DB $00
 DB $0D
 DB $0B
 DB $09
 DB $07
 DB $05
 DB $03
 DB $01
 DB $0E
 DB $0C
 DB $0A
 DB $08
 DB $06
 DB $04
 DB $02
 DB $0F
 DB $20
 DB $93
 DB $FE
 DB $AD
 DB $81
 DB $C0
 DB $AD
 DB $81
 DB $C0
 DB $A9
 DB $00
 DB $8D
 DB $00
 DB $E0
 DB $4C
 DB $44
 DB $B7
 DB $00
 DB $00
 DB $00
 DB $8D
 DB $63
 DB $AA
 DB $8D
 DB $70
 DB $AA
 DB $8D
 DB $71
 DB $AA
 DB $60
 DB $20
 DB $5B
 DB $A7
 DB $8C
 DB $B7
 DB $AA
 DB $60
 DB $20
 DB $7E
 DB $AE
 DB $AE
 DB $9B
 DB $B3
 DB $9A
 DB $20
 DB $16
 DB $A3
 DB $BA
 DB $8E
 DB $9B
 DB $B3
 DB $A9
 DB $09
 DB $4C
 DB $85
 DB $B3
 DB $84
 DB $48
 DB $85
 DB $49
 DB $A0
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
L6F28 DB $00                  ; Data buffer
L6F29 DB $00                  ; Data buffer
L6F2A DB $00                  ; Data buffer
L6F2B DB $00                  ; Data buffer
L6F2C DB $00                  ; Position buffer
L6F2D DB $00                  ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00                       ; Position buffer
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
L6FAB DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
*---------------------------------------------------------*
* Disassembled with The Flaming Bird Disassembler *
* (c) Phoenix corp. 1992,93 - All rights reserved *
*---------------------------------------------------------*
 TYP BIN
 ORG $000200
* Disassembled loader: $0200-$0400
L0200 JSR L5E4A
 JSR L0217
 JSR L5E57
 JSR L5DD2
 JSR L2CB7
 CMP #$FF
 BEQ L0216
 JMP L1BFE
L0216 RTS
L0217 TSX
 STX $7666
 LDA #$00
 STA $9B
 STA $712C
 JSR L0E0C
 JSR L1BFE
 BIT $6E0D
 BPL L0244
 LDX $6F2C
 LDA $70AC,X
 BMI L0242
 LDY $6F2D
 LDA $70AC,Y
 CMP #$FF
 BNE L0242
 JSR L4035
L0242 CLC
 RTS
L0244 LDA $9B
 PHA
 JSR L0276
 PLA
 CMP $9B
 BNE L0244
L024F LDX $712C
 BEQ L026C
 DEX
 DEX
 LDA $712E,X
 BNE L0266
 STX $712C
 LDA $712D,X
 CMP #$FC
 BNE L0266
 RTS
L0266 JSR L0303
 JMP L024F
L026C CLC
 RTS
L026E LDA #$03
 JSR L02C8
 JMP L0244
L0276 JSR L2CB7
 BMI L0281
 JSR L4035
 INC $9B
 RTS
L0281 CMP #$FF
 BNE L0286
 RTS
L0286 ASL
 BMI L028F
 JSR L408A
 INC $9B
 RTS
L028F ROR
 JSR L43E5
 BCS L0298
 JMP L02AA
L0298 AND #$E0
 CMP #$C0
 BNE L02A1
 JMP L0320
L02A1 INC $9B
L02A3 LDX $7666
 TXS
 JMP L1BFE
L02AA JSR L43D0
 PHA
 TAY
 LDA $545B,Y
 BMI L02B7
 JSR L0303
L02B7 PLA
 CMP #$09
 BNE L02BF
 JMP L02E6
L02BF CMP #$0A
 BNE L02C6
 JMP L02E6
L02C6 INC $9B
L02C8 ASL
 TAY
 LDX $712C
 CPX #$1E
 BCC L02D4
 JMP L02A3
L02D4 LDA $4FF8,Y
 STA $712D,X
 LDA $4FF9,Y
 STA $712E,X
 INX
 INX
 STX $712C
 RTS
L02E6 LDX $712C
 BNE L02EC
 RTS
L02EC DEX
 LDA $712D,X
 BEQ L02F5
 JSR L5DBE
L02F5 DEX
 LDA $712D,X
 CMP #$FF
 BNE L0302
 INC $9B
 STX $712C
L0302 RTS
L0303 LDX $712C
 BEQ L031F
 DEX
 LDA $712D,X
 BEQ L031F
 STA $68
 DEX
 LDA $712D,X
 STA $67
 STX $712C
 JSR L2902
 JMP L0303
L031F RTS
L0320 LDA $70AC,X
 INC $9B
 AND #$1F
 TAX
 LDA $505D,X
 SEC
 SBC #$01
 TAY
 LDA $50B3,X
 SBC #$00
 PHA
 TYA
 PHA
 LDA $546C,X
 AND #$20
 BNE L033F
 RTS
L033F JSR L026E
 JSR L4378
 BCS L034A
 JMP L02A3
L034A RTS
 LDA #$71
 BNE L0351
 LDA #$72
L0351 PHA
 JSR L1C04
 PLA
 STA $7588
 RTS
 LDX #$43
 LDY #$1D
 STX L7664
 STY $7665
 JSR L1C04
 LDA #$00
 STA $7662
L036C LDY $9B
 LDX $6F2D,Y
 LDA $70AC,X
 CMP #$F0
 BNE L038C
 JSR L42DC
 BCC L037E
 RTS
L037E JSR L4344
 BCS L0389
 JSR L03B3
 JMP L037E
L0389 JMP L03AD
L038C INC $7662
 LDA $7662
 PHA
 LDA L7664
 PHA
 LDA $7665
 PHA
 JSR L026E
 PLA
 STA $7665
 PLA
 STA L7664
 PLA
 STA $7662
 JSR L03B3
L03AD JSR L4378
 BCC L036C
 RTS
L03B3 JMP (L7664)
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 ORA ($60,X)
 ORA ($00,X)
 DB $03
 DB $0C
 CMP ($0B),Y
 DB $9C
 ORA $00,X
 BRK
 ORA ($00,X)
 BRK
 RTS
 ORA ($00,X)
 ORA ($EF,X)
 CLD
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 JMP (LE32C)
 ORA #$C4
 CMP $00
 DB $02
 DB $D7
 DB $FF
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 BRK
 PHP
 LDA |$00
 BRK
 JMP L0800
 BRK
 BRK
 BRK
 BRK
 ORA #$03


*---------------------------------------------------------*
 TYP BIN
 ORG $000000
 DB $76
 DB $E8
 DB $B7
 DB $4C
 DB $3A
 DB $DB
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $4C
 DB $99
 DB $E1
 DB $22
 DB $00
 DB $6B
 DB $00
 DB $00
 DB $FF
 DB $04
 DB $00
 DB $00
 DB $00
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $00
 DB $97
 DB $00
 DB $28
 DB $00
 DB $18
 DB $00
 DB $00
 DB $00
 DB $03
 DB $00
 DB $04
 DB $00
 DB $60
 DB $25
 DB $15
 DB $1A
 DB $07
 DB $00
 DB $00
 DB $FF
 DB $AA
 DB $04
 DB $00
 DB $BD
 DB $9E
 DB $81
 DB $9E
 DB $00
 DB $03
 DB $05
 DB $00
 DB $00
 DB $34
 DB $00
 DB $03
 DB $A2
 DB $5B
 DB $82
 DB $98
 DB $FE
 DB $D8
 DB $E8
 DB $B7
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $21
 DB $37
 DB $69
 DB $FF
 DB $55
 DB $52
 DB $00
 DB $07
 DB $5D
 DB $D3
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $38
 DB $DE
 DB $00
 DB $80
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $00
 DB $08
 DB $27
 DB $08
 DB $27
 DB $08
 DB $27
 DB $08
 DB $00
 DB $96
 DB $00
 DB $FF
 DB $00
 DB $96
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $00
 DB $FF
 DB $00
 DB $00
 DB $08
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $03
 DB $4C
 DB $00
 DB $00
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $00
 DB $00
 DB $00
 DB $88
 DB $FF
 DB $FF
 DB $FF
 DB $69
 DB $FF
 DB $00
 DB $0C
 DB $19
 DB $2A
 DB $60
 DB $EF
 DB $D8
 DB $98
 DB $29
 DB $A9
 DB $29
 DB $FF
 DB $00
 DB $9D
 DB $15
 DB $B8
 DB $D0
 DB $02
 DB $E6
 DB $B9
 DB $AD
 DB $05
 DB $02
 DB $C9
 DB $3A
 DB $B0
 DB $0A
 DB $C9
 DB $20
 DB $F0
 DB $EF
 DB $38
 DB $E9
 DB $30
 DB $38
 DB $E9
 DB $D0
 DB $60
 DB $80
 DB $4F
 DB $C7
 DB $52
 DB $00
 DB $FF
 DB $F6
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $00
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $FE
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $F6
 DB $00
 DB $01
 DB $00
 DB $00
 DB $00
 DB $00
 DB $FF
 DB $FF
 DB $F8
 DB $00
 DB $FF
 DB $FF
 DB $00
 DB $00
 DB $FF
 DB $FE
