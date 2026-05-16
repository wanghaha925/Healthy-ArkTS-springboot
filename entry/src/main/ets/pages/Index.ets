import { router } from '@kit.ArkUI';
import Home from './Home';
import JianKang from './JianKang';
import My from './My';
import { ShengHuo } from './ShengHuo';
import { YinShi } from './YinShi';

@Entry
@Component
struct Index {
  @State fontColor: string = '#8a8a8a';
  @State selectedFontColor: string = '#d81e06';
  @State currentIndex: number = 0;
  @State selectedIndex: number = 0;
  @State ballX: number = 300;
  @State ballY: number = 620;
  private controller: TabsController = new TabsController();

  @Builder
  tabBuilder(index: number, name: string, imageUrl: Resource) {
    Column({ space: 4 }) {
      Image(imageUrl)
        .fillColor(this.currentIndex === index ? Color.Red : '#8a8a8a')
        .width(30)
        .aspectRatio(1);

      Text(name)
        .fontColor(this.currentIndex === index ? this.selectedFontColor : this.fontColor)
        .fontSize(16)
        .fontWeight(this.currentIndex === index ? 500 : 400)
        .lineHeight(22);
    }.width('100%');
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Tabs({ barPosition: BarPosition.Start, index: this.currentIndex, controller: this.controller }) {
        TabContent() {
          Home();
        }.tabBar(this.tabBuilder(0, '首页', $r('app.media.home')))
          .align(Alignment.Top);

        TabContent() {
          YinShi();
        }.tabBar(this.tabBuilder(1, '健康饮食', $r('app.media.jiankang')))
          .align(Alignment.Top);

        TabContent() {
          JianKang();
        }.tabBar(this.tabBuilder(2, '人体数据监测', $r('app.media.healthy')))
          .align(Alignment.Top);

        TabContent() {
          ShengHuo();
        }.tabBar(this.tabBuilder(3, '健康生活', $r('app.media.shenghuo')))
          .align(Alignment.Top);

        TabContent() {
          My();
        }.tabBar(this.tabBuilder(4, '个人中心', $r('app.media.person')))
          .align(Alignment.Top);
      }
      .barPosition(BarPosition.End)
      .vertical(false)
      .barMode(BarMode.Fixed)
      .animationDuration(0)
      .onChange((index: number) => {
        this.currentIndex = index;
      })
      .onAnimationStart((index: number, targetIndex: number) => {
        if (index !== targetIndex) {
          this.selectedIndex = targetIndex;
        }
      })
      .width('100%')
      .height('100%')
      .backgroundColor(Color.White);

      Button('AI')
        .width(54)
        .height(54)
        .fontColor(Color.White)
        .fontWeight(FontWeight.Bold)
        .fontSize(18)
        .backgroundColor('#3f51b5')
        .borderRadius(27)
        .shadow({ color: '#33000000', radius: 10, offsetX: 0, offsetY: 2 })
        .position({ x: this.ballX, y: this.ballY })
        .gesture(
          PanGesture()
            .onActionUpdate((event: GestureEvent) => {
              this.ballX += event.offsetX;
              this.ballY += event.offsetY;
            })
        )
        .onClick(() => {
          router.pushUrl({ url: 'pages/AiChat' });
        });
    }
    .width('100%')
    .height('100%');
  }
}

