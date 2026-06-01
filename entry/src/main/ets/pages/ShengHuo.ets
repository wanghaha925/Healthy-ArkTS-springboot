import { router, promptAction } from '@kit.ArkUI';
import { Sport, sportDao } from '../database/SportBeanDao';
import { Sleep, sleepDao } from '../database/SleepDao';

// --- 1. 定义简单的数据模型 ---
class ToolItem {
  title: string;
  icon: string | Resource; // 实际开发换成Resource
  color: string;
  url: string;

  constructor(title: string, icon: string | Resource, color: string, url: string) {
    this.title = title;
    this.icon = icon;
    this.color = color;
    this.url = url;
  }
}

// --- 1. 修改数据模型 ---
export class Article {
  id: number;
  title: string;
  desc: string;
  tag: string;
  time: string;
  imageUrl: string; // 新增：网络图片地址
  content: string;  // 新增：详情页正文

  constructor(id: number, title: string, desc: string, tag: string, time: string, imageUrl: string, content: string) {
    this.id = id;
    this.title = title;
    this.desc = desc;
    this.tag = tag;
    this.time = time;
    this.imageUrl = imageUrl;
    this.content = content;
  }
}
@Component
export struct ShengHuo {
  @Prop @Watch('onRefreshTickChanged') refreshTick: number = 0;
  // --- 状态变量 ---
  @State todayCalorie: number = 0;     // 今日消耗卡路里
  @State todayCount: number = 0;        // 今日训练次数
  @State avgHeartbeat: number = 0;      // 今日平均心率
  @State hasTodayData: boolean = false; // 今天是否有运动数据
  private readonly calorieGoal: number = 500;
  @State waterCount: number = 3;   // 模拟喝水杯数

  // BMI 计算弹窗相关状态
  @State showBMIDialog: boolean = false;
  @State bmiHeight: string = '';
  @State bmiWeight: string = '';
  @State bmiResult: string = '';
  @State bmiStatus: string = '';
  @State bmiStatusColor: string = '#333';

  // 睡眠记录弹窗相关状态
  @State showSleepDialog: boolean = false;
  @State sleepHours: string = '';
  @State sleepMinutes: string = '';
  @State sleepSaving: boolean = false;

  // 工具栏数据
  @State tools: ToolItem[] = [
    new ToolItem('喝水打卡', '💧', '#E3F2FD', ''), // 点击逻辑单独处理
    new ToolItem('睡眠记录', '🌙', '#EDE7F6', ''),
    new ToolItem('BMI计算', '⚖️', '#E8F5E9', 'pages/BMICalculator'), // 假设有这个页
    new ToolItem('添加设备', '🛒', '#FFEBEE', 'pages/DeviceStore'),
  ];

  aboutToAppear(): void {
    this.loadTodaySport();
  }

  onRefreshTickChanged(): void {
    this.loadTodaySport();
  }

  async loadTodaySport(): Promise<void> {
    try {
      const userId = AppStorage.get<number>('userId') ?? 1;
      const all = await sportDao.findAll();
      const todayPrefix = new Date().toISOString().slice(0, 10);
      const todayList = all.filter((s: Sport) =>
        s.user_id === userId &&
        typeof s.create_time === 'string' &&
        s.create_time.startsWith(todayPrefix)
      );
      if (todayList.length > 0) {
        this.todayCalorie = todayList.reduce((sum: number, s: Sport) => sum + Number(s.calorie || 0), 0);
        this.todayCount = todayList.length;
        this.avgHeartbeat = Math.round(
          todayList.reduce((sum: number, s: Sport) => sum + Number(s.average_heartbeat || 0), 0) / todayList.length
        );
        this.hasTodayData = true;
      } else {
        this.todayCalorie = 0;
        this.todayCount = 0;
        this.avgHeartbeat = 0;
        this.hasTodayData = false;
      }
    } catch (error) {
      console.error('Load today sport failed', JSON.stringify(error));
      this.hasTodayData = false;
    }
  }

