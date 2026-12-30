import test from "node:test";
import assert from "node:assert/strict";

import {
  DEFAULT_REPO_URL,
  DEFAULT_SITE_URL,
  resolveSiteConfig,
} from "../src/lib/site_config.ts";

test("resolveSiteConfig resolves Halibut-Electronics defaults and explicit overrides", () => {
  const localDefault = resolveSiteConfig({});
  assert.equal(localDefault.repoUrl, DEFAULT_REPO_URL);
  assert.equal(localDefault.siteUrl, DEFAULT_SITE_URL);

  const fork = resolveSiteConfig({
    GITHUB_REPOSITORY: "rwjblue/HaliKey-Releases",
  });
  assert.equal(fork.repoUrl, "https://github.com/rwjblue/HaliKey-Releases");
  assert.equal(fork.siteUrl, "https://rwjblue.github.io/HaliKey-Releases/");

  const pagesBuild = resolveSiteConfig({
    GITHUB_REPOSITORY: "Halibut-Electronics/HaliKey-Releases",
    PUBLIC_SITE_URL: "https://halibut-electronics.github.io/HaliKey-Releases",
  });
  assert.equal(pagesBuild.repoUrl, "https://github.com/Halibut-Electronics/HaliKey-Releases");
  assert.equal(pagesBuild.siteUrl, "https://halibut-electronics.github.io/HaliKey-Releases/");
});
