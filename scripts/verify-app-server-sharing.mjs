#!/usr/bin/env node

import { execFileSync, spawn } from "node:child_process";
import { existsSync, mkdtempSync, mkdirSync, readdirSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import readline from "node:readline";

const CODEX_BIN = process.env.CODEX_BIN || "codex";
const TIMEOUT_MS = 20_000;
const INTERACTIVE_SOURCE_KINDS = [
  "cli",
  "vscode",
  "exec",
  "appServer",
  "subAgent",
  "subAgentReview",
  "subAgentCompact",
  "subAgentThreadSpawn",
  "subAgentOther",
  "unknown",
];

class AppServerClient {
  constructor(name, codexHome) {
    this.name = name;
    this.nextId = 1;
    this.pending = new Map();
    this.notifications = [];
    this.notificationWaiters = [];
    this.stderr = "";
    this.exited = false;

    this.proc = spawn(
      CODEX_BIN,
      ["app-server", "--listen", "stdio://", "-c", "thread_unload_delay_secs=0"],
      {
      env: { ...process.env, CODEX_HOME: codexHome },
      stdio: ["pipe", "pipe", "pipe"],
      },
    );

    const stdout = readline.createInterface({ input: this.proc.stdout });
    stdout.on("line", (line) => this.handleLine(line));
    this.proc.stderr.on("data", (chunk) => {
      this.stderr += chunk.toString();
      if (this.stderr.length > 16_000) this.stderr = this.stderr.slice(-16_000);
    });
    this.proc.on("exit", (code, signal) => {
      this.exited = true;
      for (const { reject, timer } of this.pending.values()) {
        clearTimeout(timer);
        reject(new Error(`${this.name} exited code=${code} signal=${signal}\n${this.stderr}`));
      }
      this.pending.clear();
    });
  }

  handleLine(line) {
    let message;
    try {
      message = JSON.parse(line);
    } catch {
      return;
    }

    if (message.id !== undefined) {
      const pending = this.pending.get(message.id);
      if (!pending) return;
      this.pending.delete(message.id);
      clearTimeout(pending.timer);
      if (message.error) pending.reject(message.error);
      else pending.resolve(message.result);
      return;
    }

    for (let index = 0; index < this.notificationWaiters.length; index += 1) {
      const waiter = this.notificationWaiters[index];
      if (waiter.method === message.method && waiter.predicate(message)) {
        this.notificationWaiters.splice(index, 1);
        clearTimeout(waiter.timer);
        waiter.resolve(message);
        return;
      }
    }
    this.notifications.push(message);
  }

  request(method, params = {}, timeoutMs = TIMEOUT_MS) {
    if (this.exited) {
      return Promise.reject(new Error(`${this.name} is not running\n${this.stderr}`));
    }
    const id = this.nextId++;
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        this.pending.delete(id);
        reject(new Error(`${this.name} timed out waiting for ${method}`));
      }, timeoutMs);
      this.pending.set(id, { resolve, reject, timer });
      this.proc.stdin.write(`${JSON.stringify({ id, method, params })}\n`);
    });
  }

  notify(method, params = {}) {
    this.proc.stdin.write(`${JSON.stringify({ method, params })}\n`);
  }

  waitForNotification(method, predicate = () => true, timeoutMs = TIMEOUT_MS) {
    const existingIndex = this.notifications.findIndex(
      (message) => message.method === method && predicate(message),
    );
    if (existingIndex >= 0) {
      const [message] = this.notifications.splice(existingIndex, 1);
      return Promise.resolve(message);
    }
    return new Promise((resolve, reject) => {
      const waiter = {
        method,
        predicate,
        resolve,
        reject,
        timer: setTimeout(() => {
          this.notificationWaiters = this.notificationWaiters.filter((item) => item !== waiter);
          reject(new Error(`${this.name} timed out waiting for notification ${method}`));
        }, timeoutMs),
      };
      this.notificationWaiters.push(waiter);
    });
  }

  async initialize() {
    const result = await this.request("initialize", {
      clientInfo: {
        name: `codex-share-verify-${this.name.toLowerCase()}`,
        title: `Codex Share Verify ${this.name}`,
        version: "0.1.0",
      },
      capabilities: { experimentalApi: false },
    });
    this.notify("initialized", {});
    return result;
  }

  async stop() {
    if (this.exited) return;
    this.proc.stdin.end();
    await new Promise((resolve) => {
      const timer = setTimeout(() => this.proc.kill("SIGTERM"), 2_000);
      this.proc.once("exit", () => {
        clearTimeout(timer);
        resolve();
      });
    });
    if (!this.exited) this.proc.kill("SIGKILL");
  }
}

