import { ping } from "./net";
export function go(): void {
  ping(source()).then((v: string) => {
    // ruleid: promise-executor-resolve-value
    sink(v);
  });
  ping("10.0.0.1").then((v: string) => {
    // ok: promise-executor-resolve-value
    sink(v);
  });
}
