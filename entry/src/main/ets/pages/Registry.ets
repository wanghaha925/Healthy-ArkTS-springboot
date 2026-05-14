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
      promptAction.showToast({ message: 'Please complete all fields' })
      return
    }

    try {
      const existing = await userDao.findByPhone(this.phone)
      if (existing) {
        promptAction.showToast({ message: 'Phone already registered' })
        return
      }

      const newUser: User = new User(0, this.nickname, this.password, this.phone, new Date().toISOString())
      await userDao.insert(newUser)

      promptAction.showToast({ message: 'Register success' })
      router.back()
    } catch (error) {
      console.error('Register failed', JSON.stringify(error))
      promptAction.showToast({ message: 'Register failed, check API server' })
    }
  }

  build() {
    Column() {
      NavBar({ title: 'Register' })

      Row() {
        Text('Phone').fontSize(20)
        TextInput({ text: $$this.phone, placeholder: 'Enter phone' })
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
        Text('Nickname').fontSize(20)
        TextInput({ text: $$this.nickname, placeholder: 'Enter nickname' })
          .borderRadius(0)
          .padding({ left: 20 })
          .backgroundColor('#f5f5f5')
          .fontSize(20)
      }
      .width('100%')
      .border({ width: { bottom: 2 }, color: { bottom: '#eaeaea' }, style: { bottom: BorderStyle.Solid } })
      .padding({ top: 20, bottom: 20, left: 20 })

      Row() {
        Text('Password').fontSize(20)
        TextInput({ text: $$this.password, placeholder: 'Enter password' })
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

      Button('Register Now', { type: ButtonType.Normal })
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
