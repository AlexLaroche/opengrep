import { Printer, other } from "./lib";

export function go() {
  new Printer().print(source());
  other(source());
}
