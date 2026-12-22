shader_type spatial;
// Anclaje de compatibilidad para conservar nodos, atlas, escalas y navegación.
// El sprite anterior nunca participa en el render.
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment() { discard; }
