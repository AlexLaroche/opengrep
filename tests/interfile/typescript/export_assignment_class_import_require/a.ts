class Svc {
  run(x: string) {
    // ruleid: export-assignment-class-import-require
    sink(x);
  }
}
class Kept {
  run(x: string) {
    // ok: export-assignment-class-import-require
    sink(x);
  }
}
export = Svc;
