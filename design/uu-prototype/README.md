# UU 风格 UI 原型

纯静态原型，双击 `index.html` 即可预览（右上角可切换界面和深浅色）。**功能不变，只重做视觉和布局。**

## 原型界面 → Flutter 源文件

| 原型界面 | 对应源文件（`flutter/lib/`） |
|---|---|
| 标题栏 | `desktop/widgets/titlebar_widget.dart` |
| 侧边导航 + 主界面左栏（设备码/临时密码） | `desktop/pages/desktop_home_page.dart`（`buildLeftPane` / `buildIDBoard` / `buildPasswordBoard`） |
| 连接输入框、文件传输/端口转发等入口 | `desktop/pages/connection_page.dart` |
| 最近连接 / 收藏 / 地址簿卡片 | `common/widgets/peer_card.dart`、`peer_tab_page.dart` |
| 远程会话工具栏 | `desktop/widgets/remote_toolbar.dart`、`desktop/pages/remote_page.dart` |
| 文件传输 | `desktop/pages/file_manager_page.dart` |
| 设置 | `desktop/pages/desktop_setting_page.dart` |
| 颜色/圆角/字体 | `common.dart` 里的 `MyTheme`，对应本目录 `tokens.css` |

## 落地到 Flutter 的建议顺序
1. 先把 `tokens.css` 的颜色、圆角映射进 `MyTheme`（改一处，全局生效）。
2. 改 `desktop_home_page.dart`：左栏改成侧边导航，主区放两张卡片。
3. 改 `connection_page.dart` 和 peer 卡片样式。
4. 最后改远程工具栏和设置页。

每一步都只动 widget 的样式和布局，别动 `bind.*` 和 `gFFI` 相关的调用，这样功能逻辑不变，也方便以后合并上游。

## 同步官方更新
```
git fetch upstream
git merge upstream/master
```
UI 改动集中在 `flutter/lib/desktop/` 下，冲突通常集中在那里。
