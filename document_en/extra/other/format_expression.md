# Tokenizing simple algebra-like strings

Split simple algebra-like text into tokens and insert implied multiplication.

## Minimal example

```nim
import atcoder/extra/other/format_expression
doAssert formatExpression("2x+3(y-1)") == @["2", "*", "x", "+", "3", "*", "(", "y", "-", "1", ")"]
doAssert formatExpression("") == newSeq[string]()
```

## Recommended API

`formatExpression(text):seq[string]` returns tokens without evaluating them. It splits ASCII whitespace and +-*/^(), separates a digit prefix such as 2x, and inserts * between adjacent terms.

## Preconditions and limitations

This is not a general expression parser. Decimal/scientific notation, function calls, Unicode lexical rules and syntactic validity are not guaranteed. A function name beside parentheses can be treated as multiplication. Returned strings are not a guarantee of valid executable code.

## Cost and alternatives

Approximately O(L) time and O(L) space in input length, including strings/tokens. Use it as preprocessing for a deliberately restricted display/input format.

[Examples with existing APIs](../../guide/api_examples.html) · [Version scope](../../guide/version_compatibility.html)
