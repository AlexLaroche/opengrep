import { indent } from "./indent";

export function render(depth) {
  // ruleid: join-separator-taints-result
  sink(indent(depth, source()));
  // ok: join-separator-taints-result
  sink(indent(depth, "  "));
}
