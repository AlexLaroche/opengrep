import { run, safe } from "./a";
export function go() {
  let g = run;
  g! = safe;
  g(source());
}
