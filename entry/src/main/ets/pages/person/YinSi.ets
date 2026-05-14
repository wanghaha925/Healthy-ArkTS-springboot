import { promptAction, router } from '@kit.ArkUI'

// PrivacyPolicy.ets
@Entry
@Component
struct YinSi {
  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Button('←')
          .fontSize(24)
          .fontColor(Color.Black)
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            router.back()
          })

        Text('隐私政策')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 20 })
      }
      .width('100%')
      .padding(20)
      .justifyContent(FlexAlign.Start)

      // 隐私条款内容
      Scroll() {
        Column() {
          Text(`欢迎您使用我们的产品！我们高度重视您的隐私保护，请仔细阅读以下政策：`)
            .fontSize(18)
            .margin({ bottom: 20 })

          Text('一、信息收集\n1.1 我们可能收集的设备信息包括：设备型号、操作系统版本、唯一设备标识符\n1.2 在使用服务时可能收集的个人信息包括：手机号码、电子邮箱、使用日志')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('二、信息使用\n2.1 用于账户注册与验证\n2.2 提供个性化服务\n2.3 改进产品功能与用户体验\n2.4 发送重要服务通知')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('三、信息存储\n3.1 采用SSL加密技术存储数据\n3.2 境内用户数据存储于中国大陆服务器\n3.3 保留期限不超过实现目的所需时间')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('四、信息共享\n4.1 未经用户同意不会向第三方披露信息\n4.2 依法向司法机关提供的特殊情况除外\n4.3 关联公司间采用同等保护标准')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('五、用户权利\n5.1 随时访问和查看个人信息\n5.2 通过账户设置修改信息\n5.3 注销账户并删除数据\n5.4 拒绝非必要权限授权')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('六、儿童隐私\n6.1 不满14周岁的儿童需监护人同意\n6.2 发现未成年信息会主动删除\n6.3 提供专门的家长监护渠道')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('七、政策更新\n7.1 通过应用内公告或网站公示变更\n7.2 重大变更将推送通知\n7.3 继续使用视为接受更新条款')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('八、联系我们\n电子邮箱：privacy@service.com\n服务热线：400-1234-0008\n受理时间：工作日9:00-18:00')
            .fontSize(16)
            .margin({ bottom: 15 })

          Text('最后更新日期：2025年2月')
            .fontSize(14)
            .fontColor(Color.Gray)
        }
        .padding(20)
        .width('100%')
      }
      .height('80%')

      // 操作按钮
      Button('我已阅读并同意')
        .width('90%')
        .height(50)
        .fontSize(20)
        .backgroundColor('#007AFF')
        .fontColor(Color.White)
        .margin({ bottom: 30 })
        .onClick(() => {
          promptAction.showToast({ message: '隐私条款已确认' })
        })
    }
    .height('100%')
    .backgroundColor(Color.White)
  }
}