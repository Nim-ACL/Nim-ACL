# Contest Input Header

Read integers, floating-point numbers and strings from standard input when the input format is known. `include atcoder/header` also makes `min=`, `max=` and `inf` available.

## Minimal example

The example prints `5` for input `2 3`.

> **Input or runtime setup** Pass 2 3 followed by a newline on standard input to print 5. This example was excluded from the batch run.

```nim
include atcoder/header

let a = nextInt()
let b = nextInt()
echo a + b
```

## Contract and requirements

`nextInt(base)` reads an integer and subtracts `base`. Use `nextInt(1)` for one-based vertex numbers. Integer and floating-point reads use C `scanf` and expose no parse status. For integer input, use a 64-bit target and stay within the representable range. Each read takes time proportional to the characters consumed.

## Complexity and alternatives

`nextString` skips characters up to ASCII space and expects a delimiter after the token. For explicit EOF handling, use the `File` overloads in [Reader](extra/other/reader.html). `min=` and `max=` compare and assign. For integer types, `inf(T)` is `T.high div 2`. For floating-point types, it is positive infinity. Including this header also changes compiler check settings at the inclusion site.
