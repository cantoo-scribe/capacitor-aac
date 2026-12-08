import { registerPlugin } from '@capacitor/core';

import type { AacPlugin } from './definitions';

const Aac = registerPlugin<AacPlugin>('Aac', {
  web: () => import('./web').then((m) => new m.AacWeb()),
});

export * from './definitions';
export { Aac };
