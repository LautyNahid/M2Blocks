const palette = [
  "#f7f3e9", // crema muy claro
  "#f0e6d2", // beige claro
  "#e8c5a0", // durazno suave
  "#f2a65a", // naranja claro
  "#ef8354", // naranja medio
  "#d16666", // rojo coral
  "#c94545", // rojo fuerte
  "#a73737"  // rojo oscuro
];
export function numberToColor(value: number): string {
  if (value === 0) return "#cccccc";
  const idx = ((Math.log2(value) - 1) % palette.length + palette.length) % palette.length;
  return palette[idx];
}

export function delay(milliseconds: number) {
    return new Promise(resolve => setTimeout(resolve, milliseconds));
}