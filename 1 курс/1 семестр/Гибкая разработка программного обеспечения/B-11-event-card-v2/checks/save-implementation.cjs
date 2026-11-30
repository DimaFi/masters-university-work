const fs = require("node:fs");
const path = require("node:path");
const { execFileSync, spawnSync } = require("node:child_process");
const repo = path.resolve(__dirname, "../../../dem-frontend");
const output = path.resolve(__dirname, "..");
const files = [
  "src/containers/Widgets/EventCard/EventCard.tsx",
  "src/containers/Widgets/EventCard/EventCard.module.scss",
  "src/containers/Widgets/EventCard/EventCardSkeleton.tsx",
  "src/containers/pages/Events/EventsPage.module.scss",
];
const base = "6a3f349aaf6cf3745ca09f08907d4c9c099c4e92";
let patch = execFileSync("git", ["diff", "--binary", base, "--", ...files], {
  cwd: repo,
  encoding: "utf8",
});
const indexedSkeleton = spawnSync(
  "git",
  ["ls-files", "--error-unmatch", "--", files[2]],
  { cwd: repo, encoding: "utf8" },
);
if (indexedSkeleton.status !== 0) {
  const added = spawnSync(
    "git",
    ["diff", "--no-index", "--binary", "--", "/dev/null", files[2]],
    { cwd: repo, encoding: "utf8" },
  );
  if (added.status !== 1)
    throw new Error(added.stderr || "Expected new skeleton diff");
  patch += added.stdout;
}
fs.writeFileSync(path.join(output, "implementation.patch"), patch);
for (const file of files) {
  const destination = path.join(output, "source", file);
  fs.mkdirSync(path.dirname(destination), { recursive: true });
  fs.copyFileSync(path.join(repo, file), destination);
}
execFileSync(
  "git",
  ["apply", "--reverse", "--check", path.join(output, "implementation.patch")],
  { cwd: repo },
);
console.log(
  "Saved four source files and verified complete patch against working tree.",
);
