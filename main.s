;	A chess game on the STUMP Board featuring a chess clock!
;	October 25th, 2024
;	By Sanjay Krishna Rao

main		org  0x0000
init            org  0x0000 ; Setup program
        bra globptr_init
        globptr defw $1200
globptr_init    org 0x0002
        ld r6, globptr ; R6 will be the "globals" pointer: 0x1000
        bra board_init
initial_board   org 0x0004
        data &0002
        data &0003
        data &0004
        data &0005
        data &0006
        data &0004
        data &0003
        data &0002
        data &0001
        data &0001
        data &0001
        data &0001
        data &0001
        data &0001
        data &0001
        data &0001
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0009
        data &0009
        data &0009
        data &0009
        data &0009
        data &0009
        data &0009
        data &0009
        data &000a
        data &000b
        data &000c
        data &000d
        data &000e
        data &000c
        data &000b
        data &000a
board_init ; Copy 64 words (initial board pos) to 0x1000 (board)
        mov r3, r7
        sub r3, r3, #5 ; 0x39 now
        mov r5, r0
        board_init_copy_loop ; Copy, check, increment
            cmp r5, r3
            beq update_board_init
            ld r4, [r5, #4]
            st r4, [r6, r5]
            add r5, r5, #1
            bra board_init_copy_loop

        update_board_init
        ; STACK POINTER: R5 is now the STACK POINTER
        mov r5, r6

        ; Time to call updateBoardDisplay
        ; Stack LR then stack 0 for updateBoardDisplay
        add r1, r7, #5
        ; Stack it
        sub r5, r5, #2
        st r1, [r5]
        st r0, [r5, #1]

        ld r7, [r7]
        defw $1300 ; Points to dispatch center
        ; Set the current colour to white
        ld r1, [r7, #1]
        add r7, r7, #1
        defw $42

        add r2, r0, #8
        st r2, [r6, r1]

        ; Zero out the chess clocks
        add r2, r0, #4
        mov r3, r0
        zero_clocks
                cmp r3, r2
                beq display_clearing
                add r1, r1, #1
                st r0, [r6, r1]

                add r3, r3, #1
                bra zero_clocks

display_clearing
        ; Clear the LCD display by zeroing it out
        ld r1, [r7, #1]
        add r7, r7, #1
        defw $ff40
        ld r2, [r7, #1]
        add r7, r7, #1
        defw $80

        mov r3, r0
        ; Loop and zero the display
        display_clearing_loop
                st r0, [r1, r3]

                add r3, r3, #1
                cmp r3, r2
                blt display_clearing_loop

        ; Next, load the clock strings
        ld r1, [r7, #2]
        ld r2, [r7, #2]
        add r7, r7, #2
        defw $ff40
        defw $1618

        add r3, r0, #5
        add r3, r3, #15
        whiteClockDisplayLoop
                cmp r3, r0
                beq whiteClockDisplayLoopEnd
                sub r3, r3, #1
                ld r4, [r2, r3]
                st r4, [r1, r3]
                bra whiteClockDisplayLoop
        whiteClockDisplayLoopEnd

        ld r1, [r7, #2]
        ld r2, [r7, #2]
        add r7, r7, #2
        defw $ff54
        defw $162c

        add r3, r0, #5
        add r3, r3, #15
        blackClockDisplayLoop
                cmp r3, r0
                beq blackClockDisplayLoopEnd
                sub r3, r3, #1
                ld r4, [r2, r3]
                st r4, [r1, r3]
                bra blackClockDisplayLoop
        blackClockDisplayLoopEnd

        ; FINALLY: Load the clock minutes onto the timers positions
        ld r1, [r7, #2]
        ld r2, [r7, #2]
        add r7, r7, #2
        defw $ff50
        defw $47
        ld r2, [r6, r2]

        ; Add ascii 0
        ld r3, [r7, #2]
        add r2, r2, r3
        add r7, r7, #1
        defw &30

        ; Store it into the r1
        st r2, [r1]
        ; Repeat for black
        ld r1, [r7, #1]
        add r7, r7, #1
        defw $ff64
        st r2, [r1]

gameLoop
        ; Time to call promptUserMove
        ; Stack LR then stack 0 for updateBoardDisplay
        add r1, r7, #6
        ; Stack it
        sub r5, r5, #2
        st r1, [r5]
        add r1, r0, #2
        st r1, [r5, #1]
        ld r7, [r7]
        defw $1300 ; Points to dispatch center
        ; Stack the return value for later use
        sub r5, r5, #1
        st r1, [r5]

        ; Obtain the RTC's second and minute values
        ; First write 0 then 1 to ff9f
        set_clock_signals_gameloop
                ld r1, [r7, #1]
                add r7, r7, #1
                defw $ff9f

                add r2, r0, #1
                st r2, [r1]
                st r0, [r1]

                ; Now read the status
                read_clock_gameloop
                        ld r2, [r1]
                        tst r2, #4
                        bne read_clock_gameloop
                        tst r2, #2
                        beq set_clock_signals_gameloop

                ; Now read the RTC values
                sub r5, r5, #2
                ld r2, [r1, #-7]
                st r2, [r5, #1]
                ld r2, [r1, #-6]
                st r2, [r5]

        ; Swap the team colours
        ; Offset 0x42, load using PC offset method
        ld r4, [r7, #1]
        add r7, r7, #1
        defw &42
        ld r3, [r6, r4]
        ; Pop the RTC values
        ld r1, [r5, #1]
        ld r2, [r5]
        add r5, r5, #2

        ; If 0, change to 8 (3b100). Otherwise change to 0
        cmp r3, r0
        bne gameLoopWhite
                        add r3, r0, #8
                        st r3, [r6, r4]
                        ; Update black's chess clock
                        ld r3, [r7, #1]
                        add r7, r7, #1
                        defw $43
                        add r3, r3, r6

                        st r2, [r3]
                        st r1, [r3, #1]
                        bra gameLoopCheckReturn

        gameLoopWhite
                        st r0, [r6, r4]
                        ; Update white's chess clock
                        ld r3, [r7, #1]
                        add r7, r7, #1
                        defw $45
                        add r3, r3, r6

                        st r2, [r3]
                        st r1, [r3, #1]

        gameLoopCheckReturn
        ; Check return value
        ld r1, [r5]
        add r5, r5, #1

        cmp r1, r0
        beq gameLoop

        ; Checkmate! Game over, display win message
        add r2, r0, #2
        cmp r2, r1
        bne stop
        ; If we're here, the current colour wins by timeout
        ld r1, [r7, #2]
        ld r2, [r7, #2]
        add r7, r7, #2
        defw $ff68
        defw $1640
        ; Add 20 if black is current colour
        ld r3, [r7, #1]
        add r7, r7, #1
        defw $42
        ld r3, [r6, r3]
        cmp r3, r0
        bne whiteWon
        add r2, r2, #15
        add r2, r2, #5

        whiteWon
        add r3, r0, #5
        add r3, r3, #15
        timeoutDisplayLoop
                cmp r3, r0
                beq timeoutDisplayLoopEnd
                sub r3, r3, #1
                ld r4, [r2, r3]
                st r4, [r1, r3]
                bra timeoutDisplayLoop
        timeoutDisplayLoopEnd

stop
        ; Check if any button pressed
        ld r1, [r7, #1]
        add r7, r7, #1
        defw $ff95
        ld r1, [r1]

        cmp r1, r0
        beq stop

        mov r7, r0

; Methods
updateBoardDisplay  org 0x0500
    ; Push registers to stack
    sub r5, r5, #4
    st r1, [r5, #3]
    st r2, [r5, #2]
    st r3, [r5, #1]
    st r4, [r5]

    mov r1, r0 ; row
    mov r2, r0 ; col
    mov r4, r0 ; offset

    outer_updateBoardDisplay_loop
        cmp r1, #8
        beq end_updateBoardDisplay
        add r1, r1, #1
        mov r2, r0
        inner_updateBoardDisplay_loop
            cmp r2, #8
            beq outer_updateBoardDisplay_loop
            
            ; Need some more registers.. Stack r2 and r1.
            sub r5, r5, #2
            st r1, [r5, #1]
            st r2, [r5]

            ; Need globalptr + 0x41: matrixStartPtr
            add r1, r0, #15  
            add r1, r1, r1      ; r1 = 0x1e
            add r1, r1, r1      ; r1 = 0x3c
            add r1, r1, #5      ; r1 = 0x41
            ld r1, [r6, r1]

            ; Get piece
            ld r2, [r6, r4]

            ; Store a value
            ; If blank, just branch
            add r3, r0, r0
            cmp r2, #0
            beq set_colour

            ; Get offset
            add r3, pc, #7 ; TODO: This is a magic number!
            ; Check the third bit
            tst r2, #8
            bne notBlackPiece
            add r3, r3, #6 ; TODO: This is a magic number!
            notBlackPiece
                and r2, r2, #7 ; Add lowest bits -1 as offset
                sub r2, r2, #1
                ld r3, [r3, r2] ; Load colour
                bra set_colour

            colours ; piece colours
                wpawn   defw &0003
                wrook   defw &001c
                wknight defw &00fc
                wbishop defw &00e0
                wqueen  defw &00e3
                wking   defw &00ff
                bpawn   defw &0001
                brook   defw &0004
                bknight defw &0024
                bbishop defw &0020
                bqueen  defw &0041
                bking   defw &0049

            set_colour
            st r3, [r1, r4]

            ; Restore registers
            ld r2, [r5]
            ld r1, [r5, #1]
            add r5, r5, #2

            add r4, r4, #1
            add r2, r2, #1 

            bra inner_updateBoardDisplay_loop

    end_updateBoardDisplay

    ; Restore registers
    ld r1, [r5, #3]
    ld r2, [r5, #2]
    ld r3, [r5, #1]
    ld r4, [r5]
    add r5, r5, #4

    ; Pop LR
    add r5, r5, #1
    ld r7, [r5, #-1]

isMoveLegal  org 0x0600
        ; Restore R2 since used for branch
        ld r2, [r5, #1]
        ld r1, [r5, #2]

        ; Push registers to stack
        sub r5, r5, #4
        st r1, [r5, #3]
        st r2, [r5, #2]
        st r3, [r5, #1]
        st r4, [r5]

        ; r1 contains row 1, r2 col 1, r3 row 2, r4 col 2
        ; Let's store variables in a table, r4 as the base
        add r4, r7, #6 ; TODO: Magic number!
        st r1, [r4]
        st r2, [r4, #1]
        st r3, [r4, #2]
        
        ; Pop col2 into r1 and store it too
        ld r1, [r5]
        st r1, [r4, #3]
        bra afterIsMoveLegalTable

        row1 defw &0000
        col1 defw &0000
        row2 defw &0000
        col2 defw &0000
        piece1 defw &0000
        piece2 defw &0000
        colour defw &0000

        afterIsMoveLegalTable
        ; Check if moving to the same square
        ld r1, [r4]
        cmp r1, r3
        bne isMoveLegalDifferentSquares
                ld r1, [r4, #1]
                ld r2, [r4, #3]
                cmp r1, r2
                beq returnFalsePreprocess

        isMoveLegalDifferentSquares
        ; Let's get the piece and store it
        ; 8 * row1 + col1
        ; Doubling thrice = Multiplication by 8
        ld r1, [r4]
        add r1, r1, r1
        add r1, r1, r1
        add r1, r1, r1

        ld r2, [r4, #1]
        add r1, r1, r2
        ; Store piece
        ld r1, [r6, r1]
        st r1, [r4, #4]

        ; If 0, return false
        cmp r1, r0
        beq returnFalsePreprocess

        ; Get piece colour
        tst r1, #8
        beq isMoveLegalWhitePiece
        isMoveLegalBlackPiece
                add r2, r0, #0
                st r2, [r4, #6]
                bra afterColourCheck
        isMoveLegalWhitePiece
                add r2, r0, #1
                st r2, [r4, #6]
        afterColourCheck

        ; Let's get piece 2 and store it now
        ; 8 * row2 + col2
        ld r1, [r4, #2]
        add r1, r1, r1
        add r1, r1, r1
        add r1, r1, r1

        ld r2, [r4, #3]
        add r1, r1, r2
        ; Store piece
        ld r1, [r6, r1]
        st r1, [r4, #5]

        ; Check if colours are same
        ; Load 0x42 into r1
        ld r1, [r7, #1]
        add r7, r7, #1
        defw &42
        ld r1, [r6, r1]     ; r1 = currentColour

        ; Check if piece is the same colour
        ld r2, [r4, #4]
        and r2, r2, #8
        st r2, [r4, #6]
        cmp r2, r1
        bne returnFalsePreprocess

        ; Check if trying to take same colour
        ; TODO: White needs shifting
        ld r2, [r4, #5]
        cmp r2, r0
        beq emptyPiece
        and r2, r2, #8
        cmp r2, r1
        beq returnFalsePreprocess
        emptyPiece
        bra afterReturnFalsePreprocess

        returnFalsePreprocess
                ; Need to load 0x800 into r1, quite simple actually using defw
                ld r1, [r7, #1]
                mov r7, r1
                defw &800
                
        afterReturnFalsePreprocess
        ; Big switch statement
        ; TODO: If jump more than 128 away can't do it... annoying. Probably need table + orgs
        ld r2, [r4, #4]
        and r2, r2, #7 ; obtain [2:0]
        
        ; Branch to imlPieceOffsetTable + piece
        ld r7, [r7, r2]

        imlPieceOffsetTable
        defw &0000 ; pawn index is 1, so index 0 is blank
        offsetPawn defw &680
        offsetRook defw &6c0
        offsetKnight defw &740
        offsetBishop defw &780
        offsetQueen defw &6c0
        offsetKing defw &7d0
        
        pawn            org 0x680
                ld r2, [r4]
                ld r3, [r4, #2]
                
                ; Rule 1: No more than one forward unless at startpos
                cmp r1, r0
                beq imlPawnBlack
                imlPawnWhite
                        sub r3, r2, r3
                        ; r2 contains row1
                        cmp r2, #6
                        bne imlPawnWhiteMove1
                        cmp r3, #2
                        bne imlPawnWhiteMove1
                        bra sidewaysCheck
                        imlPawnWhiteMove1
                                cmp r3, #1
                                bne returnFalsePawn
                                bra sidewaysCheck
                imlPawnBlack
                        sub r3, r3, r2
                        ; r2 contains row1
                        cmp r2, #1
                        bne imlPawnBlackMove1
                        cmp r3, #2
                        bne imlPawnBlackMove1
                        bra sidewaysCheck
                        imlPawnBlackMove1
                                cmp r3, #1
                                bne returnFalsePawn
                                bra sidewaysCheck

                sidewaysCheck
                        ; Take sideways only if there is a piece
                        ld r2, [r4, #1]
                        ld r3, [r4, #3]
                        cmp r3, r2
                        beq forwardsTakeCheck
                        sub r3, r3, r2
                        cmp r3, r0
                        bgt positiveSidewaysMove
                        neg r3, r3
                        positiveSidewaysMove
                        cmp r3, #1
                        bgt returnFalsePawn
                        ld r2, [r4, #5] ; r2 = piece2
                        cmp r2, r0
                        ; TODO: Not directional now
                        beq returnFalsePawn
                        bra returnTruePawn

                forwardsTakeCheck
                        ld r2, [r4, #5] ; r2 = piece2
                        cmp r2, r0
                        bne returnFalsePawn
                        bra returnTruePawn

                returnFalsePawn
                        ld r1, [r7, #1]
                        mov r7, r1
                        defw &800
                returnTruePawn
                        ld r1, [r7, #1]
                        mov r7, r1
                        defw &802
        rook            org 0x6c0
                ; Get c1, c2
                ld r2, [r4, #1]
                ld r3, [r4, #3]
                cmp r2, r3
                beq imlRookColumnsEqual
                ; Check if rows equal
                ld r2, [r4]
                ld r3, [r4, #2]
                cmp r2, r3
                bne returnFalseRook
                bra imlRookRowsEqual
                
                imlRookColumnsEqual
                        ; Now we must check if there is a piece in the way
                        ld r1, [r4]
                        ld r2, [r4, #2]
                        cmp r1, r2
                        blt imlRookColumnsEqualPieceCheckIncrement
                        ld r2, [r4]
                        ld r1, [r4, #2]
                        imlRookColumnsEqualPieceCheckIncrement
                        add r1, r1, #1
                        imlRookColumnsEqualPieceCheck
                                cmp r1, r2
                                beq returnTrueRook
                                ; Stack r1, r2, r3
                                ; Push registers to stack
                                sub r5, r5, #3
                                st r1, [r5, #2]
                                st r2, [r5, #1]
                                st r3, [r5]

                                ; Get piece at (r1, col2)
                                ; 8 * r1 + col2
                                add r1, r1, r1
                                add r1, r1, r1
                                add r1, r1, r1

                                ld r2, [r4, #1]
                                add r1, r1, r2
                                ; Load piece
                                ld r1, [r6, r1]
                                cmp r1, r0
                                ; Restore registers
                                ld r1, [r5, #2]
                                ld r2, [r5, #1]
                                ld r3, [r5]
                                add r5, r5, #3
                                bne returnFalseRook

                                add r1, r1, #1
                                bra imlRookColumnsEqualPieceCheck
                imlRookRowsEqual
                        ; Check if there is a piece in the way
                        ; Obtain row
                        ld r3, [r4]
                        add r3, r3, r3
                        add r3, r3, r3
                        add r3, r3, r3
                        ; r3 = 8 * row1 now
                        ; Loop and check now
                        ld r1, [r4, #1]
                        ld r2, [r4, #3]
                        cmp r1, r2
                        blt imlRookRowsEqualPieceCheckIncrement
                        ld r2, [r4, #1]
                        ld r1, [r4, #3]
                        imlRookRowsEqualPieceCheckIncrement
                        add r1, r1, #1
                        imlRookRowsEqualLoop2
                                cmp r1, r2
                                beq returnTrueRook
                                ; Stack r1, r2, r3
                                ; Push registers to stack
                                sub r5, r5, #3
                                st r1, [r5, #2]
                                st r2, [r5, #1]
                                st r3, [r5]

                                add r3, r3, r1
                                ; Load piece
                                ld r3, [r6, r3]
                                cmp r3, r0
                                bne returnFalseRook

                                ; Restore registers
                                ld r1, [r5, #2]
                                ld r2, [r5, #1]
                                ld r3, [r5]
                                add r5, r5, #3

                                add r1, r1, #1
                                bra imlRookRowsEqualLoop2

                returnFalseRook
                        ; Go to bishop if this is a queen
                        ld r1, [r4, #4]
                        and r1, r1, #7
                        cmp r1, #5
                        beq bishop

                        ld r1, [r7, #1]
                        mov r7, r1
                        defw &800
                returnTrueRook
                        ld r1, [r7, #1]
                        mov r7, r1
                        defw &802

        knight          org 0x740
                ; Check c1 - c2
                ld r1, [r4, #1]
                ld r2, [r4, #3]
                sub r1, r1, r2
                ; Negate if needed
                cmp r1, r0
                bgt positiveKnightC1C2
                neg r1, r1
                positiveKnightC1C2
                cmp r1, #2
                bne imlKnightC1C2Not2
                imlKnightC1C2Is2
                        ; c1-c2 is 2, r2-r1 must be 1
                        ld r1, [r4]
                        ld r2, [r4, #2]
                        sub r1, r1, r2
                        ; abs
                        cmp r1, r0
                        bgt positiveKnightR1R2
                        neg r1, r1
                        positiveKnightR1R2
                        cmp r1, #1
                        beq returnTrueKnight
                        bra returnFalseKnight

                imlKnightC1C2Not2
                        ; c1-c2 must be 1
                        cmp r1, #1
                        bne returnFalseKnight
                        ; c1-c2 is 1, r2-r1 must be 2
                        ld r1, [r4]
                        ld r2, [r4, #2]
                        sub r1, r1, r2
                        ; abs
                        cmp r1, r0
                        bgt positiveKnightR1R22
                        neg r1, r1
                        positiveKnightR1R22
                        cmp r1, #2
                        beq returnTrueKnight
                        bra returnFalseKnight

                returnFalseKnight
                        ld r1, [r7, #1]
                        mov r7, r1
                        defw &800
                returnTrueKnight
                        ld r1, [r7, #1]
                        mov r7, r1
                        defw &802
        
        bishop          org 0x780
                ; Obtain abs(r2-r1)
                ld r2, [r4, #2]
                ld r1, [r4]
                sub r2, r2, r1
                cmp r2, r0
                bgt imlBishopR2R1Positive
                neg r2, r2
                imlBishopR2R1Positive
                ; Obtain abs(c2-c1)
                ld r3, [r4, #3]
                ld r1, [r4, #1]
                sub r3, r3, r1
                cmp r3, r0
                bgt imlBishopC2C1Positive
                neg r3, r3
                imlBishopC2C1Positive
                ; Compare equality: Must be equal for a diagonal
                cmp r2, r3
                bne returnFalseBishop

                ; Hardest part: finding a piece in the way
                ; Each iteration decrease or increase row depending on sign
                ld r2, [r4, #2]
                ld r1, [r4]
                mov r3, r0
                cmp r2, r1
                bgt imlBishopAddRow
                sub r3, r0, #2
                imlBishopAddRow
                add r3, r3, #1

                ; Find lower column and higher column and loop
                ld r1, [r4, #1]
                ld r2, [r4, #3]
                cmp r1, r2
                blt imlBishopR2GTR1
                ld r2, [r4, #1]
                ld r1, [r4, #3]
                ld r4, [r4, #2]
                neg r3, r3
                bra imlBishopIncrement  
                imlBishopR2GTR1
                ld r4, [r4]
                imlBishopIncrement
                add r1, r1, #1
                ; Goodbye r4
                sub r5, r5, #1
                st r4, [r5]
                imlBishopLoop
                        cmp r1, r2
                        ; Restore r4 in the case this is true
                        add r5, r5, #1
                        beq returnTrueBishop
                        sub r5, r5, #1
                        ; Stack r1, r2, r3
                        ; Push registers to stack
                        sub r5, r5, #4
                        st r1, [r5, #3]
                        st r2, [r5, #2]
                        st r3, [r5, #1]
                        st r4, [r5]
                        add r4, r3, r4

                        ; Obtain piece
                        ; r1 = r4 * 8
                        mov r1, r4
                        add r1, r1, r1
                        add r1, r1, r1
                        add r1, r1, r1

                        ; add r1
                        ld r2, [r5, #3]
                        add r1, r1, r2
                        ; Load piece
                        ld r1, [r6, r1]
                        cmp r1, r0

                        ; Restore registers
                        ld r1, [r5, #3]
                        ld r2, [r5, #2]
                        ld r3, [r5, #1]
                        ld r4, [r5]
                        add r5, r5, #4

                        ; Restore R4 just in case
                        add r5, r5, #1
                        bne returnFalseBishop
                        sub r5, r5, #1

                        add r1, r1, #1
                        add r4, r4, r3
                        bra imlBishopLoop                


                returnFalseBishop
                        ld r1, [r7, #1]
                        mov r7, r1
                        defw &800
                returnTrueBishop
                        ld r1, [r7, #1]
                        mov r7, r1
                        defw &802

        king            org 0x7d0
                ; Check c1 - c2
                ld r1, [r4, #1]
                ld r2, [r4, #3]
                sub r1, r1, r2
                ; Negate if needed
                cmp r1, r0
                bgt positiveKingC1C2
                neg r1, r1
                positiveKingC1C2
                cmp r1, #2
                blt checkKingR1R2
                bra returnFalse

                checkKingR1R2
                        ; Check r1 - r2
                        ld r1, [r4]
                        ld r2, [r4, #2]
                        sub r1, r1, r2
                        ; Negate if needed
                        cmp r1, r0
                        bgt positiveKingR1R2
                        neg r1, r1
                        positiveKingR1R2
                        cmp r1, #2
                        blt returnTrue
                        ; Will go to return false naturally as adjacent

        returnFalse     org 0x800
                add r1, r0, #0
                bra returnIsMoveLegal
        returnTrue      org 0x802
                add r1, r0, #1

        returnIsMoveLegal
        ; Restore registers
        ; ld r1, [r5, #3] no restoring, return value
        ld r2, [r5, #2]
        ld r3, [r5, #1]
        ld r4, [r5]
        add r5, r5, #4

        ; Pop LR
        ; Unorthodox pop because of R2 and R1
        add r5, r5, #3
        ld r7, [r5, #-3]

promptUserMove  org 0x08E0
        ; Stack registers
        sub r5, r5, #4
        st r1, [r5, #3]
        st r2, [r5, #2]
        st r3, [r5, #1]
        st r4, [r5]

        ; Start by restoring the chess clock of the given player
        pum_reset_rtc
                ; Load variable base: 43 or 45 depending on current colour
                ld r1, [r7, #1]
                add r7, r7, #1
                defw $43
                add r1, r1, r6

                ; Check if current colour is white: Add 2 if so
                ld r2, [r1, #-1]
                cmp r2, r0
                beq store_clock_values
                add r1, r1, #2

                store_clock_values
                        ; Load clock values and store them accordingly
                        ld r2, [r1, #1]
                        ld r3, [r7, #1]
                        add r7, r7, #1
                        defw $ff98
                        st r2, [r3]

                        add r3, r3, #1
                        ld r2, [r1]
                        st r2, [r3]

                        ; Now check for a valid ack signal
                        ack_check

                        ld r2, [r3, #6]
                        tst r2, #4
                        bne ack_check

                        tst r2, #2
                        beq store_clock_values

        ; Store base of variables table into R4
        mov r4, r7
        add r4, r4, #2
        bra pumInit
        col1Input defw &0000
        row1Input defw &0000
        col2Input defw &0000
        row2Input defw &0000
        digit defw &0000
        keypadAddress defw &ff94
        lcdLine4Address defw &ff7b
        pumPiece1 defw &0000
        pumPiece2 defw &0000
        pumPiece1Offset defw &0000
        pumPiece2Offset defw &0000
        buzzerAddress defw &ff92
        buzzerBusyAddress defw &ff93
        buzzerIllegalSound defw &8740
        buzzerLegalSound defw &8460
        ledAddress defw &ff97

        pumInit
        ; Reset digit to 0
        st r0, [r4, #4]
        bra inputLoop

        inputLoop       org 0x90f
                ; If digit is 4, process if the move is legal
                ld r1, [r4, #4]
                cmp r1, #4
                bne keypadCheck
                st r0, [r4, #4]
                ; Stack r4 for the impending function call
                sub r5, r5, #1
                st r4, [r5]

                ; Need to call isMoveLegal using dispatch center
                ; For columns, sub 1. For rows, subtract FROM 8
                sub r5, r5, #6

                ld r1, [r4, #1]
                add r2, r0, #8
                sub r1, r2, r1
                st r1, [r5, #5]

                ld r1, [r4]
                sub r1, r1, #1
                st r1, [r5, #4]

                ld r1, [r4, #3]
                add r2, r0, #8
                sub r1, r2, r1
                st r1, [r5, #3]

                ld r1, [r4, #2]
                sub r1, r1, #1
                st r1, [r5, #2]

                ; Stack LR then stack 1 for isMoveLegal
                add r1, r7, #5
                ; Stack it
                st r1, [r5]     
                add r1, r0, #1
                st r1, [r5, #1]
                ld r7, [r7]
                defw $1300 ; Points to dispatch center

                ; Reload r4
                ld r4, [r5]
                add r5, r5, #1

                ; If the move is legal, make the move and update display
                cmp r1, r0
                beq pumIllegalMove
                ; Obtain the two pieces and store them in variable table
                ; First piece 1
                ; (8 - row1) * 8 + (col1 - 1)
                add r3, r0, #8
                ld r2, [r4, #1]
                sub r1, r3, r2
                add r1, r1, r1
                add r1, r1, r1
                add r1, r1, r1

                ld r2, [r4]
                sub r2, r2, #1
                add r1, r1, r2
                ; Store piece
                st r1, [r4, #9]
                ld r1, [r6, r1]
                st r1, [r4, #7]

                ; Same for piece 2
                ; (8-row2) * 8 + (col2 - 1)
                add r3, r0, #8
                ld r2, [r4, #3]
                sub r1, r3, r2
                add r1, r1, r1
                add r1, r1, r1
                add r1, r1, r1

                ld r2, [r4, #2]
                sub r2, r2, #1
                add r1, r1, r2
                ; Store piece
                st r1, [r4, #10]
                ld r1, [r6, r1]
                st r1, [r4, #8]

                ; Move 0 to piece 1s location, move piece 1 to piece 2s location
                ld r1, [r4, #9]
                st r0, [r6, r1]
                ld r1, [r4, #10]
                ld r2, [r4, #7]
                st r2, [r6, r1]
                ; Update the board matrix
                add r1, r7, #5
                sub r5, r5, #2
                st r1, [r5]
                st r0, [r5, #1]

                ld r7, [r7]
                defw $1300

                ; Display or clear the message on the third line
                add r1, r7, #8
                add r2, r0, #3
                sub r5, r5, #3
                ld r3, [r4, #8] ; Piece 2
                st r1, [r5]
                st r2, [r5, #1]
                st r3, [r5, #2]

                ld r7, [r7]
                defw $1300

                playLegalBuzz
                ; Play the legal move buzz
                ld r1, [r4, #11]
                ld r2, [r4, #14]
                st r2, [r1]

                ; RETURN
                ; If piece is king, return 1
                ld r1, [r4, #8]
                and r1, r1, #7
                add r2, r0, #6
                cmp r1, r2
                bne notCheckmate
                add r1, r0, #1
                bra pumReturn
                notCheckmate
                mov r1, r0
                pumReturn

                ; Deallocate parameters
                ld r2, [r5, #2]
                ld r3, [r5, #1]
                ld r4, [r5]
                add r5, r5, #4
                
                ; Pop LR
                add r5, r5, #1
                ld r7, [r5, #-1]

                pumIllegalMove
                ; Turn on LEDs
                ld r1, [r4, #15] ; LED address 
                ld r2, [r7, #1]
                add r7, r7, #1
                defw &f8 ; LEDS D, E, F, G, H on 
                st r2, [r1]

                ; Play illegal move buzzer
                ld r1, [r4, #11]
                ld r2, [r4, #13]
                st r2, [r1]

                ; Block until buzzer sound plays
                pumIllegalBlock
                        ld r1, [r4, #12]
                        ld r1, [r1]
                        and r1, r1, #1
                        cmp r1, r0
                        bne pumIllegalBlock

                ld r1, [r4, #15]
                st r0, [r1] ; Reset LEDs

                bra keypadCheck

                ; Check if keypad pressed
                keypadCheck
                ; Ok, I need to justify myself to TA for this
                ; Performance is crucial for this loop to ensure the game feels responsive and the clock updates smoothly
                ; Therefore, this function is *inlined* which is messy but considerably faster than going to the dispatch center
                ; Update the RTC lines: Deserves a collapsible header
                pumInlineUpdateDisplay
                        ; Stack required registers
                        sub r5, r5, #1
                        st r4, [r5]

                        ; Read and stack the RTC minutes and seconds: Copied from game loop
                        pumSetClockSignals
                                ld r1, [r7, #1]
                                add r7, r7, #1
                                defw $ff9f

                                add r2, r0, #1
                                st r2, [r1]
                                st r0, [r1]

                                ; Now read the status
                                pumReadClock
                                        ld r2, [r1]
                                        tst r2, #4
                                        bne pumReadClock
                                        tst r2, #2
                                        beq pumSetClockSignals

                        ; Now read the RTC values
                        sub r5, r5, #2
                        ld r2, [r1, #-7]
                        st r2, [r5, #1]
                        ld r2, [r1, #-6]
                        st r2, [r5]

                        ; Now update the characters with some bitmasking
                        ; Load the character base for minutes
                        ld r4, [r7, #1]
                        add r7, r7, #1
                        defw $ff64

                        ; Subtract 20 if white's turn
                        ld r1, [r7, #1]
                        add r7, r7, #1
                        defw $42

                        ld r1, [r6, r1]
                        cmp r1, r0
                        beq pumWriteDisplay
                        sub r4, r4, #15
                        sub r4, r4, #5

                        pumWriteDisplay

                        ; Load minutes
                        ld r1, [r5]
                        ; Mask ACK bit.. another example where STUMP forces me to waste a register to load "255"
                        ld r2, [r7, #1]
                        add r7, r7, #1
                        defw $ff

                        and r1, r1, r2
                        ; Mask out the tens
                        and r1, r1, #15

                        ld r2, [r7, #1]
                        add r7, r7, #1
                        defw $47
                        ld r2, [r6, r2]
                        cmp r1, r2
                        bne addAsciiMinutesLower
                        ; Time's up! Return
                        add r5, r5, #3
                        ; Load 2 into r1
                        add r1, r0, #2
                        ; Deallocate parameters
                        ld r2, [r5, #2]
                        ld r3, [r5, #1]
                        ld r4, [r5]
                        add r5, r5, #4

                        ; Pop LR
                        add r5, r5, #1
                        ld r7, [r5, #-1]

                        addAsciiMinutesLower
                        sub r2, r2, #1
                        sub r1, r2, r1
                        ; Add ASCII 0
                        ld r2, [r7, #2]
                        add r1, r1, r2
                        add r7, r7, #1
                        defw &30
                        st r1, [r4]

                        ; Repeat the process for seconds.. this is very boring. Can't really make this faster with the RTC implementation
                        ; Load seconds
                        ld r1, [r5, #1]
                        ; Mask ACK bit.. another example where STUMP forces me to waste a register to load "255"
                        ld r2, [r7, #1]
                        add r7, r7, #1
                        defw $ff

                        and r1, r1, r2
                        ; Shift right thrice so that the 10s place of seconds is in the LSBs
                        add r1, r1, r0, asr
                        add r1, r1, r0, asr
                        add r1, r1, r0, asr
                        add r1, r1, r0, asr
                        ; Subtract from 5
                        add r2, r0, #5
                        sub r1, r2, r1

                        ; Add ASCII 0
                        ld r2, [r7, #2]
                        add r1, r1, r2
                        add r7, r7, #1
                        defw &30

                        ; Now store in the tens place of seconds: Repeat for the lower part
                        st r1, [r4, #2]

                        ; Load seconds
                        ld r1, [r5, #1]
                        ; Mask ACK bit.. another example where STUMP forces me to waste a register to load "255"
                        ld r2, [r7, #1]
                        add r7, r7, #1
                        defw $ff

                        and r1, r1, r2
                        ; Mask out the tens
                        and r1, r1, #15
                        ; Subtract from 9
                        add r2, r0, #9
                        sub r1, r2, r1
                        ; Add ASCII 0
                        ld r2, [r7, #2]
                        add r1, r1, r2
                        add r7, r7, #1
                        defw &30
                        st r1, [r4, #3]

                        ; Pop stack
                        add r5, r5, #2
                        ld r4, [r5]
                        add r5, r5, #1

                ld r1, [r4, #5]
                ld r1, [r1]
                cmp r1, r0
                bne findKeyPressed
                ; I HATE STUMP! 64 bit jump offset is AWFUL
                ld r7, [r7]
                defw $90f

                findKeyPressed
                ; Find which key was pressed
                add r2, r0, #1
                mov r3, r0
                ; Keep shifting r2 left until TST with keypad is true
                getKeypadDigitLoop
                        tst r1, r2
                        bne endKeypadDigitLoop ; Equivalent to result not 0
                        add r2, r2, r2 ; Double r2, equivalent to left shift 1
                        add r3, r3, #1
                        bra getKeypadDigitLoop
                endKeypadDigitLoop
                ; Input must be under 9 and not zero
                cmp r3, #9
                bge inputLoopJumppad
                cmp r3, r0
                beq inputLoopJumppad
                bra pumStoreInput

                inputLoopJumppad ; I HATE STUMP I HATE STUMP I HATE STUMP I HATE STUMP I HATE STUMP I HATE STUMP 
                        ld r7, [r7]
                        defw &90f ; Magic number! Blame STUMP

                pumStoreInput
                ; Store input into variable table
                ld r1, [r4, #4]
                st r3, [r4, r1]
                add r1, r1, #1 ; Increment digit
                st r1, [r4, #4]

                ; Update the LCD text display
                ; Clear the display if this is the first digit
                cmp r1, #1
                bne pumNotFirstDigit
                ld r2, [r4, #6]
                add r1, r0, #1
                pumClearLCDLine4
                        cmp r1, #5
                        beq pumNotFirstDigit
                        st r0, [r2, r1]
                        add r1, r1, #1
                        bra pumClearLCDLine4
                pumNotFirstDigit
                ; If even, store ascii otherwise digit
                ld r1, [r4, #4]
                tst r1, #1
                beq pumDigitOdd
                ; Add 96 to obtain ascii for a
                ; Can use a defw to avoid the hassle
                ld r1, [r7, #2]
                add r3, r1, r3
                add r7, r7, #1
                defw &60
                ld r1, [r4, #4]
                ld r2, [r4, #6]
                st r3, [r2, r1]
                bra pumWaitForKeyUp
                pumDigitOdd
                ; Add 48 to obtain ascii for a
                ; Can use a defw to avoid the hassle
                ld r1, [r7, #2]
                add r3, r1, r3
                add r7, r7, #1
                defw &30
                ld r1, [r4, #4]
                ld r2, [r4, #6]
                st r3, [r2, r1]
                bra pumWaitForKeyUp

                ; Buffer: Wait for the key to be released before branching back
                pumWaitForKeyUp
                        ; Do a ton of add instructions: At 1mhz, this should take atleast 0.1 seconds
                        mov r2, r0
                        pumWaitForKeyUpDelay
                                add r2, r2, #1
                                cmp r2, r0
                                bgt pumWaitForKeyUpDelay

                        ld r1, [r4, #5]
                        ld r1, [r1]
                        cmp r1, r0
                        bne pumWaitForKeyUp
                        ; Out of range, do stupid hack back to inputLoop
                        ld r7, [r7]
                        defw &90f ; Magic number! Blame STUMP

displayPieceTaken       org 0x1000
        ; Get one parameter
        ld r1, [r5]
        add r5, r5, #1

        ; Push registers to stack
        sub r5, r5, #4
        st r1, [r5, #3]
        st r2, [r5, #2]
        st r3, [r5, #1]
        st r4, [r5]

        ; Get the offset to the string pointer for the displayed message
        add r3, pc, #6 ; TODO: This is a magic number!
        ; Check the third bit
        tst r1, #8
        bne dplNotBlackPiece
        add r3, r3, #7 ; TODO: This is a magic number!
        dplNotBlackPiece
                and r1, r1, #7 ; Add lowest bits -1 as offset
                ld r3, [r3, r1] ; Load string pointer
                bra displayMessage
        stringPointers
                wNoneMessage defw &1500
                wPawnMessage defw &1514
                wRookMessage defw &1528
                wKnightMessage defw &153C
                wBishopMessage defw &1550
                wQueenMessage defw &1564
                wKingMessage defw &1578
                bNoneMessage defw &158c
                bPawnMessage defw &15a0
                bRookMessage defw &15b4
                bKnightMessage defw &15c8
                bBishopMessage defw &15dc
                bQueenMessage defw &15f0
                bKingMessage defw &1604

        displayMessage
                ; R1 contains index, R2 line base, R3 string pointer base, R4 decimal 20
                add r4, r0, #15
                add r4, r4, #5
                mov r1, r0

                ; Load line base into r2
                ld r2, [r7, #1]
                add r7, r7, #1
                defw &ff68

                ; Copy 20 times 
                displayMessageStrcopy
                        cmp r1, r4
                        beq dplReturn

                        ; Stack r3 for a moment
                        sub r5, r5, #1
                        st r3, [r5]

                        ; Load character from R3, store into R2
                        ld r3, [r3, r1]
                        st r3, [r2, r1]

                        ; Restore r3
                        ld r3, [r5]
                        add r5, r5, #1

                        add r1, r1, #1
                        bra displayMessageStrcopy
                        
        dplReturn
        ; Restore registers
        ld r1, [r5, #3]
        ld r2, [r5, #2]
        ld r3, [r5, #1]
        ld r4, [r5]
        add r5, r5, #4

        ; Pop LR
        add r5, r5, #1
        ld r7, [r5, #-1]


globals    org 0x1200
; 0x40 reserved for board
matrixStartPtr          org 0x1241
defw $ff00
currentColour           org 0x1242
defw $8
blackMinutes            org 0x1243
defw $0
blackSeconds            org 0x1244
defw $0
whiteMinutes            org 0x1245
defw $0
whiteSeconds            org 0x1246
defw $0
chessClockMinutes       org 0x1247
defw $5

dispatchCenter  org 0x1300
; Expects the LR at top of stack, then chosen function, then parameters in order
        ld r1, [r5, #1]
        ld r7, [r7, r1]

        dispatchCenterMethodsTable
        updateBoardDisplayDispatchPtr defw $1310
        isMoveLegalDispatchPtr defw $1320
        promptUserMoveDispatchPtr defw $1335
        displayPieceTakenDispatchPtr defw $1345

        updateBoardDisplayDispatch      org 0x1310
                ; Expect the stack to only contain LR
                ld r1, [r5] 
                add r5, r5, #1
                st r1, [r5]

                ; Branch to updateBoardDisplay
                ld r7, [r7]
                defw $500

        isMoveLegalDispatch     org 0x1320
                ; Unorthodox stack layout due to 4 parameters
                ; Temporarily store the LR here. Messy but oh well
                ld r1, [r5]
                st r1, [r7, #1]
                add r7, r7, #1
                isMoveLegalDispatchLR org 0x1323
                        defw &0000

                ; Store 4 parameters into 4 registers
                ld r4, [r5, #2]
                ld r3, [r5, #3]
                ld r2, [r5, #4]
                ld r1, [r5, #5]
                add r5, r5, #3

                ; Stack r2 and r1, and LR
                st r2, [r5, #1]
                st r1, [r5, #2]
                ld r1, [r7, #1]
                add r7, r7, #1
                defw &1323
                ld r1, [r1]
                st r1, [r5]

                ; Finally branch
                ld r7, [r7]
                defw $600

        promptUserMoveDispatch  org 0x1335
                ; Expect the stack to only contain LR
                ld r1, [r5] 
                add r5, r5, #1
                st r1, [r5]

                ; Branch to promptUserMove
                ld r7, [r7]
                defw $8E0

        displayPieceTakenDispatch      org 0x1345
                ; Expect the stack to contain piece at top, then LR
                ld r1, [r5]
                ld r2, [r5, #2]
                add r5, r5, #1
                st r2, [r5]
                st r1, [r5, #1]

                ; Branch to displayPieceTaken
                ld r7, [r7]
                defw $1000

; ""
        org &1500
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
; "Blck took whte pawn"
        org &1514
        data &0042
        data &006c
        data &0063
        data &006b
        data &0020
        data &0074
        data &006f
        data &006f
        data &006b
        data &0020
        data &0077
        data &0068
        data &0074
        data &0065
        data &0020
        data &0070
        data &0061
        data &0077
        data &006e
        data &0000
; "Blck took whte rook"
        org &1528
        data &0042
        data &006c
        data &0063
        data &006b
        data &0020
        data &0074
        data &006f
        data &006f
        data &006b
        data &0020
        data &0077
        data &0068
        data &0074
        data &0065
        data &0020
        data &0072
        data &006f
        data &006f
        data &006b
        data &0000
; "Blck took whte knght"
        org &153c
        data &0042
        data &006c
        data &0063
        data &006b
        data &0020
        data &0074
        data &006f
        data &006f
        data &006b
        data &0020
        data &0077
        data &0068
        data &0074
        data &0065
        data &0020
        data &006b
        data &006e
        data &0067
        data &0068
        data &0074
; "Blck took whte bshop"
        org &1550
        data &0042
        data &006c
        data &0063
        data &006b
        data &0020
        data &0074
        data &006f
        data &006f
        data &006b
        data &0020
        data &0077
        data &0068
        data &0074
        data &0065
        data &0020
        data &0062
        data &0073
        data &0068
        data &006f
        data &0070
; "Blck took whte queen"
        org &1564
        data &0042
        data &006c
        data &0063
        data &006b
        data &0020
        data &0074
        data &006f
        data &006f
        data &006b
        data &0020
        data &0077
        data &0068
        data &0074
        data &0065
        data &0020
        data &0071
        data &0075
        data &0065
        data &0065
        data &006e
; "Checkmate,Blck wins!"
        org &1578
        data &0043
        data &0068
        data &0065
        data &0063
        data &006b
        data &006d
        data &0061
        data &0074
        data &0065
        data &002c
        data &0042
        data &006c
        data &0063
        data &006b
        data &0020
        data &0077
        data &0069
        data &006e
        data &0073
        data &0021
; ""
        org &158c
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
        data &0000
; "Whte took blck pawn"
        org &15a0
        data &0057
        data &0068
        data &0074
        data &0065
        data &0020
        data &0074
        data &006f
        data &006f
        data &006b
        data &0020
        data &0062
        data &006c
        data &0063
        data &006b
        data &0020
        data &0070
        data &0061
        data &0077
        data &006e
        data &0000
; "Whte took blck rook"
        org &15b4
        data &0057
        data &0068
        data &0074
        data &0065
        data &0020
        data &0074
        data &006f
        data &006f
        data &006b
        data &0020
        data &0062
        data &006c
        data &0063
        data &006b
        data &0020
        data &0072
        data &006f
        data &006f
        data &006b
        data &0000
; "Whte took blck knght"
        org &15c8
        data &0057
        data &0068
        data &0074
        data &0065
        data &0020
        data &0074
        data &006f
        data &006f
        data &006b
        data &0020
        data &0062
        data &006c
        data &0063
        data &006b
        data &0020
        data &006b
        data &006e
        data &0067
        data &0068
        data &0074
; "Whte took blck bshop"
        org &15dc
        data &0057
        data &0068
        data &0074
        data &0065
        data &0020
        data &0074
        data &006f
        data &006f
        data &006b
        data &0020
        data &0062
        data &006c
        data &0063
        data &006b
        data &0020
        data &0062
        data &0073
        data &0068
        data &006f
        data &0070
; "Whte took blck queen"
        org &15f0
        data &0057
        data &0068
        data &0074
        data &0065
        data &0020
        data &0074
        data &006f
        data &006f
        data &006b
        data &0020
        data &0062
        data &006c
        data &0063
        data &006b
        data &0020
        data &0071
        data &0075
        data &0065
        data &0065
        data &006e
; "Checkmate,Whte wins!"
        org &1604
        data &0043
        data &0068
        data &0065
        data &0063
        data &006b
        data &006d
        data &0061
        data &0074
        data &0065
        data &002c
        data &0057
        data &0068
        data &0074
        data &0065
        data &0020
        data &0077
        data &0069
        data &006e
        data &0073
        data &0021
; "White:           :"
        org &1618
        data &0057
        data &0068
        data &0069
        data &0074
        data &0065
        data &003a
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &003a
        data &0000
        data &0000
; "Black:           :"
        org &162c
        data &0042
        data &006c
        data &0061
        data &0063
        data &006b
        data &003a
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &0020
        data &003a
        data &0030
        data &0030
; "White wins by time!"
        org &1640
        data &0057
        data &0068
        data &0069
        data &0074
        data &0065
        data &0020
        data &0077
        data &0069
        data &006e
        data &0073
        data &0020
        data &0062
        data &0079
        data &0020
        data &0074
        data &0069
        data &006d
        data &0065
        data &0021
        data &0000
; "Black wins by time!"
        org &1654
        data &0042
        data &006c
        data &0061
        data &0063
        data &006b
        data &0020
        data &0077
        data &0069
        data &006e
        data &0073
        data &0020
        data &0062
        data &0079
        data &0020
        data &0074
        data &0069
        data &006d
        data &0065
        data &0021
        data &0000