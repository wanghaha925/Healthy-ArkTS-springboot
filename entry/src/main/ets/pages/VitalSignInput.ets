import { promptAction, router } from '@kit.ArkUI'
import { NavBar } from './NavBar'
import { VitalSign, vitalSignDao } from '../database/VitalSignDao'

@Entry
@Component
struct VitalSignInput {
  @State systolic: string = ''
  @State diastolic: string = ''
  @State respiratoryRate: string = ''
  @State heartRate: string = ''

  async submitSample(): Promise<void> {
    if (!this.systolic || !this.diastolic || !this.respiratoryRate || !this.heartRate) {
      promptAction.showToast({ message: '请完整填写采样数据' })
      return
    }

    const userId = AppStorage.get<number>('userId') ?? 1
    const payload = new VitalSign(
      0,
      userId,
      Number(this.systolic),
      Number(this.diastolic),
      Number(this.respiratoryRate),
      Number(this.heartRate),
      new Date().toISOString()
    )

    try {
      await vitalSignDao.insert(payload)
      promptAction.showToast({ message: '采样已保存' })
      router.back()
    } catch (error) {
      console.error('save vital sign failed', JSON.stringify(error))
      promptAction.showToast({ message: '保存失败，请检查后端服务' })
    }
  }

  build() {
    Column() {
      NavBar({ title: '手动录入采样' })

      Column({ space: 14 }) {
        Row() {
          Text('收缩压(mmHg)').fontSize(18).width('42%')
          TextInput({ text: $$this.systolic, placeholder: '例如 126' })
            .type(InputType.Number)
            .backgroundColor('#f5f5f5')
            .layoutWeight(1)
            .height(44)
            .borderRadius(6)
        }

        Row() {
          Text('舒张压(mmHg)').fontSize(18).width('42%')
          TextInput({ text: $$this.diastolic, placeholder: '例如 83' })
            .type(InputType.Number)
            .backgroundColor('#f5f5f5')
            .layoutWeight(1)
            .height(44)
            .borderRadius(6)
        }

        Row() {
          Text('呼吸频率(次/分)').fontSize(18).width('42%')
          TextInput({ text: $$this.respiratoryRate, placeholder: '例如 16' })
            .type(InputType.Number)
            .backgroundColor('#f5f5f5')
            .layoutWeight(1)
            .height(44)
            .borderRadius(6)
        }

        Row() {
          Text('心率(次/分)').fontSize(18).width('42%')
          TextInput({ text: $$this.heartRate, placeholder: '例如 96' })
            .type(InputType.Number)
            .backgroundColor('#f5f5f5')
            .layoutWeight(1)
            .height(44)
            .borderRadius(6)
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16 })

      Button('保存采样', { type: ButtonType.Normal })
        .backgroundColor('#3f51b5')
        .fontColor(Color.White)
        .width('88%')
        .height(46)
        .margin({ top: 28 })
        .onClick(() => {
          this.submitSample()
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#ffffff')
  }
}
