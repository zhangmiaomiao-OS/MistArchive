/**
 * EndingPage.ets
 * 结局页：展示结局、证据评分与条件命中情况，并提供"查看线索板 / 重新开始"。
 * 结局本身也是存档的一部分，退出后重进仍能看到自己走到的那一个。
 */
import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { EndingDef } from '../model/GameTypes';
import { GameState } from '../model/GameState';
import { GameStore } from '../viewmodel/GameStore';
import { findEnding } from '../data/StoryData';

@Entry
@Component
struct EndingPage {
  @State state: GameState = GameStore.get().state;
  @State endingTitle: string = '未完成';
  @State endingSubtitle: string = '结局';
  @State endingNarrative: string = '这一局还没有得出结论。';
  @State rise: number = 30;
  @State alpha: number = 0;

  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    const ending: EndingDef | undefined = findEnding(this.state.endingId);
    if (ending !== undefined) {
      this.endingTitle = ending.title;
      this.endingSubtitle = ending.subtitle;
      this.endingNarrative = ending.narrative;
    }
    animateTo({ duration: 600, curve: Curve.EaseOut }, () => {
      this.rise = 0;
      this.alpha = 1;
    });
  }

  async restart(): Promise<void> {
    await GameStore.get().reset(this.context);
    router.clear();
    router.replaceUrl({ url: 'pages/Index' });
  }

  @Builder
  conditionRow(label: string, passed: boolean) {
    Row({ space: 8 }) {
      Circle()
        .width(8)
        .height(8)
        .fill(passed ? '#7C9CBF' : '#7A5540')
      Text(label)
        .fontSize(13)
        .lineHeight(20)
        .fontColor(passed ? '#C3CBD8' : '#8B7E72')
    }
    .width('100%')
  }

  build() {
    Column({ space: 16 }) {
      Column({ space: 8 }) {
        Text(this.endingSubtitle)
          .fontSize(12)
          .letterSpacing(3)
          .fontColor('#6E7B8C')
        Text(this.endingTitle)
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor('#F2F5FA')
      }
      .alignItems(HorizontalAlign.Center)
      .width('100%')
      .margin({ top: 24 })

      Text('线索 ' + this.state.clueIds.length + ' / 6　·　调查点 ' + this.state.enteredNodeIds.length + ' 处')
        .fontSize(12)
        .fontColor('#7A8494')

      Scroll() {
        Column({ space: 14 }) {
          if (this.state.endingId.length > 0) {
            Column({ space: 12 }) {
              Row({ space: 12 }) {
                Text(this.state.evidenceScore + ' 分')
                  .fontSize(26)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.state.evidenceScore >= 80 ? '#7C9CBF' : '#C08A6B')
                Blank()
                Text('命中 ' + this.state.judgePassed.length + ' / 5 项条件')
                  .fontSize(12)
                  .fontColor('#8B95A5')
              }
              .width('100%')

              if (this.state.judgePassed.length > 0) {
                Column({ space: 8 }) {
                  Text('已命中条件')
                    .fontSize(12)
                    .fontColor('#7C9CBF')
                  ForEach(this.state.judgePassed, (item: string) => {
                    this.conditionRow(item, true)
                  }, (item: string) => item)
                }
                .width('100%')
              }

              if (this.state.judgeFailed.length > 0) {
                Column({ space: 8 }) {
                  Text('证据缺口')
                    .fontSize(12)
                    .fontColor('#A8745A')
                  ForEach(this.state.judgeFailed, (item: string) => {
                    this.conditionRow(item, false)
                  }, (item: string) => item)
                }
                .width('100%')
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#141922')
            .borderRadius(16)
          }

          Text(this.endingNarrative)
            .fontSize(14)
            .lineHeight(26)
            .fontColor('#C3CBD8')
            .padding(20)
            .backgroundColor('#141922')
            .borderRadius(16)
            .width('100%')
        }
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 16 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)

      Row({ space: 12 }) {
        Button('查看线索板')
          .layoutWeight(1)
          .height(48)
          .fontSize(14)
          .borderRadius(24)
          .backgroundColor('#1B2230')
          .fontColor('#C9D2DE')
          .onClick(() => {
            router.pushUrl({ url: 'pages/ClueBoardPage' });
          })
        Button('重新开始')
          .layoutWeight(1)
          .height(48)
          .fontSize(14)
          .borderRadius(24)
          .backgroundColor('#7C9CBF')
          .fontColor('#0E1116')
          .onClick(() => {
            this.restart();
          })
      }
      .width('100%')
      .margin({ bottom: 40 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0E1116')
    .translate({ y: this.rise })
    .opacity(this.alpha)
  }
}
