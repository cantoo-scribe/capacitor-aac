import { WebPlugin } from '@capacitor/core';

import type { AacPlugin } from './definitions';

/**
 * No-op stub: AAC is iOS-only. Resolves so callers can invoke start/stop
 * unconditionally in cross-platform exam code.
 */
export class AacWeb extends WebPlugin implements AacPlugin {
  async start(): Promise<void> {}

  async stop(): Promise<void> {}

  async isActive(): Promise<{ active: boolean }> {
    return { active: false };
  }
}
