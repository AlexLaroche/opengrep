import { load } from "./a";
export function go() {
  load().then(source());
}
