import { afterEach, expect, test } from "bun:test";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { QueryObserver } from "@tanstack/react-query";
import { spaceQueryClient } from "./src/client";

afterEach(() => {
  spaceQueryClient.clear();
});

test("fire-and-forget mutation refetches active queries and marks inactive queries stale", async () => {
  let activeCalls = 0;
  let inactiveCalls = 0;

  await spaceQueryClient.fetchQuery({
    queryKey: ["board", "b"],
    queryFn: async () => ({ rev: ++inactiveCalls }),
  });

  const observer = new QueryObserver(spaceQueryClient, {
    queryKey: ["board", "a"],
    queryFn: async () => ({ rev: ++activeCalls }),
  });
  const unsub = observer.subscribe(() => {});
  await new Promise((r) => setTimeout(r, 20));
  expect(activeCalls).toBe(1);
  expect(inactiveCalls).toBe(1);

  const mutation = spaceQueryClient.getMutationCache().build(spaceQueryClient, {
    mutationFn: async () => ({ ok: true }),
  });
  await mutation.execute(undefined);
  await new Promise((r) => setTimeout(r, 20));

  expect(activeCalls).toBe(2);
  expect(inactiveCalls).toBe(1);
  expect(spaceQueryClient.getQueryState(["board", "b"])?.isInvalidated).toBe(true);

  await spaceQueryClient.ensureQueryData({
    queryKey: ["board", "b"],
    queryFn: async () => ({ rev: ++inactiveCalls }),
    revalidateIfStale: true,
  });
  await new Promise((r) => setTimeout(r, 20));
  expect(inactiveCalls).toBe(2);

  unsub();
});

test("mutation with onSuccess marks other cached queries stale without forcing an unrequested active refetch", async () => {
  let activeCalls = 0;
  let otherCalls = 0;

  await spaceQueryClient.fetchQuery({
    queryKey: ["boards"],
    queryFn: async () => ({ count: ++otherCalls }),
  });

  const observer = new QueryObserver(spaceQueryClient, {
    queryKey: ["board", "a"],
    queryFn: async () => ({ rev: ++activeCalls }),
  });
  const unsub = observer.subscribe(() => {});
  await new Promise((r) => setTimeout(r, 20));
  expect(activeCalls).toBe(1);

  const mutation = spaceQueryClient.getMutationCache().build(spaceQueryClient, {
    mutationFn: async () => ({ rev: 99 }),
    onSuccess: (data) => {
      spaceQueryClient.setQueryData(["board", "a"], data);
    },
  });
  await mutation.execute(undefined);
  await new Promise((r) => setTimeout(r, 20));

  expect(activeCalls).toBe(1);
  expect(spaceQueryClient.getQueryData(["board", "a"])).toEqual({ rev: 99 });
  expect(spaceQueryClient.getQueryState(["board", "a"])?.isInvalidated).toBe(false);
  expect(spaceQueryClient.getQueryState(["boards"])?.isInvalidated).toBe(true);

  unsub();
});

test("mutation with meta.skipAutoInvalidate opts out of cache invalidation", async () => {
  await spaceQueryClient.fetchQuery({
    queryKey: ["boards"],
    queryFn: async () => ({ count: 1 }),
  });

  const mutation = spaceQueryClient.getMutationCache().build(spaceQueryClient, {
    mutationFn: async () => ({ ok: true }),
    meta: { skipAutoInvalidate: true },
  });
  await mutation.execute(undefined);

  expect(spaceQueryClient.getQueryState(["boards"])?.isInvalidated).toBe(false);
});

test("SDK stylesheet themes default white Recharts tooltips in dark mode without clobbering custom styles", () => {
  const css = readFileSync(join(import.meta.dir, "styles.css"), "utf8");
  expect(css).toContain('.recharts-default-tooltip:is(');
  expect(css).toContain('[style*="background-color: rgb(255, 255, 255)"]');
  expect(css).toContain('background-color: var(--surface, #1a1a1a) !important;');
  expect(css).toContain(':root[data-hatch-host-theme][data-hatch-color-scheme="dark"]');
});
