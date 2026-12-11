import { Svc } from "./a";
export function go() {
  function make() {
    return new Svc();
  }
  make().run(source());
}
