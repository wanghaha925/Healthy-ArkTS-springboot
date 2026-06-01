import { promptAction, router } from '@kit.ArkUI'
import { userDao } from '../database/UserBeanDao'

class listItemType {
  icon: ResourceStr; // 使用 ResourceStr 兼容 string 和 Resource
  title: string = '';
  url: string = '';

  constructor(icon: ResourceStr, title: string, url: string) {
    this.icon = icon;
    this.title = title;
    this.url = url;
  }
}

@Component
export default struct My {
  @StorageProp('nickname') nickname: string = '未登录用户';
  // 假设 avatar2 存储的是图片路径，如果没有则显示默认
  @StorageProp('avatar2') avatar2: string = '';

  @State list: listItemType[] = [
    new listItemType($rawfile('my/approve.png'), '修改资料', 'pages/ProfileEdit'),
    new listItemType($rawfile('my/approve.png'), '我的订单', 'pages/MyOrders'),
    new listItemType($rawfile('my/approve.png'), '用户服务协议', 'pages/person/XieYi'),
    new listItemType($rawfile('my/meeting.png'), '隐私条款', 'pages/person/YinSi'),
    new listItemType($rawfile('my/information.png'), '关于我们', 'pages/person/GuanYu'),
    new listItemType($rawfile('my/setting.png'), '系统设置', 'pages/person/Setting'),
  ]

  // --- 封装：列表项构建函数 ---
  @Builder
  listBuilder(title: string, icon: ResourceStr, onClickAction: () => void) {
    Row() {
      // 左侧图标
      Image(icon)
        .width(24)
        .height(24)
        .objectFit(ImageFit.Contain)
        .margin({ right: 12 })

      // 文字
      Text(title)
        .fontSize(16)
        .fontColor('#333')
        .layoutWeight(1) // 占据剩余空间

      // 右侧箭头 (如果没有图标资源，可以用文本 '>' 代替，或者使用系统图标)
      Text('>')
        .fontSize(18)
        .fontColor('#999')
    }
    .width('100%')
    .padding({ top: 15, bottom: 15, left: 10, right: 10 })
    .backgroundColor(Color.White)
    .onClick(() => {
      onClickAction();
    })
  }

  // --- 封装：顶部数据统计项 (丰富页面内容) ---
  @Builder
  StatsItem(count: string, label: string) {
    Column({ space: 5 }) {
      Text(count)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
      Text(label)
        .fontSize(12)
        .fontColor('rgba(255,255,255,0.8)')
    }
    .alignItems(HorizontalAlign.Center)
  }

  // --- 逻辑：处理退出登录 ---
  handleLogout() {
    AlertDialog.show({
      title: '提示',
      message: '确定要退出登录吗？',
      autoCancel: true, // 点击遮罩层是否关闭
      alignment: DialogAlignment.Center, // 弹窗居中
      offset: { dx: 0, dy: -20 },
      gridCount: 4,
      primaryButton: {
        value: '取消',
        action: () => {
          console.info('取消退出')
        }
      },
      secondaryButton: {
        value: '确定',
        fontColor: '#D94841', // 警示色
        action: () => {
          // 1. 这里可以执行清除 token 等清理操作
          // AppStorage.setOrCreate('token', '');
          AppStorage.setOrCreate('userId', 0);
          AppStorage.setOrCreate('nickname', '未登录用户');
          AppStorage.setOrCreate('aiSessionId', 0);
          AppStorage.setOrCreate('aiSessionUserId', 0);

          // 2. 跳转回登录页
          router.replaceUrl({
            url: "pages/Login"
          })
        }
      }
    })
  }

  // --- 逻辑：处理注销账号（删除用户）---
  handleDeleteAccount() {
    AlertDialog.show({
      title: '注销账号',
      message: '注销后账号将被永久删除，且无法恢复。是否继续？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      offset: { dx: 0, dy: -20 },
      gridCount: 4,
      primaryButton: {
        value: '取消',
        action: () => {
          console.info('取消注销')
        }
      },
      secondaryButton: {
        value: '确认注销',
        fontColor: '#D94841',
        action: async () => {
          const userId = AppStorage.get<number>('userId') ?? 0
          if (userId <= 0) {
            promptAction.showToast({ message: '未登录，无需注销' })
            return
          }
          try {
            await userDao.delete(userId)
            AppStorage.setOrCreate('userId', 0)
            AppStorage.setOrCreate('nickname', '未登录用户')
            AppStorage.setOrCreate('aiSessionId', 0)
            AppStorage.setOrCreate('aiSessionUserId', 0)
            promptAction.showToast({ message: '账号已注销' })
            setTimeout(() => {
              router.replaceUrl({ url: 'pages/Login' })
            }, 400)
          } catch (error) {
            const msg = (error as Error)?.message ?? JSON.stringify(error)
            console.error('delete account failed', msg)
            promptAction.showToast({ message: `注销失败: ${msg}`, duration: 5000 })
          }
        }
      }
    })
  }

  build() {
    Column() {
      // --- 顶部区域 ---
      Column() {
        // 1. 头像与昵称
        Row() {
          Image(this.avatar2 ? this.avatar2 : $r("app.media.head"))
            .width(64)
            .height(64)
            .borderRadius(32) // 圆形
            .objectFit(ImageFit.Cover)
            .backgroundColor(Color.White) // 防止透明底图看不清

          Column({ space: 5 }) {
            Text(this.nickname)
              .fontColor(Color.White)
              .fontSize(20)
              .fontWeight(FontWeight.Medium)
            Text('普通会员') // 模拟标签
              .fontSize(12)
              .fontColor('#4749a1')
              .backgroundColor('#FFD700') // 金色背景
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .borderRadius(10)
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 15 })
        }
        .width('100%')
        .padding({ left: 20, top: 20 })


      }
      .width('100%')
      .height(130) // 增加高度以容纳统计栏
      .linearGradient({ // 加上渐变色更美观
        direction: GradientDirection.Bottom,
        colors: [['#4749a1', 0.0], ['#6a6cb8', 1.0]]
      })
      .borderRadius({ bottomLeft: 24, bottomRight: 24 })
      .shadow({ radius: 10, color: 'rgba(71, 73, 161, 0.2)', offsetY: 5 })

      // --- 列表区域 ---
      List() {
        // 渲染配置列表
        ForEach(this.list, (item: listItemType) => {
          ListItem() {
            this.listBuilder(item.title, item.icon, () => {
              router.pushUrl({ url: item.url }, router.RouterMode.Single)
            })
          }
          .border({ width: { bottom: 1 }, color: '#F5F5F5' })
        })

        // 渲染退出登录 (单独处理)
        ListItem() {
          this.listBuilder('退出登录', $r("app.media.loginout"), () => {
            // 调用退出逻辑
            this.handleLogout()
          })
        }
        .margin({ top: 20 }) // 与上方列表拉开一点距离，区分功能区

        // 渲染注销账号 (危险操作，单独处理)
        ListItem() {
          this.listBuilder('注销账号', $r("app.media.loginout"), () => {
            this.handleDeleteAccount()
          })
        }
      }
      .width('92%') // 稍微收窄一点，做成卡片悬浮感
      .layoutWeight(1)
      .margin({ top: -30 }) // 向上负边距，压在 Header 上面，更有层次感
      .padding({ top: 10, bottom: 10 })
      .backgroundColor(Color.White)
      .borderRadius(16)
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.05)' })

    }
    .width('100%')
    .height("100%")
    .backgroundColor("#F8F8F8") // 整体背景灰一点，突出白色卡片
  }
}
