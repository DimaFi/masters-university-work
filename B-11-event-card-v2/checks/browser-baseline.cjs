const fs = require("node:fs");
const path = require("node:path");
const { chromium } = require(
  process.env.PLAYWRIGHT_MODULE ||
    "C:/Program Files/WindowsApps/OpenAI.CodexPrimaryRuntime.v26-1123-915-0_26.1123.915.0_x64__3k8sg7r9htsxt/dependencies/node/node_modules/playwright",
);

(async () => {
  const browser = await chromium.launch({ channel: "chrome", headless: true });
  const page = await browser.newPage();
  await page.route("**/config.js", (route) =>
    route.fulfill({
      contentType: "application/javascript",
      body: 'window.__APP_CONFIG__ = {VITE_AUTH_ENABLED: "false"};',
    }),
  );
  await page.route("**/api/v1/**", (route) => route.fulfill({ json: [] }));
  const results = [];
  for (const width of [320, 375, 768, 1440]) {
    await page.setViewportSize({ width, height: 1000 });
    await page.goto("http://127.0.0.1:5173/events");
    await page
      .getByRole("heading", { name: "Научная конференция 2023" })
      .waitFor();
    results.push(
      await page.evaluate(() => ({
        width: innerWidth,
        scrollWidth: document.documentElement.scrollWidth,
        page: document
          .querySelector('[class*="pageContainer"]')
          .getBoundingClientRect()
          .toJSON(),
        overflowing: [...document.querySelectorAll("body *")]
          .filter((el) => el.getBoundingClientRect().right > innerWidth + 1)
          .slice(0, 8)
          .map((el) => ({ tag: el.tagName, class: el.className })),
      })),
    );
    if ([375, 1440].includes(width))
      await page.screenshot({
        path: path.join(__dirname, "../screenshots", `before-${width}.png`),
        fullPage: true,
      });
  }
  fs.writeFileSync(
    path.join(__dirname, "browser-baseline.json"),
    JSON.stringify(results, null, 2),
  );
  console.log(JSON.stringify(results, null, 2));
  await browser.close();
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
