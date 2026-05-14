// pages/NewsDetailPage.ets
import { router } from '@kit.ArkUI';
import { Article } from './ShengHuo'; // 假设 Article 类在 ShengHuo.ets 导出，或者你把它提取到单独文件

@Entry
@Component
struct NewsDetailPage {
  // 接收上个页面传来的参数
  @State article: Article = new Article(0, '', '', '', '', '', '');

  aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as Record<string, Article>;
    if (params && params.article) {
      this.article = params.article;
    }
  }

  build() {
    Column() {
      // 1. 顶部导航栏
      Row() {
        Image($r('app.media.ic_public_back_white')) // 确保有这个资源，或者用 Text('<')
          .width(24)
          .height(24)
          .fillColor(Color.Black)
          .onClick(() => {
            router.back();
          })

        Text("资讯详情")
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .margin({ left: 16 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16 })
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          // 2. 顶部大图 (网络图片)
          Image(this.article.imageUrl)
            .width('100%')
            .height(220)
            .objectFit(ImageFit.Cover)
            .alt($r('app.media.startIcon')) // 加载失败或加载中显示的占位图

          // 3. 文章内容区
          Column({ space: 15 }) {
            // 标题
            Text(this.article.title)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333')
              .lineHeight(32)

            // 元数据 (标签、时间)
            Row({ space: 10 }) {
              Text(this.article.tag)
                .fontSize(12)
                .fontColor('#4749a1')
                .backgroundColor('#F0F0FF')
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .borderRadius(4)

              Text(this.article.time)
                .fontSize(12)
                .fontColor('#999')
            }

            Divider().color('#F5F5F5')

            // 正文
            Text(this.article.content)
              .fontSize(16)
              .lineHeight(28) // 增加行高，适合阅读
              .fontColor('#444')
              .textAlign(TextAlign.JUSTIFY) // 两端对齐
          }
          .padding(20)
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius({ topLeft: 24, topRight: 24 }) // 视觉上向上包围图片
          .margin({ top: -20 }) // 负边距实现卡片效果
        }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F9F9F9')
  }
}