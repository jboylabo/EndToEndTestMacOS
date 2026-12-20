import { test, describe } from '@e2e-dev/desktop';
import { expect } from 'e2e';

describe('でかけどき', { tags: ['departure'] }, () => {
  test('出発時刻をセットして開始し、停止する', async ({ app, screen, desktop }) => {
    // 1. アプリ起動
    await app.open();
    const picker = screen.getByLabel('出発時刻');
    const box = (await picker.boundingBox())!;
    const midY = box.y + box.height / 2;

    // 2. 時刻をよる10:00(22:00)にセット
    //    日付ピッカーは時・分のパーツごとにタップして数字キーで入力する。
    //    分の先頭に '0' は入力できない(DatePickerの仕様)ので、
    //    時をひとつ前の 21 にして ':59' から ↑キーで繰り上げて 22:00 にする。
    await screen.tapAt({ x: box.x + box.width / 4, y: midY });
    await desktop.keyboard.press('2');
    await desktop.keyboard.press('1');
    await screen.tapAt({ x: box.x + box.width * 0.62, y: midY });
    for (const key of ['5', '9', 'ArrowUp'] as const) {
      await desktop.keyboard.press(key);
    }
    await screen.getByRole('button', 'スタート').waitFor();

    // 3. 開始
    await screen.getByRole('button', 'スタート').tap();
    await screen.getByText('22:00 出発').waitFor();
    await app.screenshot('countdown');

    // 4. 停止
    await screen.getByRole('button', '再設定').tap();

    await expect(screen.getByText('何時に出かける？')).toBeVisible();
    await expect(screen.getByRole('button', 'スタート')).toBeVisible();
  });
});
