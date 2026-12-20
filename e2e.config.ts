import type { E2EConfig } from 'e2e';
import { desktop } from '@e2e-dev/desktop';

export default {
  // Replace com.apple.calculator with your app's bundle id, or set appPath to a built .app.
  targets: [{ name: 'macos', engine: desktop(), app: { bundleId: 'com.apple.calculator' } }],
} satisfies E2EConfig;
