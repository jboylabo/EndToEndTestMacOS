import type { E2EConfig } from 'e2e';
import { desktop } from '@e2e-dev/desktop';

export default {
  targets: [
    {
      name: 'macos',
      engine: desktop({ physicalInput: true }),
      app: { appPath: 'build/Build/Products/Debug/EndToEndTestMacOS.app' },
    },
  ],
} satisfies E2EConfig;
