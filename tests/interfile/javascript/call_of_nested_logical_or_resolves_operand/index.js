import { emit } from "./util";

export function nested(a, b) {
  (a || emit || b)(source());
}
