# LigyMedical

本地健康档案：多人档案、就诊 / 体检记录、指标趋势、注射计划。数据只存本机（SQLite），通过备份文件迁移。

发布流程见 [发布流程.md](发布流程.md)。

正式 APK 与 LigyTally 共用私有 OSS 桶 `ligy-tally-release-kit` 里的签名密钥。构建脚本运行时取用，用完删除。混淆符号上传到该桶的 `medical/symbols/<version>/`。安装包只上传到公开桶的 `medical/` 目录。

```bash
./scripts/build_release.sh
```