  // --- 更新：包含网络图片和详细内容的数据 ---
  @State newsList: Article[] = [
    new Article(
      1,
      '早起空腹喝水的好处',
      '不仅能补充水分，还能促进新陈代谢，排出体内毒素。',
      '养生',
      '10:00',
      'https://images.unsplash.com/photo-1548839140-29a749e1cf4d?q=80&w=800&auto=format&fit=crop',
      '早晨起床后空腹喝一杯温开水，可以有效补充睡眠期间流失的水分，降低血液粘稠度，促进血液循环。此外，还能刺激肠胃蠕动，缓解便秘...'
    ),
    new Article(
      2,
      '办公室久坐的拉伸指南',
      '缓解肩颈酸痛，只需这三个动作。',
      '运动',
      '09:30',
      'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?q=80&w=800&auto=format&fit=crop',
      '长期伏案工作容易导致肩颈僵硬。动作一：颈部侧拉伸，保持30秒；动作二：开肩扩胸，感受背部夹紧...'
    ),
    new Article(
      3,
      '如何科学地进行断糖饮食？',
      '控糖不是完全不吃糖，而是选择对的糖。',
      '科普',
      '昨天',
      'https://images.unsplash.com/photo-1490645935967-10de6ba17061?q=80&w=800&auto=format&fit=crop',
      '断糖饮食的核心在于减少“游离糖”的摄入，如甜点、含糖饮料等。优质的碳水化合物如全谷物、薯类是不应该完全戒断的...'
    ),
    new Article(
      4,
      '夏季养生：祛湿是关键',
      '推荐几款简单易做的祛湿汤。',
      '食疗',
      '昨天',
      'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=800&auto=format&fit=crop',
      '夏季雨水多，湿气重。推荐红豆薏米水、冬瓜排骨汤等，能有效利尿消肿，排出体内湿气...'
    ),
  ];

  build() {
    Stack() {
      // 主内容
      Column() {
        // --- 顶部标题 ---
        Text("健康生活")
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .width('100%')
          .padding({ left: 20, top: 20, bottom: 10 })
          .backgroundColor('#F5F7FA')

        Scroll() {
          Column({ space: 20 }) {

            // 1. 顶部数据大卡片 (步数环)
            this.StatusCard()

            // 2. 快捷功能网格
            this.ToolsGrid()

            // 3. 健康资讯列表
            this.NewsSection()
          }
          .width('100%')
          .padding({ bottom: 20 })
        }
        .layoutWeight(1) // 占满剩余空间
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring) // 滑动回弹效果

      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F7FA') // 整体浅灰背景

      // BMI 计算弹窗遮罩层
      if (this.showBMIDialog) {
        this.BMIDialog()
      }

      // 睡眠记录弹窗遮罩层
      if (this.showSleepDialog) {
        this.SleepDialog()
      }
    }
    .width('100%')
    .height('100%')
  }

