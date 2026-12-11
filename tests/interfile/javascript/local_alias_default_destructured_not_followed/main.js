import { run, safe } from "./a";
export function go(o) {
  let g = run;
  ({ g = safe } = o);
  g(source());
}
