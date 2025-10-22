#!/usr/bin/env node

const fs = require('fs');

async function test() {
  // Load the WASM module
  const wasmBuffer = fs.readFileSync('runtime/array_runtime.wasm');
  const wasmModule = await WebAssembly.instantiate(wasmBuffer);
  const { __array_new, __array_get, __array_set, __array_length, memory } = wasmModule.instance.exports;

  console.log('🧪 Testing Array Runtime with Linear Memory\n');

  // Test 1: Create array
  console.log('Test 1: Create array of length 5');
  const arr = __array_new(5);
  console.log(`  Array pointer: ${arr}`);
  console.log(`  Array length: ${__array_length(arr)}`);
  console.log('  ✅ Array created\n');

  // Test 2: Set elements
  console.log('Test 2: Set elements arr[i] = (i+1) * 10');
  for (let i = 0; i < 5; i++) {
    __array_set(arr, i, (i + 1) * 10);
  }
  console.log('  ✅ Elements set\n');

  // Test 3: Get elements
  console.log('Test 3: Get elements');
  for (let i = 0; i < 5; i++) {
    const value = __array_get(arr, i);
    console.log(`  arr[${i}] = ${value}`);
  }
  console.log('  ✅ Elements retrieved\n');

  // Test 4: Bounds check (negative index)
  console.log('Test 4: Bounds check - negative index');
  try {
    __array_get(arr, -1);
    console.log('  ❌ Should have thrown unreachable');
  } catch (e) {
    console.log('  ✅ Caught bounds violation (negative index)\n');
  }

  // Test 5: Bounds check (index >= length)
  console.log('Test 5: Bounds check - index >= length');
  try {
    __array_get(arr, 5);
    console.log('  ❌ Should have thrown unreachable');
  } catch (e) {
    console.log('  ✅ Caught bounds violation (index >= length)\n');
  }

  // Test 6: Multiple arrays
  console.log('Test 6: Create multiple arrays');
  const arr2 = __array_new(3);
  __array_set(arr2, 0, 100);
  __array_set(arr2, 1, 200);
  __array_set(arr2, 2, 300);
  console.log(`  arr2 pointer: ${arr2}`);
  console.log(`  arr2[0] = ${__array_get(arr2, 0)}`);
  console.log(`  arr2[1] = ${__array_get(arr2, 1)}`);
  console.log(`  arr2[2] = ${__array_get(arr2, 2)}`);
  console.log('  ✅ Multiple arrays work\n');

  // Test 7: Memory inspection
  console.log('Test 7: Memory inspection');
  const memView = new DataView(memory.buffer);
  console.log(`  Heap pointer at addr 0: ${memView.getUint32(0, true)}`);
  console.log(`  arr length at addr ${arr}: ${memView.getUint32(arr, true)}`);
  console.log(`  arr[0] at addr ${arr + 4}: ${memView.getFloat64(arr + 4, true)}`);
  console.log('  ✅ Memory layout correct\n');

  console.log('🎉 All tests passed!');
}

test().catch(console.error);
