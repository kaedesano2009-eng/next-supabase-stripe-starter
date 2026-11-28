import { expect, test } from '@playwright/test';

/**
 * IPA「安全なウェブサイトの作り方」6 (CSRF) / ASVS V4 の検証。
 * 正規の Server Action 送信を捕捉し、Origin を外部サイトに書き換えて再送すると拒否されることを確認する。
 */
test('server action rejects cross-origin POST (CSRF)', async ({ page, request, baseURL }) => {
  await page.goto('/en/contact');
  let captured: { headers: Record<string, string>; body: Buffer | null; url: string } | null = null;
  await page.route('**/en/contact', async (route) => {
    const req = route.request();
    if (req.method() === 'POST' && req.headers()['next-action']) {
      captured = { headers: req.headers(), body: req.postDataBuffer(), url: req.url() };
    }
    await route.continue();
  });
  await page.fill('#f-name', 'Fictional Person');
  await page.fill('#f-email', 'csrf@example.test');
  await page.fill('#f-message', 'CSRF test with fictional data.');
  await page.check('#f-consentPrivacy');
  await page.getByTestId('form-submit').click();
  await expect(page.getByTestId('form-success')).toBeVisible();
  expect(captured).not.toBeNull();
  const c = captured!;

  // 同一オリジンからの再送は受理される（比較対象）
  const same = await request.post(c.url, {
    headers: { ...c.headers, origin: baseURL! },
    data: c.body!,
  });
  expect(same.status()).toBe(200);

  // 外部オリジンからの送信は拒否される
  const cross = await request.post(c.url, {
    headers: { ...c.headers, origin: 'https://evil.example' },
    data: c.body!,
  });
  expect(cross.status()).toBeGreaterThanOrEqual(400);
  const text = await cross.text();
  expect(text).not.toContain('INQ-');
});
