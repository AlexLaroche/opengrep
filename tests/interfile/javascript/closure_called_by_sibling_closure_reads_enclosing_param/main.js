import { compile } from "./lib";
export function go() {
  const template = compile(source());
  template();
}
