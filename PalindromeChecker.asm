.ORIG x3000

    BR MAIN
    
NEG_LF     .FILL xFFF6    ; -10, for line feed (enter)
NEG_CR     .FILL xFFF3    ; -13, for carriage return (enter)
NEG_MAX    .FILL #-50     ; -50, upper bound for input length
NEWLINE    .FILL x000A    ; ASCII code for newline '\n'

MAIN
        LEA R0, WELCOME_MSG  ; Load address of welcome message
        PUTS                 ; Print

        LEA R0, INSTRUCTION  ; Load address of the input prompt
        PUTS                   ; Print

        LD R1, STRING_PTR    ; R1 = base address
        ADD R4, R1, #0       ; R4 = write pointer, starts at buffer start
        AND R5, R5, #0       ; R5 = character counter, initialized to 0


INPUT_LOOP
        GETC                 ; Read one character from keyboard into R0 (no auto-echo)

        ; Check if user pressed LINE FEED (ASCII 10)
        LD R6, NEG_LF        ; R6 = -10
        ADD R6, R0, R6       ; Compare input char with 10
        BRz INPUT_DONE       ; If equal, exit input loop

        ; Check if user pressed CARRIAGE RETURN (ASCII 13)
        LD R6, NEG_CR        ; R6 = -13
        ADD R6, R0, R6       ; Compare input char with 13
        BRz INPUT_DONE       ; If equal, exit input loop

        ; Check if we already reached the max allowed length (50 chars)
        LD R6, NEG_MAX       ; R6 = -50
        ADD R6, R5, R6       ; R5 - 50
        BRzp INPUT_TOO_LONG  ; Result >= 0: we hit limit, jump to error

        STR R0, R4, #0       ; Store the char in the buffer R4
        OUT                  ; Display the char on screen
        ADD R4, R4, #1       ; Move write pointer
        ADD R5, R5, #1       ; Increment char count

        BR INPUT_LOOP

INPUT_DONE
        ADD R5, R5, #0       ; Set CC based on input length
        BRz EMPTY_INPUT      ; If count = 0, user pressed enter with no text

        LD R0, NEWLINE       ; Load ASCII newline character
        OUT                  ; Print a newline

        AND R0, R0, #0       ; R0 = 0, the null terminator '\0'
        STR R0, R4, #0       ; Append null terminator at the end of string


        JSR ISPALINDROME
        
        ADD R3, R3, #0       ; Check the return value
        BRz NOT_PALINDROME   ; If R3 = 0, it is not a palindrome
        
IS_PALINDROME
        LEA R0, SUCCESS_MSG  ; Load success message address
        PUTS                 ; Print result
        BR PROGRAM_END       

NOT_PALINDROME
        LEA R0, FAILURE_MSG  ; Load failure message address
        PUTS                 
        BR PROGRAM_END       

EMPTY_INPUT
        LD R0, NEWLINE       ; Print newline
        OUT
        LEA R0, EMPTY_MSG    ; Empty-input error message
        PUTS
        BR PROGRAM_END

INPUT_TOO_LONG
        LD R0, NEWLINE       ; Print newline
        OUT
        LEA R0, ERROR_MSG    ; Load length-limit error message
        PUTS

PROGRAM_END
        HALT

STRING_PTR .FILL x4000    ; The address to store entered str
        
WELCOME_MSG
        .STRINGZ "============== PALINDROME CHECKER ============== \n"
INSTRUCTION
        .STRINGZ "Welcome! Please enter a word and press ENTER: "
SUCCESS_MSG
        .STRINGZ "Result: This is a palindrome!"
FAILURE_MSG
        .STRINGZ "Result: This is NOT a palindrome!"
EMPTY_MSG
        .STRINGZ "Error: You did not enter anything!"
ERROR_MSG
        .STRINGZ "Error: Input is too long! Maximum 50 characters."
    
;ISPALINDROME checker subroutine:

