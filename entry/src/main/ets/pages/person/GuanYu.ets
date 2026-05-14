import { router } from '@kit.ArkUI'

// BehaviorMonitorIntroduction.ets
@Entry
@Component
struct GuanYu {
  build() {
    Column() {
      // 导航栏
      Row() {
        Button('←')
          .fontSize(24)
          .fontColor(Color.Black)
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            router.back()
          })

        Text('系统说明')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 20 })

      }
      .width('100%')
      .padding(20)
      .justifyContent(FlexAlign.Start)

      // 核心功能区域
      Scroll() {
        Column() {
          // 主标题
          Text('智能行为监测专家系统')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor('#007AFF')
            .margin({ bottom: 20 })

          // 功能模块
          this.BuildFeatureItem('sensor', '多模态数据融合', [
            '• 支持9轴IMU/毫米波雷达/红外热成像',
            '• 同步处理生物电信号(ECG/EMG)',
            '• 多传感器时空对齐精度＜5ms'
          ])

          this.BuildFeatureItem('graph', '行为模式分析', [
            '• 16种步态特征实时提取',
            '『步幅/步频/足底压力分布』',
            '• 坐姿/跌倒/抽搐行为识别',
            '• 活动强度MET值计算'
          ])

          this.BuildFeatureItem('shield-lock', '隐私安全保护', [
            '• 联邦学习本地化处理',
            '• 符合GDPR/CCPA合规标准',
            '• 生物特征加密存储'
          ])

          this.BuildFeatureItem('report', '健康评估报告', [
            '• 自动生成PDF格式报告',
            '• 异常行为时间轴回溯',
            '• 医疗级数据可视化'
          ])

          // 技术指标
          Text('核心性能指标')
            .fontSize(20)
            .fontColor('#007AFF')
            .margin({ top: 30, bottom: 15 })

          Text('✓ 动作识别准确率≥95.4%\n✓ 延迟＜80ms(端到端)\n✓ 支持ISO 13482安全标准\n✓ 每日算法自动迭代')
            .fontSize(16)
            .lineHeight(28)
            .padding(15)
            .backgroundColor('#F5F5F5')
            .borderRadius(8)
        }
        .padding(20)
      }
      .height('75%')
    }
    .height('100%')
    .backgroundColor(Color.White)
  }

  @Builder
  BuildFeatureItem(icon: string, title: string, details: string[]) {
    Column() {
      // 图标标题行
      Row() {
        Image($r(`app.media.${icon}`))
          .width(28)
          .height(28)
          .margin({ right: 10 })

        Text(title)
          .fontSize(20)
          .fontColor('#333333')
      }
      .margin({ bottom: 10 })

      // 功能细节
      Column() {
        ForEach(details, (item: string) => {
          Text(item)
            .fontSize(16)
            .fontColor('#666666')
            .margin({ bottom: 8 })
        })
      }
      .padding(15)
      .backgroundColor('#F8F9FF')
      .borderRadius(8)
    }
    .margin({ bottom: 25 })
  }
}