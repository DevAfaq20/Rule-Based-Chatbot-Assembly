; ============================================================
;  Rule-Based AI Chatbot in 8086 Assembly Language (EMU8086)
;  Student : Afaq Ahmad        Roll No : 70191390
;  Class   : BS EI, 3rd Semester - University of Lahore, Sargodha Campus
;
;  How it works (read this first):
;   1. The program reads what you type and keeps it in a buffer on the STACK.
;   2. It changes capital letters to small letters.
;   3. It looks for keywords (hello, time, help ...) inside your sentence.
;   4. When a keyword is found it prints the matching reply.
;
;  No .data section is used. Messages are placed inside the code
;  by the SAY macro, and keywords are placed by the MATCH macro.
; ============================================================

; ---------- MACROS (must come before .model) ----------

; SAY "text"  -> prints the text on the screen
; (the text must NOT contain commas, semicolons or the $ sign)
say macro text
    local skip, txt
    push ax
    push dx
    push ds
    jmp skip
txt db text, '$'
skip:
    push cs
    pop ds
    mov dx, offset txt
    mov ah, 09h
    int 21h
    pop ds
    pop dx
    pop ax
endm

; PRINTCHAR 'x' -> prints one character
printchar macro c
    push ax
    push dx
    mov dl, c
    mov ah, 02h
    int 21h
    pop dx
    pop ax
endm

; NEWLINE -> goes to the next line (nested macro: uses PRINTCHAR twice)
newline macro
    printchar 0Dh
    printchar 0Ah
endm

; MATCH "word" -> looks for the word in the buffer
; Result: ZF = 1 (je) if found,  ZF = 0 (jne) if not found
match macro kw
    local skip, k
    jmp skip
k db kw, 0
skip:
    mov di, offset k
    call findkw
endm

.model small
.stack 200h
.code

; ============================================================
;  MAIN PROCEDURE
;  Buffer layout on the stack (BP points to the start):
;    [bp+0  .. bp+79 ] = the sentence typed by the user
;    [bp+80 .. bp+99 ] = the user's name (ends with 0)
;    [bp+100]          = message counter
; ============================================================
main proc
    push ss
    pop ds                  ; DS = SS so the stack buffer is easy to reach
    sub sp, 104             ; make room for the workspace
    mov bp, sp

    mov si, bp              ; fill the workspace with zeros
    mov cx, 104
clr1:
    mov byte ptr [si], 0
    inc si
    loop clr1

    call clearscreen
    say "=== Rule-Based Chatbot in 8086 Assembly ==="
    newline
    say "Bot: Hello! Type help to see what I can do."
    newline

chat:
    say "You> "
    call readline           ; read a line from the keyboard
    newline
    call tolower            ; make all letters small
    inc byte ptr [bp+100]   ; count the message
    call dispatch           ; find the keyword and reply
    cmp al, 1               ; AL = 1 means the user said bye
    jne chat

    add sp, 104
    mov ah, 4Ch
    int 21h
main endp

; ------------------------------------------------------------
;  clearscreen : clears the screen (BIOS INT 10h)
; ------------------------------------------------------------
clearscreen proc
    push ax
    mov ax, 0003h
    int 10h
    pop ax
    ret
clearscreen endp

; ------------------------------------------------------------
;  readline : reads a sentence until Enter is pressed.
;  The sentence is stored as:  space + text + space + 0
; ------------------------------------------------------------
readline proc
    push ax
    push cx
    push dx
    push si
    mov si, bp
    mov byte ptr [si], ' '
    inc si
    mov cx, 0               ; CX = number of letters typed
rl1:
    mov ah, 01h             ; read one key (shows it on screen)
    int 21h
    cmp al, 0Dh             ; Enter key?
    je rl_done
    cmp al, 08h             ; Backspace key?
    jne rl_store
    cmp cx, 0
    je rl1                  ; nothing to delete
    dec si
    dec cx
    mov ah, 02h             ; erase the letter on the screen
    mov dl, ' '
    int 21h
    mov dl, 08h
    int 21h
    jmp rl1
rl_store:
    cmp cx, 70              ; buffer full? ignore extra letters
    jae rl1
    mov [si], al
    inc si
    inc cx
    jmp rl1
