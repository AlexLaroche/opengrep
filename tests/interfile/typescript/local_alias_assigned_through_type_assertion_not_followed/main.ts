import { run, safe } from "./a";
export function go() {
  let g: any = run;
  (g as any) = safe;
  g(source());
}
