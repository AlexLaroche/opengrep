import { ping } from "./net";
function arp(address) {
  // ruleid: promise-executor-resolve-in-nested-function
  sink(address);
}
export function go() {
  ping(source()).then(arp);
}
export function control() {
  ping("10.0.0.1").then((v) => {
    // ok: promise-executor-resolve-in-nested-function
    sink(v);
  });
}
