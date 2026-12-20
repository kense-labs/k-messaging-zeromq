# 有限域契约验证

- 实现提交 `5bf055c9897ad0a358785f4290130b0efe13c258`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为ZeroMQ ZMTP 多帧消息重组：校验 MORE 续帧标志、单消息最大帧数与字节上限，仅在末帧到达时交付完整消息。
- [独立判据及枚举](model.k) 生成 24 个观察值，期望为真的有 8 个，为假的有 16 个。
- 输入边界为续帧 MORE 标志、帧数上限、字节数上限及超限回滚保护组合。
- 契约文件 SHA-256 为 `accace973646d08457495b1331ea4631b48364a12e6eedd3cb2d0e84d1f27e76`。

## 结果

```text
states: 47 generated, 24 distinct, 0 left on queue, depth 2
actions (times enabled): Done=23 Evaluate=23
VERDICT: PASS
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `st.parts + 1 > st.max_parts` 改为 `st.parts + 1 >= st.max_parts` 后，第 10 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