;R1 points to the starting address of the str
;R2 points to the end of the str
;R3 is a result: R3=1 if PALINDROME, else R3=0
;R4 is a scratch reg for calc
;R5 for current char of R1
;R6 for current char of R2

;We start by assuming that the given str is a palindrome

ISPALINDROME

        ST R1, SAVER1
        ST R2, SAVER2
        ST R4, SAVER4
        
        LD R1, STRING_PTR    ; R1 = start str pointer
        ADD R2, R4, #-1      ; R2 = end str pointer
        
        AND R3, R3, #0  ; We assume that our str is not a palindrome
        
        
LOOP    AND R4, R4, #0  ; Clear scratch reg

        LDR R5, R1, #0  ; Get the char values
        LDR R6, R2, #0

        NOT R4, R1      ; Flip the val of R1
        ADD R4, R4, #1  ; Get the neg val of our front pointer
        ADD R4, R4, R2  ; R4 = R2 - R1
        BRn DONE
        
CHECKR1 ; Check if CHAR[R1] is an up case letter (65 <= CHAR <= 90)
        LD R4, UPCASESTART
        ADD R4, R4, R5 ; CHAR[R1] - 65: lower lim
        BRn SKIPR1
        
        LD R4, UPCASEFIN
        ADD R4, R4, R5 ; CHAR[R1] - 90: upper lim
        BRnz CHECKR2
        
        ; check if char is a low case letter (97 <= CHAR <= 122)
        LD R4, LOWCASESTART
        ADD R4, R4, R5 ; CHAR[R1] - 97: lower lim
        BRn SKIPR1
        
        LD R4, LOWCASEFIN
        ADD R4, R4, R5 ; CHAR[R1] - 122: upper lim
        BRp SKIPR1
        
CHECKR2
        LD R4, UPCASESTART
        ADD R4, R4, R6 ; CHAR[R2] - 65: LOWER LIM
        BRn SKIPR2
        
        LD R4, UPCASEFIN
        ADD R4, R4, R6 ; CHAR[R2] - 90: UPPER LIM
        BRnz ISLETTER
        
        ; check if char is a low case letter (97 <= CHAR <= 122)
        LD R4, LOWCASESTART
        ADD R4, R4, R6 ;CHAR[R2] - 97: LOWER LIM
        BRn SKIPR2
        
        LD R4, LOWCASEFIN
        ADD R4, R4, R6 ;CHAR[R2] - 122: UPPER LIM, >122: SKIP
        BRp SKIPR2
        
ISLETTER    
        ADD R3, R3 #1  ;Assume that it is a palindrome if it contains at least one letter
        LD R4, TOUPPER
        AND R5, R5, R4 ; Convert both chars to up case
        AND R6, R6, R4
        
        NOT R5, R5
        ADD R5, R5, #1 ; R5 = -R5
        
        AND R4, R4, #0 ; Clear R4
        
        ADD R4, R6, R5 ;R4 = R6-R5
        
        BRnp NOTPALINDROME
        
        ADD R1, R1, #1
        ADD R2, R2, #-1
        BR LOOP

NOTPALINDROME
        AND R3, R3, #0
        BR DONE

SKIPR1  ADD R1, R1, #1
        BR LOOP
        
SKIPR2  ADD R2, R2, #-1
        BR LOOP
       
DONE    LD R1, SAVER1
        LD R2, SAVER2
        LD R4, SAVER4
        RET
    
    
SAVER1 .BLKW 1
SAVER2 .BLKW 1
SAVER4 .BLKW 1

UPCASESTART .FILL #-65
UPCASEFIN   .FILL #-90
LOWCASESTART .FILL #-97
LOWCASEFIN  .FILL #-122

TOUPPER .FILL b11011111 ; Set 5th bit to 0 to convert to upper case

.END

; Space to store user's input:
.ORIG X4000

STRING .BLKW 51

.END