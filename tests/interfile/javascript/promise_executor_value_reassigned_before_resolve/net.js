export function ping(address) {
  return new Promise(function (resolve) {
    address = "10.0.0.1";
    resolve(address);
  });
}
export function pingAsGiven(address) {
  return new Promise(function (resolve) {
    resolve(address);
  });
}
