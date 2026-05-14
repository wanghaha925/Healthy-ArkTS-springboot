import { AbilityConstant, common, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { router, window } from '@kit.ArkUI';
import AppDB from '../database/AppDB';
import { sensor } from '@kit.SensorServiceKit'

export default class EntryAbility extends UIAbility {

  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    AppDB.initDb(this.context as common.UIAbilityContext)

    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Login', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      hilog.info(0x0000, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onForeground');

    startSensor()
  }



  onBackground(): void {
    // Ability has back to background
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onBackground');
    stopSensor()
  }
}

// 动画旋转角度
let gradientRotateAngle: number = 0



class SensorManage{
  // 是否静止状态
   static  isStatic: boolean = false
  // 传感器数据
  static  sensorResponse: sensor.AccelerometerResponse | null = null
}


// 订阅传感器
function startSensor() {
  sensor.on(sensor.SensorId.ACCELEROMETER, (response) => {
    // 1. 先保存第一次传感器的数据
    if (SensorManage.sensorResponse === null) {
      SensorManage.sensorResponse = response
      return
    }
    // 2. 对比两次传感器的值，如果在误差范围内则为静止
    //   response               当前传感器的数据
    //   this.sensorResponse    上次保存的传感器数据
    // this.isStatic = this.checkStatic(response, this.sensorResponse)

    if (checkStatic(response, SensorManage.sensorResponse)) {
      // 静止状态
      SensorManage.isStatic = true
    } else {
      // 在赋值前判断，其实时判断上一个状态
      if (SensorManage.isStatic === true) {
        if (router.getState().name!="GuardAlarmPage"){
          router.pushUrl({ url: 'pages/GuardAlarmPage' })
        }
      }
      // 移动状态
      SensorManage.isStatic = checkStatic(response, SensorManage.sensorResponse)
    }
    // 3. 保存传感器数据，用于下次比较
    SensorManage.sensorResponse = response
  }, { interval: 'game' })
}

// 取消传感器订阅
function stopSensor() {
  sensor.off(sensor.SensorId.ACCELEROMETER)
}


// 检测手机是否静止
function checkStatic(value: sensor.AccelerometerResponse, oldValue: sensor.AccelerometerResponse) {
  // Math.abs  计算绝对值，用于判断误差范围，只要误差范围小于等于 1 都认为设备静止
  return (
    Math.abs(value.x - oldValue.x) <= 1 &&
      Math.abs(value.y - oldValue.y) <= 1 &&
      Math.abs(value.z - oldValue.z) <= 1
  )
}