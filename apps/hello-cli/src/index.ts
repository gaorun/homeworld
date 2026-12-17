#!/usr/bin/env node
import { greet } from '@homeworld/greeting';

const args = process.argv.slice(2);
const name = args.find((arg) => !arg.startsWith('-')) ?? 'homeworld';
const uppercase = args.includes('--upper');

console.log(greet(name, { uppercase }));
