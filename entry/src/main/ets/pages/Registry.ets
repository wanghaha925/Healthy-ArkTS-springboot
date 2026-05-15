import { promptAction, router } from '@kit.ArkUI'
import { User, userDao } from '../database/UserBeanDao'
import { NavBar } from './NavBar'

@Entry
@Component
struct Registry {
  @State phone: string = ''
  @State password: string = ''
  @State nickname: string = ''

  async submitRegister() {
    if (!this.phone || !this.password || !this.nickname) {
      promptAction.showToast({ message: '请完整填写信息' })
      return
    }

    try {
      const existing = await userDao.findByPhone(this.phone)
      if (existing) {
        promptAction.showToast({ message: '手机号已注册' })
        return
      }

      const newUser: User = new User(0, this.nickname, this.password, this.phone, new Date().toISOString())
      await userDao.insert(newUser)

      promptAction.showToast({ message: '注册成功' })
      router.back()
    } catch (error) {
      console.error('Register failed', JSON.stringify(error))
      promptAction.showToast({ message: '注册失败，请检查后端服务' })
    }
  }

  build() {
    Column() {
      NavBar({ title: '注册' })

      Row() {
        Text('手机号').fontSize(20)
        TextInput({ text: $$this.phone, placeholder: '请输入手机号' })
          .borderRadius(0)
          .padding({ left: 20 })
          .backgroundColor('#f5f5f5')
          .fontSize(20)
          .type(InputType.PhoneNumber)
          .maxLength(11)
      }
      .width('100%')
      .border({ width: { bottom: 2 }, color: { bottom: '#eaeaea' }, style: { bottom: BorderStyle.Solid } })
      .padding({ top: 20, bottom: 20, left: 20 })

      Row() {
        Text('昵称').fontSize(20)
        TextInput({ text: $$this.nickname, placeholder: '请输入昵称' })
          .borderRadius(0)
          .padding({ left: 20 })
          .backgroundColor('#f5f5f5')
          .fontSize(20)
      }
      .width('100%')
      .border({ width: { bottom: 2 }, color: { bottom: '#eaeaea' }, style: { bottom: BorderStyle.Solid } })
      .padding({ top: 20, bottom: 20, left: 20 })

      Row() {
        Text('密码').fontSize(20)
        TextInput({ text: $$this.password, placeholder: '请输入密码' })
          .borderRadius(0)
          .padding({ left: 20 })
          .backgroundColor('#f5f5f5')
          .fontSize(20)
          .type(InputType.Password)
          .maxLength(16)
      }
      .width('100%')
      .border({ width: { bottom: 2 }, color: { bottom: '#eaeaea' }, style: { bottom: BorderStyle.Solid } })
      .padding({ top: 20, bottom: 20, left: 20 })

      Button('立即注册', { type: ButtonType.Normal })
        .backgroundColor('#484a9c')
        .width('85%')
        .height('8%')
        .margin({ top: 30 })
        .onClick(() => {
          this.submitRegister()
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }
}
