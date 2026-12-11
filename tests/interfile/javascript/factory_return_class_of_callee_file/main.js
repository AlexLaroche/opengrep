import { getSvc } from "./a";
class Svc {
  run(x) {
    // ok: factory-return-class-of-callee-file
    sink(x);
  }
}
export function go() {
  const s = getSvc();
  s.run(source());
}
