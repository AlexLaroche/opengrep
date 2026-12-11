import { Ops } from "./ops";
export function go(target) {
  new Ops().run(target, "literal", source());
}
