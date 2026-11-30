const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { chromium } = require(
  process.env.PLAYWRIGHT_MODULE ||
    "C:/Program Files/WindowsApps/OpenAI.CodexPrimaryRuntime.v26-1123-915-0_26.1123.915.0_x64__3k8sg7r9htsxt/dependencies/node/node_modules/playwright",
);

(async () => {
  const browser = await chromium.launch({ channel: "chrome", headless: true });
  try {
    const page = await browser.newPage();
    const errors = [];
    page.on("pageerror", (error) => errors.push(error.message));
    page.on("console", (message) => {
      if (message.type() === "error") errors.push(message.text());
    });
    const results = { fixtures: [], application: [], errors, navigation: {} };
    for (const width of [320, 360, 375, 768, 1024, 1280, 1440, 1920]) {
      await page.setViewportSize({ width, height: 1000 });
      await page.goto("http://127.0.0.1:5173/b11-checks.local/");
      await page.locator('[data-scenario="normal"] a').waitFor();
      const metrics = await page.evaluate(() => {
        const cards = [...document.querySelectorAll("[data-scenario]")];
        const rect = (element) => {
          const { x, y, width, height, right, bottom } =
            element.getBoundingClientRect();
          return { x, y, width, height, right, bottom };
        };
        return {
          width: innerWidth,
          scrollWidth: document.documentElement.scrollWidth,
          cards: cards.map((el) => ({
            scenario: el.dataset.scenario,
            ...rect(el),
            card: rect(el.firstElementChild),
            link: el.querySelector("a") && rect(el.querySelector("a")),
            sections:
              el.querySelector('[class*="sections"]') &&
              rect(el.querySelector('[class*="sections"]')),
            title: el.querySelector("h3") && {
              ...rect(el.querySelector("h3")),
              lineHeight: parseFloat(
                getComputedStyle(el.querySelector("h3")).lineHeight,
              ),
              fullHeight: el.querySelector("h3").scrollHeight,
            },
          })),
        };
      });
      assert.equal(metrics.scrollWidth, width, `Fixture overflow at ${width}`);
      const columns = metrics.cards.filter(
        (card) => Math.abs(card.y - metrics.cards[0].y) < 1,
      ).length;
      assert.equal(
        columns,
        width < 600 ? 1 : width < 900 ? 2 : 3,
        `Columns at ${width}`,
      );
      for (const item of metrics.cards) {
        assert(
          item.x >= -1 && item.right <= width + 1,
          `Grid overflow: ${item.scenario} ${width}`,
        );
        assert(
          Math.abs(item.card.width - item.width) <= 1,
          `Card width: ${item.scenario}`,
        );
        if (item.link)
          assert(
            Math.abs(item.link.height - item.card.height) <= 1,
            `Link height: ${item.scenario}`,
          );
        if (item.title)
          assert(
            item.title.height <= item.title.lineHeight * 2 + 1,
            `Title clamp: ${item.scenario}`,
          );
        if (item.sections)
          assert(
            item.sections.height <= 53,
            `Section rows: ${item.scenario} ${width}`,
          );
      }
      assert.equal(
        await page
          .locator('[data-scenario="many"] [aria-label="Ещё секций: 9"]')
          .count(),
        1,
      );
      assert.equal(
        await page
          .locator('[data-scenario="thousand"] [aria-label="Ещё секций: 997"]')
          .count(),
        1,
      );
      assert.equal(
        await page
          .locator('[data-scenario="three"] [aria-label^="Ещё секций"]')
          .count(),
        0,
      );
      assert.equal(
        await page
          .locator('[data-scenario="many"] [class*="sections"] .MuiChip-root')
          .count(),
        4,
      );
      assert.equal(
        await page
          .locator('[data-scenario="empty"] [class*="sections"] .MuiChip-root')
          .count(),
        0,
      );
      assert.equal(
        await page
          .locator('[data-scenario="normal"] [class*="statusChip"]')
          .count(),
        0,
      );
      assert.equal(
        await page
          .locator('[data-scenario="closed"] [class*="statusChip"]')
          .innerText(),
        "Регистрация закрыта",
      );
      assert.equal(
        await page
          .locator('[data-scenario="past"] [class*="statusChip"]')
          .innerText(),
        "Мероприятие прошло",
      );
      assert.equal(
        await page.locator("a a, a button").count(),
        0,
        "Nested interactive elements",
      );
      assert.equal(
        await page
          .locator('[data-scenario="skeleton"] [aria-hidden="true"]')
          .count(),
        1,
      );
      assert.equal(
        await page
          .locator(
            '[data-scenario="skeleton"] a, [data-scenario="skeleton"] button, [data-scenario="skeleton"] [tabindex]',
          )
          .count(),
        0,
      );
      await page.screenshot({
        path: path.join(__dirname, "../screenshots", `fixtures-${width}.png`),
        fullPage: true,
        animations: "disabled",
      });
      const skeleton = page.locator('[data-scenario="skeleton"]');
      const before = await skeleton.boundingBox();
      await page.getByRole("button", { name: "Заменить skeleton" }).click();
      const after = await skeleton.boundingBox();
      assert(
        Math.abs(before.height - after.height) <= 1,
        `Skeleton height shift at ${width}: ${before.height} -> ${after.height}`,
      );
      assert(
        Math.abs(before.width - after.width) <= 1,
        `Skeleton width shift at ${width}`,
      );
      results.fixtures.push({
        ...metrics,
        columns,
        skeletonReplacement: { before, after },
      });
    }
    await page.setViewportSize({ width: 375, height: 900 });
    await page.goto("http://127.0.0.1:5173/b11-checks.local/");
    await page.locator('[data-scenario="normal"] a').waitFor();
    await page.keyboard.press("Tab");
    const focused = await page.evaluate(() => ({
      tag: document.activeElement.tagName,
      href: document.activeElement.getAttribute("href"),
      outline: getComputedStyle(document.activeElement).outlineStyle,
      outlineWidth: getComputedStyle(document.activeElement).outlineWidth,
      focusVisible: document.activeElement.matches(":focus-visible"),
    }));
    assert.equal(focused.tag, "A");
    assert.equal(focused.href, "/event/conf-2023");
    assert.equal(focused.focusVisible, true);
    assert.equal(focused.outline, "solid");
    assert.equal(focused.outlineWidth, "3px");
    await page.screenshot({
      path: path.join(__dirname, "../screenshots/focus-375.png"),
      fullPage: false,
      animations: "disabled",
    });
    await page.keyboard.press("Enter");
    await page.waitForURL("**/event/conf-2023");
    await page.goto("http://127.0.0.1:5173/b11-checks.local/");
    const [popup] = await Promise.all([
      page.context().waitForEvent("page"),
      page
        .locator('[data-scenario="normal"] a')
        .click({ modifiers: ["Control"] }),
    ]);
    await popup.waitForURL("**/event/conf-2023");
    await popup.close();
    await page
      .locator('[data-scenario="empty"] a')
      .getByText("Подробнее")
      .click();
    await page.waitForURL("**/event/empty");
    results.navigation = {
      tabAndEnter: true,
      controlClickNewTab: true,
      detailsClick: true,
      focused,
    };
    await page.emulateMedia({ reducedMotion: "reduce" });
    await page.goto("http://127.0.0.1:5173/b11-checks.local/");
    await page.locator('[data-scenario="normal"] a').waitFor();
    assert.equal(
      await page
        .locator('[data-scenario="normal"] .MuiCard-root')
        .evaluate((el) => getComputedStyle(el).transitionDuration),
      "0s",
    );
    await page.route("**/config.js", (route) =>
      route.fulfill({
        contentType: "application/javascript",
        body: 'window.__APP_CONFIG__ = {VITE_AUTH_ENABLED: "false"};',
      }),
    );
    await page.route("**/api/v1/**", (route) => route.fulfill({ json: [] }));
    for (const width of [320, 375, 768, 1024, 1440, 1920]) {
      await page.setViewportSize({ width, height: 1000 });
      await page.goto("http://127.0.0.1:5173/events");
      await page
        .getByRole("heading", { name: "Научная конференция 2023" })
        .waitFor();
      const metric = await page.evaluate(() => {
        const container = document.querySelector('[class*="pageContainer"]');
        const cards = [
          ...container.querySelectorAll(".MuiGrid-container > .MuiGrid-root"),
        ].map((el) => {
          const { x, y, right, width, height } = el.getBoundingClientRect();
          return { x, y, right, width, height };
        });
        return {
          width: innerWidth,
          scrollWidth: document.documentElement.scrollWidth,
          containerScrollWidth: container.scrollWidth,
          containerWidth: container.clientWidth,
          cards,
        };
      });
      assert(
        metric.containerScrollWidth <= metric.containerWidth + 1,
        `Catalog container overflow at ${width}`,
      );
      assert(
        metric.cards.every((card) => card.x >= 0 && card.right <= width + 1),
        `Catalog cards overflow at ${width}`,
      );
      results.application.push(metric);
      await page.screenshot({
        path: path.join(__dirname, "../screenshots", `catalog-${width}.png`),
        fullPage: true,
        animations: "disabled",
      });
    }
    await page.setViewportSize({ width: 1440, height: 1000 });
    await page.goto("http://127.0.0.1:5173/events");
    await page
      .getByRole("link", { name: "Научная конференция 2023", exact: true })
      .click();
    await page.waitForURL("**/event/conf-2023");
    await page
      .getByRole("heading", { name: "Научная конференция 2023", level: 1 })
      .waitFor();
    results.navigation.realEventPage = true;
    await page.screenshot({
      path: path.join(__dirname, "../screenshots/event-details-1440.png"),
      fullPage: true,
      animations: "disabled",
    });
    assert.deepEqual(errors, [], "Browser console/page errors");
    fs.writeFileSync(
      path.join(__dirname, "browser-results.json"),
      JSON.stringify(results, null, 2),
    );
    console.log(
      JSON.stringify(
        {
          passed: true,
          fixtureWidths: results.fixtures.map((item) => item.width),
          application: results.application.map(({ width, scrollWidth }) => ({
            width,
            scrollWidth,
          })),
          navigation: results.navigation,
          errors,
        },
        null,
        2,
      ),
    );
  } finally {
    await browser.close();
  }
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
