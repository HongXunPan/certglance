# CertGlance

**Mac 桌面的 TLS 证书与域名注册到期看板及小组件。**

CertGlance 在系统桌面小组件中快速呈现最需要关注的证书；宿主 App 提供多端点图形看板、管理、主动检查和本地通知授权。界面使用 macOS 原生 SwiftUI 组件与系统语义颜色。

## 功能范围

- 自动小尺寸展示当前最需要关注的证书；固定端点小尺寸可添加多份，每份在系统编辑界面单独选择一个已监控的域名与端口。中尺寸按风险展示最多三个端点或同日到期组；大尺寸展示最多六个端点或日期组及状态分布。日期组只合并显示，检查与提醒仍逐端点进行。
- 宿主看板以状态总览、紧凑焦点圆环和单列端点列表展示检查结果，支持搜索与“需处理”筛选；圆环对应证书完整有效期比例，天数和到期日同步展示，失败时可查看失败类别、最近成功时间与连续失败次数。同次 HTTPS 检查取得的 HTTP 状态码仅供诊断，不作为网站可用性判定。可粘贴带路径的 HTTPS URL，也支持 `域名:端口`，同一域名的不同 HTTPS 端口独立监控。旧数据缺少端口时按 443 读取。
- 使用系统 TLS 信任结果读取 HTTPS 证书到期时间，区分已过期、不受信任与检查失败，不把网络错误误报为健康。
- 本地提醒默认提前 30／7／1 天，可在原生设置中调整；Widget 时间线预排天数变化、分批检查端点，实际运行仍受 macOS 调度与通知权限影响，新构建的投递需重新验收。
- 独立的域名注册看板与小／中号注册 Widget：官方 RDAP 为主、WHOIS 定向补充，分别标注注册商、注册局和服务报告日期；公开源不提供日期时明确提示，不承诺所有后缀均能取得续费期限。注册监控不要求有网站或 HTTPS；输入域名、子域名或网址时，按本地公共后缀规则识别注册主域名，添加前显示实际监控对象，不改变 TLS 端点。
- 不添加 Widget 也可周期查询：宿主运行时约每 30 分钟评估到期队列，TLS 间隔 12 小时、注册域名间隔 24 小时；关闭窗口仍继续运行，完全退出后停止宿主查询，不新增系统后台服务。调度不保证准点，注册 Widget 仅显示已保存的快照。
- 不监控网站可用率，不自动续签证书或续费域名。注册日期不一定等于实际续费期限，详见[域名注册到期检测](docs/域名注册到期检测.md)。

## 小组件预览

以下图片由仓库的固定假数据离屏生成，只展示排版；不包含真实用户域名，也不代表系统图库或桌面 WidgetKit 的实机效果。

| 自动小号 | 自动中号 | 自动大号 |
| --- | --- | --- |
| <img src="docs/assets/widget-small-preview.png" alt="自动小号：证书剩余天数与到期日期" width="180"> | <img src="docs/assets/widget-medium-preview.png" alt="自动中号：按风险排序的证书端点" width="310"> | <img src="docs/assets/widget-large-preview.png" alt="自动大号：多端点与状态分布" width="310"> |

## 项目状态

**当前源码版本为 0.1.5（构建 16），功能代码与已验证的特性构建 15 一致，仅递增正式构建号。2026-11-30，构建 15 的双架构签名特性 CI 通过，维护者随后确认本机升级正常；该反馈不等于各尺寸小组件、VoiceOver、长期周期调度或通知投递均已逐项验收。** 本项目仍使用非公证自签名与实验性受控升级；新构建和跨机器行为需要分别核对，不应作为唯一生产告警渠道。发行变更及安装边界见 [v0.1.5 说明](docs/releases/v0.1.5.md)。

Xcode 工程与 scheme 沿用内部名称 `SSLWidget`，正式宿主 Bundle ID 为 `com.HongXunPan.CertGlance`，Widget Bundle ID 为 `com.HongXunPan.CertGlance.Widget`。技术边界见[工程代码技术选型](docs/工程代码技术选型.md)。

本次新增注册监控与 App 级周期调度已通过固定规则测试、本机无签名构建及 `example.com` 的 RDAP／WHOIS 网络检查；域名 Widget、通知和关闭窗口后的长期调度仍待签名安装后实测。当前已安装候选不会随源码修改自动更新，验证明细见[功能方案](docs/域名注册到期检测.md)。

## 开发验证

在本目录运行：

```sh
bash scripts/check-certglance.sh
xcodebuild -project SSLWidget.xcodeproj -scheme SSLWidget -destination 'platform=macOS' -derivedDataPath .build/DerivedData CODE_SIGNING_ALLOWED=NO build
```

无签名构建仅证明源码和工程能编译，不能证明系统小组件注册、共享文件桥接和通知投递可用。父仓 `scripts/verify.sh` 另可做双架构与真实域名网络冒烟。

## 安装与升级

正式安装包由维护者在 CI 产物核验后手动发布至 [GitHub Releases](https://github.com/HongXunPan/certglance/releases)。下载 `CertGlance.dmg`、`SHA256SUMS` 与静态报告，核对版本、来源及校验和；发布版本不自动安装，也不启用自动更新。

手动工作流 [CertGlance 候选打包](.github/workflows/certglance.yml) 使用项目专用自签名证书生成双架构、非公证 DMG，不自动发布 Release。DMG 保留首次安装用的 `CertGlance.app`，另提供实验性的“升级 CertGlance.app”；它只做显式确认后的固定位置受控替换，不自动提权或后台更新。首次安装、系统安全提示、签名校验、升级验收和已知限制见[正式候选验收](docs/正式候选验收.md)。不要把假数据 PoC DMG 当成正式 App，也不要用 Finder 拖拽覆盖已安装的旧版。

功能分支无需先合并 `main`：同一手动工作流会调用独立[特性打包脚本](docs/特性候选打包.md)，产物明确标注分支与提交，仅作安装验收，不发布 Release 或自动安装；正式入口仍限制 `main`。

证书检查会连接用户添加的端点，配置与检查记录保存在当前账户本机。数据范围、通知内容与清除方式见[隐私与数据](docs/隐私与数据.md)。

## 签名文件共享实验

独立的 [WidgetKit 共享 PoC](PoC/WidgetSharing/README.md) 只使用假数据，曾验证自签名宿主与小组件能否访问同一专用文件。它保留为升级与共享诊断工程，与正式 CertGlance 的 Bundle ID、数据目录和打包工作流隔离；其运行态结果不能代替正式应用验收。

## 开源许可

本项目源码采用 [MIT 许可证](LICENSE)；内置公共后缀规则数据采用 Mozilla 公共许可证 2.0，来源与许可见[资源说明](Shared/Resources/README.md)。

## 参与与反馈

开发约定见[贡献指南](CONTRIBUTING.md)；使用问题见[支持说明](SUPPORT.md)，安全漏洞请按[安全策略](SECURITY.md)私密报告。仓库协作遵守[社区行为准则](CODE_OF_CONDUCT.md)。普通 Pull Request 会执行不接触签名密钥的无签名检查；签名 DMG 仍由维护者手动打包与验收。
