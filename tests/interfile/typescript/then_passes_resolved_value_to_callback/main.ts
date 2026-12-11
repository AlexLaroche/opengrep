import { handle } from "./handler";
export async function go(): Promise<void> {
  const n: number = await fetchText(source()).then(handle);
  // ok: then-passes-resolved-value-to-callback
  sink(n);
}
