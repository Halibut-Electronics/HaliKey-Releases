/**
 * Build-time site URL & repository identity helpers.
 */

export const DEFAULT_REPO_URL = "https://github.com/Halibut-Electronics/HaliKey-Releases";
export const DEFAULT_SITE_URL = "https://halibut-electronics.github.io/HaliKey-Releases/";
export const DEFAULT_CHANGELOG_URL = "https://halibut-electronics.github.io/HaliKey-Releases/flasher/changelog.html";

function normalizeSiteUrl(raw: string): string {
  const trimmed = String(raw || DEFAULT_SITE_URL).trim();
  return trimmed.endsWith("/") ? trimmed : `${trimmed}/`;
}

export interface ResolvedSiteConfig {
  repoUrl: string;
  siteUrl: string;
}

export function resolveSiteConfig(env: Record<string, string | boolean | undefined> = {}): ResolvedSiteConfig {
  const ghRepo = String(env.GITHUB_REPOSITORY || "").trim();
  const repoUrl = String(env.PUBLIC_REPO_URL || "").trim() ||
    (ghRepo ? `https://github.com/${ghRepo}` : DEFAULT_REPO_URL);

  let derivedSiteUrl = DEFAULT_SITE_URL;
  if (ghRepo.includes("/")) {
    const [repoOwner, repo] = ghRepo.split("/", 2);
    if (repoOwner && repo) {
      derivedSiteUrl = `https://${repoOwner.toLowerCase()}.github.io/${repo}/`;
    }
  }
  const siteUrl = normalizeSiteUrl(String(env.PUBLIC_SITE_URL || "").trim() || derivedSiteUrl);

  return { repoUrl, siteUrl };
}

export function getBuildSiteConfig(): ResolvedSiteConfig {
  const metaEnv = (typeof import.meta !== "undefined" && (import.meta as any).env) || {};
  const procEnv = (globalThis as any).process?.env || {};
  return resolveSiteConfig({
    PUBLIC_REPO_URL: metaEnv.PUBLIC_REPO_URL ?? procEnv.PUBLIC_REPO_URL,
    PUBLIC_SITE_URL: metaEnv.PUBLIC_SITE_URL ?? procEnv.PUBLIC_SITE_URL,
    GITHUB_REPOSITORY: procEnv.GITHUB_REPOSITORY,
  });
}
