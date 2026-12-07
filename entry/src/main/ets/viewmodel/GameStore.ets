/**
 * GameStore.ets
 * 视图与规则之间的唯一入口：页面不直接改 GameState，也不直接调 Preferences。
 * 每次操作后统一"改状态 → 落盘 → 返回快照"，让界面刷新与持久化不会互相漏掉。
 */
import { common } from '@kit.AbilityKit';
import { GameState } from '../model/GameState';
import { JudgmentResult } from '../model/GameTypes';
import { RuleEngine } from '../service/RuleEngine';
import { SaveService } from '../service/SaveService';

export class GameStore {
  private static instance: GameStore | undefined = undefined;
  state: GameState = RuleEngine.newGame();
  lastMessage: string = '';

  static get(): GameStore {
    if (GameStore.instance === undefined) {
      GameStore.instance = new GameStore();
    }
    return GameStore.instance;
  }

  /** 开新局并覆盖旧存档 */
  async newGame(context: common.Context): Promise<GameState> {
    this.state = RuleEngine.newGame();
    await SaveService.save(context, this.state);
    this.lastMessage = '新的调查已经开始';
    return this.state.clone();
  }

  /** 读档：成功则替换内存状态，失败返回 null 交给首页提示 */
  async restore(context: common.Context): Promise<GameState | null> {
    const saved: GameState | null = await SaveService.load(context);
    if (saved === null) {
      return null;
    }
    this.state = saved;
    return this.state.clone();
  }

  async enterNode(context: common.Context, nodeId: string): Promise<GameState> {
    const result = RuleEngine.enterNode(nodeId, this.state);
    this.lastMessage = result.message;
    if (result.ok) {
      await SaveService.save(context, this.state);
    }
    return this.state.clone();
  }

  async choose(context: common.Context, nodeId: string, choiceId: string): Promise<GameState> {
    const result = RuleEngine.applyChoice(nodeId, choiceId, this.state);
    this.lastMessage = result.message;
    if (result.ok) {
      await SaveService.save(context, this.state);
    }
    return this.state.clone();
  }

  async judge(context: common.Context, targetId: string): Promise<JudgmentResult> {
    const result: JudgmentResult = RuleEngine.commitJudgment(this.state, targetId);
    this.lastMessage = result.reason;
    await SaveService.save(context, this.state);
    return result;
  }

  async reset(context: common.Context): Promise<void> {
    await SaveService.clear(context);
    this.state = RuleEngine.newGame();
    this.lastMessage = '存档已清除';
  }

  /** 当前阶段文案，供状态条与首页共用 */
  stageLabel(): string {
    return RuleEngine.stageLabel(RuleEngine.stageOf(this.state));
  }

  clueCount(): number {
    return this.state.clueIds.length;
  }

  /** 用于首页判断是否需要弹出"继续调查" */
  progressText(): string {
    const nodeCount: number = this.state.enteredNodeIds.length;
    return '已查 ' + nodeCount + ' 处 · 线索 ' + this.state.clueIds.length + ' / 6';
  }
}
