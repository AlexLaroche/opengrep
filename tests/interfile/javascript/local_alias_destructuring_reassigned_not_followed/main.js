import { run, safe } from "./a";
export function go() {
  let g = run;
  ({ g } = { g: safe });
  g(source());
}
