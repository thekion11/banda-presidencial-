# Propuesta de plantilla de exportación a medida (docs/DECISIONES.md §EV). NO se usa todavía en el CI.
# Uso, desde un clon de godotengine/godot en la etiqueta 4.7.2-stable:
#   scons platform=android arch=arm64 target=template_release profile=/ruta/a/tools/motor/custom.py
#   scons platform=windows arch=x86_64 target=template_release profile=/ruta/a/tools/motor/custom.py
# Cada módulo apagado se verificó con grep sobre game/, sim/, tests/, project.godot y los recursos importados
# (9-dic-2026). Si el juego empieza a usar alguno, hay que volver a encenderlo aquí.

optimize = "size"  # la plantilla oficial optimiza por velocidad; el juego es por turnos y 2D casi todo
lto = "full"
deprecated = "no"
disable_3d = "no"  # Comité 3D y obras 3D
disable_advanced_gui = "no"

# Sin uso en el juego (ninguna clase de estos módulos aparece en el código ni en escenas):
module_webrtc_enabled = "no"
module_openxr_enabled = "no"
module_mobile_vr_enabled = "no"
module_webxr_enabled = "no"
module_csg_enabled = "no"
module_navigation_2d_enabled = "no"
module_navigation_3d_enabled = "no"
module_gridmap_enabled = "no"
module_multiplayer_enabled = "no"
module_enet_enabled = "no"
module_websocket_enabled = "no"
module_jsonrpc_enabled = "no"
module_upnp_enabled = "no"
module_gltf_enabled = "no"
module_fbx_enabled = "no"
module_noise_enabled = "no"
module_theora_enabled = "no"
module_mp3_enabled = "no"  # el audio es .ogg (musica.gd) y .wav
module_lightmapper_rd_enabled = "no"
module_xatlas_unwrap_enabled = "no"
module_vhacd_enabled = "no"
module_camera_enabled = "no"
module_mono_enabled = "no"

# Se quedan, porque se usan:
#   gdscript; regex (linea_carta.gd); ogg y vorbis (música); webp (arte de cartas importado como WebP con pérdida,
#   auditoría 08-dic §5); svg (icon.svg); freetype y text_server_adv (Inter y Space Grotesk con pesos variables);
#   interactive_music no se usa pero pesa poco y Musica podría crecer: se deja.
