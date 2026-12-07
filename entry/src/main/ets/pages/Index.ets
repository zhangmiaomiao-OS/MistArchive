/**
 * Index.ets
 * 首页：读取本地存档、显示进度、提供"继续调查 / 重新开始 / 清除存档"三个入口。
 * 这里是持久化的第一道验证：杀掉进程再进来，按钮状态必须与上次离开时一致。
 */
import { common } from '@kit.AbilityKit';
import { router, promptAction } from '@kit.ArkUI';
import { GameState } from '../model/GameState';
import { SaveService } from '../service/SaveService';
import { GameStore } from '../viewmodel/GameStore';
import { CLUE_TOTAL } from '../data/StoryData';

function pad2(value: number): string {
  return value < 10 ? '0' + value : '' + value;
}

function timeText(timestamp: number): string {
  if (timestamp <= 0) {
    return '';
  }
  const date: Date = new Date(timestamp);
  return date.getFullYear() + '-' + pad2(date.getMonth() + 1) + '-' + pad2(date.getDate()) +
    ' ' + pad2(date.getHours()) + ':' + pad2(date.getMinutes());
}

@Entry
@Component
struct Index {
  @State hasSave: boolean = false;
  @State saveSummary: string = '';
  @State fadeIn: number = 0;
  @State contentOffset: number = 24;

  aboutToAppear(): void {
    this.readSave();
    animateTo({ duration: 520, curve: Curve.EaseOut }, () => {
      this.fadeIn = 1;
      this.contentOffset = 0;
    });
  }

  async readSave(): Promise<void> {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    const saved: GameState | null = await SaveService.load(context);
    if (saved === null) {
      this.hasSave = false;
      this.saveSummary = '';
      return;
    }
    this.hasSave = true;
    this.saveSummary = timeText(saved.updatedAt) + ' · 线索 ' + saved.clueIds.length + ' / ' + CLUE_TOTAL +
      ' · 调查点 ' + saved.enteredNodeIds.length + ' 处';
  }

  async continueGame(): Promise<void> {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    const restored: GameState | null = await GameStore.get().restore(context);
    if (restored === null) {
      promptAction.showToast({ message: '存档已损坏，请重新开始' });
      this.hasSave = false;
      return;
    }
    router.pushUrl({ url: 'pages/GamePage' });
  }

  async startNew(): Promise<void> {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    await GameStore.get().newGame(context);
    router.pushUrl({ url: 'pages/GamePage' });
  }

  async clearSave(): Promise<void> {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    await GameStore.get().reset(context);
    this.hasSave = false;
    this.saveSummary = '';
    promptAction.showToast({ message: '存档已清除' });
  }

  build() {
    Stack() {
      Column() {
        Column({ space: 10 }) {
          Text('MIST ARCHIVE')
            .fontSize(12)
            .letterSpacing(4)
            .fontColor('#6E7B8C')
          Text('迷雾档案')
            .fontSize(34)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F2F5FA')
          Text('校园线索推理与多结局探索')
            .fontSize(14)
            .fontColor('#8B95A5')
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .margin({ top: 72 })

        Text('校史馆的《启明计划记录本》在闭馆后消失了。展柜完好，锁没有被撬。' +
          '一条匿名短信把你叫到旧馆——三个场景、六条线索、两个结局，都在等你的判断。')
          .fontSize(14)
          .lineHeight(24)
          .fontColor('#AEB7C6')
          .width('100%')
          .margin({ top: 22 })

        Blank()

        if (this.hasSave) {
          Column({ space: 8 }) {
            Button('继续上次调查')
              .width('100%')
              .height(52)
              .fontSize(16)
              .backgroundColor('#7C9CBF')
              .fontColor('#0E1116')
              .borderRadius(26)
              .onClick(() => {
                this.continueGame();
              })
            Text(this.saveSummary)
              .fontSize(12)
              .fontColor('#7A8494')
          }
          .width('100%')
          .margin({ bottom: 16 })
        }

        Column({ space: 12 }) {
          Button(this.hasSave ? '重新开始（覆盖存档）' : '开始调查')
            .width('100%')
            .height(52)
            .fontSize(16)
            .backgroundColor(this.hasSave ? '#1B2230' : '#7C9CBF')
            .fontColor(this.hasSave ? '#C9D2DE' : '#0E1116')
            .borderRadius(26)
            .onClick(() => {
              this.startNew();
            })

          if (this.hasSave) {
            Button('清除存档')
              .width('100%')
              .height(44)
              .fontSize(14)
              .backgroundColor(Color.Transparent)
              .fontColor('#6E7B8C')
              .onClick(() => {
                this.clearSave();
              })
          }
        }
        .width('100%')
        .margin({ bottom: 48 })
      }
      .width('100%')
      .height('100%')
      .padding({ left: 24, right: 24 })
      .translate({ y: this.contentOffset })
      .opacity(this.fadeIn)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0E1116')
  }
}
