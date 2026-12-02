# 系统策划作品集

目标：2028 年鹰角网络 系统策划 暑期实习
开始：2026-12
定位：系统策划（主）+ 关卡策划（备）

## 目录

- `01_Teardown`：拆解案（2 万字主线 + 短篇），模板见 `00_template.md`
- `01_Teardown/00_Template`：通用拆解分析表（Excel + 结构说明），任何系统都能套
- `02_SystemDesign`：系统设计案，模板见 `00_template.md`
- `03_Prototype`：Axure / Figma / Unity 原型
- `04_Playtest`：测试记录与报告，模板见 `00_template.md`
- `05_Video`：演示视频
- `06_Resume`：简历、一页纸简介
- `07_Reference`：参考资料、竞品截图、数据表

## 主线项目

明日方舟 基建系统：拆解 -> 重设计 -> Axure 原型 -> Playtest

## 进度

- [ ] 2 万字拆解（先 5000 字骨架）
- [ ] 重设计案
- [ ] Excel 数值模型
- [ ] Axure 可点击原型
- [ ] Playtest 报告
- [ ] 3-5 分钟演示视频

## 时间线

- 2026.12：工具（Excel / Axure / Visio / SVN）、定选题
- 2027.1-2：2 万字拆解
- 2027.3：重设计案 + 数值模型
- 2027.4：Axure 原型 + Playtest
- 2027.5-6：第二个项目 + Game Jam
- 2027.7-8：日常实习
- 2027.9-12：作品集成型 + 笔试训练
- 2028.1-3：投鹰角暑期实习

## 日程

详见 [schedule.md](schedule.md)：12.2–12.13 准备、12.14 起四周排班、工作日/周末模板。

## 每日收尾

双击 `day.bat`，或在终端运行：

```powershell
.\day.ps1          # 交互：今天有产出吗？
.\day.ps1 -Yes     # 有产出，会提示输入一句话
.\day.ps1 -No      # 无产出，会问“今天学了什么”
.\day.ps1 -No -Learn "看了两章游戏设计艺术"   # 无产出但记录学习
.\day.ps1 -Stats   # 统计有产出 / 无产出 / 连续天数
```

脚本会自动：写 `log/日期.md` -> `git add` -> commit -> push。