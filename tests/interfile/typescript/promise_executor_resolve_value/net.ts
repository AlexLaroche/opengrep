export function ping(address: string): Promise<string> {
  return new Promise<string>((resolve) => {
    resolve(address);
  });
}
