import { HealthyNews } from "../database/HealthyNewsBeanDao"
import { NavBar } from "./NavBar"

// 定义一个简单的分享选项接口，方便管理数据
class ShareOption {
  icon: ResourceStr | string; // 实际开发用 ResourceStr ($r), 这里为了演示也支持 string
  text: string;
  color: string; // 图标背景色

  constructor(icon: ResourceStr | string, text: string, color: string) {
    this.icon = icon;
    this.text = text;
    this.color = color;
  }
}

@Entry
@Component
export default struct ActivityDetail {
  // 模拟数据，防止报错，实际使用你的 dataItem
  @StorageProp("item") dataItem: HealthyNews = new HealthyNews(0, '健康饮食', '内容...', '2024-01-01', '小编', '')

  // 1. 【关键】控制半模态展示的状态变量
  @State isShowSheet: boolean = false;

  // 2. 准备分享平台的数据 (你可以替换 icon 为 $r('app.media.xxx'))
  private shareList: ShareOption[] = [
    new ShareOption('W', '微信', '#07C160'),
    new ShareOption('P', '朋友圈', '#42B029'),
    new ShareOption('Q', 'QQ', '#12B7F5'),
    new ShareOption('W', '微博', '#E6162D'),
    new ShareOption('L', '复制链接', '#FF9800'),
    new ShareOption('S', '系统分享', '#607D8B'),
  ]

  // 3. 【关键】构建半模态的内容界面 (@Builder)
  @Builder
  ShareSheetBuilder() {
    Column() {
      // --- 顶部装饰条 (可选，增加美观度) ---
      Row()
        .width(40)
        .height(5)
        .backgroundColor('#E0E0E0')
        .borderRadius(2.5)
        .margin({ top: 10, bottom: 20 })

      Text("分享至")
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333')
        .margin({ bottom: 20 })

      // --- 中间网格布局 ---
      Grid() {
        ForEach(this.shareList, (item: ShareOption) => {
          GridItem() {
            Column({ space: 8 }) {
              // 图标区域 (这里模拟了一个圆形图标)
              Stack() {
                // 如果你有真实图片，直接用 Image(item.icon) 即可
                // 这里用 Text 模拟图标占位
                Circle({ width: 50, height: 50 })
                  .fill(item.color)
                  .opacity(0.1) // 淡背景

                // 模拟图标内容，实际请换成 Image
                Text(typeof item.icon === 'string' ? item.icon.substring(0, 1) : '')
                  .fontSize(20)
                  .fontColor(item.color)
                  .fontWeight(FontWeight.Bold)
              }
              .width(56)
              .height(56)
              .alignContent(Alignment.Center)

              // 文字标签
              Text(item.text)
                .fontSize(12)
                .fontColor('#666')
            }
            .width('100%')
            .onClick(() => {
              // TODO: 处理点击分享逻辑
              console.info(`点击了分享: ${item.text}`)
              this.isShowSheet = false // 关闭弹窗
            })
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr 1fr') // 一行4列
      .rowsGap(20) // 行间距
      .width('100%')
      .height(180) // 给网格定一个合适的高度

      // --- 底部取消按钮 ---
      Button("取消")
        .width('90%')
        .height(45)
        .fontSize(16)
        .fontColor('#333')
        .backgroundColor('#F5F5F5') // 浅灰色按钮
        .margin({ top: 20, bottom: 10 }) // 底部留白
        .onClick(() => {
          this.isShowSheet = false;
        })
    }
    .width('100%')
    .padding({ bottom: 20 }) // 适配底部安全区
    .backgroundColor(Color.White)
    .borderRadius({ topLeft: 24, topRight: 24 }) // 上方圆角
  }

  build() {
    Column({ space: 20 }) {
      NavBar({
        title: "详情页"
      })

      // 图片处理：添加圆角更美观
      Image(this.dataItem.image_source || $r('app.media.startIcon')) // 防止空图
        .width("100%")
        .height(180)
        .borderRadius(12)
        .objectFit(ImageFit.Cover)

      Text(this.dataItem.title)
        .width("100%")
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1A1A1A')

      Text(this.dataItem.content)
        .width("100%")
        .fontSize(16)
        .lineHeight(26) // 增加行高，提升阅读体验
        .fontColor('#444')

      Blank() // 使用 Blank 撑开空间，把底部栏推到底部（可选）

      // --- 底部栏 ---
      Row() {
        Column({ space: 4 }) {
          Text(this.dataItem.create_time)
            .fontSize(12)
            .fontColor(Color.Gray)
          Text(this.dataItem.reporter)
            .fontSize(12)
            .fontColor(Color.Gray)
        }
        .alignItems(HorizontalAlign.Start)

        // 分享按钮区域
        Row({ space: 6 }) {
          Text("分享")
            .fontSize(14)
            .fontColor('#007DFF') // 蓝色引导点击
          Image($r("app.media.share")) // 确保此资源存在
            .width(18)
            .aspectRatio(1)
            .fillColor('#007DFF') // 图标也可以染成主题色
        }
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .backgroundColor('#F0F8FF') // 淡淡的蓝色背景增强按钮感
        .borderRadius(20)
        // 4. 【关键】绑定点击事件和半模态
        .onClick(() => {
          this.isShowSheet = true;
        })
        .bindSheet($$this.isShowSheet, this.ShareSheetBuilder(), {
          height: SheetSize.FIT_CONTENT, // 半屏高度，也可以自定义数值如 400
          dragBar: true, // 显示顶部的拖拽条
          backgroundColor: Color.White,
          maskColor: 'rgba(0,0,0,0.3)', // 遮罩颜色
        })

      }
      .width("100%")
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .padding({ top: 10 })
      .border({ width: { top: 1 }, color: '#F1F1F1' }) // 顶部分割线

    }
    .padding(16) // 增加整体边距
    .width("100%")
    .height("100%")
    .backgroundColor(Color.White)
  }
}