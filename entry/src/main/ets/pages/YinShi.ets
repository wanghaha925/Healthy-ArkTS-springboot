import { router } from "@kit.ArkUI";
import { DietAdvice, dietAdviceDao, DietStat } from "../database/DietAdviceDao";
import { vitalSignDao } from "../database/VitalSignDao";

@Component
export struct YinShi {
  // 2. 数据源（从后端数据库拉取）
  @State adviceList: DietAdvice[] = [];

  // 3. 筛选功能状态
  @State selectedTag: string = '全部';
  private tagList: string[] = ['全部', '核心', '习惯', '警告', '营养', '推荐'];
  private tagColors: Record<string, string> = {
    '全部': '#607D8B',
    '核心': '#4CAF50',
    '习惯': '#2196F3',
    '警告': '#FF5722',
    '营养': '#9C27B0',
    '推荐': '#8BC34A'
  };

  // 4. 筛选后的列表（使用 @State 以支持响应式更新）
  @State filteredList: DietAdvice[] = [];

  // 搜索关键词（② 模糊查询）
  @State keyword: string = '';
  // 分类统计（③ 聚合查询 GROUP BY）
  @State stats: DietStat[] = [];
  // 个性化提示与需高亮的标题（① 结合用户血压）
  @State healthTip: string = '';
  @State highlightTitles: string[] = [];

  // 5. 更新筛选列表的方法
  updateFilteredList(): void {
    if (this.selectedTag === '全部') {
      this.filteredList = this.adviceList;
    } else {
      this.filteredList = this.adviceList.filter(item => item.tag === this.selectedTag);
    }
  }

  // 从数据库拉取全部建议
  private loadAdvice(): void {
    dietAdviceDao.findAll().then((res) => {
      this.adviceList = res;
      this.updateFilteredList();
    }).catch((e: Object) => {
      console.error(`load diet advice failed: ${e}`);
    });
  }

  // ② 搜索：关键词为空则回退全部
  private onSearch(): void {
    const kw = this.keyword.trim();
    if (kw.length === 0) {
      this.loadAdvice();
      return;
    }
    dietAdviceDao.search(kw).then((res) => {
      this.adviceList = res;
      this.updateFilteredList();
    }).catch((e: Object) => {
      console.error(`search diet advice failed: ${e}`);
    });
  }

  // ③ 加载分类统计
  private loadStats(): void {
    dietAdviceDao.stats().then((res) => {
      this.stats = res;
    }).catch((e: Object) => {
      console.error(`load diet stats failed: ${e}`);
    });
  }

  // ① 结合当前用户最新血压做个性化提示
  private loadHealthTip(): void {
    const userId = AppStorage.get<number>('userId') ?? 1;
    vitalSignDao.findRecentByUserId(userId, 1).then((list) => {
      if (list && list.length > 0) {
        const sys = list[0].systolic ?? 0;
        const dia = list[0].diastolic ?? 0;
        if (sys >= 140 || dia >= 90) {
          this.healthTip = `检测到您血压偏高（${sys}/${dia}），建议重点关注：`;
          this.highlightTitles = ['低盐低脂', '控糖限酒'];
        }
      }
    }).catch((e: Object) => {
      console.error(`load health tip failed: ${e}`);
    });
  }

  // 6. 组件初始化时从数据库拉取数据
  aboutToAppear(): void {
    this.loadAdvice();
    this.loadStats();
    this.loadHealthTip();
  }

