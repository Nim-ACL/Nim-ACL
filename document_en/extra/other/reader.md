# Incremental input and output for integers, floats and strings (Reader)

> When using a File with v0.5.3, include a newline or other delimiter after the last token.

Read one delimited token at a time from standard input or a file. Choose `nextInt`, `nextFloat` or `nextString` for the desired value type. Use `print` or `print0` to write delimited output.

## Minimal example

> **Input or runtime setup** The input is the string supplied in the example. This example was excluded from the batch run.

```nim
import std/streams
import atcoder/extra/other/reader

let input = newStringStream(" -42 word 2.5 ")
doAssert input.nextInt() == -42
doAssert input.nextString() == "word"
doAssert input.nextFloat() == 2.5
input.close()
```

## Contract and requirements


A Stream returns NUL from readChar at EOF. The final token is returned, and a read that reaches EOF before a token raises EOFError. Sequence values passed to print0 format each element with its existing dollar operator and join them with spaces. See [interactive_reader](interactive_reader.html) for the explicit File contract.

Reading takes time proportional to the skipped delimiters and token length. `print0` writes values separated by the requested separator and returns the written string including its trailing newline.
