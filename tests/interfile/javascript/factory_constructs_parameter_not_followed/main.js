import { build } from "./a";
class Other {
  save(x) {
    return x;
  }
}
export function go() {
  build(Other).save(source());
}