  build() {
    Column() {
      // --- 顶部标题栏 ---
      Row() {
        Text("饮食指南")
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        // emoji 装饰，放在白色圆形背景里更精致
        Text("🥗")
          .fontSize(20)
          .width(32)
          .height(32)
          .textAlign(TextAlign.Center)
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({ radius: 4, color: 'rgba(0,0,0,0.06)', offsetY: 1 })
          .margin({ left: 10 })

        Blank()

        // ④ 我的收藏入口
        Row() {
          Text("❤").fontSize(14).fontColor('#E91E63').margin({ right: 4 })
          Text("我的收藏").fontSize(13).fontColor('#666666')
        }
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .backgroundColor(Color.White)
        .borderRadius(16)
        .shadow({ radius: 4, color: 'rgba(0,0,0,0.06)', offsetY: 1 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/MyFavorites' });
        })
      }
      .width('100%')
      .padding({ top: 20, bottom: 20, left: 16, right: 16 })
      .backgroundColor('#F1F3F5') // 浅灰色背景作为Header背景

      // --- 搜索框（② LIKE 模糊查询）---
      this.SearchBar()

      // --- 筛选标签栏 ---
      this.FilterTabs()

      // --- 个性化提示（① 血压联动）---
      this.HealthTipBar()

      // --- 主要内容列表 ---
      List({ space: 12 }) {
        // 顶部的一个大卡片：今日重点
        ListItem() {
          this.TopBanner()
        }


        // 循环渲染注意事项列表（使用筛选后的列表）
        ForEach(this.filteredList, (item: DietAdvice) => {
          ListItem() {
            this.AdviceCard(item)
          }
          .onClick(() => {
            router.pushUrl({
              url: 'pages/DietDetailPage', // 请确保路径与你在 main_pages.json 配置的一致
              params: {
                advice: item // 将整个对象传递过去
              }
            })
          })
        }, (item: DietAdvice) => item.id.toString())

        // 底部留白，防止遮挡
        ListItem().height(20)
      }
      .width('100%')
      .layoutWeight(1) // 占满剩余空间
      .padding({ left: 16, right: 16 })
      .scrollBar(BarState.Off) // 隐藏滚动条
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5') // 整体背景色
  }

  // --- 封装：搜索框（② LIKE 模糊查询）---
  @Builder SearchBar() {
    Row() {
      Text("🔍").fontSize(16).margin({ right: 8 })
      TextInput({ text: this.keyword, placeholder: '搜索饮食建议…' })
        .layoutWeight(1)
        .height(40)
        .backgroundColor(Color.White)
        .borderRadius(20)
        .padding({ left: 14, right: 14 })
        .onChange((value: string) => {
          this.keyword = value;
          this.onSearch();
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 8 })
    .backgroundColor('#F1F3F5')
  }

  // --- 封装：个性化提示（① 血压联动）---
  @Builder HealthTipBar() {
    Column() {
      if (this.healthTip.length > 0) {
        Row() {
          Text("🎯").fontSize(14).margin({ right: 6 })
          Text(this.healthTip + this.highlightTitles.join('、'))
            .fontSize(13)
            .fontColor('#E65100')
            .layoutWeight(1)
        }
        .width('100%')
        .padding(10)
        .backgroundColor('#FFF3E0')
        .borderRadius(10)
        .margin({ bottom: 8 })
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
  }

  // ③ 某分类的条数（来自后端 GROUP BY 聚合，显示在分类标签上）
  private tagCount(tag: string): number {
    if (tag === '全部') {
      let sum = 0;
      this.stats.forEach((s: DietStat) => { sum += s.cnt; });
      return sum;
    }
    let result = 0;
    this.stats.forEach((s: DietStat) => {
      if (s.tag === tag) { result = s.cnt; }
    });
    return result;
  }

  // 标签文案：有统计时显示「核心 1」，未加载时只显示名字
  private tagLabel(tag: string): string {
    const count = this.tagCount(tag);
    return count > 0 ? `${tag} ${count}` : tag;
  }

  // --- 封装：筛选标签栏组件 ---
  @Builder FilterTabs() {
    Scroll(new Scroller()) {
      Row({ space: 10 }) {
        ForEach(this.tagList, (tag: string) => {
          Text(this.tagLabel(tag))
            .fontSize(14)
            .fontWeight(this.selectedTag === tag ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.selectedTag === tag ? Color.White : this.tagColors[tag])
            .backgroundColor(this.selectedTag === tag ? this.tagColors[tag] : Color.White)
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .borderRadius(20)
            .border({
              width: 1,
              color: this.tagColors[tag]
            })
            .onClick(() => {
              this.selectedTag = tag;
              this.updateFilteredList();
            })
        }, (tag: string) => tag)
      }
      .padding({ left: 16, right: 16 })
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .height(50)
    .backgroundColor('#F1F3F5')
  }

  // --- 封装：顶部横幅组件 ---
  @Builder TopBanner() {
    Stack() {
      // 背景渐变
      Column()
        .width('100%')
        .height(120)
        .borderRadius(16)
        .linearGradient({
          direction: GradientDirection.Right,
          colors: [['#56CCF2', 0.0], ['#2F80ED', 1.0]]
        })

      // 内容层：自己用 Row 做左右布局
      Row() {
        // 左下文字
        Column() {
          Text("由内而外的健康")
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ bottom: 4 })
          Text("均衡膳食是健康的基石")
            .fontSize(14)
            .fontColor('rgba(255,255,255,0.8)')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 右下：问 AI 营养师 入口
        Row() {
          Text("🤖")
            .fontSize(14)
            .margin({ right: 4 })
          Text("问问 AI 营养师")
            .fontSize(13)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
        }
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .backgroundColor('rgba(255,255,255,0.25)')
        .borderRadius(20)
        .border({ width: 1, color: 'rgba(255,255,255,0.4)' })
        .onClick(() => {
          router.pushUrl({
            url: 'pages/AiChat',
            params: {
              presetPrompt: '请根据《中国居民膳食指南》，结合常见健康饮食原则，给我一些日常饮食建议。'
            }
          });
        })
      }
      .width('100%')
      .height(120)
      .padding(16)
      .alignItems(VerticalAlign.Bottom)
    }
    .width('100%')
    .margin({ bottom: 8 })
  }

  // --- 封装：单条建议卡片组件 ---
  @Builder AdviceCard(item: DietAdvice) {
    Row() {
      // 左侧 emoji 圆形头
      Text(item.emoji)
        .fontSize(24)
        .width(48)
        .height(48)
        .textAlign(TextAlign.Center)
        .backgroundColor(this.tintBackground(item.color))
        .borderRadius(24)
        .margin({ right: 14 })

      // 右侧文字主体
      Column() {
        Row() {
          // 标题
          Text(item.title)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          // ① 个性化推荐角标
          if (this.highlightTitles.includes(item.title)) {
            Text("🎯 为你推荐")
              .fontSize(10)
              .fontColor('#E65100')
              .backgroundColor('#FFF3E0')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(8)
              .margin({ left: 8 })
          }

          Blank() // 撑开空间

          // 标签
          Text(item.tag)
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor(item.color)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(12)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .margin({ bottom: 8 })

        // 正文内容
        Text(item.content)
          .fontSize(15)
          .fontColor('#666666')
          .lineHeight(22) // 增加行高提升阅读体验
          .width('100%')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .border(this.highlightTitles.includes(item.title) ? { width: 2, color: item.color } : { width: 0, color: 'rgba(0,0,0,0)' })
    .alignItems(VerticalAlign.Top)
    // 添加一点阴影增加立体感
    .shadow({ radius: 4, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
  }

  // 把 tag 颜色淡化作为 emoji 圆头背景
  private tintBackground(color: ResourceColor): string {
    const hex = (color as string) || '#607D8B';
    // 兼容 #RRGGBB 格式：转成 rgba(...) 0.12 透明度
    if (hex.startsWith('#') && hex.length === 7) {
      const r = parseInt(hex.substring(1, 3), 16);
      const g = parseInt(hex.substring(3, 5), 16);
      const b = parseInt(hex.substring(5, 7), 16);
      return `rgba(${r},${g},${b},0.12)`;
    }
    return '#F1F3F5';
  }
}