import { test } from '@e2e-dev/desktop';
import { expect } from 'e2e';

test('Calculator opens', async ({ app, screen }) => {
  await app.open();
  await expect(screen.getByRole('button', '7')).toBeVisible();
});
