/**
 * SaveService.ets
 * 持久化层：用 Preferences 把整局状态写成本地键值对。
 * 只存"业务状态"，不存 UI 选中态；写入失败不抛给界面，而是返回布尔结果由上层提示。
 */
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { GameState } from '../model/GameState';

const STORE_NAME: string = 'mist_archive_store';
const KEY_STATE: string = 'game_state';
const KEY_SAVED_AT: string = 'saved_at';

export class SaveService {
  private static store: preferences.Preferences | undefined = undefined;

  private static async openStore(context: common.Context): Promise<preferences.Preferences> {
    if (SaveService.store !== undefined) {
      return SaveService.store;
    }
    const options: preferences.Options = { name: STORE_NAME };
    const store: preferences.Preferences = await preferences.getPreferences(context, options);
    SaveService.store = store;
    return store;
  }

  /** 保存整局状态，返回是否落盘成功 */
  static async save(context: common.Context, state: GameState): Promise<boolean> {
    try {
      const store: preferences.Preferences = await SaveService.openStore(context);
      state.updatedAt = Date.now();
      const text: string = state.toJson();
      await store.put(KEY_STATE, text);
      await store.put(KEY_SAVED_AT, state.updatedAt);
      await store.flush();
      return true;
    } catch (err) {
      return false;
    }
  }

  /** 读取存档，没有存档或存档损坏都返回 null */
  static async load(context: common.Context): Promise<GameState | null> {
    try {
      const store: preferences.Preferences = await SaveService.openStore(context);
      const raw: preferences.ValueType = await store.get(KEY_STATE, '');
      if (typeof raw !== 'string' || raw.length === 0) {
        return null;
      }
      const state: GameState | null = GameState.fromJson(raw);
      return state;
    } catch (err) {
      return null;
    }
  }

  /** 存档时间戳，用于首页"继续上次调查"旁边的时间提示 */
  static async savedAt(context: common.Context): Promise<number> {
    try {
      const store: preferences.Preferences = await SaveService.openStore(context);
      const raw: preferences.ValueType = await store.get(KEY_SAVED_AT, 0);
      if (typeof raw === 'number') {
        return raw;
      }
      return 0;
    } catch (err) {
      return 0;
    }
  }

  static async hasSave(context: common.Context): Promise<boolean> {
    const state: GameState | null = await SaveService.load(context);
    return state !== null;
  }

  /** 清档：重开一局或结局后重置都走这里 */
  static async clear(context: common.Context): Promise<boolean> {
    try {
      const store: preferences.Preferences = await SaveService.openStore(context);
      await store.delete(KEY_STATE);
      await store.delete(KEY_SAVED_AT);
      await store.flush();
      return true;
    } catch (err) {
      return false;
    }
  }
}
