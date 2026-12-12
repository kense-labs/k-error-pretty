# k-error-pretty

K0070 · 多行诊断排版 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按外层到根因逐行输出错误码、消息和可选位置，转义反斜杠、ASCII 控制字符和 DEL，总字节预算含已有输出。失败不追加。未做终端折行、Unicode 控制符处理或路径脱敏。

## 使用与验证

在消费项目运行 `k add kense-labs/k-error-pretty` 和 `k lock`，然后在源码中使用 `import error_pretty;`。

[实现](error_pretty.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

5 类消息、3 类位置、两种嵌套深度及预算相对正确输出差 -2 至 2 字节，检查逐字节文本、预算和输入隔离。端到端另测三层错误、自环、位置缺失和独立重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
