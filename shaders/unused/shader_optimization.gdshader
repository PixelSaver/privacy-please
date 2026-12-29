shader_type canvas_item;
// Comparisons are component-wise: 1.0 for true, 0.0 for false.

// True where x equals y.
vec4 when_eq(vec4 x, vec4 y) {
  return 1.0 - abs(sign(x - y));
}

// True where x differs from y.
vec4 when_neq(vec4 x, vec4 y) {
  return abs(sign(x - y));
}

// True where x is greater than y.
vec4 when_gt(vec4 x, vec4 y) {
  return max(sign(x - y), 0.0);
}

// True where x is less than y.
vec4 when_lt(vec4 x, vec4 y) {
  return max(sign(y - x), 0.0);
}

// True where x is greater than or equal to y.
vec4 when_ge(vec4 x, vec4 y) {
  return 1.0 - when_lt(x, y);
}

// True where x is less than or equal to y.
vec4 when_le(vec4 x, vec4 y) {
  return 1.0 - when_gt(x, y);
}

// Logical helpers expect binary masks (0.0 or 1.0 in each component).

// True where both masks are true.
vec4 and(vec4 a, vec4 b) {
  return a * b;
}

// True where at least one mask is true.
vec4 or(vec4 a, vec4 b) {
  return min(a + b, 1.0);
}

// True where exactly one mask is true.
vec4 xor(vec4 a, vec4 b) {
  return mod(a + b, 2.0);
}

// Flips true and false in each component.
vec4 mask_not(vec4 a) {
  return 1.0 - a;
}
