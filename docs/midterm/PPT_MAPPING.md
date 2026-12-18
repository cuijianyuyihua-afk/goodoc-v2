# 굿닥 v2 — PPT证据对照表

本文件是后续补充PPT的计划，**只有成功在用户本机运行后截取的图片才属于真实运行证据**。

| PPT | 完成时应放的证据 | 当前对应代码/素材 |
|---|---|---|
| 第4页 v1→v2 | 真实原版굿닥截图 + Flutter A/B/C运行截图及宽屏 | 主页A `records_screen.dart`; B `guide_screen.dart`; C `medication_screen.dart` |
| 第8页 AI自我论证 | 前（概念设计：把记录卡放首页）/后（独立记录Tab的实现） | `main.dart` 的底部标签及主界面；AI记录 `prompt-log.md` 待本人核实 |
| 第9页 Flutter技术说明 | Navigator/TabBar/BottomSheet/Dialog、GET、三状态、宽屏 | `main.dart`, `records_screen.dart`, `services/demo_api.dart` |
| 第13页 B1 | 画面A/B/C、Loading、Error、Empty、宽屏、演示视频链接 | 启动Flutter后实际截图/录屏 |
| 第14页 B2 | P07原始评论证据 + 记录标签的操作演示；另制P02/P05原则卡 | `records_screen.dart`、`guide_screen.dart`、`common.dart` |
| 第16页 B4 | 截图/仓库/视频完成后再自评 | 不要提前填满分 |
| 第20页 B5-4 | 画面A截图标A-1至A-7，和Flutter组件表一致 | `main.dart`、`records_screen.dart` |

## A画面组件编号

- A-1 `AppBar`：当前标题，`lib/main.dart`。
- A-2 `ListView`：记录列表，`lib/screens/records_screen.dart`。
- A-3 `Card`：记录/处方/费用整合卡片，`lib/screens/records_screen.dart`。
- A-4 `ExpansionTile`：医学术语简明说明，`records_screen.dart`、`record_detail_screen.dart`。
- A-5 `IconButton`：服药信息入口，`records_screen.dart`。
- A-6 `TabBar`：全部/诊疗/处方/费用，`records_screen.dart`。
- A-7 `BottomNavigationBar`：独立诊疗记录入口，`lib/main.dart`。宽屏时替换为 `NavigationRail`。

## 设计原则

- P07：减少为找记录而跳转的次数（独立Tab、分类Tab）。
- P02：用普通语言解释医学术语，同时保留原文。
- P05：参考性英文翻译/说明附警示，明确不能替代医疗判断。

## 状态标记

- `// STATE: S1`：点击诊疗记录（选择详情）。
- `// STATE: S2`：选择记录分类Tab。
- `// STATE: S3`：显示/隐藏参考英文。
- `// STATE: S4`：GET加载、成功、空数据、404及重试。

## 重要限制

所有模拟信息来自 `mock_server/db.json`，没有真实患者或机构数据。`PPT` 应称“계획/프로토타입”，不要声称真实医疗系统已经上线。
