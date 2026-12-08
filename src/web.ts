import { WebPlugin } from '@capacitor/core';

import type { AacPlugin } from './definitions';

const UNAVAILABLE = 'Automatic Assessment Configuration is only available on iOS.';

export class AacWeb extends WebPlugin implements AacPlugin {
  async start(): Promise<void> {
    throw this.unavailable(UNAVAILABLE);
  }

  async stop(): Promise<void> {
    throw this.unavailable(UNAVAILABLE);
  }

  async isActive(): Promise<{ active: boolean }> {
    return { active: false };
  }
}
