# @cantoo/capacitor-aac

Capacitor plugin that starts / stops Apple **Automatic Assessment Configuration** (`AEAssessmentSession`) on iOS.

Android and web: `start` / `stop` are no-ops (resolve), so exam code can call them on every platform.

## Install

```bash
npm install @cantoo/capacitor-aac
npx cap sync
```

## iOS entitlement

The host app needs the entitlement:

```
com.apple.developer.automatic-assessment-configuration
```

Request it via Apple’s [Automatic Assessment Configuration Entitlement Request](https://developer.apple.com/contact/request/automatic-assessment-configuration/) form if you don’t have it yet. Add it to the app’s entitlements file (Xcode → Signing & Capabilities).

## Usage

```ts
import { Aac } from '@cantoo/capacitor-aac';

await Aac.start();
// … run the exam …
await Aac.stop();

Aac.addListener('interrupted', ({ message }) => {
  // Hide sensitive UI; the plugin ends the session for you.
  console.warn('AAC interrupted', message);
});
```

| Method | Notes |
| --- | --- |
| `start()` | Resolves after the OS has applied restrictions. |
| `stop()` | Resolves after restrictions are lifted. No-op if inactive. |
| `isActive()` | `{ active: boolean }` |

## API surface

JS name: `Aac` · methods: `start`, `stop`, `isActive` · event: `interrupted`.
