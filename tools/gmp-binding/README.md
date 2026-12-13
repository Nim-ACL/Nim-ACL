# GMP dependency for the Decimal modules

Use the default pure binding from chaemon/nim-gmp commit `ea2802c38069da4df121968dc9e2d6454a295d13`. The bundled patch produces tree `4e613ae106ff49ce678c190d99ae934b581c6ef9`. The binding notice is in COPYING. The recipe uses an existing native GMP installation.

```sh
bash tools/gmp-binding/prepare.sh /path/to/new-binding
nim c --mm:orc --path:src --path:/path/to/new-binding/src \
  --passC:-I/opt/homebrew/include --passL:-L/opt/homebrew/lib --passL:-lgmp example.nim
DYLD_LIBRARY_PATH=/opt/homebrew/lib ./example
```

The paths are examples for Apple Silicon with Homebrew GMP. Set the native search paths for your installation. Expander output uses the same binding path and GMP options. Verification used `--noNimblePath` to isolate the pinned binding.

## 利用条件

上の依存準備は新規ディレクトリに限定されます。Apple SiliconではNim 1.6.20、2.2.4、2.2.10のrefc・ORCを確認済みです。Intel Mac、Linux、Windowsは実行未確認です。バインディングパッチを配布する場合はCOPYINGの著作権・許諾表示を保持します。ネイティブGMP自体を再配布する場合は、選択するライセンスの条件が別途適用されます。[GNU MP copying conditions](https://gmplib.org/manual/Copying.html)
