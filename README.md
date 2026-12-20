# k-mem-shared

K1018 · 共享内存段 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

共享内存段借用管理器，支持多读者共享借用与独占写者借用，禁止读写别名冲突与越界切片。

## 架构与安装

根门面 [`mem_shared.k`](mem_shared.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import mem_shared;`：

```sh
k add kense-labs/k-mem-shared --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](mem_shared.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：已有读者数 0..2、写锁状态 0..1、请求模式读/写及区间合法性共 48 组借用校验。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
