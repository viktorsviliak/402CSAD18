// Перевірка результату агента (команда /check). Файли проєкту не змінює.
import { spawnSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";

const win = process.platform === "win32";
const run = (cmd) => {
  const r = spawnSync(cmd, { shell: true, encoding: "utf8", env: { ...process.env, NO_COLOR: "1" } });
  return { ok: r.status === 0, out: `${r.stdout ?? ""}${r.stderr ?? ""}` };
};
const read = (f) => (existsSync(f) ? readFileSync(f, "utf8").replace(/\r\n/g, "\n") : "");
const missing = (files) => files.filter((f) => !existsSync(f));
const needPackage = () => (existsSync("package.json") ? null : "немає package.json, спершу /create-build");
const results = [];
const check = (name, fn) => {
  let error;
  try { error = fn(); } catch (e) { error = e.message; }
  results.push(!error);
  console.log(`${String(results.length).padStart(2)}  ${error ? "FAIL" : "PASS"}  ${name}${error ? `: ${error}` : ""}`);
};

const agent = ".github/agents/build-engineer.agent.md";
const skills = ["project-scaffold", "build-and-test", "github-actions"].map((s) => `.github/skills/${s}/SKILL.md`);
const steps = ["git-init", "create-project", "create-build", "create-actions", "check"];
const prompts = [...steps, "project-init"].map((c) => `.github/prompts/${c}.prompt.md`);

check("manifest: роль, заборони, критерії завершення", () => {
  const lost = ["## Роль", "## Заборонені дії", "## Критерії завершення"].filter((h) => !read(agent).includes(h));
  return lost.length ? `немає розділів ${lost.join(", ")}` : null;
});
check("skills: вхід, вихід, перевірки", () => {
  const bad = skills.filter((f) => !["## Вхід", "## Вихід", "## Перевірки"].every((h) => read(f).includes(h)));
  return bad.length ? bad.join(", ") : null;
});
check("commands: 5 операцій і оркестратор", () => missing(prompts).join(", ") || null);
check("project-init: правильний порядок команд", () => {
  const pos = steps.map((s) => read(prompts[5]).indexOf(`](${s}.prompt.md)`));
  return pos.every((p, i) => p >= 0 && (i === 0 || p > pos[i - 1])) ? null : `позиції ${pos}`;
});
check("файли проєкту на місці", () =>
  missing(["src/hello.ts", "src/calculator.ts", "tests/calculator.test.ts", "package.json",
    "package-lock.json", "tsconfig.json", "ci.sh", "ci.bat", ".gitignore"]).join(", ") || null);
check("складання: npm run build", () => {
  // Без проєкту нічого не запускаємо: npx створив би кеш поза .gitignore.
  if (needPackage()) return needPackage();
  if (!existsSync("node_modules") && !run("npm ci").ok) return "npm ci завершився з помилкою";
  const r = run("npm run build");
  return r.ok && existsSync("dist/hello.js") ? null : r.out.trim().split("\n").slice(-3).join(" ");
});
check("запуск: Hello, World!", () => {
  if (!existsSync("dist/hello.js")) return "немає dist/hello.js";
  const r = run("node dist/hello.js");
  return r.ok && r.out.startsWith("Hello, World!") ? null : r.out.trim().split("\n")[0];
});
check("тест BasicAddition", () => {
  if (needPackage()) return needPackage();
  const r = run("npx vitest run --reporter=verbose");
  if (r.ok && /BasicAddition/.test(r.out)) return null;
  return r.out.split("\n").find((l) => /Error:/.test(l))?.trim() ?? "тест не пройшов або не знайдений";
});
check("ci.yml: три ОС, тільки ci.sh / ci.bat", () => {
  const y = read(".github/workflows/ci.yml");
  const lost = ["ubuntu-latest", "windows-latest", "macos-latest", "pull_request:"].filter((s) => !y.includes(s));
  if (lost.length) return `немає ${lost.join(", ")}`;
  const runs = [...y.matchAll(/^\s*(?:- )?run:\s*(.+)$/gm)].map((m) => m[1].trim());
  const extra = runs.filter((r) => !["./ci.sh", "ci.bat", ".\\ci.bat"].includes(r));
  return runs.length && !extra.length ? null : `зайві команди: ${extra.join("; ") || "немає run"}`;
});
check("Git: ci.sh має право на виконання", () =>
  run("git ls-files -s ci.sh").out.startsWith("100755") ? null : "git update-index --chmod=+x ci.sh");
check("Git: немає build-каталогів і секретів", () => {
  const bad = run("git ls-files").out.split("\n").filter((f) => /^(dist|build|node_modules)\/|\.env$|\.pem$|\.key$/.test(f));
  return bad.length ? bad.join(", ") : null;
});

const ok = results.every(Boolean);
console.log(`\n${results.filter(Boolean).length}/${results.length} PASS (${win ? "Windows" : process.platform})`);
console.log(`STATUS: ${ok ? "PASSED" : "FAILED"}`);
process.exit(ok ? 0 : 1);
