import { Conf } from "./conf";

export function go() {
  // the second object replaced the one with extra
  new Conf().extra(source());
}
