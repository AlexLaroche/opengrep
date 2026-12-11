import { run } from "./a";
export function go() {
  const g = run.bind(null);
  g(source());
}
