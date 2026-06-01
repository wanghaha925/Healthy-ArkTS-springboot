import { router } from '@kit.ArkUI';
import Home from './Home';
import JianKang from './JianKang';
import My from './My';
import { ShengHuo } from './ShengHuo';
import { YinShi } from './YinShi';

class BallPosition {
  x: number;
  y: number;

  constructor(x: number, y: number) {
    this.x = x;
    this.y = y;
  }
}

@Entry
@Component
struct Index {
  private readonly ballSize: number = 54;
  private readonly ballMargin: number = 10;
  private readonly bottomSafeGap: number = 90;
  @State fontColor: string = '#8a8a8a';
  @State selectedFontColor: string = '#d81e06';
  @State currentIndex: number = 0;
  @State selectedIndex: number = 0;
  @State refreshHealthTick: number = 0;
  @State refreshShengHuoTick: number = 0;
  @State ballX: number = 300;
  @State ballY: number = 620;
  @State viewportWidth: number = 360;
  @State viewportHeight: number = 760;
  @State dragStartX: number = 300;
  @State dragStartY: number = 620;
  private controller: TabsController = new TabsController();

  private clampBallPosition(x: number, y: number): BallPosition {
    const minX = this.ballMargin;
    const maxX = Math.max(minX, this.viewportWidth - this.ballSize - this.ballMargin);
    const minY = this.ballMargin;
    const maxY = Math.max(minY, this.viewportHeight - this.ballSize - this.bottomSafeGap);
    const nextX = Math.min(maxX, Math.max(minX, x));
    const nextY = Math.min(maxY, Math.max(minY, y));
    return new BallPosition(nextX, nextY);
  }

  onPageShow(): void {
    if (this.currentIndex === 2) {
      this.refreshHealthTick++;
    }
    if (this.currentIndex === 3) {
      this.refreshShengHuoTick++;
    }
  }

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
          JianKang({ refreshTick: this.refreshHealthTick });
        }.tabBar(this.tabBuilder(2, '人体数据监测', $r('app.media.healthy')))
          .align(Alignment.Top);

        TabContent() {
          ShengHuo({ refreshTick: this.refreshShengHuoTick });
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
        if (index === 2) {
          this.refreshHealthTick++;
        }
        if (index === 3) {
          this.refreshShengHuoTick++;
        }
      })
      .onAnimationStart((index: number, targetIndex: number) => {
        if (index !== targetIndex) {
          this.selectedIndex = targetIndex;
        }
      })
      .width('100%')
      .height('100%')
      .backgroundColor(Color.White);

      Image($r('app.media.robot'))
        .width(this.ballSize)
        .height(this.ballSize)
        .borderRadius(this.ballSize / 2)
        .objectFit(ImageFit.Cover)
        .backgroundColor('#5B7CFA')
        .border({ width: 2, color: '#FFFFFF' })
        .shadow({ color: '#33000000', radius: 10, offsetX: 0, offsetY: 2 })
        .position({ x: this.ballX, y: this.ballY })
        .gesture(
          PanGesture()
            .onActionStart(() => {
              this.dragStartX = this.ballX;
              this.dragStartY = this.ballY;
            })
            .onActionUpdate((event: GestureEvent) => {
              const next = this.clampBallPosition(this.dragStartX + event.offsetX, this.dragStartY + event.offsetY);
              this.ballX = next.x;
              this.ballY = next.y;
            })
            .onActionEnd(() => {
              const middle = this.viewportWidth / 2;
              const stickLeft = this.ballX + this.ballSize / 2 < middle;
              const targetX = stickLeft
                ? this.ballMargin
                : Math.max(this.ballMargin, this.viewportWidth - this.ballSize - this.ballMargin);
              const next = this.clampBallPosition(targetX, this.ballY);
              this.ballX = next.x;
              this.ballY = next.y;
            })
        )
        .onClick(() => {
          router.pushUrl({ url: 'pages/AiChat' });
        });
    }
    .onAreaChange((_: Area, current: Area) => {
      const width = Number(current.width);
      const height = Number(current.height);
      if (width > 0 && height > 0) {
        this.viewportWidth = width;
        this.viewportHeight = height;
        const next = this.clampBallPosition(this.ballX, this.ballY);
        this.ballX = next.x;
        this.ballY = next.y;
      }
    })
    .width('100%')
    .height('100%');
  }
}
