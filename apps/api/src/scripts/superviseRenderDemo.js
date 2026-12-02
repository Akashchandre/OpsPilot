import { spawn } from "node:child_process";

const children = new Set();
let stopping = false;

function stop(exitCode) {
  if (stopping) return;
  stopping = true;
  process.exitCode = exitCode;
  for (const child of children) child.kill("SIGTERM");
}

process.once("SIGTERM", () => stop(0));
process.once("SIGINT", () => stop(0));

for (const entry of ["server.js", "worker.js"]) {
  const child = spawn(process.execPath, ["--import", "tsx", `apps/api/src/${entry}`], {
    stdio: "inherit",
  });
  children.add(child);
  child.once("exit", (code) => {
    children.delete(child);
    stop(code || 1);
  });
  child.once("error", (error) => {
    children.delete(child);
    console.error(`Failed to start ${entry}: ${error.code ?? error.name}`);
    stop(1);
  });
}
