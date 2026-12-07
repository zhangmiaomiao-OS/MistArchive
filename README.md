# 迷雾档案（MistArchive）

《鸿蒙高级应用开发工程师认证》期末大作业 · 主题一「迷雾档案——校园线索推理与多结局探索 App」

一款纯本地运行的 HarmonyOS 应用：玩家作为校报记者调查校史馆《启明计划记录本》失窃案，在 3 个场景中探索 14 个事件节点、收集 6 条线索、通过线索板验证推理条件，最终在两个不同结局之间落点。全程离线，无服务器、无 AI 生成剧情。

## 功能

| 功能 | 说明 | 入口 |
| --- | --- | --- |
| 场景探索 | 图书馆旧馆、实验楼三层、学生活动中心三个场景，节点按线索解锁 | GamePage |
| 线索收集 | 6 条线索，进入节点或作出选择时发放，重复/超限被规则层拦截 | GamePage / ClueBoardPage |
| 线索板 | 按场景分组、卡片点击展开完整描述 | ClueBoardPage |
| 状态提示 | 阶段进度（接受调查→搜集线索→验证推理→作出判断）、线索计数、当前位置 | StatusBar |
| 推理验证 | 证据清单 + 三名嫌疑人指认，五条件判定 | DeductionPage |
| 双结局 | 五条件全中进入 E1《档案归还》，否则进入 E2《雾未散》 | EndingPage |
| 存档与恢复 | 每次操作自动写入 Preferences，杀进程后可从首页继续 | SaveService / Index |
| 重开与清档 | 覆盖存档重新开始、一键清除存档 | Index / EndingPage |

剧情规则：线索与选择真实改变后续事件。例如当场逼问周叙（`pressureZhou`）会导致监控与工作台被清理，C4、C5 两条线索无法获得，从而失去 C6 便签与真相结局；与林越对话留下的 `linEvade` 标记是真相结局的必要条件之一。

## 开发环境

- DevEco Studio 5.0.x（Compatible SDK 5.0.0 / API 12，HarmonyOS NEXT）
- 语言与框架：ArkTS + ArkUI（Stage 模型，`@Entry` 组件）
- 持久化：`@kit.ArkData` 的 Preferences
- 测试：`@ohos/hypium` 本地单元测试（`entry/src/test`）
- 真机/模拟器：HarmonyOS 5.0 及以上

## 目录结构

```
MistArchive/
├── AppScope/                          # 应用级配置与图标
├── entry/src/main/ets/
│   ├── entryability/EntryAbility.ets  # 应用入口
│   ├── model/GameTypes.ets            # 数据契约（接口）
│   ├── model/GameState.ets            # 全局状态与序列化
│   ├── data/StoryData.ets             # 3 场景 / 14 节点 / 6 线索 / 2 结局
│   ├── service/RuleEngine.ets         # 规则层（进入、选项、阶段、结局判定）
│   ├── service/SaveService.ets        # Preferences 持久化与容错
│   ├── viewmodel/GameStore.ets        # 页面唯一状态入口
│   ├── components/                    # StatusBar、ClueCard
│   └── pages/                         # Index / GamePage / ClueBoardPage / DeductionPage / EndingPage
├── entry/src/test/                    # 8 条 hypium 单元测试
└── docs/软件需求说明书.md
```

## 运行方法

1. 用 DevEco Studio 5.0.x 打开本目录（`File → Open` 选择 `MistArchive`）。
2. 等待 Sync 完成（首次会下载 `@ohos/hypium` 等依赖）。
3. `Project Structure → Signing Configs` 勾选自动签名（需登录华为账号）。
4. 选择 `entry` 模块，点击运行到模拟器或真机。
5. 验证存档：进入游戏走 2—3 个节点后，从任务管理器结束应用，重新打开，首页应出现「继续上次调查」并显示线索数量。

## 单元测试

`entry/src/test` 下共 8 条用例，覆盖正常、边界、异常三类：

- 正常：`enterNode_normal_awardsClue`、`judge_normal_truthEnding`
- 边界：`addClue_boundary_rejectWhenFull`、`enterNode_boundary_lockedWithoutClue`、`enterNode_boundary_clueBlockedByFlag`
- 异常：`enterNode_abnormal_unknownNode`、`applyChoice_abnormal_unknownChoice`、`fromJson_abnormal_brokenText`

运行方式：在 DevEco Studio 中右键 `entry/src/test/RuleEngine.test.ets` → `Run`，或在项目根目录执行 `hvigorw test`。

## 截图

运行后请将以下 4 张截图放入 `docs/screenshots/` 并在 README 中引用：

1. 首页（含「继续上次调查」）
2. 场景探索页（含状态条与锁定节点提示）
3. 线索板（展开态）
4. 结局页（E1 或 E2）

## 演示录屏

录屏需覆盖：新建 → 探索 → 线索板 → 推理 → 结局 → 结束进程 → 重启恢复，建议 2—3 分钟，放在仓库根目录或 README 外链。
