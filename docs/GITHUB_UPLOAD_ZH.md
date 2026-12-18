# 上传到 GitHub 的步骤

## 1. 创建公开仓库

建议在 GitHub 新建 Public 仓库：

```text
cloud_repair_qa_envi
```

创建时不要勾选 Add README、Add .gitignore 或 Choose a license，因为
本目录已经包含这些文件。

## 2. 上传文件结构

上传本仓库根目录中的实际内容：

```text
custom_code/
extensions/
docs/
samples/
scripts/
.gitignore
README.md
README_ZH.md
LICENSE
CHANGELOG.md
install_cloud_repair_qa.ps1
```

不要只上传最终 ZIP。ENVI 官方贡献指南要求源码目录能够直接看到
`custom_code` 和扩展目录。

## 3. 使用 Git 上传

```powershell
cd "D:\codex文件项目\2026-12-15\http-xb-chinasmp-com-article-2025\outputs\github_upload\cloud_repair_qa_envi_repo"
git init
git add .
git commit -m "Release Cloud Repair QA for ENVI 0.2.0"
git branch -M main
git remote add origin https://github.com/lyq-Prog/cloud_repair_qa_envi.git
git push -u origin main
```

## 4. 检查公开访问

用无痕窗口打开：

```text
https://github.com/lyq-Prog/cloud_repair_qa_envi
```

仓库根目录必须直接看到 `custom_code/`、`extensions/` 和 `README.md`。

## 5. 渠道说明

向易智睿或 NV5 提交前，可把该公开仓库地址写入邮件正文。不要直接向
`envi-idl` 官方组织提交未经沟通的代码；如对方要求，再 Fork 官方仓库
并创建 Pull Request。

