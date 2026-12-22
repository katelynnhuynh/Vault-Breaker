			AREA project, CODE, READONLY
            EXPORT __main

RS          EQU 0x20   ; PA5
RW          EQU 0x40   ; PA6
EN          EQU 0x80   ; PA7

__main      PROC
            ; turn on GPIOA, GPIOB, and GPIOC
            LDR   R0, =0x40023830
            MOV   R1, #0x07
            STR   R1, [R0]

            ; set up the pins
            LDR   R0, =0x40020000    ; GPIOA
            LDR   R1, =0x40020800    ; GPIOC
            LDR   R5, =0x40020400    ; GPIOB

            ; configure GPIOA
            LDR   R2, =0x28005455
            STR   R2, [R0, #0x00]

            B     skip_pool
            LTORG
skip_pool
            ; configure GPIOC
            LDR   R2, =0x00005555
            STR   R2, [R1, #0x00]

            ; configure GPIOB (PB3 and PB5 LEDs)
            LDR   R2, =0x00000440
            STR   R2, [R5, #0x00]

            ; configure pull-ups for PC8 and PC9 buttons
            ; configure pull-down for PC10 sensor
            LDR   R2, =0x00250000
            STR   R2, [R1, #0x0C]

            BL    LCDInit

            ; sensor loop
restart
            LDR   R6, [R1, #0x10]
            AND   R7, R6, #0x400
            CMP   R7, #0x400
            BNE   restart

            MOV   R2, #0x80          ; top line
            BL    LCDCommand

            MOV   R3, #'U'
            BL    LCDData

            MOV   R3, #'N'
            BL    LCDData

            MOV   R3, #'A'
            BL    LCDData

            MOV   R3, #'U'
            BL    LCDData

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'H'
            BL    LCDData

            MOV   R3, #'O'
            BL    LCDData

            MOV   R3, #'R'
            BL    LCDData

            MOV   R3, #'I'
            BL    LCDData

            MOV   R3, #'Z'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'D'
            BL    LCDData

            MOV   R2, #0xC0          ; bottom line
            BL    LCDCommand

            MOV   R3, #'A'
            BL    LCDData

            MOV   R3, #'C'
            BL    LCDData

            MOV   R3, #'C'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'S'
            BL    LCDData

            MOV   R3, #'S'
            BL    LCDData

            BL    longdelay

            MOV   R2, #0x01          ; clear the screen
            BL    LCDCommand

            MOV   R2, #0x80          ; top line
            BL    LCDCommand

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'N'
            BL    LCDData

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'R'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'P'
            BL    LCDData

            MOV   R3, #'A'
            BL    LCDData

            MOV   R3, #'S'
            BL    LCDData

            MOV   R3, #'S'
            BL    LCDData

            MOV   R3, #'C'
            BL    LCDData

            MOV   R3, #'O'
            BL    LCDData

            MOV   R3, #'D'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #':'
            BL    LCDData

            BL    longdelay

            ; turn on LEDs
            LDR   R8, [R0, #0x14]
            ORR   R8, R8, #0x03
            STR   R8, [R0, #0x14]

            MOV   R8, #0x20
            STR   R8, [R5, #0x14]

            MOV   R12, #3            ; lives left

            ; Level 1
            MOV   R2, #0x01
            BL    LCDCommand

            MOV   R2, #0x80          ; top
            BL    LCDCommand

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'V'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'1'
            BL    LCDData

            MOV   R2, #0xC0          ; bottom
            BL    LCDCommand

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'I'
            BL    LCDData

            MOV   R3, #'M'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #':'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'3'
            BL    LCDData

            MOV   R3, #'0'
            BL    LCDData

            BL    delay

            ; start at 30 seconds
            MOV   R6, #3             ; tens digit
            MOV   R7, #0             ; ones digit

one_tens
            MOV   R2, #0xC6
            BL    LCDCommand

            ADD   R11, R6, #0x30
            MOV   R3, R11
            BL    LCDData

            BL    delay

one_ones
            MOV   R2, #0xC7
            BL    LCDCommand

            ADD   R11, R7, #0x30
            MOV   R3, R11
            BL    LCDData

            MOV   R4, #150
            MOV   R3, #10000
            MUL   R4, R4, R3

one_buttons
            LDR   R9, [R1, #0x10]

            ; checking red - win
            AND   R10, R9, #0x100
            CMP   R10, #0
            BEQ   one_red_release

            ; checking white - lose life
            AND   R10, R9, #0x200
            CMP   R10, #0
            BEQ.W one_white_release

            SUBS  R4, R4, #1
            BNE   one_buttons       ; second not over, keep checking

            ; decrement timer
            SUBS  R7, R7, #1
            BPL   one_ones

            ADD   R7, R7, #1

            ADD   R11, R6, R7
            CMP   R11, #0
            BEQ.W lose

            SUB   R6, R6, #1
            MOV   R7, #9
            B     one_tens

one_white_release
            LDR   R9, [R1, #0x10]
            AND   R10, R9, #0x200
            CMP   R10, #0
            BEQ   one_white_release

            BL    invalid_code
            BL    lose_life

            CMP   R12, #0
            BEQ.W lose

            ; redraw Level 1 without resetting the timer
            MOV   R2, #0x01
            BL    LCDCommand

            MOV   R2, #0x80
            BL    LCDCommand

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'V'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'1'
            BL    LCDData

            MOV   R2, #0xC0
            BL    LCDCommand

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'I'
            BL    LCDData

            MOV   R3, #'M'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #':'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            ; display the saved time
            ADD   R11, R6, #0x30
            MOV   R3, R11
            BL    LCDData

            ADD   R11, R7, #0x30
            MOV   R3, R11
            BL    LCDData

            B     one_tens

one_red_release
            ; wait for red button to be released
            LDR   R9, [R1, #0x10]
            AND   R10, R9, #0x100
            CMP   R10, #0
            BEQ   one_red_release

            B     one_red

one_red                         ; red is the right answer
            LDR   R8, [R5, #0x14]
            ORR   R8, R8, #0x08
            STR   R8, [R5, #0x14]

            ; clear LCD and position cursor for win message
            MOV   R2, #0x01
            BL    LCDCommand

            BL    delay

            MOV   R2, #0x80
            BL    LCDCommand

            ; display winning message
            BL    win

            ; wait so player can see winning message
            BL    longdelay

			; turn off green LED when moving to Level 2
            LDR   R8, [R5, #0x14]
            BIC   R8, R8, #0x08
            STR   R8, [R5, #0x14]

            ; clear then Level 2
            MOV   R2, #0x01
            BL    LCDCommand

            BL    delay

            ; position cursor at top line
            MOV   R2, #0x80
            BL    LCDCommand

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'V'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'2'
            BL    LCDData

            BL    longdelay

            BL    delay

            ; move cursor to bottom line
            MOV   R2, #0xC0
            BL    LCDCommand

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'I'
            BL    LCDData

            MOV   R3, #'M'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #':'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'4'
            BL    LCDData

            MOV   R3, #'5'
            BL    LCDData

            MOV   R6, #4
            MOV   R7, #5

			MOV R10, #5
			MOV R9, #1

level2_tens
            ; display tens digit
            MOV   R2, #0xC6
            BL    LCDCommand

            ADD   R11, R6, #0x30
            MOV   R3, R11
            BL    LCDData

            BL    delay

level2_ones
            ; display ones digit
            MOV   R2, #0xC7
            BL    LCDCommand

            ADD   R11, R7, #0x30
            MOV   R3, R11
            BL    LCDData

            MOV   R4, #150
            MOV   R3, #10000
            MUL   R4, R4, R3

two_buttons
            LDR   R2, [R1, #0x10]

            ; check red button
            AND   R3, R2, #0x100
            CMP   R3, #0
            BEQ   two_red

            ; check white button
            AND   R3, R2, #0x200
            CMP   R3, #0
            BEQ   two_white

            SUBS  R4, R4, #1
            BNE   two_buttons

            ; decrement timer
            SUBS  R7, R7, #1
            BPL   level2_ones

            ADD   R7, R7, #1

            ADD   R11, R6, R7
            CMP   R11, #0
            BEQ.W lose

            SUB   R6, R6, #1
            MOV   R7, #9
            B     level2_tens
			
two_red
            BL    delay
            B     two_red_release

two_white
            BL    delay
            B     two_white_release
			
two_red_release
            LDR   R2, [R1, #0x10]
            AND   R3, R2, #0x100
            CMP   R3, #0
            BEQ   two_red_release

            BL    delay

            LSL   R9, R9, #1
            ORR   R9, R9, #1
            B     two_check
            BL    delay

two_white_release
            LDR   R2, [R1, #0x10]
            AND   R3, R2, #0x200
            CMP   R3, #0
            BEQ   two_white_release

            BL    delay

            LSL   R9, R9, #1

two_check
            CMP   R9, #4
            BLT   two_buttons       ; waiting for second press

            CMP   R9, R10
            BEQ   two_right

            ; wrong code
            BL    invalid_code
            BL    lose_life

            CMP   R12, #0
            BEQ.W lose

            MOV   R9, #1             ; reset player's answer

            ; redraw Level 2 without resetting timer
            MOV   R2, #0x01
            BL    LCDCommand

            MOV   R2, #0x80
            BL    LCDCommand

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'V'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'2'
            BL    LCDData

            MOV   R2, #0xC0
            BL    LCDCommand

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'I'
            BL    LCDData

            MOV   R3, #'M'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #':'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            ; display saved time
            ADD   R11, R6, #0x30
            MOV   R3, R11
            BL    LCDData

            ADD   R11, R7, #0x30
            MOV   R3, R11
            BL    LCDData

            B     level2_tens

two_right
            ; Level 2 code is correct
            MOV   R2, #0x01
            BL    LCDCommand

            BL    delay

            MOV   R2, #0x80
            BL    LCDCommand

            BL    win
			
            ; turn green LED back on
            LDR   R8, [R5, #0x14]
            ORR   R8, R8, #0x08
            STR   R8, [R5, #0x14]
			
			BL    longdelay
			
level3
            ; clear then Level 3
            MOV   R2, #0x01
            BL    LCDCommand

            BL    delay

            ; position cursor at top line
            MOV   R2, #0x80
            BL    LCDCommand

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'V'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'3'
            BL    LCDData

            BL    longdelay

            BL    delay

            ; move cursor to bottom line
            MOV   R2, #0xC0
            BL    LCDCommand

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'I'
            BL    LCDData

            MOV   R3, #'M'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #':'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'6'
            BL    LCDData

            MOV   R3, #'0'
            BL    LCDData

            MOV   R6, #6
            MOV   R7, #0
			
			MOV R10, #12
			MOV R9, #1
			
level3_tens
            ; display tens digit
            MOV   R2, #0xC6
            BL    LCDCommand

            ADD   R11, R6, #0x30
            MOV   R3, R11
            BL    LCDData

            BL    delay

level3_ones
            ; display ones digit
            MOV   R2, #0xC7
            BL    LCDCommand

            ADD   R11, R7, #0x30
            MOV   R3, R11
            BL    LCDData

            MOV   R4, #150
            MOV   R3, #10000
            MUL   R4, R4, R3

level3_buttons
            LDR   R2, [R1, #0x10]

            ; check red button
            AND   R3, R2, #0x100
            CMP   R3, #0
            BEQ   three_red

            ; check white button
            AND   R3, R2, #0x200
            CMP   R3, #0
            BEQ   three_white

            SUBS  R4, R4, #1
            BNE   level3_buttons

            ; decrement timer
            SUBS  R7, R7, #1
            BPL   level3_ones

            ADD   R7, R7, #1
            ADD   R11, R6, R7
            CMP   R11, #0
            BEQ.W lose

            SUB   R6, R6, #1
            MOV   R7, #9
            B     level3_tens

three_red
            BL    delay

three_red_release
            LDR   R2, [R1, #0x10]
            AND   R3, R2, #0x100
            CMP   R3, #0
            BEQ   three_red_release

            BL    delay

            LSL   R9, R9, #1
            ORR   R9, R9, #1
            B     three_check

three_white
            BL    delay

three_white_release
            LDR   R2, [R1, #0x10]
            AND   R3, R2, #0x200
            CMP   R3, #0
            BEQ   three_white_release

            BL    delay

            LSL   R9, R9, #1

three_check
            CMP   R9, #8
            BLT   level3_buttons
            CMP   R9, R10
            BEQ   three_right

            ; wrong code
            BL    invalid_code
            BL    lose_life
            CMP   R12, #0
            BEQ.W lose

            MOV   R9, #1
			
			 ; redraw Level 2 without resetting timer
            MOV   R2, #0x01
            BL    LCDCommand

            MOV   R2, #0x80
            BL    LCDCommand

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'V'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'3'
            BL    LCDData

            MOV   R2, #0xC0
            BL    LCDCommand

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'I'
            BL    LCDData

            MOV   R3, #'M'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #':'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            ; display saved time
            ADD   R11, R6, #0x30
            MOV   R3, R11
            BL    LCDData

            ADD   R11, R7, #0x30
            MOV   R3, R11
            BL    LCDData

            B     level3_tens

three_right
            LDR   R8, [R5, #0x14]
            ORR   R8, R8, #0x08
            STR   R8, [R5, #0x14]

            MOV   R2, #0x01
            BL    LCDCommand

            BL    delay

            MOV   R2, #0x80
            BL    LCDCommand

            MOV   R2, #0x80          ; top line
            BL    LCDCommand

            MOV   R3, #'A'
            BL    LCDData

            MOV   R3, #'C'
            BL    LCDData

            MOV   R3, #'C'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'S'
            BL    LCDData

            MOV   R3, #'S'
            BL    LCDData
			
			MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'G'
            BL    LCDData

            MOV   R3, #'R'
            BL    LCDData

            MOV   R3, #'A'
            BL    LCDData

            MOV   R3, #'N'
            BL    LCDData

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'D'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'!'
            BL    LCDData

            B     stay

lose
            ; turn off green PB3
            LDR   R8, [R5, #0x14]
            BIC   R8, R8, #0x08
            STR   R8, [R5, #0x14]
			
            ; turn off red PA0
            LDR   R8, [R0, #0x14]
            BIC   R8, R8, #0x01
            STR   R8, [R0, #0x14]

            BL    longdelay

            ; turn off red PA1
            LDR   R8, [R0, #0x14]
            BIC   R8, R8, #0x02
            STR   R8, [R0, #0x14]

            BL    longdelay

            ; turn off red PB5
            LDR   R8, [R5, #0x14]
            BIC   R8, R8, #0x20
            STR   R8, [R5, #0x14]

            BL    longdelay

            ; display SECURITY_ALERTED
            MOV   R2, #0x01
            BL    LCDCommand

            MOV   R2, #0x80
            BL    LCDCommand

            MOV   R3, #'S'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'C'
            BL    LCDData

            MOV   R3, #'U'
            BL    LCDData

            MOV   R3, #'R'
            BL    LCDData

            MOV   R3, #'I'
            BL    LCDData

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'Y'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'A'
            BL    LCDData

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'R'
            BL    LCDData

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'D'
            BL    LCDData

            MOV   R2, #0xC0
            BL    LCDCommand

            MOV   R3, #'Y'
            BL    LCDData

            MOV   R3, #'O'
            BL    LCDData

            MOV   R3, #'U'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #'O'
            BL    LCDData

            MOV   R3, #'S'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'!'
            BL    LCDData

stay
            B     stay
            ENDP

            LTORG

LCDInit     FUNCTION
            ; send the LCD setup commands
            PUSH  {LR}

            MOV   R2, #0x38
            BL    LCDCommand

            MOV   R2, #0x0C
            BL    LCDCommand

            MOV   R2, #0x01
            BL    LCDCommand

            MOV   R2, #0x06
            BL    LCDCommand

            POP   {LR}
            BX    LR
            ENDP

LCDCommand  FUNCTION
            STRB  R2, [R1, #0x14]

            LDR   R2, [R0, #0x14]
            BIC   R2, R2, #0xE0
            ORR   R2, R2, #EN
            STR   R2, [R0, #0x14]

            PUSH  {LR}
            BL    delay

            LDR   R2, [R0, #0x14]
            BIC   R2, R2, #0xE0
            STR   R2, [R0, #0x14]

            POP   {LR}
            BX    LR
            ENDP

LCDData     FUNCTION
            STRB  R3, [R1, #0x14]

            LDR   R3, [R0, #0x14]
            BIC   R3, R3, #0xE0
            ORR   R3, R3, #EN
            ORR   R3, R3, #RS
            STR   R3, [R0, #0x14]

            PUSH  {LR}
            BL    delay

            LDR   R3, [R0, #0x14]
            BIC   R3, R3, #0xE0
            ORR   R3, R3, #RS
            STR   R3, [R0, #0x14]

            POP   {LR}
            BX    LR
            ENDP

delay       FUNCTION
            PUSH  {R4, LR}
            LDR   R4, =12750

dl
            SUBS  R4, R4, #1
            BNE   dl

            POP   {R4, PC}
            ENDP

longdelay   FUNCTION
            PUSH  {R4, LR}
            LDR   R4, =10000000

ld
            SUBS  R4, R4, #1
            BNE   ld

            POP   {R4, PC}
            ENDP

invalid_code FUNCTION
            PUSH  {R2, R3, R11, LR}

            MOV   R2, #0x01
            BL    LCDCommand

            MOV   R2, #0x80
            BL    LCDCommand

            MOV   R3, #'I'
            BL    LCDData

            MOV   R3, #'N'
            BL    LCDData

            MOV   R3, #'V'
            BL    LCDData

            MOV   R3, #'A'
            BL    LCDData

            MOV   R3, #'L'
            BL    LCDData

            MOV   R3, #'I'
            BL    LCDData

            MOV   R3, #'D'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'C'
            BL    LCDData

            MOV   R3, #'O'
            BL    LCDData

            MOV   R3, #'D'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            ; keep message visible
            BL    longdelay

            POP   {R2, R3, R11, PC}
            ENDP

lose_life   FUNCTION
            SUBS  R12, R12, #1

            CMP   R12, #2
            BNE   ll_not_two

            ; 3 to 2 lives: PB5 off only
            LDR   R8, [R5, #0x14]
            BIC   R8, R8, #0x20
            STR   R8, [R5, #0x14]

            BX    LR

ll_not_two
            CMP   R12, #1
            BNE   ll_not_one

            ; 2 to 1 lives: PA1 off
            LDR   R8, [R0, #0x14]
            BIC   R8, R8, #0x02
            STR   R8, [R0, #0x14]

            BX    LR

ll_not_one
            ; 1 to 0 lives: PA0 off
            LDR   R8, [R0, #0x14]
            BIC   R8, R8, #0x01
            STR   R8, [R0, #0x14]

            BX    LR
            ENDP

win         FUNCTION
            PUSH  {LR}

            MOV   R3, #'C'
            BL    LCDData

            MOV   R3, #'R'
            BL    LCDData

            MOV   R3, #'A'
            BL    LCDData

            MOV   R3, #'C'
            BL    LCDData

            MOV   R3, #'K'
            BL    LCDData

            MOV   R3, #'E'
            BL    LCDData

            MOV   R3, #'D'
            BL    LCDData

            MOV   R3, #' '
            BL    LCDData

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'H'
            BL    LCDData

            MOV   R3, #'A'
            BL    LCDData

            MOV   R3, #'T'
            BL    LCDData

            MOV   R3, #'!'
            BL    LCDData

            POP   {PC}
            ENDP

            END