# 代数則のローカル確認

`checkMonoid`、`checkGroup`、`checkSemiring`、`checkLazyAction` は渡した標本について代数則を確認します。反例は法則名、具体的な引数、得た値、期待値を含みます。有限集合の全値を渡すか、呼び出し側で固定seedから標本を生成します。標本上の一致だけでは一般の型についての証明になりません。

`checkLazyAction` の合成はACLと同じく `composition(f,g)` が g の後に f を適用します。結合則と分配則の検査は標本数の三乗なので、小さい集合に使います。
