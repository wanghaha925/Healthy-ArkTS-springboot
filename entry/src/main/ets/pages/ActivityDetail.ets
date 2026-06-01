import { HealthyNews } from "../database/HealthyNewsBeanDao"
import { NavBar } from "./NavBar"

class ShareOption {
  icon: ResourceStr | string;
  text: string;
  color: string;

  constructor(icon: ResourceStr | string, text: string, color: string) {
    this.icon = icon;
    this.text = text;
    this.color = color;
  }
}

@Entry
@Component
export default struct ActivityDetail {
  @StorageProp("item") dataItem: HealthyNews = new HealthyNews(0, '健康饮食', '内容...', '2024-01-01', '小编', '')

  @State isShowSheet: boolean = false;

  private shareList: ShareOption[] = [
    new ShareOption('W', '微信', '#07C160'),
    new ShareOption('P', '朋友圈', '#42B029'),
    new ShareOption('Q', 'QQ', '#12B7F5'),
    new ShareOption('W', '微博', '#E6162D'),
    new ShareOption('L', '复制链接', '#FF9800'),
    new ShareOption('S', '系统分享', '#607D8B'),
  ]

  @Builder
  ShareSheetBuilder() {
    Column() {
      Row()
        .width(40)
        .height(5)
        .backgroundColor('#E0E0E0')
        .borderRadius(2.5)
        .margin({ top: 10, bottom: 20 })

      Text("分享到")
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333')
        .margin({ bottom: 20 })

      Grid() {
        ForEach(this.shareList, (item: ShareOption) => {
          GridItem() {
            Column({ space: 8 }) {
              Stack() {
                Circle({ width: 50, height: 50 })
                  .fill(item.color)
                  .opacity(0.1)

                Text(typeof item.icon === 'string' ? item.icon.substring(0, 1) : '')
                  .fontSize(20)
                  .fontColor(item.color)
                  .fontWeight(FontWeight.Bold)
              }
              .width(56)
              .height(56)
              .alignContent(Alignment.Center)

              Text(item.text)
                .fontSize(12)
                .fontColor('#666')
            }
            .width('100%')
            .onClick(() => {
              console.info(`点击了分享 ${item.text}`)
              this.isShowSheet = false
            })
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .rowsGap(20)
      .width('100%')
      .height(180)

      Button("取消")
        .width('90%')
        .height(45)
        .fontSize(16)
        .fontColor('#333')
        .backgroundColor('#F5F5F5')
        .margin({ top: 20, bottom: 10 })
        .onClick(() => {
          this.isShowSheet = false;
        })
    }
    .width('100%')
    .padding({ bottom: 20 })
    .backgroundColor(Color.White)
    .borderRadius({ topLeft: 24, topRight: 24 })
  }

  build() {
    Column({ space: 20 }) {
      NavBar({
        title: "详情页"
      })

      Image(this.dataItem.image_source || $r('app.media.startIcon'))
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
        .lineHeight(26)
        .fontColor('#444')

      Blank()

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

        Row({ space: 6 }) {
          Text("分享")
            .fontSize(14)
            .fontColor('#007DFF')
          Image($r("app.media.share"))
            .width(18)
            .aspectRatio(1)
            .fillColor('#007DFF')
        }
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .backgroundColor('#F0F8FF')
        .borderRadius(20)
        .onClick(() => {
          this.isShowSheet = true;
        })
        .bindSheet($$this.isShowSheet, this.ShareSheetBuilder(), {
          height: SheetSize.FIT_CONTENT,
          dragBar: true,
          backgroundColor: Color.White,
          maskColor: 'rgba(0,0,0,0.3)',
        })
      }
      .width("100%")
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .padding({ top: 10 })
      .border({ width: { top: 1 }, color: '#F1F1F1' })
    }
    .padding(16)
    .width("100%")
    .height("100%")
    .backgroundColor(Color.White)
  }
}
