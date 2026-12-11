import { run } from "./a";
import { safe } from "./b";
export function go() {
  let g = run;
  g = safe;
  g(source());
}
