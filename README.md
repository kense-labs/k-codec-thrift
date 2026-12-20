# k-codec-thrift

K0267 · 紧凑协议 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

解码 Apache Thrift Compact Protocol 的单个结构。按顺序返回顶层字段 ID、类型、整数或布尔值和载荷范围。递归跳过并检查列表、集合、映射和嵌套结构，深度 1–128。二进制、浮点和 UUID 保留原始字节。未处理 RPC 信封、模式约束或容器元素投影。

## 架构与安装

公开接口与实现位于 [`codec_thrift.k`](codec_thrift.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import codec_thrift;`：

```sh
k add kense-labs/k-codec-thrift --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](codec_thrift.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：十五种字段编号差、四种列表声明数量及四种实际数量，核对字段 ID、类型、结束位置和失败不追加。另测 Python thrift 0.25.0 固定向量和逐前缀短读、空记录、显式 ID、映射嵌套、非法布尔、溢出和重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
