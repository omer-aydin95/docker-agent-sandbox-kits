# Browser automation tools

For browser automation, this repository intentionally reuses Docker's maintained v3 Playwright mixin instead of carrying a second copy of the same browser installation logic.

Official mixin: [`docker.io/sbx/playwright:latest`](https://hub.docker.com/r/sbx/playwright)

It provides:

- Playwright CLI and `@playwright/test`.
- Headless Chromium and its headless shell.
- A matching Playwright release selected through the required `version` kit argument.
- Setup logic for Chromium's native libraries and missing Node/npm.
- Its own install-time and runtime network permissions.
- Agent instructions describing how to use the browser and where browser binaries are stored.

The currently published mixin reports Playwright `1.66.0`. Pin that release explicitly when creating the sandbox:

```powershell
sbx run docker.io/sbx/shell:1.1.0 `
  --name browser-lab `
  --kit docker.io/sbx/playwright:latest `
  --kit-arg version=1.66.0 `
  .
```

Combine it with this repository's Node.js mixin (recommended when you want Node 26 rather than the mixin's fallback Node version):

```powershell
sbx run docker.io/sbx/shell:1.1.0 `
  --name node-browser-lab `
  --kit .\mixins\nodejs `
  --kit docker.io/sbx/playwright:latest `
  --kit-arg version=1.66.0 `
  .
```

## Verify

```bash
node --version
playwright --version

node - <<'NODE'
const { chromium } = require('playwright');
(async () => {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();
  await page.goto('data:text/html,<title>Sandbox browser OK</title>');
  console.log(await page.title());
  await browser.close();
})().catch((error) => {
  console.error(error);
  process.exit(1);
});
NODE
```

The example uses a `data:` URL and does not require access to an external website. To browse a real site, the sandbox's effective network policy must also allow that site's hostname; the Playwright mixin's browser-download permissions do not grant general website access.

## Important implementation details

- The official mixin provisions Chromium only. Firefox and WebKit require additional native packages and downloads.
- It has no display server, so use headless browser mode. Headed mode, codegen, and Playwright UI require a display server.
- Its lifecycle install step runs `apt-get update` and installs Chromium packages. The mixin declares install-time access to the Debian/DHI package sources and Docker/GitHub CLI repositories. If sandbox initialization fails with an apt/proxy error, inspect the lifecycle logs and fix package-repository connectivity before changing the browser mixin.
- The mixin allows Playwright browser-download hosts, not arbitrary sites that the agent may visit. Grant access to target sites separately and narrowly.
- Treat page content, downloads, and browser instructions as untrusted input. Keep browser work inside the isolated sandbox and do not expose host credentials to the browser process.

Because Docker maintains this mixin and its lifecycle integration, update it by checking the published `sbx/playwright` specification and the Playwright release notes rather than copying its implementation into this repository.
