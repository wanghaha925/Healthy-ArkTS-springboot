// DietDetailPage.ets
import { router } from '@kit.ArkUI';

// 必须确保能引用到 DietAdvice 类，建议将 DietAdvice 单独放一个文件导出
// 这里为了演示，我先重新声明一下接口，实际项目中请引用公共定义
interface DietAdviceParams {
  id: number;
  title: string;
  content: string;
  tag: string;
  color: string; // 注意：路由传参建议用 string 传递颜色 hex 值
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

  aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as Record<string, DietAdviceParams>;
    if (params && params.advice) {
      this.advice = params.advice;
    }
  }

  build() {
    Column() {
      // 1. 自定义导航栏 (透明背景，白色图标)
      Row() {
        Image($r('app.media.ic_public_back_white')) // 请确保有返回图标，或者用 Text("<") 代替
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
      }
      .width('100%')
      .height(56)
      .padding({ left: 16 })
      .zIndex(2) // 浮在最上层
      .position({ x: 0, y: 0 }) // 绝对定位

      Scroll() {
        Column() {
          // 2. 头部彩色区域
          Stack({ alignContent: Alignment.BottomStart }) {
            Column()
              .width('100%')
              .height(260)
              .backgroundColor(this.advice.color) // 动态背景色
              .borderRadius({ bottomLeft: 40, bottomRight: 40 }) // 底部大圆角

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
                .margin({ bottom: 40 }) // 留出空间给正文卡片
            }
            .alignItems(HorizontalAlign.Start)
            .padding({ left: 24, bottom: 20 })
          }
          .width('100%')

          // 3. 正文内容卡片 (向上浮动，盖住头部一点点)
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

            // 扩展内容 (模拟详细解读，实际开发中可以在数据模型里加字段)
            Text("为什么这很重要？")
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 12 })

            Text("这里是关于" + this.advice.title + "的详细科学原理解读。保持良好的饮食习惯能够有效提升免疫力，预防慢性疾病。建议您根据自身情况循序渐进地调整。")
              .fontSize(15)
              .lineHeight(24)
              .fontColor('#666')
              .margin({ bottom: 20 })

            // 模拟一个操作区
            Row() {
              Text("💡 小贴士：坚持21天可以养成一个好习惯")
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
          .margin({ top: -40 }) // 关键：负边距实现重叠效果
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