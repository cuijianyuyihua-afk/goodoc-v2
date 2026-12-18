# 굿닥 v2 期末升级版 — Mac 从零运行

**先不要覆盖原来期中的文件。** 将新 ZIP 解压到桌面，得到 goodoc_v2_final 文件夹。所有数据为课堂模拟数据；不要录入实际病名、真实处方、姓名、证件或其他个人信息。

## 1. 检查环境
打开 Mac 的「终端」(Terminal)。
```bash
flutter --version
node --version
```
需要 Flutter stable（本开发版本使用 Flutter 3.50.3 / Dart 3.14.3），json-server 需要 Node 22.12+。如果已有 Flutter 可以先用原环境运行，不要盲目卸载。没有 Node 22 时可先使用下述无依赖服务器（支持现代 Node）。

## 2. 启动服务器（第一个终端）
输入 `cd `（cd 后面有一个空格），将解压后的 goodoc_v2_final 文件夹拖进终端，回车。然后：
```bash
cd mock_server
npm ci
npm start
```
打开 Safari/Chrome，输入 http://127.0.0.1:3000/records ，应该能看到 3 条模拟诊疗记录的 JSON。
第一终端保持开着。如果 npm ci 报网络或版本错误，先停止启动命令，再用 `node server.mjs`（无需安装 npm 包；与 json-server 二选一）。

## 3. 启动 Flutter（第二个终端）
按 Command+N 打开另一个终端。输入 cd 加空格，将 goodoc_v2_final 文件夹拖进去并回车。
```bash
flutter pub get
flutter run -d chrome --web-port=8080
```
通常会自动打开 Chrome。若没有打开，访问 http://127.0.0.1:8080 。
保持两个终端开着。如果端口已经被旧项目占用，先在旧终端按 Ctrl+C 停掉旧程序（不要删除旧项目）。

## 4. 先把这些功能自己操作一遍
1. 首页点击「진료기록 바로가기」。正常：显示三条记录；点击「상세 확인」打开详情，费用可核算。
2. 切到「빈 목록」和「오류」，看空态与真实 404 错误；点击「다시 시도」恢复。
3. 在医疗说明页点击术语展开，打开/关闭英语参考显示；返回后再次进入，状态保留。
4. 在「복약정보」点击「일정 추가」，直接点保存，出现名称/时间错误。输入名称「예시 일정 B」、时间「10:30」、备注「수업 시연」；保存成功，返回首页看今日计划统计变化。
5. 编辑该计划时间，勾选「오늘 일정 확인」，刷新列表，确认状态仍然存在。删除前会出现确认对话框，删除后刷新确认结果。
6. 保存后关闭再运行 App，检查服务器中的计划仍然存在；若保存超时，先刷新，确认是否已经写入再决定是否重试。

## 5. 真机运行（老师明确要求录制真实手机）
Mac 和手机连同一个 Wi-Fi。Mac 终端运行：
```bash
ipconfig getifaddr en0
```
例如显示 192.168.1.25（只是示例，不是你的地址），先在手机浏览器访问 http://192.168.1.25:3000/records （换成真实 Mac IP）。

- 默认 json-server 已配置对局域网开放。如果使用无依赖服务器，停止旧进程，改为 `HOST=0.0.0.0 node server.mjs`。仅限可信本地网络课堂演示。
- Android：设置→关于手机→软件信息→版本号连续点7次→开发者选项→USB调试，数据线连接并允许。
- iPhone：Mac 必须安装 Xcode；打开 ios/Runner.xcworkspace（若不存在先打开 ios/Runner.xcodeproj），Runner→Signing & Capabilities→选择个人 Apple ID Team，使用独立 Bundle ID；手机开启开发者模式并信任开发者。可能看到本地网络权限请求。
- 在项目根目录执行 `flutter devices`；复制真实手机 DEVICE_ID 和真实 Mac IP，替换下面对应文字：

```bash
flutter run -d DEVICE_ID --dart-define=API_BASE_URL=http://MAC_IP:3000
```

老师课堂第13周要求真机上跑；电脑 Web 运行不能代替真机。手机不能使用 127.0.0.1 或 Android 模拟器的 10.0.2.2。
Android 可构建课堂演示 APK（工程现有 debug 签名配置，不是商店发布）：
```bash
flutter build apk --release --dart-define=API_BASE_URL=http://MAC_IP:3000
```
输出 build/app/outputs/flutter-apk/app-release.apk。安装前后均保持模拟服务器开着。

## 6. 测试和 GitHub（运行成功后）
```bash
flutter analyze --no-fatal-infos
flutter test
flutter build web
python3 scripts/test_server.py
python3 scripts/test_server.py --json-server
```
Flutter 3.50 对课堂原有的 Material 导入会提示弃用信息，不是编译错误。依据实际结果填写 docs/validation.md。不要伪造真机截图或测试，也不要提前创建 v2.0 标签。
在 GitHub 创建你自己的空仓库，再在项目根目录运行：
```bash
git init
git config user.name "CUIJIANYU"
git config user.email "你的GitHub邮箱"
git add .
git commit -m "Implement and verify final project v2.0"
git branch -M main
git remote add origin 你的GitHub仓库URL
git push -u origin main
```
在最后一次实际成功构建的 commit 上：
```bash
git tag -a v2.0 -m "Verified build v2.0"
git push origin v2.0
```
不要把示例邮箱、占位符 URL 原样输入。不要上传 node_modules、build 文件夹或任何真实个人信息。课程要求本人名字和真实提交。

## 7. 最后交作业
需要 GitHub URL、最终成功构建 commit 的 v2.0 标签、README.md、AGENTS.md、docs/，另有发表 PPT/PDF、真实手机展示、本人声音的 6 分钟以内视频、YouTube 部分公开链接、作品集与附属资料。
docs/submission.md 有顺序。老师在线评分指南仍需要你用自己电脑打开核对缺失项。
