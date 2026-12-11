import { run } from "./a";
export function go(xs) {
  const g = run.bind(null, ...xs);
  g(source());
}
