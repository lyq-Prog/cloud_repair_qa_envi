# Cloud Repair QA for ENVI

Cloud Repair QA 是一个 ENVI 原生 Toolbox 扩展和 Custom Task，用于对多个
去云工具生成的候选结果做逐像元验收和回退决策。它不生成新的去云影像，
也不包含 QGIS、Python 运行时、模型权重或在线服务。

## 功能

- 输入目标影像、云掩膜、1—4 个去云候选结果；
- 可选输入与候选对应的不确定性图和两幅历史参考影像；
- 逐像元输出：
  - 行动图：保留原图、接受候选、人工复核、拒绝自动修复；
  - 候选编号图；
  - 0—100 风险图；
  - CSV 审计报告。
- 厚云区域需要足够的有效候选、低分歧、低风险和稳定的参考影像。
- 证据不足时不会自动接受结果。

## 目录结构

```text
custom_code/
  CloudRepairQATask.task
  cloud_repair_qa_task.pro
  cloud_repair_qa_task_idl93.sav
extensions/
  cloud_repair_qa.pro
  cloud_repair_qa_idl93.sav
docs/
samples/
scripts/
README.md
README_ZH.md
LICENSE
CHANGELOG.md
install_cloud_repair_qa.ps1
```

## 安装

解压后在 PowerShell 中运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\install_cloud_repair_qa.ps1
```

重启 ENVI，打开：

```text
Toolbox → Cloud Repair QA → Cloud Repair QA
```

也可以使用命令行验证：

```powershell
pwsh -File .\scripts\run_envi_example.ps1
```

## 验证结果

- ENVI 5.6 / IDL 8.8 使用源码任务实际运行成功；
- ENVI 6.3 / IDL 9.3 使用源码任务实际运行成功；
- ENVI 6.3 使用 IDL 9.3 SAV 文件实际运行成功；
- 128×128、三波段样例输出：
  - 保留原图：8320；
  - 接受候选：6912；
  - 人工复核：1152。

## 限制

- 第一版整幅读取栅格到内存，超大影像建议分块或降低尺寸；
- ENVI 5.6 当前以源码 `.pro` 验证，IDL 9.3 SAV 面向 ENVI 6.3 runtime；
- 决策风险值是保守规则指数，不是经过统计校准的错误概率。

## 许可证

GPL-2.0-or-later。

