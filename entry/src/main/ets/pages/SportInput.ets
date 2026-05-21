import { promptAction, router } from '@kit.ArkUI'
import { NavBar } from './NavBar'
import { Sport, sportDao } from '../database/SportBeanDao'

@Entry
@Component
struct SportInput {
  @State calorie: string = ''
  @State averageHeartbeat: string = ''
  @State createTime: string = ''

  async submitSport(): Promise<void> {
    if (!this.calorie || !this.averageHeartbeat) {
      promptAction.showToast({ message: '请填写卡路里和平均心跳' })
      return
    }

    const userId = AppStorage.get<number>('userId') ?? 1
    const payload = new Sport(
      0,
      userId,
      this.calorie,
      this.averageHeartbeat,
      this.createTime || new Date().toISOString()
    )

    try {
      await sportDao.insert(payload)
      promptAction.showToast({ message: '运动数据已保存' })
      router.back()
    } catch (error) {
      console.error('save sport failed', JSON.stringify(error))
      promptAction.showToast({ message: '保存失败，请检查后端服务' })
    }
  }

  build() {
    Column() {
      NavBar({ title: '录入运动数据' })

      Column({ space: 14 }) {
        Row() {
          Text('卡路里(千卡)').fontSize(18).width('42%')
          TextInput({ text: $$this.calorie, placeholder: '例如 230' })
            .type(InputType.Number)
            .backgroundColor('#f5f5f5')
            .layoutWeight(1)
            .height(44)
            .borderRadius(6)
        }

        Row() {
          Text('平均心跳(次/分)').fontSize(18).width('42%')
          TextInput({ text: $$this.averageHeartbeat, placeholder: '例如 102' })
            .type(InputType.Number)
            .backgroundColor('#f5f5f5')
            .layoutWeight(1)
            .height(44)
            .borderRadius(6)
        }

        Row() {
          Text('采集时间').fontSize(18).width('42%')
          TextInput({ text: $$this.createTime, placeholder: '例如 星期一（留空自动填）' })
            .backgroundColor('#f5f5f5')
            .layoutWeight(1)
            .height(44)
            .borderRadius(6)
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16 })

      Button('保存运动数据', { type: ButtonType.Normal })
        .backgroundColor('#3f51b5')
        .fontColor(Color.White)
        .width('88%')
        .height(46)
        .margin({ top: 28 })
        .onClick(() => {
          this.submitSport()
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#ffffff')
  }
}
