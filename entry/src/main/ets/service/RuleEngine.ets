/**
 * RuleEngine.ets
 * 规则层：所有"能不能进入、选了会发生什么、够不够指认、进哪个结局"的判断都在这里。
 * 这一层不依赖 UI 与设备能力，可以被单元测试直接调用，也保证三个场景的规则口径一致。
 */
import { ActionResult, ChoiceDef, EventNode, JudgmentResult } from '../model/GameTypes';
import { GameState, MAX_CLUE_COUNT, STAGE_ACCEPT, STAGE_COLLECT, STAGE_DEDUCE, STAGE_JUDGE } from '../model/GameState';
import {
  ENDING_MISTAKE, ENDING_TRUTH, FLAG_LIN_EVADE, JUDGE_NODE, START_NODE,
  findClue, findNode
} from '../data/StoryData';

export class RuleEngine {
  /** 节点是否可进入：节点存在，且它要求的线索全部已收集 */
  static canEnter(nodeId: string, state: GameState): boolean {
    if (nodeId.length === 0) {
      return false;
    }
    const node: EventNode | undefined = findNode(nodeId);
    if (node === undefined) {
      return false;
    }
    for (let i = 0; i < node.requires.length; i++) {
      if (!state.hasClue(node.requires[i])) {
        return false;
      }
    }
    return true;
  }

  /** 节点被锁住时给玩家的具体说明，避免只显示一个灰按钮 */
  static enterBlockedHint(nodeId: string, state: GameState): string {
    const node: EventNode | undefined = findNode(nodeId);
    if (node === undefined) {
      return '该调查点不存在';
    }
    const missing: string[] = [];
    for (let i = 0; i < node.requires.length; i++) {
      const clueId: string = node.requires[i];
      if (!state.hasClue(clueId)) {
        const clue = findClue(clueId);
        missing.push(clue === undefined ? clueId : clue.name);
      }
    }
    if (missing.length === 0) {
      return '';
    }
    return '需要先获得：' + missing.join('、');
  }

  /** 进入节点：写当前节点、记访问、按规则发放线索、刷新阶段 */
  static enterNode(nodeId: string, state: GameState): ActionResult {
    const node: EventNode | undefined = findNode(nodeId);
    if (node === undefined) {
      return { ok: false, message: '节点不存在：' + nodeId, awardedClue: '' };
    }
    if (!RuleEngine.canEnter(nodeId, state)) {
      return { ok: false, message: RuleEngine.enterBlockedHint(nodeId, state), awardedClue: '' };
    }

    state.currentNodeId = nodeId;
    state.markEntered(nodeId);

    let awarded: string = '';
    if (node.awardClue.length > 0 && !state.hasFlag(node.awardBlockedFlag)) {
      if (state.addClue(node.awardClue)) {
        awarded = node.awardClue;
        const clue = findClue(node.awardClue);
        state.pushLog('获得线索：' + (clue === undefined ? node.awardClue : clue.name));
      }
    }
    state.stage = RuleEngine.stageOf(state);
    state.pushLog('进入调查点：' + node.title);
    return { ok: true, message: node.blockedNarrative.length > 0 && awarded.length === 0
      ? node.blockedNarrative : node.title, awardedClue: awarded };
  }

  /** 选项是否可选：线索门槛与剧情标记门槛都要满足 */
  static isChoiceAvailable(choice: ChoiceDef, state: GameState): boolean {
    if (choice.requiresClue.length > 0 && !state.hasClue(choice.requiresClue)) {
      return false;
    }
    if (choice.requiresFlag.length > 0 && !state.hasFlag(choice.requiresFlag)) {
      return false;
    }
    return true;
  }

  /**
   * 作出选择：先校验，再改状态。
   * 无效选项、不满足门槛、跳向不存在的节点都返回 ok=false，状态保持原样。
   */
  static applyChoice(nodeId: string, choiceId: string, state: GameState): ActionResult {
    const node: EventNode | undefined = findNode(nodeId);
    if (node === undefined) {
      return { ok: false, message: '节点不存在：' + nodeId, awardedClue: '' };
    }
    let target: ChoiceDef | undefined = undefined;
    for (let i = 0; i < node.choices.length; i++) {
      if (node.choices[i].id === choiceId) {
        target = node.choices[i];
        break;
      }
    }
    if (target === undefined) {
      return { ok: false, message: '选项不存在：' + choiceId, awardedClue: '' };
    }
    if (!RuleEngine.isChoiceAvailable(target, state)) {
      const hint: string = target.blockedHint.length > 0 ? target.blockedHint : '当前条件不满足，无法选择';
      return { ok: false, message: hint, awardedClue: '' };
    }

    let awarded: string = '';
    if (target.addClue.length > 0 && state.addClue(target.addClue)) {
      awarded = target.addClue;
    }
    if (target.setFlag.length > 0) {
      state.setFlag(target.setFlag);
      state.pushLog('选择：' + target.label);
    }

    const nextId: string = target.nextNodeId;
    if (nextId.length === 0) {
      state.stage = RuleEngine.stageOf(state);
      return { ok: true, message: target.label, awardedClue: awarded };
    }
    const nextNode: EventNode | undefined = findNode(nextId);
    if (nextNode === undefined) {
      return { ok: false, message: '跳转目标不存在：' + nextId, awardedClue: awarded };
    }
    if (!RuleEngine.canEnter(nextId, state)) {
      state.stage = RuleEngine.stageOf(state);
      return {
        ok: false,
        message: '还进不去：' + RuleEngine.enterBlockedHint(nextId, state),
        awardedClue: awarded
      };
    }
    state.currentNodeId = nextId;
    state.markEntered(nextId);
    if (nextNode.awardClue.length > 0 && !state.hasFlag(nextNode.awardBlockedFlag)) {
      if (state.addClue(nextNode.awardClue)) {
        awarded = nextNode.awardClue;
        const clue = findClue(nextNode.awardClue);
        state.pushLog('获得线索：' + (clue === undefined ? nextNode.awardClue : clue.name));
      }
    }
    state.stage = RuleEngine.stageOf(state);
    return { ok: true, message: nextNode.title, awardedClue: awarded };
  }