function summarizeThread(thread) {
  if (!thread) return null;
  return {
    id: thread.id,
    name: thread.name ?? null,
    cwd: thread.cwd ?? null,
    status: thread.status ?? null,
  };
}

function summarizeError(error) {
  if (!error) return null;
  return {
    code: error.code ?? null,
    message: error.message ?? String(error),
  };
}

function findThread(response, threadId) {
  return (response?.data ?? []).find((thread) => thread.id === threadId) ?? null;
}

async function listThreads(client) {
  return client.request("thread/list", {
    limit: 50,
    sourceKinds: INTERACTIVE_SOURCE_KINDS,
    useStateDbOnly: true,
  });
}

async function runShellTurn(client, threadId, command) {
  const completed = client.waitForNotification(
    "turn/completed",
    (message) => message.params?.threadId === threadId,
  );
  await client.request("thread/shellCommand", { threadId, command });
  return completed;
}

async function unsubscribeAndWait(client, threadId) {
  const closed = client.waitForNotification(
    "thread/closed",
    (message) => message.params?.threadId === threadId,
  );
  const response = await client.request("thread/unsubscribe", { threadId });
  await closed;
  return response;
}

function sqliteIntegrity(codexHome) {
  const results = {};
  for (const name of [
    "state_5.sqlite",
    "thread_history_1.sqlite",
    "turn_metadata_1.sqlite",
    "goals_1.sqlite",
    "queue_1.sqlite",
  ]) {
    const dbPath = join(codexHome, name);
    if (!existsSync(dbPath)) continue;
    results[name] = execFileSync("sqlite3", [dbPath, "PRAGMA integrity_check;"], {
      encoding: "utf8",
    }).trim();
  }
  return results;
}

