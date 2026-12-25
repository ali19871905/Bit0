
# Bit0

Bit0 is an experimental esoteric programming language whose source code consists exclusively of binary digits (`0` and `1`).

Inspired by languages such as Malbolge and Brainfuck, Bit0 is designed for experimentation, entertainment, and exploring low-level programming concepts rather than practical software development.

The Bit0 interpreter is written in x86-64 Assembly using NASM.

## Features

- Binary-only source code
- 256 variables
- Arithmetic operations
- Logical and bitwise operations
- Conditional and unconditional jumps
- Function calls and returns
- ASCII character output
- Native Linux execution

## Requirements

- Linux x86-64
- NASM
- GNU Linker (`ld`)

Install NASM on Debian-based distributions:

```bash id="sx1v82"
sudo apt install nasm
```

## Building

```bash id="e9x54v"
nasm -f elf64 interpreter.asm -o interpreter.o
ld interpreter.o -o interpreter
```

## Running

```bash id="ms5y4z"
./interpreter hello.bt
```

The recommended source file extension is `.bt` or `.bitf`, but other extensions are supported.

---

# Tutorial

## 1. How Bit0 works

Bit0 reads its source code in groups of eight binary digits. Each group represents one byte.

```text id="q7ndh9"
00000001 01000001 00000010 00000000
```

The interpreter converts each binary group into a numerical value and executes the corresponding instruction.

Spaces and line breaks are ignored between binary digits.

Bit0 maintains an active 8-bit value that instructions can modify, store, load, compare, or print.

## 2. Instruction set

| Binary | Instruction | Description |
|---|---|---|
| `00000000` | HALT | Terminate the program |
| `00000001` | SET | Set the active value |
| `00000010` | PRINT | Print the active value as a character |
| `00000011` | INC | Increment the active value |
| `00000100` | DEC | Decrement the active value |
| `00000101` | STORE | Store the active value in a variable |
| `00000110` | LOAD | Load a variable into the active value |
| `00000111` | EQUAL | Compare the active value with a variable |
| `00001000` | NOT | Logical negation |
| `00001001` | AND | Bitwise AND with a variable |
| `00001010` | OR | Bitwise OR with a variable |
| `00001011` | JMP | Unconditional jump |
| `00001100` | JMP ZERO | Jump if the active value is zero |
| `00001101` | CALL | Call a function |
| `00001110` | RETURN | Return from a function |

## 3. Hello World

Create a file named `hello.bt`:

```text id="ovk29w"
00000001 01001000 00000010
00000001 01100101 00000010
00000001 01101100 00000010
00000010
00000001 01101111 00000010
00000001 00100000 00000010
00000001 01010111 00000010
00000001 01101111 00000010
00000001 01110010 00000010
00000001 01101100 00000010
00000001 01100100 00000010
00000001 00001010 00000010
00000000
```

Output:

```text id="0uhbqc"
Hello World
```

`PRINT` converts the active numerical value into its corresponding ASCII character.

## 4. Variables

Bit0 provides 256 variables with addresses ranging from 0 to 255. Each variable stores one byte.

| Binary address | Variable |
|---|---|
| `00000000` | Variable 0 |
| `00000001` | Variable 1 |
| `00000010` | Variable 2 |
| `00000011` | Variable 3 |
| `11111111` | Variable 255 |

### Storing a value

```text id="t8cv6d"
00000001 01000001
00000101 00000000
```

The first instruction sets the active value to 65, which represents the ASCII character `A`. The second instruction stores it in variable 0.

### Loading a value

```text id="8trn2e"
00000110 00000000
```

This instruction loads variable 0 into the active value.

### Complete example

```text id="b8dkn5"
00000001 01000001
00000101 00000000

00000001 01000010

00000110 00000000
00000010

00000000
```

Output:

```text id="uxphs0"
A
```

Variables are initialized to zero and reset when the interpreter starts again.

## 5. Arithmetic

### INC

Increments the active value by one.

```text id="xt7mdw"
00000001 01000001
00000011
00000010
00000000
```

Output:

```text id="10foml"
B
```

### DEC

Decrements the active value by one.

```text id="d5e4lf"
00000001 01000010
00000100
00000010
00000000
```

Output:

```text id="5wdohc"
A
```

Arithmetic wraps around because values are eight bits wide.

- Incrementing 255 produces 0.
- Decrementing 0 produces 255.

## 6. Logic operations

### EQUAL

```text id="0xk1dv"
00000001 01000001
00000101 00000000

00000001 01000001
00000111 00000000

00000000
```

Compares the active value with variable 0.

- If equal, the active value becomes 1.
- Otherwise, it becomes 0.

### NOT

```text id="ky5j38"
00001000
```

- If the active value is zero, it becomes 1.
- Otherwise, it becomes 0.

### AND

```text id="1g5nch"
00001001 00000000
```

Performs a bitwise AND between the active value and variable 0.

### OR

```text id="2g1xdw"
00001010 00000000
```

Performs a bitwise OR between the active value and variable 0.

## 7. Jumps

Bit0 uses zero-based byte addresses. Whitespace does not count as a byte.

```text id="4fnx4a"
00000001 01000001 00000010 00000000
```

| Address | Byte |
|---|---|
| 0 | `00000001` |
| 1 | `01000001` |
| 2 | `00000010` |
| 3 | `00000000` |

### JMP

```text id="v6tk2u"
00001011 00000101
```

Jumps to byte address 5.

### JMP ZERO

```text id="v4sqne"
00001100 00000101
```

Jumps to byte address 5 if the active value is zero. Otherwise, execution continues normally.

## 8. Functions

Bit0 functions are called using byte addresses instead of names.

```text id="t71s48"
00000001 01000001
00001101 00000101
00000000

00000010
00001110
```

Output:

```text id="ojcv3b"
A
```

Execution:

1. Set the active value to `A`.
2. Call the function at byte address 5.
3. Print the active character.
4. Return to the calling position.
5. Terminate the program.

Nested function calls are supported up to a depth of 64.

## 9. Binary and ASCII reference

| Character | Binary |
|---|---|
| A | `01000001` |
| B | `01000010` |
| C | `01000011` |
| a | `01100001` |
| b | `01100010` |
| c | `01100011` |
| 0 | `00110000` |
| 1 | `00110001` |
| Space | `00100000` |
| Newline | `00001010` |

## Project structure

```text id="nwnp61"
Bit0/
├── interpreter.asm
├── README.md
├── LICENCE
├── Examples
├──--calculator.bt
├──--hello.bt
├──--input.bt
```

## Limitations

- Variables store unsigned 8-bit values.
- Direct jump addresses are limited to 0–255.
- Functions use addresses instead of names.
- PRINT outputs ASCII characters rather than numerical values.
- Variable contents are not persistent.
- The interpreter currently reads up to 64 KiB of source code.

## License

MIT LICENCE

