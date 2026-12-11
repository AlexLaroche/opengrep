import { run } from "./a";
export function go(o) {
  let g = run;
  ({ ...g } = o);
  g(source());
}
