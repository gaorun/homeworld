export interface GreetOptions {
  uppercase?: boolean;
}

export function greet(name: string, options: GreetOptions = {}): string {
  const message = `Hello, ${name}!`;
  return options.uppercase ? message.toUpperCase() : message;
}