async function main() {
  const root = mkdtempSync(join(tmpdir(), "codex-app-server-sharing-"));
  const codexHome = join(root, "codex-home");
  const workspaceA = join(root, "workspace-a");
  const workspaceB = join(root, "workspace-b");
  mkdirSync(codexHome, { recursive: true });
  mkdirSync(workspaceA, { recursive: true });
  mkdirSync(workspaceB, { recursive: true });

  const report = {
    codexVersion: null,
    tempCodexHome: codexHome,
    steps: [],
    conclusions: {},
  };

  let clientA;
  let clientB;
  try {
    clientA = new AppServerClient("A", codexHome);
    const initA = await clientA.initialize();
    report.codexVersion = initA?.userAgent ?? null;
    report.steps.push({ name: "start-a", ok: true });

    clientB = new AppServerClient("B", codexHome);
    await clientB.initialize();
    report.steps.push({ name: "start-b-while-a-is-running", ok: true });

    const threadAStart = await clientA.request("thread/start", {
      cwd: workspaceA,
      ephemeral: false,
    });
    const threadA = threadAStart.thread;
    await runShellTurn(clientA, threadA.id, "printf codex-share-test");
    report.steps.push({
      name: "a-create-and-persist-thread",
      ok: true,
      thread: summarizeThread(threadA),
    });

    const listFromB = await listThreads(clientB);
    report.steps.push({
      name: "b-list-after-persist",
      ok: true,
      visibleInList: Boolean(findThread(listFromB, threadA.id)),
      thread: summarizeThread(findThread(listFromB, threadA.id)),
    });

    const readFromB = await clientB.request("thread/read", {
      threadId: threadA.id,
      includeTurns: false,
    });
    report.steps.push({
      name: "b-read-without-resume",
      ok: readFromB?.thread?.id === threadA.id,
      thread: summarizeThread(readFromB?.thread),
    });

    let blockedWhileAOwns = null;
    try {
      const result = await clientB.request("thread/resume", { threadId: threadA.id });
      blockedWhileAOwns = { ok: false, result: summarizeThread(result?.thread) };
    } catch (error) {
      blockedWhileAOwns = {
        ok: true,
        blocked: true,
        error: summarizeError(error),
      };
    }
    report.steps.push({ name: "b-resume-blocked-while-a-owns-thread", ...blockedWhileAOwns });

    const unsubscribeA = await unsubscribeAndWait(clientA, threadA.id);
    report.steps.push({
      name: "a-unsubscribe-and-release-writer",
      ok: unsubscribeA?.status === "unsubscribed",
      result: unsubscribeA,
    });

    const resumeB = await clientB.request("thread/resume", { threadId: threadA.id });
    report.steps.push({
      name: "b-resume-after-a-unload",
      ok: resumeB?.thread?.id === threadA.id,
      thread: summarizeThread(resumeB?.thread),
    });

    let aBlockedByB = null;
    try {
      const result = await clientA.request("thread/resume", { threadId: threadA.id });
      aBlockedByB = { ok: false, result: summarizeThread(result?.thread) };
    } catch (error) {
      aBlockedByB = { ok: true, blocked: true, error: summarizeError(error) };
    }
    report.steps.push({ name: "a-resume-blocked-while-b-owns-thread", ...aBlockedByB });

    await unsubscribeAndWait(clientB, threadA.id);
    const resumeAAgain = await clientA.request("thread/resume", { threadId: threadA.id });
    report.steps.push({
      name: "a-resume-after-b-unload",
      ok: resumeAAgain?.thread?.id === threadA.id,
      thread: summarizeThread(resumeAAgain?.thread),
    });
    await unsubscribeAndWait(clientA, threadA.id);

    const [startA2, startB2] = await Promise.all([
      clientA.request("thread/start", {
        cwd: workspaceA,
        ephemeral: false,
      }),
      clientB.request("thread/start", {
        cwd: workspaceB,
        ephemeral: false,
      }),
    ]);
    const threadA2 = startA2.thread;
    const threadB2 = startB2.thread;
    await Promise.all([
      runShellTurn(clientA, threadA2.id, "printf parallel-a"),
      runShellTurn(clientB, threadB2.id, "printf parallel-b"),
    ]);
    const [readB2FromA, readA2FromB, turnsB2FromA] = await Promise.all([
      clientA.request("thread/read", { threadId: threadB2.id, includeTurns: false }),
      clientB.request("thread/read", { threadId: threadA2.id, includeTurns: false }),
      clientA.request("thread/turns/list", {
        threadId: threadB2.id,
        limit: 10,
        itemsView: "summary",
      }),
    ]);
    report.steps.push({
      name: "parallel-different-thread-writes",
      ok:
        readB2FromA?.thread?.id === threadB2.id &&
        readA2FromB?.thread?.id === threadA2.id &&
        (turnsB2FromA?.data?.length ?? 0) >= 1,
      threads: [summarizeThread(threadA2), summarizeThread(threadB2)],
      turnsVisibleAcrossProcesses: turnsB2FromA?.data?.length ?? 0,
    });

    await unsubscribeAndWait(clientA, threadA2.id);
    await unsubscribeAndWait(clientB, threadB2.id);
    await clientA.stop();
    await clientB.stop();
    clientA = null;
    clientB = null;
    report.steps.push({ name: "stop-both-servers", ok: true });

    const integrity = sqliteIntegrity(codexHome);
    report.sqliteIntegrity = integrity;
    report.steps.push({
      name: "sqlite-integrity-check",
      ok: Object.values(integrity).every((value) => value === "ok"),
      result: integrity,
    });

    const lockDir = join(codexHome, "thread-writer-locks");
    const leftoverLocks = existsSync(lockDir)
      ? readdirSync(lockDir).filter((name) => name.endsWith(".lock") && name !== ".coordination.lock")
      : [];
    report.leftoverThreadLocks = leftoverLocks;
    report.steps.push({
      name: "no-leftover-thread-writer-locks",
      ok: leftoverLocks.length === 0,
      result: leftoverLocks,
    });
  } catch (error) {
    report.steps.push({ name: "verification-failed", ok: false, error: summarizeError(error) });
  } finally {
    if (clientA) await clientA.stop().catch(() => {});
    if (clientB) await clientB.stop().catch(() => {});
  }

  report.conclusions = {
    twoServersStartOnSameCodexHome: report.steps.find((step) => step.name === "start-b-while-a-is-running")?.ok === true,
    persistedThreadVisibleAcrossProcesses: report.steps.find((step) => step.name === "b-read-without-resume")?.ok === true,
    sameThreadLockPreventsParallelWriters:
      report.steps.find((step) => step.name === "b-resume-blocked-while-a-owns-thread")?.blocked === true &&
      report.steps.find((step) => step.name === "a-resume-blocked-while-b-owns-thread")?.blocked === true,
    sequentialHandoffWorksAfterUnload:
      report.steps.find((step) => step.name === "b-resume-after-a-unload")?.ok === true &&
      report.steps.find((step) => step.name === "a-resume-after-b-unload")?.ok === true,
    parallelDifferentThreadsWork: report.steps.find((step) => step.name === "parallel-different-thread-writes")?.ok === true,
    sqliteIntegrityOk: report.steps.find((step) => step.name === "sqlite-integrity-check")?.ok === true,
    noLeftoverThreadLocks: report.steps.find((step) => step.name === "no-leftover-thread-writer-locks")?.ok === true,
  };

  const passed = report.steps.every((step) => step.ok !== false);
  report.passed = passed;
  console.log(JSON.stringify(report, null, 2));
  if (!passed || process.env.KEEP_VERIFY_TMP) {
    console.error(`Verification temp directory retained at: ${root}`);
  } else {
    rmSync(root, { recursive: true, force: true });
  }
  process.exitCode = passed ? 0 : 1;
}

await main();
