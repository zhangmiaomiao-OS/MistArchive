/**
 * ClueBoardPage.ets
 * 线索板：按场景分组查阅已获得的线索，并根据线索完整度决定能否进入推理。
 */
import { common } from '@kit.AbilityKit';
import { router, promptAction } from '@kit.ArkUI';
import { ClueDef, SceneDef } from '../model/GameTypes';
import { GameState } from '../model/GameState';
import { GameStore } from '../viewmodel/GameStore';
import { RuleEngine } from '../service/RuleEngine';
import { CLUES, SCENES, CLUE_TOTAL, findScene } from '../data/StoryData';
import { StatusBar } from '../components/StatusBar';
import { ClueCard } from '../components/ClueCard';

@Entry
@Component
struct ClueBoardPage {
  @State state: GameState = GameStore.get().state;

  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  ownedCluesOfScene(sceneId: string): ClueDef[] {
    const list: ClueDef[] = [];
    for (let i = 0; i < CLUES.length; i++) {
      const clue: ClueDef = CLUES[i];
      if (clue.sceneId === sceneId && this.state.hasClue(clue.id)) {
        list.push(clue);
      }
    }
    return list;
  }

  sceneNameOf(sceneId: string): string {
    const scene = findScene(sceneId);
    return scene === undefined ? '其他' : scene.name;
  }

  async openDeduction(): Promise<void> {
    if (!RuleEngine.deductionReady(this.state)) {
      const missing: string[] = RuleEngine.missingForJudgment(this.state);
      promptAction.showToast({ message: '还缺：' + missing.join('、') });
      return;
    }
    router.pushUrl({ url: 'pages/DeductionPage' });
  }

  build() {
    Column({ space: 14 }) {
      Row() {
        Text('线索板')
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
        Column({ space: 18 }) {
          ForEach(SCENES, (scene: SceneDef) => {
            Column({ space: 10 }) {
              Row() {
                Text(this.sceneNameOf(scene.id))
                  .fontSize(13)
                  .fontColor('#8B95A5')
                Blank()
                Text(this.ownedCluesOfScene(scene.id).length + ' 条')
                  .fontSize(12)
                  .fontColor('#5F6875')
              }
              .width('100%')

              if (this.ownedCluesOfScene(scene.id).length === 0) {
                Text('这一处还没有可查阅的线索')
                  .fontSize(12)
                  .fontColor('#5A6270')
                  .width('100%')
                  .padding(14)
                  .backgroundColor('#141922')
                  .borderRadius(12)
              } else {
                ForEach(this.ownedCluesOfScene(scene.id), (clue: ClueDef) => {
                  ClueCard({ clue: clue })
                }, (clue: ClueDef) => clue.id)
              }
            }
            .width('100%')
          }, (scene: SceneDef) => scene.id)

          Text('共 ' + CLUE_TOTAL + ' 条线索，已掌握 ' + this.state.clueIds.length + ' 条')
            .fontSize(12)
            .fontColor('#5F6875')
            .width('100%')
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 20 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)

      Button(RuleEngine.deductionReady(this.state) ? '进入推理验证' : '线索不足，先继续调查')
        .width('100%')
        .height(50)
        .fontSize(15)
        .borderRadius(25)
        .backgroundColor(RuleEngine.deductionReady(this.state) ? '#7C9CBF' : '#1A202B')
        .fontColor(RuleEngine.deductionReady(this.state) ? '#0E1116' : '#616A78')
        .margin({ left: 16, right: 16, bottom: 24 })
        .onClick(() => {
          this.openDeduction();
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0E1116')
    .padding({ top: 8 })
  }
}
