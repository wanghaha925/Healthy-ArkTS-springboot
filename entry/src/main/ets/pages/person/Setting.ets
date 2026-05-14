// Settings.ets
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { BusinessError } from '@ohos.base';
import fs from '@ohos.file.fs';
import common from '@ohos.app.ability.common';

@Entry
@Component
struct SettingsPage {
  @State cacheSize: string = '计算中...'
  @State isClearing: boolean = false
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext

  // 获取缓存目录路径
  private getCacheDir(): string {
    return this.context.cacheDir
  }

  // 计算缓存大小
  private async calculateCacheSize() {
    try {
      const cachePath = this.getCacheDir()
      const size = await this.getFolderSize(cachePath)
      this.cacheSize = this.formatSize(size)
    } catch (error) {
      this.cacheSize = '0B'
      console.error('Calculate cache size failed:', error)
    }
  }

  // 递归获取文件夹大小
  private async getFolderSize(path: string): Promise<number> {
    let totalSize = 0
    const dir = fs.listFileSync(path)

    for (let entry of dir) {
      const entryPath = path + '/' + entry
      const stats = fs.statSync(entryPath)
      if (stats.isFile()) {
        totalSize += stats.size
      } else if (stats.isDirectory()) {
        totalSize += await this.getFolderSize(entryPath)
      }
    }
    return totalSize
  }

  // 格式化文件大小
  private formatSize(bytes: number): string {
    const units = ['B', 'KB', 'MB', 'GB']
    let size = bytes
    let unitIndex = 0

    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024
      unitIndex++
    }
    return `${size.toFixed(1)}${units[unitIndex]}`
  }

  // 清除缓存
  private async clearCache() {
    this.isClearing = true
    try {
      const cachePath = this.getCacheDir()
      await this.deleteFolderRecursive(cachePath)
      promptAction.showToast({ message: '缓存已清除' })
      this.cacheSize = '0B'
    } catch (error) {
      promptAction.showToast({ message: '清除失败，请重试' })
      console.error('Clear cache failed:', error)
    } finally {
      this.isClearing = false
    }
  }

  // 递归删除文件夹
  private async deleteFolderRecursive(path: string) {
    const dir = fs.listFileSync(path)

    for (let entry of dir) {
      const entryPath = path + '/' + entry
      const stats = fs.statSync(entryPath)
      if (stats.isFile()) {
        fs.unlinkSync(entryPath)
      } else if (stats.isDirectory()) {
        await this.deleteFolderRecursive(entryPath)
      }
    }
    fs.rmdirSync(path)
  }

  build() {
    Column() {
      // 导航栏
        Row() {
          Button('←')
            .fontSize(24)
            .fontColor(Color.Black)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              // 返回上一页
              router.back()
            })


          Text('系统设置')
            .fontSize(20)
            .margin({ left: 12 })
        }
        .backgroundColor(Color.White)
        .width('100%')
        .padding(16)


      // 内容区域
      List() {
        ListItem() {
          Row() {
            Text('清除应用缓存')
              .fontSize(18)
              .fontColor('#182431')

            if (this.isClearing) {
              LoadingProgress()
                .width(24)
                .height(24)
                .margin({ left: 8 })
            } else {
              Text(this.cacheSize)
                .fontSize(16)
                .fontColor('#6B7280')
            }
          }
          .width("100%")
          .justifyContent(FlexAlign.SpaceBetween)
          .padding(16)
          .onClick(async () => {
            if (this.isClearing) return

            const result = await promptAction.showDialog({
              title: '清除缓存',
              message: `确定要清除 ${this.cacheSize} 的缓存数据吗？`,
              buttons: [{ text: '取消' ,color:"#black"}, { text: '确定', color: '#FF3B30' }]
            })

            if (result.index === 1) {
              this.clearCache()
            }
          })
        }
        .borderRadius(12)
        .margin({ top: 8, bottom: 8 })
        .backgroundColor('#FFFFFF')
        .transition({ scale: { x: 0.95, y: 0.95 }, opacity: 0.8 })
      }
      .width('100%')
      .padding(16)
      .layoutWeight(1)
    }
    .onAppear(() => {
      this.calculateCacheSize()
    })
    .height('100%')
    .backgroundColor('#F8FAFB')
  }
}