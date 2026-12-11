import { Ops, Batch } from "./ops";
export function go() {
  const ops = new Ops();
  ops.run("show", source());
}
export function goAll() {
  const batch = new Batch();
  batch.runAll("show", [source()]);
}