  // --- 组件：顶部状态卡片 ---
  @Builder StatusCard() {
    Stack({ alignContent: Alignment.TopEnd }) {
      // 背景
      Column()
        .width('100%')
        .height(180)
        .borderRadius(20)
        .linearGradient({
          direction: GradientDirection.Right,
          colors: [['#667eea', 0.0], ['#764ba2', 1.0]] // 紫蓝色渐变
        })
        .shadow({ radius: 10, color: 'rgba(118, 75, 162, 0.3)', offsetY: 5 })

      // 内容布局
      Row() {
        // 左侧：环形进度条
        Stack() {
          // 底环
          Progress({ value: 100, total: 100, type: ProgressType.Ring })
            .width(120)
            .color('rgba(255,255,255,0.2)')
            .style({ strokeWidth: 10 })

          // 进度环
          Progress({ value: this.todayCalorie, total: this.calorieGoal, type: ProgressType.Ring })
            .width(120)
            .color(Color.White)
            .style({ strokeWidth: 10 })

          // 中间文字
          Column() {
            Text("今日卡路里")
              .fontSize(12)
              .fontColor('rgba(255,255,255,0.8)')
            Text(this.hasTodayData ? this.todayCalorie.toString() : '--')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
          }
        }
        .margin({ left: 30 })

        // 右侧：数据概览
        Column({ space: 15 }) {
          Column() {
            Text(this.hasTodayData ? this.todayCount.toString() : '--')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text("训练次数")
              .fontSize(12)
              .fontColor('rgba(255,255,255,0.7)')
          }
          Column() {
            Text(this.hasTodayData ? this.avgHeartbeat.toString() : '--')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text("平均心率")
              .fontSize(12)
              .fontColor('rgba(255,255,255,0.7)')
          }
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)
        .padding({ right: 20 })
      }
      .width('100%')
      .height('100%')
      .alignItems(VerticalAlign.Center)

      // 右上角装饰图标
      Text("🏃")
        .fontSize(80)
        .opacity(0.1)
        .margin({ top: -10, right: -10 })
    }
    .width('92%')
    .height(180)
    .margin({ top: 10 })
  }

  // 小数据项封装
  @Builder MiniStat(label: string, value: string) {
    Column() {
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
      Text(label)
        .fontSize(12)
        .fontColor('rgba(255,255,255,0.7)')
    }
  }

