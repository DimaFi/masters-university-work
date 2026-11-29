const fs = require("node:fs");
const path = require("node:path");
const { execFileSync } = require("node:child_process");
const repo = path.resolve(__dirname, "../../../dem-frontend");
const prettier = require(path.join(repo, "node_modules/prettier"));

(async () => {
  const files = execFileSync(
    "git",
    ["ls-tree", "-r", "--name-only", "6a3f349"],
    { cwd: repo, encoding: "utf8" },
  )
    .trim()
    .split("\n");
  const failures = [];
  let checked = 0;
  for (const file of files) {
    const { inferredParser } = await prettier.getFileInfo(
      path.join(repo, file),
    );
    if (!inferredParser) continue;
    const text = execFileSync("git", ["show", `6a3f349:${file}`], {
      cwd: repo,
      encoding: "utf8",
    });
    checked += 1;
    if (!(await prettier.check(text, { filepath: file }))) failures.push(file);
  }
  const result = {
    base: "6a3f349",
    checked,
    failures,
    note: "Original Git blobs, without Windows checkout CRLF conversion",
  };
  fs.writeFileSync(
    path.join(__dirname, "format-git-baseline.json"),
    JSON.stringify(result, null, 2),
  );
  console.log(JSON.stringify(result, null, 2));
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
