# AI 视频提示词结构（数字人/实拍感通道）

> 仅在改走 AI 视频生成通道时使用；本地合成管线见 `../SKILL.md` 阶段 3。
> 提示词按三段锁定结构组织：Character/Setting/Voice Lock → 镜头声明 → 光线/杂物/皮肤补丁 → 四段式分镜 → 结尾质量指令 + 负面轰炸。

## 1. 系列共用锁定块（第二条起原样保留）

```
[Character Lock — 男主角]
32 岁中国男性，短黑发，淡淡胡茬，脸型偏瘦；穿深灰色旧连帽卫衣，外搭黑色夹克。
身材普通，站姿放松，像对着手机自言自语。
全部镜头保持同一套服装与外观；皮肤有自然纹理、可见毛孔和细微瑕疵，不是光滑塑料感。

[Setting Lock]
夜晚出租屋书桌前，旧笔记本电脑打开，屏幕冷光映在脸上；
桌面有喝了一半、杯壁有水痕的咖啡杯、拆开一半的快递袋、揉皱的纸巾、缠在一起的充电线、几张便利贴。
所有镜头同一间屋子；屏幕内容为终端界面或软件下载页，不出现其他品牌 logo。

[Voice Lock]
普通话，带轻微口音，嗓音偏低沉；语速偏慢，允许口语碎词（「就是」「其实」「你懂吧」）。
口型严格对应每句台词，不说话时闭合静止；对准每个中文音节。
```

## 2. 通用镜头与质感声明

```
Shot on iPhone，手持带轻微自然晃动，轻微动态模糊，构图略偏心，竖屏 9:16，业余自拍质感。
混合光源：窗边冷色夜光 + 头顶暖色台灯，色温自然冲撞，面部有不均匀阴影，无补光。
纪实写实风格贯穿全片，不要 AI 绘画质感，不要 3D 渲染感，不要插画感。
```

## 3. 分镜块格式（每条 3 个镜头）

每个镜头写：时间段、景别/运镜、口播台词。样例（脚本 1）：

```
镜头 1（0–3s）：中景自拍，男主坐在书桌前，台灯暖光从右侧打来，slow push-in over 3 seconds。
口播：「你是不是也有过这种时刻：下载软件，一串名字摆在那，点哪个都心虚。」
镜头 2（3–11s）：过肩拍笔记本屏幕，下载页一排架构选项，subtle 1.05x zoom。
口播：「记住两步，先看位数，再看架构。现在基本都是 64 位，优先挑带 64 的；x86 多是电脑，ARM 多是手机。」
镜头 3（11–18s）：切回近景，男主摊手，轻微手持晃动。
口播：「拿不准就打开系统设置，关于本机，写得明明白白。下次下载先对一遍，别再瞎点。」
```

其余四条分镜口播见 `script-writing.md` 第 3 节，按同样景别/运镜格式展开。

## 4. 结尾质量指令区块（每条结尾重复贴一次）

```
[Quality directives]
男主角的面部特征在全部镜头中保持一致——同一张脸、同样的发型角度、同样的胡茬、同样的卫衣与夹克。
Hands have natural anatomy with five fingers and correct proportions.
Skin shows natural texture with pores and subtle imperfections, not over-smoothed plastic.
Eyes remain stable and focused without flickering or jitter.
Mouth movement strictly synchronized to dialogue per shot — closed and still otherwise. Lip-sync precise to each Mandarin syllable.
光照全程与混合光源一致：窗边冷夜光 + 暖色台灯，无补光。

NO text, NO Chinese characters, NO English text, NO numbers, NO logos, NO UI elements, NO recognizable symbols, NO punctuation.
Documentary realism throughout, NOT AI-art aesthetic, NOT 3D render, NOT illustration. NOT professional advertising footage.
```

## 5. 负面轰炸（镜头块内与结尾各堆一次）

```
professional photography, studio lighting, softbox, three-point lighting, perfect skin, flawless, retouched,
symmetrical, centered composition, clean background, minimalist set, 3D render, CGI, oversaturated,
hyperreal, AI-art aesthetic, illustration, plastic skin, over-smoothed,
NO text, NO Chinese characters, NO English text, NO numbers, NO logos, NO UI elements, NO recognizable symbols, NO punctuation
```
