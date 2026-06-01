import { promptAction, router } from '@kit.ArkUI'
import { NavBar } from './NavBar'
import { User, userDao } from '../database/UserBeanDao'

interface ProfilePatch {
  username?: string;
  phone?: string;
  password?: string;
}

@Entry
@Component
struct ProfileEdit {
  @State username: string = ''
  @State phone: string = ''
  @State newPassword: string = ''
  @State confirmPassword: string = ''
  @State isLoading: boolean = true
  @State isSaving: boolean = false
  private originalUsername: string = ''
  private originalPhone: string = ''

  async aboutToAppear(): Promise<void> {
    const userId = AppStorage.get<number>('userId') ?? 0
    if (userId <= 0) {
      promptAction.showToast({ message: '请先登录' })
      router.back()
      return
    }
    try {
      const user = await userDao.findById(userId)
      this.username = user.username ?? ''
      this.phone = user.phone ?? ''
      this.originalUsername = this.username
      this.originalPhone = this.phone
    } catch (error) {
      console.error('load profile failed', JSON.stringify(error))
      promptAction.showToast({ message: '加载失败，请检查后端服务' })
    } finally {
      this.isLoading = false
    }
  }

  async submitSave(): Promise<void> {
    if (this.isSaving) {
      return
    }
    if (!this.username.trim()) {
      promptAction.showToast({ message: '昵称不能为空' })
      return
    }
    if (!this.phone.trim()) {
      promptAction.showToast({ message: '手机号不能为空' })
      return
    }
    if (this.phone.length !== 11) {
      promptAction.showToast({ message: '手机号须为 11 位' })
      return
    }
    if (this.newPassword || this.confirmPassword) {
      if (this.newPassword !== this.confirmPassword) {
        promptAction.showToast({ message: '两次密码输入不一致' })
        return
      }
      if (this.newPassword.length < 6) {
        promptAction.showToast({ message: '密码至少 6 位' })
        return
      }
    }

    const userId = AppStorage.get<number>('userId') ?? 0
    if (userId <= 0) {
      promptAction.showToast({ message: '请先登录' })
      return
    }

    const patch: ProfilePatch = {}
    if (this.username !== this.originalUsername) {
      patch.username = this.username.trim()
    }
    if (this.phone !== this.originalPhone) {
      patch.phone = this.phone.trim()
    }
    if (this.newPassword) {
      patch.password = this.newPassword
    }
    if (Object.keys(patch).length === 0) {
      promptAction.showToast({ message: '未修改任何内容' })
      return
    }

    this.isSaving = true
    try {
      const updated = await userDao.update(userId, patch as Partial<User>)
      if (patch.username !== undefined) {
        AppStorage.setOrCreate('nickname', updated.username)
      }
      promptAction.showToast({ message: '修改成功' })
      setTimeout(() => router.back(), 300)
    } catch (error) {
      const msg = (error as Error)?.message ?? JSON.stringify(error)
      console.error('update profile failed', msg)
      if (msg.indexOf('phone already in use') >= 0) {
        promptAction.showToast({ message: '该手机号已被占用', duration: 4000 })
      } else {
        promptAction.showToast({ message: `保存失败: ${msg}`, duration: 5000 })
      }
    } finally {
      this.isSaving = false
    }
  }

  @Builder
  fieldRow(label: string, value: string, placeholder: string,
           inputType: InputType, onChange: (v: string) => void) {
    Column({ space: 8 }) {
      Text(label).fontSize(14).fontColor('#666').width('100%')
      TextInput({ text: value, placeholder: placeholder })
        .type(inputType)
        .backgroundColor('#f5f5f5')
        .width('100%')
        .height(46)
        .borderRadius(8)
        .padding({ left: 12, right: 12 })
        .fontSize(16)
        .onChange(onChange)
    }
    .width('100%')
  }

  build() {
    Column() {
      NavBar({ title: '修改资料' })

      if (this.isLoading) {
        Column() {
          Text('加载中...').fontSize(14).fontColor('#999')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 18 }) {
            this.fieldRow('昵称', this.username, '请输入昵称', InputType.Normal,
              (v: string) => { this.username = v })

            this.fieldRow('手机号', this.phone, '请输入 11 位手机号', InputType.PhoneNumber,
              (v: string) => { this.phone = v })

            Divider().color('#eee').margin({ top: 4, bottom: 4 })

            Text('修改密码 (留空则不修改)').fontSize(13).fontColor('#999').width('100%')

            this.fieldRow('新密码', this.newPassword, '至少 6 位', InputType.Password,
              (v: string) => { this.newPassword = v })

            this.fieldRow('确认新密码', this.confirmPassword, '再次输入新密码', InputType.Password,
              (v: string) => { this.confirmPassword = v })

            Button(this.isSaving ? '保存中...' : '保存修改')
              .width('100%')
              .height(46)
              .fontSize(16)
              .backgroundColor('#4749a1')
              .fontColor(Color.White)
              .enabled(!this.isSaving)
              .margin({ top: 20 })
              .onClick(() => this.submitSave())
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 20, bottom: 30 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#ffffff')
  }
}
