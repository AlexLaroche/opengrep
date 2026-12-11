class Client {
  then(x) {
    // ok: async-factory-not-followed
    sink(x);
  }
}
export async function load() {
  return new Client();
}
