extends RefCounted
# DLSS y Reflex, si el complemento va instalado junto al juego (sólo Windows con Vulkan).
# Sin él, o sin una gráfica RTX, todo esto responde que no y el juego sigue igual.
const NOMBRE="LatencyUpscaling"
const CALIDADES=["AUTOMÁTICA","DLAA","CALIDAD","EQUILIBRADA","RENDIMIENTO","ULTRA RENDIMIENTO"]
const REFLEX=["NO","SÍ","SÍ + BOOST"]
static func hay()->bool:return Engine.has_singleton(NOMBRE)
static func uno()->Object:return Engine.get_singleton(NOMBRE) if hay() else null
static func dlss()->bool:return hay() and uno().is_dlss_supported()
static func reflex()->bool:return hay() and uno().is_reflex_supported()
static func poner_dlss(si:bool,calidad:int):
 if hay():uno().set("dlss_enabled",si and dlss());uno().set("dlss_quality",calidad)
static func poner_reflex(modo:int,fps:int):
 if hay():uno().set("reflex_mode",modo);uno().set("reflex_fps_limit",float(fps))
static func estado()->String:return uno().get_dlss_status() if hay() else ""
static func corte():
 if hay():uno().reset_dlss_history()
