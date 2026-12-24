# Rule-Based Chatbot in 8086 Assembly

A simple **rule-based chatbot** written in **8086 Assembly Language**. It runs in **EMU8086**. I made it as a project for my **Computer Organization & Assembly Language (COAL)** course.

**Student:** Afaq Ahmad
**University:** University of Lahore, Sargodha Campus
**Semester:** 3rd

## Features

- Greets you when you say `hello`, `hi`, or `salam`
- Remembers your name (`my name is Afaq`)
- Tells the current time (`time`) and date (`date`)
- Adds two digits (`add 3 and 4`)
- Shows all commands (`help`)
- Tells you who it is (`who are you`)
- Says goodbye and shows how many messages you sent (`bye`)

## How It Works

1. The program reads your sentence from the keyboard and stores it in a buffer on the **stack**.
2. It changes capital letters to small letters.
3. It searches the sentence for keywords like `hello`, `time`, or `help`.
4. When a keyword is found, it prints the matching reply.
5. If no keyword is found, it says it did not understand.

> **Note:** This is a rule-based chatbot, not a machine learning model. It replies using fixed rules written in the code.

## Assembly Concepts Used

- Macros, including nested macros
- Procedures and the stack
- DOS interrupts (INT 21h) and BIOS interrupts (INT 10h)
- String searching and comparison
- Reading the system time and date

## How to Run

1. Install **EMU8086**.
2. Open `mycode.asm` in EMU8086.
3. Click **Emulate**, then click **Run**.
4. Type `help` to see what the chatbot can do.

## Files

- `mycode.asm` - the full source code of the chatbot
