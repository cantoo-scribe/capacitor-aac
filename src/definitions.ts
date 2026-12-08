import type { PluginListenerHandle } from '@capacitor/core';

export interface InterruptedEvent {
  message: string;
}

/**
 * Apple Automatic Assessment Configuration (AAC) via `AEAssessmentSession`.
 * Active on iOS / iPadOS only. On other platforms, `start` / `stop` are no-ops
 * and `isActive` returns `{ active: false }`.
 */
export interface AacPlugin {
  /** Begin assessment mode. Resolves after restrictions are applied (iOS). */
  start(): Promise<void>;

  /** End assessment mode. Resolves after restrictions are lifted. No-op if inactive. */
  stop(): Promise<void>;

  /** Whether an assessment session is currently active. */
  isActive(): Promise<{ active: boolean }>;

  /**
   * Fired when the OS interrupts an active session. Hide sensitive UI;
   * the plugin then ends the session.
   */
  addListener(
    eventName: 'interrupted',
    listenerFunc: (event: InterruptedEvent) => void,
  ): Promise<PluginListenerHandle>;

  removeAllListeners(): Promise<void>;
}
