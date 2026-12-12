# k-codec-thrift

K0267 · 紧凑协议 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

解码 Apache Thrift Compact Protocol 的单个结构。按顺序返回顶层字段 ID、类型、整数或布尔值和载荷范围。递归跳过并检查列表、集合、映射和嵌套结构，深度 1–128。二进制、浮点和 UUID 保留原始字节。未处理 RPC 信封、模式约束或容器元素投影。

## 使用与验证

在消费项目运行 `k add kense-labs/k-codec-thrift` 和 `k lock`，然后在源码中使用 `import codec_thrift;`。

[实现](codec_thrift.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

十五种字段编号差、四种列表声明数量及四种实际数量，核对字段 ID、类型、结束位置和失败不追加。另测 Python thrift 0.25.0 固定向量和逐前缀短读、空记录、显式 ID、映射嵌套、非法布尔、溢出和重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
