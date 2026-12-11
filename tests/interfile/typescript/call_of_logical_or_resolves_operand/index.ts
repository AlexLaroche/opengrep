import { generate } from "./generate";

export function compile(alt?: (p: string, d: string) => void) {
  (alt || generate)(source(), "html");
}
