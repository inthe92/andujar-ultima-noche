// Reject semi-transparent matte outside the drops and between individual stems.
bool recortar(vec4 c, int mascara) {
 if (c.a < .43) return true;
 if (mascara == 1) return c.g > c.r * .49 || c.b > c.r * .72;
 if (mascara == 2) return c.b > c.r * .58 || c.g > c.r * .94;
 return false;
}