  /** 阶段推进：接受调查 → 搜集线索 → 验证推理 → 作出判断 */
  static stageOf(state: GameState): number {
    if (state.endingId.length > 0) {
      return STAGE_JUDGE;
    }
    if (state.enteredNodeIds.indexOf(JUDGE_NODE) >= 0 || state.clueIds.length >= 3) {
      return STAGE_DEDUCE;
    }
    if (state.currentNodeId.length > 0) {
      return STAGE_COLLECT;
    }
    return STAGE_ACCEPT;
  }

  static stageLabel(stage: number): string {
    if (stage === STAGE_COLLECT) {
      return '搜集线索';
    }
    if (stage === STAGE_DEDUCE) {
      return '验证推理';
    }
    if (stage === STAGE_JUDGE) {
      return '作出判断';
    }
    return '接受调查';
  }

  /** 线索板上的线索是否足够支撑一次指认：书面证据 + 时间线证据 */
  static deductionReady(state: GameState): boolean {
    return state.hasClue('C2') && state.hasClue('C3');
  }

  static missingForJudgment(state: GameState): string[] {
    const missing: string[] = [];
    if (!state.hasClue('C2')) {
      missing.push('借阅机残页');
    }
    if (!state.hasClue('C3')) {
      missing.push('三层门禁日志');
    }
    return missing;
  }

  /**
   * 结局判定：五个条件全中才进入真相结局，其余进入悬案结局。
   * 这里刻意不把"证据不足"当成错误，而是让它成为另一种合法结局。
   */
  static evaluateJudgment(state: GameState, targetId: string): JudgmentResult {
    const passed: string[] = [];
    const failed: string[] = [];

    if (targetId === 'lin') {
      passed.push('指认对象为林越');
    } else {
      failed.push('指认对象不是林越');
    }
    if (state.hasClue('C2')) {
      passed.push('借阅残页签名残笔指向林越');
    } else {
      failed.push('缺少借阅机残页');
    }
    if (state.hasClue('C3')) {
      passed.push('门禁日志显示 23:41 林越在实验楼');
    } else {
      failed.push('缺少三层门禁日志');
    }
    if (state.hasClue('C6')) {
      passed.push('匿名便签字迹与残页一致');
    } else {
      failed.push('缺少匿名便签，字迹无法比对');
    }
    if (state.hasFlag(FLAG_LIN_EVADE)) {
      passed.push('林越对话中回避 23:41 的行踪');
    } else {
      failed.push('没有林越回避行踪的记录');
    }

    const total: number = 5;
    const score: number = Math.round((passed.length / total) * 100);
    const endingId: string = failed.length === 0 ? ENDING_TRUTH : ENDING_MISTAKE;
    const reason: string = failed.length === 0
      ? '证据链闭合：书面证据、时间线、字迹比对与当事人反应相互印证。'
      : '证据链仍有缺口：' + failed.join('；') + '。';
    return { endingId: endingId, evidenceScore: score, passed: passed, failed: failed, reason: reason };
  }

  /** 提交判断：把结论写回状态，调用方随后存档并跳转结局页 */
  static commitJudgment(state: GameState, targetId: string): JudgmentResult {
    const result: JudgmentResult = RuleEngine.evaluateJudgment(state, targetId);
    state.judgmentTarget = targetId;
    state.endingId = result.endingId;
    state.evidenceScore = result.evidenceScore;
    state.judgePassed = result.passed.slice();
    state.judgeFailed = result.failed.slice();
    state.stage = STAGE_JUDGE;
    state.pushLog('最终判断：' + targetId + '，结局 ' + result.endingId);
    return result;
  }

  /** 新开一局：只保留起始节点，其余全部清空 */
  static newGame(): GameState {
    const state: GameState = new GameState();
    state.currentNodeId = START_NODE;
    state.markEntered(START_NODE);
    state.stage = STAGE_COLLECT;
    state.pushLog('开始调查：匿名短信');
    return state;
  }

  /** 调试与测试用：把线索直接塞满，检查上限逻辑 */
  static clueCount(state: GameState): number {
    return state.clueIds.length;
  }

  static clueLimit(): number {
    return MAX_CLUE_COUNT;
  }
}
