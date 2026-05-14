import { promptAction, router } from '@kit.ArkUI'
import { User, userDao } from '../database/UserBeanDao'

@Entry
@Component
struct Login {
  @State phone: string = '13800001111'
  @State password: string = '123456'

  async startLogin() {
    if (!this.phone || !this.password) {
      promptAction.showToast({ message: 'Phone and password are required' })
      return
    }

    try {
      const user = await userDao.findByPhone(this.phone)
      if (!user) {
        promptAction.showToast({ message: 'User not found' })
        return
      }

      if (user.password !== this.password) {
        promptAction.showToast({ message: 'Wrong password' })
        return
      }

      AppStorage.setOrCreate('userId', user.id!)
      AppStorage.setOrCreate('nickname', user.username)

      promptAction.showToast({ message: 'Login success' })
      setTimeout(() => {
        router.replaceUrl({ url: 'pages/Index' })
      }, 300)
    } catch (error) {
      console.error('Login failed', JSON.stringify(error))
      promptAction.showToast({ message: 'Login failed, check API server' })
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
          TextInput({ text: $$this.phone, placeholder: 'Enter phone' })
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
          TextInput({ text: $$this.password, placeholder: 'Enter password' })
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

        Button('Login')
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

      Text('Register account')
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
