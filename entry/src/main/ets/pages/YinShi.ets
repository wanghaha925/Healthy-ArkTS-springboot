import { router } from "@kit.ArkUI";

// 1. 定义数据模型，方便后续扩展内容
class DietAdvice {
  id: number;
  title: string;
  content: string;
  tag: string; // 标签，例如 "建议", "警告", "科普"
  color: ResourceColor; // 标签背景色

  constructor(id: number, title: string, content: string, tag: string, color: ResourceColor) {
    this.id = id;
    this.title = title;
    this.content = content;
    this.tag = tag;
    this.color = color;
  }
}

@Component
export struct YinShi {
  // 2. 准备数据源
  @State adviceList: DietAdvice[] = [
    new DietAdvice(1, '低盐低脂', '每日食盐摄入量不超过5克，烹饪时少油炸，多蒸煮。', '核心', '#4CAF50'),
    new DietAdvice(2, '规律三餐', '早餐要吃好，午餐要吃饱，晚餐要吃少。睡前3小时尽量不进食。', '习惯', '#2196F3'),
    new DietAdvice(3, '控糖限酒', '减少含糖饮料摄入，过量饮酒会增加肝脏负担，建议戒烟限酒。', '警告', '#FF5722'),
    new DietAdvice(4, '优质蛋白', '多摄入鱼、虾、蛋、奶及豆制品，补充身体所需氨基酸。', '营养', '#9C27B0'),
    new DietAdvice(5, '果蔬充足', '每天保证"一斤菜，半斤果"，深色蔬菜应占一半以上。', '推荐', '#8BC34A'),
    new DietAdvice(6, '足量饮水', '成年人每日饮水量建议1500-1700毫升，少量多次，白开水最佳。', '习惯', '#03A9F4'),
  ];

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

  // 5. 更新筛选列表的方法
  updateFilteredList(): void {
    if (this.selectedTag === '全部') {
      this.filteredList = this.adviceList;
    } else {
      this.filteredList = this.adviceList.filter(item => item.tag === this.selectedTag);
    }
  }

  // 6. 组件初始化时设置默认列表
  aboutToAppear(): void {
    this.updateFilteredList();
  }

  build() {
    Column() {
      // --- 顶部标题栏 ---
      Row() {
        Text("饮食指南")
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        // 可以添加一个简单的图标或装饰
        Text("🥗")
          .fontSize(28)
          .margin({ left: 10 })
      }
      .width('100%')
      .padding({ top: 20, bottom: 20, left: 16 })
      .backgroundColor('#F1F3F5') // 浅灰色背景作为Header背景

      // --- 筛选标签栏 ---
      this.FilterTabs()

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

  // --- 封装：筛选标签栏组件 ---
  @Builder FilterTabs() {
    Scroll(new Scroller()) {
      Row({ space: 10 }) {
        ForEach(this.tagList, (tag: string) => {
          Text(tag)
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
    Stack({ alignContent: Alignment.BottomStart }) {
      // 背景（模拟图片或渐变）
      Column()
        .width('100%')
        .height(120)
        .borderRadius(16)
        .linearGradient({
          direction: GradientDirection.Right,
          colors: [['#56CCF2', 0.0], ['#2F80ED', 1.0]]
        })

      // 文字内容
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
      .padding(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .margin({ bottom: 8 })
  }

  // --- 封装：单条建议卡片组件 ---
  @Builder AdviceCard(item: DietAdvice) {
    Column() {
      Row() {
        // 标题
        Text(item.title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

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
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(16)
    // 添加一点阴影增加立体感
    .shadow({ radius: 4, color: 'rgba(0,0,0,0.05)', offsetY: 2 })
  }
}