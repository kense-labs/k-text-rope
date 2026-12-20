# 有限域契约验证

- 实现提交 `32b750309ced2793c12a8b439b70e33b960179ae`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为分块绳索文本编辑器，按固定块长维护有界文本分片，支持任意合法偏移的原子删除与插入拼接并可完整还原。
- [独立判据及枚举](model.k) 生成 108 个观察值，期望为真的有 66 个，为假的有 42 个。
- 输入边界为初始 6 字节文本在偏移 -1..7、删除长度 0..4 与插入 0..3 字节下的拼接，与朴素字节拼接模型逐步对照。
- 契约文件 SHA-256 为 `36897a557af5b213e8c6348cfadd87c26c44911edb567f8124764c60e7222dd9`。

## 结果

```text
states: 215 generated, 108 distinct, 0 left on queue, depth 2
actions (times enabled): Done=107 Evaluate=107
VERDICT: PASS
states: 217 generated, 109 distinct, 0 left on queue, depth 2
actions (times enabled): Done=108 Evaluate=108
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if pos < 0 || del_len < 0 || pos + del_len > cur_len` 改为 `if pos < 0 || del_len < 0 || pos > cur_len` 后，第 69 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
