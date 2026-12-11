import { compile } from "./template";

export function render() {
  return compile({ name: source() });
}
