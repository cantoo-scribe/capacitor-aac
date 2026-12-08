import type { PluginListenerHandle } from '@capacitor/core';

export interface InterruptedEvent {
  message: string;
}

/**
 * Apple Automatic Assessment Configuration (AAC) via `AEAssessmentSession`.
 * Supported on iOS / iPadOS only. Other platforms reject with `unavailable`.
 */
export interface AacPlugin {
  /**
   * Begin an assessment session. Resolves only after the OS has finished
   * applying restrictions (`assessmentSessionDidBegin`).
   */
  start(): Promise<void>;

  /**
   * End the active assessment session. Resolves after restrictions are lifted.
   * Safe to call when no session is active.
   */
  stop(): Promise<void>;

  /** Whether an assessment session is currently active. */
  isActive(): Promise<{ active: boolean }>;

  /**
   * Fired when the OS interrupts an active session. Sensitive UI should be
   * hidden immediately; the plugin then ends the session.
   */
  addListener(
    eventName: 'interrupted',
    listenerFunc: (event: InterruptedEvent) => void,
  ): Promise<PluginListenerHandle>;

  removeAllListeners(): Promise<void>;
}
