import { promptAction, router } from '@kit.ArkUI'
import { User, userDao } from '../database/UserBeanDao'

@Entry
@Component
struct Login {
  @State phone: string = '13800001111'
  @State password: string = '123456'

  async startLogin() {
    if (!this.phone || !this.password) {
      promptAction.showToast({ message: '请输入手机号和密码' })
      return
    }

    try {
      const user = await userDao.findByPhone(this.phone)
      if (!user) {
        promptAction.showToast({ message: '用户不存在' })
        return
      }

      if (user.password !== this.password) {
        promptAction.showToast({ message: '密码错误' })
        return
      }

      AppStorage.setOrCreate('userId', user.id!)
      AppStorage.setOrCreate('nickname', user.username)
      AppStorage.setOrCreate('aiSessionId', 0)
      AppStorage.setOrCreate('aiSessionUserId', user.id!)

      promptAction.showToast({ message: '登录成功' })
      setTimeout(() => {
        router.replaceUrl({ url: 'pages/Index' })
      }, 300)
    } catch (error) {
      console.error('Login failed', JSON.stringify(error))
      promptAction.showToast({ message: '登录失败，请检查后端服务' })
    }
  }

  build() {
    Stack() {
      Image($r('app.media.i'))
        .width('100%')
        .height('35%')

      Column() {
        Row() {
          Image($rawfile('account/username_icon.png')).width(30)
          TextInput({ text: $$this.phone, placeholder: '请输入手机号' })
            .borderRadius(0)
            .backgroundColor(Color.White)
            .layoutWeight(1)
            .height('100%')
            .type(InputType.PhoneNumber)
        }
        .width('90%')
        .height('14%')
        .border({ width: 1, color: '#dedede', style: BorderStyle.Solid })
        .justifyContent(FlexAlign.Start)
        .margin({ top: 30 })

        Row() {
          Image($rawfile('account/password_icon.png')).width(30)
          TextInput({ text: $$this.password, placeholder: '请输入密码' })
            .type(InputType.Password)
            .borderRadius(0)
            .backgroundColor(Color.White)
            .layoutWeight(1)
            .height('100%')
        }
        .width('90%')
        .height('14%')
        .border({ width: 1, color: '#dedede', style: BorderStyle.Solid })
        .justifyContent(FlexAlign.Start)
        .margin({ top: 30 })

        Button('登录')
          .width('90%')
          .height('18%')
          .backgroundColor('#4749a1')
          .margin({ top: 30 })
          .onClick(() => {
            this.startLogin()
          })
      }
      .backgroundColor(Color.White)
      .borderRadius(10)
      .width('95%')
      .height('48%')
      .offset({ y: '28%' })

      Text('注册账号')
        .fontColor('#4749a1')
        .width('100%')
        .offset({ y: '85%' })
        .textAlign(TextAlign.Center)
        .fontWeight(600)
        .onClick(() => {
          router.pushUrl({ url: 'pages/Registry' }, router.RouterMode.Single)
        })
    }
    .width('100%')
    .backgroundColor('#f5f5f5')
    .height('100%')
    .alignContent(Alignment.Top)
  }
}
