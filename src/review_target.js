export function locateTarget(input) {
  if (!input || typeof input !== "string") {
    return null;
  }
  return input.trim().toLowerCase();
}