rl_done:
    mov byte ptr [si], ' '
    inc si
    mov byte ptr [si], 0    ; 0 marks the end of the sentence
    pop si
    pop dx
    pop cx
    pop ax
    ret
readline endp

; ------------------------------------------------------------
;  tolower : changes A-Z into a-z inside the buffer
; ------------------------------------------------------------
tolower proc
    push ax
    push si
    mov si, bp
tl1:
    mov al, [si]
    cmp al, 0
    je tl3
    cmp al, 'A'
    jb tl2
    cmp al, 'Z'
    ja tl2
    add al, 20h
    mov [si], al
tl2:
    inc si
    jmp tl1
tl3:
    pop si
    pop ax
    ret
tolower endp

; ------------------------------------------------------------
;  findkw : searches the buffer for a keyword
;  Input  : DI = address of the keyword (inside the code, ends with 0)
;  Output : ZF = 1 if found (and BX = place just after the keyword)
;           ZF = 0 if not found
; ------------------------------------------------------------
findkw proc
    push ax
    push dx
    push si
    push di
    mov dx, di              ; remember where the keyword starts
    mov si, bp              ; SI = place in the buffer we are checking
fk1:
    cmp byte ptr [si], 0    ; end of sentence?
    je fk_no
    mov bx, si
    mov di, dx
fk2:
    mov al, cs:[di]         ; next letter of the keyword
    cmp al, 0               ; keyword finished = every letter matched
    je fk_yes
    cmp al, [bx]
    jne fk_next
    inc bx
    inc di
    jmp fk2
fk_next:
    inc si                  ; try the next place in the sentence
    jmp fk1
fk_yes:
    pop di
    pop si
    pop dx
    pop ax
    cmp sp, sp              ; makes ZF = 1
    ret
fk_no:
    pop di
    pop si
    pop dx
    pop ax
    cmp sp, 0               ; makes ZF = 0
    ret
findkw endp

; ------------------------------------------------------------
;  dispatch : tries every keyword in order, runs the reply
;  Output : AL = 1 if the user said bye, otherwise AL = 0
; ------------------------------------------------------------
dispatch proc
    match "bye"
    je dsp_bye
    match "exit"
    jne dsp_n1
dsp_bye:
    call doBye
    mov al, 1
    ret
dsp_n1:
    match "my name is "
    jne dsp_n2
    call doName
    mov al, 0
    ret
dsp_n2:
    match "help"
    jne dsp_n3
    call doHelp
    mov al, 0
    ret
dsp_n3:
    match "time"
    jne dsp_n4
    call doTime
    mov al, 0
    ret
dsp_n4:
    match "date"
    jne dsp_n5
    call doDate
    mov al, 0
    ret
dsp_n5:
    match "add "
    je dsp_calc
    match "plus"
    jne dsp_n6
dsp_calc:
    call doCalc
    mov al, 0
    ret
dsp_n6:
    match "who are you"
    je dsp_about
    match "your name"
    jne dsp_n7
dsp_about:
    call doAbout
    mov al, 0
    ret
dsp_n7:
    match "hello"
    je dsp_greet
    match "salam"
    je dsp_greet
    match " hi "
    jne dsp_n8
dsp_greet:
    call doGreet
    mov al, 0
    ret
dsp_n8:
    call doUnknown
    mov al, 0
    ret
dispatch endp

; ============================================================
;  REPLY PROCEDURES (one for each intent)
; ============================================================

doGreet proc
    say "Bot: Hello"
    cmp byte ptr [bp+80], 0     ; do we know the name?
    je dg1
    say " "
    call printName
dg1:
    say "! How can I help you?"
    newline
    ret
doGreet endp

; BX points just after "my name is " (given by findkw)
doName proc
    push ax
    push cx
    push si
    lea si, [bp+80]
    mov cx, 18                  ; keep at most 18 letters
dn1:
    mov al, [bx]
    cmp al, ' '                 ; the name ends at a space
    je dn2
    cmp al, 0
    je dn2
    mov [si], al
    inc bx
    inc si
    loop dn1
