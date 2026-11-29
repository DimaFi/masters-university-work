const fs = require("node:fs");
const path = require("node:path");
const { execFileSync } = require("node:child_process");
const repo = path.resolve(__dirname, "../../../dem-frontend");
const prettier = require(path.join(repo, "node_modules/prettier"));

(async () => {
  const files = execFileSync("git", ["ls-files", "-z"], {
    cwd: repo,
    encoding: "utf8",
  })
    .split("\0")
    .filter(Boolean);
  let normalized = 0;
  for (const file of files) {
    const filePath = path.join(repo, file);
    const { inferredParser } = await prettier.getFileInfo(filePath);
    if (!inferredParser) continue;
    const text = fs.readFileSync(filePath, "utf8");
    if (!text.includes("\r\n")) continue;
    fs.writeFileSync(filePath, text.replace(/\r\n/g, "\n"));
    normalized += 1;
  }
  console.log(
    `Normalized CRLF to LF in ${normalized} tracked text files; Git index unchanged.`,
  );
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
