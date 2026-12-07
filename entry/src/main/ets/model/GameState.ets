/**
 * GameState.ets
 * 一局调查的完整状态。除 UI 选中态外，所有业务状态都收敛到这一个对象，
 * 以便"改一次状态、存一次档"，并在进程重启后原样恢复。
 */

export const MAX_CLUE_COUNT: number = 6;
export const STAGE_ACCEPT: number = 1;
export const STAGE_COLLECT: number = 2;
export const STAGE_DEDUCE: number = 3;
export const STAGE_JUDGE: number = 4;

export class GameState {
  /** 当前停留的事件节点，空串表示尚未开始 */
  currentNodeId: string = '';
  /** 已进入过的节点，用于"一次性事件"与进度统计 */
  enteredNodeIds: string[] = [];
  /** 已收集的线索 id 列表 */
  clueIds: string[] = [];
  /** 剧情标记（对话选择留下的痕迹），供后续节点与结局使用 */
  flags: Record<string, boolean> = {};
  /** 阶段：1 接受调查 / 2 搜集线索 / 3 验证推理 / 4 作出判断 */
  stage: number = STAGE_ACCEPT;
  /** 最终指认对象 */
  judgmentTarget: string = '';
  /** 已进入的结局 id，空串表示未结束 */
  endingId: string = '';
  /** 最终判断的证据分（0–100），0 表示尚未提交判断 */
  evidenceScore: number = 0;
  /** 判定时命中的条件描述，供结局页展示证据链 */
  judgePassed: string[] = [];
  /** 判定时未命中的条件描述，供结局页展示证据缺口 */
  judgeFailed: string[] = [];
  /** 操作日志，线索板与存档预览用 */
  log: string[] = [];
  /** 最近一次保存时间戳 */
  updatedAt: number = 0;

  hasClue(clueId: string): boolean {
    return this.clueIds.indexOf(clueId) >= 0;
  }

  /**
   * 添加线索，重复收集与超出上限都返回 false。
   * 线索总数为 6，重复与越界都属于需要被规则层拦截的异常输入。
   */
  addClue(clueId: string): boolean {
    if (clueId.length === 0) {
      return false;
    }
    if (this.hasClue(clueId)) {
      return false;
    }
    if (this.clueIds.length >= MAX_CLUE_COUNT) {
      return false;
    }
    this.clueIds.push(clueId);
    return true;
  }

  hasFlag(flag: string): boolean {
    if (flag.length === 0) {
      return false;
    }
    return this.flags[flag] === true;
  }

  setFlag(flag: string): void {
    if (flag.length > 0) {
      this.flags[flag] = true;
    }
  }

  markEntered(nodeId: string): void {
    if (this.enteredNodeIds.indexOf(nodeId) < 0) {
      this.enteredNodeIds.push(nodeId);
    }
  }

  pushLog(line: string): void {
    this.log.push(line);
    if (this.log.length > 60) {
      this.log.splice(0, this.log.length - 60);
    }
  }

  /** 深拷贝：给规则层做纯函数式的试算，避免中途失败污染原状态 */
  clone(): GameState {
    const copy: GameState = new GameState();
    copy.currentNodeId = this.currentNodeId;
    copy.enteredNodeIds = this.enteredNodeIds.slice();
    copy.clueIds = this.clueIds.slice();
    copy.stage = this.stage;
    copy.judgmentTarget = this.judgmentTarget;
    copy.endingId = this.endingId;
    copy.evidenceScore = this.evidenceScore;
    copy.judgePassed = this.judgePassed.slice();
    copy.judgeFailed = this.judgeFailed.slice();
    copy.log = this.log.slice();
    copy.updatedAt = this.updatedAt;
    const flagKeys: string[] = Object.keys(this.flags);
    for (let i = 0; i < flagKeys.length; i++) {
      const key: string = flagKeys[i];
      copy.flags[key] = this.flags[key];
    }
    return copy;
  }

  toJson(): string {
    return JSON.stringify(this);
  }

  /**
   * 反序列化：损坏的存档、缺字段的旧版本、非法类型都返回 null，
   * 由调用方决定"提示并开新局"，而不是抛异常崩溃。
   */
  static fromJson(text: string): GameState | null {
    if (text.length === 0) {
      return null;
    }
    try {
      const raw: GameState = JSON.parse(text) as GameState;
      if (raw === null || raw === undefined) {
        return null;
      }
      if (typeof raw.clueIds !== 'object' || raw.clueIds === null) {
        return null;
      }
      const state: GameState = new GameState();
      state.currentNodeId = typeof raw.currentNodeId === 'string' ? raw.currentNodeId : '';
      state.enteredNodeIds = Array.isArray(raw.enteredNodeIds) ? raw.enteredNodeIds : [];
      state.clueIds = raw.clueIds;
      state.flags = raw.flags === undefined || raw.flags === null ? {} : raw.flags;
      state.stage = typeof raw.stage === 'number' ? raw.stage : STAGE_ACCEPT;
      state.judgmentTarget = typeof raw.judgmentTarget === 'string' ? raw.judgmentTarget : '';
      state.endingId = typeof raw.endingId === 'string' ? raw.endingId : '';
      state.evidenceScore = typeof raw.evidenceScore === 'number' ? raw.evidenceScore : 0;
      state.judgePassed = Array.isArray(raw.judgePassed) ? raw.judgePassed : [];
      state.judgeFailed = Array.isArray(raw.judgeFailed) ? raw.judgeFailed : [];
      state.log = Array.isArray(raw.log) ? raw.log : [];
      state.updatedAt = typeof raw.updatedAt === 'number' ? raw.updatedAt : 0;
      return state;
    } catch (err) {
      return null;
    }
  }
}
