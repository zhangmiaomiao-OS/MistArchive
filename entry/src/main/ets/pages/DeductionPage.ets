/**
 * DeductionPage.ets
 * 推理验证页：勾选证据、指认对象、提交判断。
 * 提交后由 RuleEngine 计算五个条件，结果直接决定进入哪个结局。
 */
import { common } from '@kit.AbilityKit';
import { router, promptAction } from '@kit.ArkUI';
import { ClueDef, JudgmentResult, SuspectDef } from '../model/GameTypes';
import { GameState } from '../model/GameState';
import { GameStore } from '../viewmodel/GameStore';
import { RuleEngine } from '../service/RuleEngine';
import { CLUES, SUSPECTS, findClue } from '../data/StoryData';
import { StatusBar } from '../components/StatusBar';

@Entry
@Component
struct DeductionPage {
  @State state: GameState = GameStore.get().state;
  @State selectedSuspect: string = '';
  @State submitting: boolean = false;
  @State result: JudgmentResult | undefined = undefined;

  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  clueName(clueId: string): string {
    const clue: ClueDef | undefined = findClue(clueId);
    return clue === undefined ? clueId : clue.name;
  }

  async submit(): Promise<void> {
    if (this.selectedSuspect.length === 0) {
      promptAction.showToast({ message: '请先选择你要指认的对象' });
      return;
    }
    if (this.submitting) {
      return;
    }
    this.submitting = true;
    const result: JudgmentResult = await GameStore.get().judge(this.context, this.selectedSuspect);
    this.result = result;
    this.state = GameStore.get().state;
    this.submitting = false;
    router.replaceUrl({ url: 'pages/EndingPage' });
  }

  @Builder
  suspectRow(item: SuspectDef) {
    Column({ space: 6 }) {
      Row({ space: 8 }) {
        Text(item.name)
          .fontSize(16)
          .fontColor('#E6E9EF')
          .fontWeight(FontWeight.Medium)
        Text(item.role)
          .fontSize(11)
          .fontColor('#7C9CBF')
        Blank()
        if (this.selectedSuspect === item.id) {
          Text('已选')
            .fontSize(11)
            .fontColor('#0E1116')
            .backgroundColor('#7C9CBF')
            .borderRadius(4)
            .padding({ left: 6, right: 6 })
        }
      }
      .width('100%')

      Text(item.desc)
        .fontSize(12)
        .lineHeight(20)
        .fontColor('#8B95A5')
        .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor(this.selectedSuspect === item.id ? '#1B2635' : '#141922')
    .border({
      width: this.selectedSuspect === item.id ? 1 : 0,
      color: '#7C9CBF'
    })
    .borderRadius(12)
    .onClick(() => {
      this.selectedSuspect = item.id;
    })
  }

  build() {
    Column({ space: 14 }) {
      Row() {
        Text('推理验证')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor('#F2F5FA')
        Blank()
        Text('返回')
          .fontSize(13)
          .fontColor('#7C9CBF')
          .onClick(() => {
            router.back();
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 14 })

      StatusBar({
        stage: RuleEngine.stageOf(this.state),
        clueCount: this.state.clueIds.length,
        sceneName: ''
      })
        .margin({ left: 16, right: 16 })

      Scroll() {
        Column({ space: 16 }) {
          Text('一、证据清单')
            .fontSize(13)
            .fontColor('#8B95A5')
            .width('100%')

          Column({ space: 8 }) {
            ForEach(CLUES, (clue: ClueDef) => {
              Row({ space: 8 }) {
                Circle()
                  .width(8)
                  .height(8)
                  .fill(this.state.hasClue(clue.id) ? '#7C9CBF' : '#3A414D')
                Text(clue.name)
                  .fontSize(13)
                  .fontColor(this.state.hasClue(clue.id) ? '#C3CBD8' : '#5A6270')
                Blank()
                Text(this.state.hasClue(clue.id) ? '已掌握' : '缺失')
                  .fontSize(11)
                  .fontColor(this.state.hasClue(clue.id) ? '#7C9CBF' : '#7A5540')
              }
              .width('100%')
            }, (clue: ClueDef) => clue.id)
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#141922')
          .borderRadius(12)

          Text('二、指认对象')
            .fontSize(13)
            .fontColor('#8B95A5')
            .width('100%')

          ForEach(SUSPECTS, (item: SuspectDef) => {
            this.suspectRow(item)
          }, (item: SuspectDef) => item.id)

          if (this.result !== undefined) {
            Text(this.result.reason)
              .fontSize(12)
              .fontColor('#9FB2C9')
              .width('100%')
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 20 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)

      Button(this.submitting ? '正在提交…' : '提交最终判断')
        .width('100%')
        .height(50)
        .fontSize(15)
        .borderRadius(25)
        .backgroundColor(this.selectedSuspect.length > 0 ? '#7C9CBF' : '#1A202B')
        .fontColor(this.selectedSuspect.length > 0 ? '#0E1116' : '#616A78')
        .margin({ left: 16, right: 16, bottom: 24 })
        .onClick(() => {
          this.submit();
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0E1116')
    .padding({ top: 8 })
  }
}
