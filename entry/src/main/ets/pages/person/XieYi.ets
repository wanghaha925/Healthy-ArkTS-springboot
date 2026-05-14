import { promptAction, router } from '@kit.ArkUI'

// UserAgreement.ets
@Entry
@Component
struct XieYi {
  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Button('←')
          .fontSize(24)
          .fontColor(Color.Black)
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            // 返回上一页
            router.back()
          })

        Text('用户服务协议')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 20 })
      }
      .width('100%')
      .padding(20)
      .justifyContent(FlexAlign.Start)

      // 协议内容区域
      Scroll() {
        Column() {
          Text(`欢迎使用我们的服务！在开始使用前，请仔细阅读以下协议内容：`)
            .fontSize(18)
            .margin({ bottom: 20 })

          Text('一、服务内容\n我们为您提供基于本平台的互联网服务，包括但不限于信息查询、数据管理、在线交流等功能。具体服务内容以实际提供的为准。')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('二、用户义务\n1. 遵守国家法律法规\n2. 不得进行任何非法活动\n3. 妥善保管账户信息\n4. 不得干扰服务正常运行')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('三、隐私政策\n我们承诺严格保护用户个人信息，详细内容请参阅《隐私政策》条款。未经用户许可，不会向第三方披露个人信息。')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('四、免责声明\n因不可抗力或第三方原因导致的服务中断，我们不承担相应责任。用户应自行承担使用服务可能产生的风险。')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('五、协议变更\n我们保留随时修改本协议的权利，修改后的协议将在公示后生效，继续使用服务视为接受新协议。')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('六、法律适用\n本协议受中华人民共和国法律管辖，任何争议应提交有管辖权的人民法院诉讼解决。')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('最后更新日期：2023年10月')
            .fontSize(14)
            .fontColor(Color.Gray)
        }
        .padding(20)
        .width('100%')
      }
      .height('80%')
      .scrollable(ScrollDirection.Vertical)

      // 同意按钮
      Button('同意并继续')
        .width('90%')
        .height(50)
        .fontSize(20)
        .backgroundColor('#007AFF')
        .fontColor(Color.White)
        .margin({ bottom: 30 })
        .onClick(() => {
          // 处理同意逻辑
          promptAction.showToast({ message: '已同意协议' })
        })
    }
    .height('100%')
    .backgroundColor(Color.White)
  }
}