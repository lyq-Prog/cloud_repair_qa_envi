# 给易智睿团队的提交邮件草稿

> 发送前补充：收件人邮箱、GitHub 仓库地址、联系人电话（可选）。
> 附件建议只附带最终的
> `CloudRepairQA_ENVI_0.2.0_Submission.zip`。

## 邮件主题

```text
ENVI 自定义扩展收录申请｜Cloud Repair QA（ENVI 5.6/6.3 已实测）
```

## 邮件正文

您好：

我们希望申请收录一个面向 ENVI 的原生自定义扩展和 Custom Task：
**Cloud Repair QA**。该工具用于对多个去云工具生成的候选结果进行逐像元
质量验收与回退决策，不包含新的去云模型，也不依赖 QGIS、Python 或联网
服务。

主要功能如下：

1. 输入原始有云影像、云掩膜和 1—4 个外部去云候选结果；
2. 可选输入与候选一一对应的不确定性图；
3. 可选输入两幅历史参考影像，用于估计时序不一致性；
4. 逐像元输出保留原图、接受候选、人工复核和拒绝自动修复四类行动；
5. 输出行动图、候选编号图、0—100 风险图和 CSV 审计报告；
6. 在厚云区域要求足够的候选支持、较低的分歧和风险，证据不足时采用
   保守回退。

该工具已在本地使用真实 ENVI Task Engine 验证：

- ENVI 5.6 / IDL 8.8：任务识别与样例执行通过；
- ENVI 6.3 / IDL 9.3：任务识别与样例执行通过；
- ENVI 6.3 使用 IDL 9.3 SAV 的 runtime 模式执行通过；
- 128×128、三波段样例的输出栅格、ENVI 头文件、UTM 投影和 CSV 报告
  均验证通过。

附件中的 `CloudRepairQA_ENVI_0.2.0_Submission.zip` 已按 ENVI 任务仓库
结构整理，包含：

- `custom_code/`：Task 模板、IDL 源码、IDL 9.3 SAV；
- `extensions/`：Toolbox 扩展源码与 SAV；
- `docs/`：安装、参数和提交说明；
- `samples/`：可重复测试数据；
- `scripts/`：自动验证和样例运行脚本；
- GPL-2.0-or-later 许可证及中英文 README。

公开代码仓库：

```text
https://github.com/lyq-Prog/cloud_repair_qa_envi
```

（如仓库名称不同，请改成最终公开地址。）

希望确认以下事项：

1. 当前是否接受此类 ENVI Toolbox Extension / Custom Task 收录；
2. 是否应提交到 ENVI App Store、ENVI 官方 GitHub 组织，还是由贵方
   统一转交 NV5；
3. 是否需要调整目录结构、许可证、截图或补充测试数据；
4. 是否有指定的收件邮箱或正式提交表单。

感谢审阅。

联系人：赖瑛琪  
邮箱：261406009@gnnu.edu.cn  
日期：2026-12-17

## 附件检查

发送前确认只附加最终提交包，不要附加旧的 QGIS ZIP 或运行输出目录。