  // --- 组件：功能网格 ---
  @Builder ToolsGrid() {
    Column() {
      Text("每日打卡")
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .margin({ bottom: 15 })

      Grid() {
        ForEach(this.tools, (item: ToolItem, index: number) => {
          GridItem() {
            Column({ space: 8 }) {
              // 图标背景
              Stack() {
                Circle({ width: 50, height: 50 })
                  .fill(item.color)
                Text(typeof item.icon === 'string' ? item.icon : '')
                  .fontSize(24)
              }

              // 标题
              Text(item.title)
                .fontSize(14)
                .fontColor('#333')

              // 特殊逻辑：如果是喝水，显示当前杯数
              if (item.title === '喝水打卡') {
                Text(`已喝 ${this.waterCount} 杯`)
                  .fontSize(10)
                  .fontColor('#999')
              }
            }
            .width('100%')
            .height(100)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.handleToolClick(item.title, item.url)
            })
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .rowsGap(12)
      .columnsGap(12)
      .height(110)
    }
    .width('92%')
  }

  // --- 组件：资讯列表 ---
  // --- 关键修改：NewsSection ---
  @Builder NewsSection() {
    Column() {
      Row() {
        Text("健康百科")
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text("查看更多 >")
          .fontSize(12)
          .fontColor('#999')
      }
      .width('100%')
      .margin({ bottom: 15 })

      List({ space: 15 }) {
        ForEach(this.newsList, (item: Article) => {
          ListItem() {
            Row() {
              // 左侧文字
              Column({ space: 8 }) {
                Text(item.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                Text(item.desc)
                  .fontSize(12)
                  .fontColor('#666')
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .lineHeight(18)

                Row({ space: 10 }) {
                  Text(item.tag)
                    .fontSize(10)
                    .fontColor('#4749a1')
                    .backgroundColor('#F0F0FF')
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    .borderRadius(4)

                  Text(item.time)
                    .fontSize(10)
                    .fontColor('#ccc')
                }
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              // 右侧：网络图片
              Image(item.imageUrl)
                .width(90) // 稍微加大一点
                .height(80)
                .borderRadius(8)
                .backgroundColor('#eee')
                .alt($r('app.media.startIcon')) // 必填：加载失败或加载中显示的占位图
                .margin({ left: 10 })
                .objectFit(ImageFit.Cover)
            }
            .width('100%')
            .padding(15)
            .backgroundColor(Color.White)
            .borderRadius(12)
            // --- 点击跳转逻辑 ---
            .onClick(() => {
              router.pushUrl({
                url: 'pages/NewsDetailPage', // 跳转到详情页
                params: {
                  article: item // 传递当前文章对象
                }
              })
            })
          }
        })
      }
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('92%')
  }

  // --- 逻辑处理 ---
  handleToolClick(title: string, url: string) {
    if (title === '喝水打卡') {
      this.waterCount++;
      promptAction.showToast({ message: '打卡成功！记得多喝水哦 🥤' });
    } else if (title === 'BMI计算') {
      // 显示 BMI 计算弹窗
      this.showBMIDialog = true;
    } else if (title === '睡眠记录') {
      this.showSleepDialog = true;
    } else if (url) {
      // 路由跳转
      router.pushUrl({ url: url });
    } else {
      promptAction.showToast({ message: `${title} 功能开发中...` });
    }
  }

  async saveSleep(): Promise<void> {
    const h = parseInt(this.sleepHours || '0', 10);
    const m = parseInt(this.sleepMinutes || '0', 10);
    if (isNaN(h) || isNaN(m) || h < 0 || m < 0) {
      promptAction.showToast({ message: '请输入合法的时长' });
      return;
    }
    const total = h * 60 + m;
    if (total <= 0) {
      promptAction.showToast({ message: '请输入有效时长' });
      return;
    }
    if (total > 24 * 60) {
      promptAction.showToast({ message: '时长不能超过 24 小时' });
      return;
    }
    this.sleepSaving = true;
    try {
      const userId = AppStorage.get<number>('userId') ?? 1;
      await sleepDao.insert(new Sleep(userId, total));
      promptAction.showToast({ message: '已记录' });
      this.showSleepDialog = false;
      this.sleepHours = '';
      this.sleepMinutes = '';
    } catch (error) {
      const msg = (error as Error)?.message ?? JSON.stringify(error);
      console.error('save sleep failed', msg);
      promptAction.showToast({ message: `保存失败: ${msg}`, duration: 4000 });
    } finally {
      this.sleepSaving = false;
    }
  }

  // --- BMI 计算逻辑 ---
  calculateBMI() {
    const height = parseFloat(this.bmiHeight);
    const weight = parseFloat(this.bmiWeight);

    if (isNaN(height) || isNaN(weight) || height <= 0 || weight <= 0) {
      promptAction.showToast({ message: '请输入有效的身高和体重' });
      return;
    }

    // BMI = 体重(kg) / 身高(m)²
    const heightInM = height / 100;
    const bmi = weight / (heightInM * heightInM);
    this.bmiResult = bmi.toFixed(1);

    // 评估标准 (中国标准)
    if (bmi < 18.5) {
      this.bmiStatus = '偏瘦';
      this.bmiStatusColor = '#2196F3';
    } else if (bmi < 24) {
      this.bmiStatus = '正常';
      this.bmiStatusColor = '#4CAF50';
    } else if (bmi < 28) {
      this.bmiStatus = '偏胖';
      this.bmiStatusColor = '#FF9800';
    } else {
      this.bmiStatus = '肥胖';
      this.bmiStatusColor = '#F44336';
    }
  }

  // --- 组件：BMI 计算弹窗 ---
  @Builder BMIDialog() {
    // 遮罩层
    Column() {
      // 弹窗卡片
      Column({ space: 16 }) {
        // 标题栏
        Row() {
          Text('⚖️ BMI 计算')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
          Blank()
          Text('✕')
            .fontSize(20)
            .fontColor('#999')
            .onClick(() => {
              this.showBMIDialog = false;
              this.bmiResult = '';
              this.bmiStatus = '';
              this.bmiHeight = '';
              this.bmiWeight = '';
            })
        }
        .width('100%')

        // 分隔线
        Divider().color('#eee').height(1)

        // 身高输入
        Row() {
          Text('身高 (cm)')
            .fontSize(15)
            .fontColor('#666')
            .width(90)
          TextInput({ placeholder: '请输入身高', text: this.bmiHeight })
            .type(InputType.Number)
            .layoutWeight(1)
            .height(44)
            .borderRadius(8)
            .backgroundColor('#F5F5F5')
            .onChange((value: string) => {
              this.bmiHeight = value;
            })
        }
        .width('100%')

        // 体重输入
        Row() {
          Text('体重 (kg)')
            .fontSize(15)
            .fontColor('#666')
            .width(90)
          TextInput({ placeholder: '请输入体重', text: this.bmiWeight })
            .type(InputType.Number)
            .layoutWeight(1)
            .height(44)
            .borderRadius(8)
            .backgroundColor('#F5F5F5')
            .onChange((value: string) => {
              this.bmiWeight = value;
            })
        }
        .width('100%')

        // 计算按钮
        Button('计算 BMI')
          .width('100%')
          .height(48)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .backgroundColor('#667eea')
          .borderRadius(24)
          .onClick(() => {
            this.calculateBMI();
          })

        // 结果显示
        if (this.bmiResult) {
          Divider().color('#eee').height(1)

          Column({ space: 8 }) {
            Row() {
              Text('您的 BMI：')
                .fontSize(16)
                .fontColor('#666')
              Text(this.bmiResult)
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333')
            }

            Row() {
              Text('健康评估：')
                .fontSize(16)
                .fontColor('#666')
              Text(this.bmiStatus)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.bmiStatusColor)
            }

            // BMI 参考范围
            Text('参考：偏瘦<18.5 | 正常18.5-23.9 | 偏胖24-27.9 | 肥胖≥28')
              .fontSize(11)
              .fontColor('#999')
              .margin({ top: 8 })
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#F9F9F9')
          .borderRadius(12)
        }
      }
      .width('85%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(20)
      .shadow({ radius: 20, color: 'rgba(0,0,0,0.15)', offsetY: 10 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.5)')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      // 点击遮罩层关闭（可选）
    })
  }

  // --- 组件：睡眠记录弹窗 ---
  @Builder SleepDialog() {
    Column() {
      Column({ space: 16 }) {
        // 标题栏
        Row() {
          Text('🌙 睡眠记录')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
          Blank()
          Text('✕')
            .fontSize(20)
            .fontColor('#999')
            .onClick(() => {
              if (this.sleepSaving) {
                return;
              }
              this.showSleepDialog = false;
              this.sleepHours = '';
              this.sleepMinutes = '';
            })
        }
        .width('100%')

        Divider().color('#eee').height(1)

        Text('记录昨晚的睡眠时长')
          .fontSize(13)
          .fontColor('#888')
          .width('100%')

        // 小时输入
        Row() {
          Text('小时')
            .fontSize(15)
            .fontColor('#666')
            .width(90)
          TextInput({ placeholder: '如 8', text: this.sleepHours })
            .type(InputType.Number)
            .layoutWeight(1)
            .height(44)
            .borderRadius(8)
            .backgroundColor('#F5F5F5')
            .onChange((value: string) => {
              this.sleepHours = value;
            })
        }
        .width('100%')

        // 分钟输入
        Row() {
          Text('分钟')
            .fontSize(15)
            .fontColor('#666')
            .width(90)
          TextInput({ placeholder: '如 30', text: this.sleepMinutes })
            .type(InputType.Number)
            .layoutWeight(1)
            .height(44)
            .borderRadius(8)
            .backgroundColor('#F5F5F5')
            .onChange((value: string) => {
              this.sleepMinutes = value;
            })
        }
        .width('100%')

        // 保存按钮
        Button(this.sleepSaving ? '保存中...' : '保存')
          .width('100%')
          .height(48)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .backgroundColor('#A214DF')
          .borderRadius(24)
          .enabled(!this.sleepSaving)
          .onClick(() => {
            this.saveSleep();
          })
      }
      .width('85%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(20)
      .shadow({ radius: 20, color: 'rgba(0,0,0,0.15)', offsetY: 10 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.5)')
    .justifyContent(FlexAlign.Center)
  }
}