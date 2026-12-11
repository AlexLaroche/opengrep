import { run, safe } from "./a";
export function go() {
  let g = run;
  const call = () => g(source());
  g = safe;
  call();
}
