# k-text-rope

K0034 · 大文本编辑 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

分块绳索文本编辑器，按固定块长维护有界文本分片，支持任意合法偏移的原子删除与插入拼接并可完整还原。

## 架构与安装

根门面 [`text_rope.k`](text_rope.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import text_rope;`：

```sh
k add kense-labs/k-text-rope --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](text_rope.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：初始 6 字节文本在偏移 -1..7、删除长度 0..4 与插入 0..3 字节下的拼接，与朴素字节拼接模型逐步对照。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
