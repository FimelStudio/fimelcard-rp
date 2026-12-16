# 作者窗口图标

工作室标志选用用户提供的`FIMEL STUDIO.png`透明白色字标，原件保存在`original/studio.png`。它在游戏的暗色对话框上比白底圆形标志更清楚，也比霓虹边框版紧凑。QQ、Discord为用户提供的16×16图标，原件分别为`original/qq.png`、`original/discord.png`。

`bilibili.svg`是为同一套小尺寸圆角按钮绘制的粉色电视图标；`bilibili.png`与摘要文件是可重复使用的渲染缓存。构建采用仓库已有的隔离浏览器SVG渲染流程。

在数据包目录执行`python tools/build_author_assets.py`可从这里的原件重建。首次导入可附加`--import-logos <提供的logo目录>`；后续生成无需个人目录。此工具只缩小并导出选中的三个提供图标，不覆盖原件。

运行资源：`assets/card/textures/gui/authors/`与`assets/card/font/authors.json`。工作室字标256×96，三个社交图标16×16，所有图片字体源格均不超过256×256。字标同时以40px用于窗口顶部、9px用于作品页按钮，共用同一张PNG。顶部字体内容保留5行高度，防止较大的单字形遮住下方介绍。
