// DietDetailPage.ets
import { router, promptAction } from '@kit.ArkUI';
import { aiChatDao } from '../database/AiChatDao';
import { dietFavoriteDao } from '../database/DietFavoriteDao';

// 必须确保能引用到 DietAdvice 类，建议将 DietAdvice 单独放一个文件导出
// 这里为了演示，先重新声明一下接口，实际项目中请引用公共定义
interface DietAdviceParams {
  id: number;
  title: string;
  content: string;
  tag: string;
  color: string; // 路由传参建议用 string 传递颜色 hex 值
}

@Entry
@Component
struct DietDetailPage {
  // 接收传递过来的参数，设置默认值防止空指针
  @State advice: DietAdviceParams = {
    id: 0,
    title: '加载中...',
    content: '',
    tag: '',
    color: '#CCCCCC'
  };

  // AI 解读状态
  @State aiExplanation: string = '';
  @State aiLoading: boolean = false;
  @State aiError: string = '';

  // 收藏状态（diet_favorite，按当前登录用户隔离）
  @State isFavorite: boolean = false;

  aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as Record<string, DietAdviceParams>;
    if (params && params.advice) {
      this.advice = params.advice;
    }
    this.loadFavoriteState();
  }

  // 查询当前建议是否已被当前用户收藏
  private loadFavoriteState(): void {
    if (!this.advice || !this.advice.id) {
      return;
    }
    const userId = AppStorage.get<number>('userId') ?? 1;
    dietFavoriteDao.favoriteIds(userId).then((ids) => {
      this.isFavorite = ids.includes(this.advice.id);
    }).catch((e: Object) => {
      console.error(`load favorite state failed: ${e}`);
    });
  }

  // 切换收藏（写入 / 删除数据库）
  private toggleFavorite(): void {
    if (!this.advice || !this.advice.id) {
      return;
    }
    const userId = AppStorage.get<number>('userId') ?? 1;
    const adviceId = this.advice.id;
    if (this.isFavorite) {
      dietFavoriteDao.remove(userId, adviceId).then(() => {
        this.isFavorite = false;
        promptAction.showToast({ message: '已取消收藏' });
      }).catch((e: Object) => {
        console.error(`remove favorite failed: ${e}`);
        promptAction.showToast({ message: '操作失败' });
      });
    } else {
      dietFavoriteDao.add(userId, adviceId).then(() => {
        this.isFavorite = true;
        promptAction.showToast({ message: '已收藏 ❤' });
      }).catch((e: Object) => {
        console.error(`add favorite failed: ${e}`);
        promptAction.showToast({ message: '操作失败' });
      });
    }
  }

  private async loadAiExplanation(): Promise<void> {
    if (!this.advice || !this.advice.id || !this.advice.title) {
      return;
    }
    const cacheKey = `ai_explain_${this.advice.id}`;
    const cached = AppStorage.get<string>(cacheKey);
    if (cached && cached.length > 0) {
      this.aiExplanation = cached;
      return;
    }

    this.aiLoading = true;
    this.aiError = '';
    try {
      const answer = await aiChatDao.explain(this.advice.title, this.advice.content);
      if (answer && answer.trim().length > 0) {
        this.aiExplanation = answer.trim();
        AppStorage.setOrCreate<string>(cacheKey, this.aiExplanation);
      } else {
        this.aiError = 'AI 暂未返回内容';
      }
    } catch (error) {
      console.error(`load ai explanation failed: ${error}`);
      this.aiError = '解读失败，已显示通用说明';
    } finally {
      this.aiLoading = false;
    }
  }

  // 兜底说明，AI 失败或为空时显示
  private fallbackExplanation(): string {
    return `这里是关于 ${this.advice.title} 的详细科学原理解读。保持良好的饮食习惯能够有效提升免疫力，预防慢性疾病。建议您根据自身情况循序渐进地调整。`;
  }

  build() {
    Column() {
      // 1. 自定义导航栏
      Row() {
        Image($r('app.media.ic_public_back_white'))
          .width(24)
          .height(24)
          .fillColor(Color.White)
          .onClick(() => {
            router.back();
          })

        Text("详情")
          .fontSize(18)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
          .margin({ left: 16 })

        Blank()

        // 收藏按钮（写入 / 删除 diet_favorite）
        Text(this.isFavorite ? '♥' : '♡')
          .fontSize(28)
          .fontColor(this.isFavorite ? '#FF4081' : Color.White)
          .onClick(() => {
            this.toggleFavorite();
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .zIndex(2)
      .position({ x: 0, y: 0 })

      Scroll() {
        Column() {
          // 2. 头部彩色区域
          Stack({ alignContent: Alignment.BottomStart }) {
            Column()
              .width('100%')
              .height(260)
              .backgroundColor(this.advice.color)
              .borderRadius({ bottomLeft: 40, bottomRight: 40 })

            // 头部大标题
            Column() {
              Text(this.advice.tag)
                .fontSize(14)
                .fontColor(this.advice.color)
                .backgroundColor(Color.White)
                .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                .borderRadius(20)
                .margin({ bottom: 10 })

              Text(this.advice.title)
                .fontSize(32)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
                .margin({ bottom: 40 })
            }
            .alignItems(HorizontalAlign.Start)
            .padding({ left: 24, bottom: 20 })
          }
          .width('100%')

          // 3. 正文内容卡片
          Column() {
            // 核心建议
            Text("核心建议")
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 12 })

            Text(this.advice.content)
              .fontSize(16)
              .lineHeight(26)
              .fontColor('#333')
              .margin({ bottom: 30 })

            // 扩展内容：AI 智能解读
            Row() {
              Text("为什么这很重要？")
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
              Button(this.aiLoading ? "AI 解读中..." : "AI 解读")
                .fontSize(11)
                .fontColor(Color.White)
                .backgroundColor(this.advice.color)
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .borderRadius(8)
                .margin({ left: 8 })
                .enabled(!this.aiLoading)
                .onClick(() => {
                  this.loadAiExplanation();
                })
            }
            .alignItems(VerticalAlign.Center)
            .margin({ bottom: 12 })

            if (this.aiLoading) {
              Row() {
                Text("AI")
                  .fontSize(14)
                  .margin({ right: 6 })
                Text("AI 正在为你解读...")
                  .fontSize(14)
                  .fontColor('#888')
              }
              .padding(12)
              .backgroundColor('#F5F7FA')
              .borderRadius(8)
              .width('100%')
              .margin({ bottom: 20 })
            } else if (this.aiExplanation.length > 0) {
              Text(this.aiExplanation)
                .fontSize(15)
                .lineHeight(24)
                .fontColor('#666')
                .margin({ bottom: 8 })
              if (this.aiError.length > 0) {
                Text(this.aiError)
                  .fontSize(12)
                  .fontColor('#999')
                  .margin({ bottom: 20 })
              } else {
                Blank().margin({ bottom: 12 })
              }
            } else {
              Text("请点击上方 AI 解读按钮查看详细分析")
                .fontSize(15)
                .lineHeight(24)
                .fontColor('#666')
                .margin({ bottom: 8 })
              if (this.aiError.length > 0) {
                Text(this.aiError)
                  .fontSize(12)
                  .fontColor('#999')
                  .margin({ bottom: 20 })
              } else {
                Blank().margin({ bottom: 12 })
              }
            }

            // 小贴士区域
            Row() {
              Text("小贴士：坚持21天可以养成一个好习惯")
                .fontSize(13)
                .fontColor('#888')
                .backgroundColor('#F5F5F5')
                .padding(12)
                .borderRadius(8)
                .width('100%')
            }
          }
          .width('90%')
          .backgroundColor(Color.White)
          .borderRadius(24)
          .padding(24)
          .shadow({ radius: 20, color: 'rgba(0,0,0,0.08)', offsetY: 5 })
          .margin({ top: -40 })
        }
        .width('100%')
        .padding({ bottom: 40 })
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .height('100%')
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F9F9F9')
  }
}
