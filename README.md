# k-error-pretty

K0070 · 多行诊断排版 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按外层到根因逐行输出错误码、消息和可选位置，转义反斜杠、ASCII 控制字符和 DEL，总字节预算含已有输出。失败不追加。未做终端折行、Unicode 控制符处理或路径脱敏。

## 架构与安装

公开接口与实现位于 [`error_pretty.k`](error_pretty.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import error_pretty;`：

```sh
k add kense-labs/k-error-pretty --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](error_pretty.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：5 类消息、3 类位置、两种嵌套深度及预算相对正确输出差 -2 至 2 字节，检查逐字节文本、预算和输入隔离。端到端另测三层错误、自环、位置缺失和独立重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