dn2:
    mov byte ptr [si], 0
    cmp byte ptr [bp+80], 'a'   ; make the first letter a capital letter
    jb dn3
    cmp byte ptr [bp+80], 'z'
    ja dn3
    sub byte ptr [bp+80], 20h
dn3:
    pop si
    pop cx
    pop ax
    say "Bot: Nice to meet you "
    call printName
    say "!"
    newline
    ret
doName endp

doHelp proc
    say "Bot: I can do these things:"
    newline
    say "   hello            - say hi to me"
    newline
    say "   my name is Ali   - I will remember your name"
    newline
    say "   time or date     - I tell you the time or the date"
    newline
    say "   add 3 and 4      - I add two digits"
    newline
    say "   who are you      - about me"
    newline
    say "   bye              - end the chat"
    newline
    ret
doHelp endp

doTime proc
    mov ah, 2Ch                 ; DOS: get time  (CH = hour, CL = minute)
    int 21h
    mov bx, cx
    say "Bot: The time is "
    mov al, bh
    call print2
    printchar ':'
    mov al, bl
    call print2
    newline
    ret
doTime endp

doDate proc
    mov ah, 2Ah                 ; DOS: get date (CX=year DH=month DL=day)
    int 21h
    push cx
    push dx
    say "Bot: The date today is "
    pop dx
    mov al, dl
    call print2
    printchar '/'
    mov al, dh
    call print2
    printchar '/'
    pop ax                      ; the year
    call printnum
    newline
    ret
doDate endp

; Finds the first two digits in the sentence and adds them
doCalc proc
    push si
    mov si, bp
    mov cl, 0                   ; CL = how many digits found
    mov bl, 0                   ; BL = the sum
dc1:
    mov al, [si]
    cmp al, 0
    je dc3
    cmp al, '0'
    jb dc2
    cmp al, '9'
    ja dc2
    sub al, '0'                 ; character -> number
    add bl, al
    inc cl
    cmp cl, 2
    je dc3
dc2:
    inc si
    jmp dc1
dc3:
    pop si
    cmp cl, 2
    jne dc_bad
    say "Bot: The answer is "
    mov al, bl
    mov ah, 0
    call printnum
    newline
    ret
dc_bad:
    say "Bot: Please give me two digits for example add 3 and 4"
    newline
    ret
doCalc endp

doAbout proc
    say "Bot: I am a rule-based chatbot written in 8086 assembly language."
    newline
    ret
doAbout endp

doBye proc
    say "Bot: Goodbye"
    cmp byte ptr [bp+80], 0
    je by1
    say " "
    call printName
by1:
    say "! You sent "
    mov al, [bp+100]
    mov ah, 0
    call printnum
    say " messages. See you soon."
    newline
    ret
doBye endp

doUnknown proc
    say "Bot: Sorry I did not understand. Type help to see what I know."
    newline
    ret
doUnknown endp

; ============================================================
;  HELPER PROCEDURES
; ============================================================

; printName : prints the saved name
printName proc
    push ax
    push dx
    push si
    lea si, [bp+80]
pnm1:
    mov dl, [si]
    cmp dl, 0
    je pnm2
    mov ah, 02h
    int 21h
    inc si
    jmp pnm1
pnm2:
    pop si
    pop dx
    pop ax
    ret
printName endp

; print2 : prints AL (0 to 99) as two digits, for example 05
print2 proc
    push ax
    push bx
    push dx
    mov ah, 0
    mov bl, 10
    div bl                      ; AL = tens, AH = units
    mov bh, ah
    mov dl, al
    add dl, 30h
    mov ah, 02h
    int 21h
    mov dl, bh
    add dl, 30h
    mov ah, 02h
    int 21h
    pop dx
    pop bx
    pop ax
    ret
print2 endp

; printnum : prints AX as a normal decimal number (uses the stack)
printnum proc
    push ax
    push bx
    push cx
    push dx
    mov bx, 10
    mov cx, 0
pnu1:
    mov dx, 0
    div bx
    push dx                     ; save the last digit
    inc cx
    cmp ax, 0
    jne pnu1
pnu2:
    pop dx
    add dl, 30h
    mov ah, 02h
    int 21h
    loop pnu2
    pop dx
    pop cx
    pop bx
    pop ax
    ret
printnum endp

end main
